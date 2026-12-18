# Implementation Plan: Pistage automatique du chasseur

**Branch**: `001-auto-hunter-tracking` (branche git de travail : `develop`) | **Date**: 2026-12-15 | **Spec**: [spec.md](./spec.md)

## Summary

Un addon WoW pour Forever qui, à chaque changement de cible (et au début d'un combat), choisit le pistage de chasseur correspondant au type de la créature hostile ou neutre ciblée, afin d'obtenir le bonus du talent « Improved Tracking ». Il protège un pistage de récolte hors combat, le remplace en combat puis rétablit le pistage d'avant combat, ignore cibles amicales et mortes, et expose `/at on`, `/at off` et `/at test`.

Approche technique (détails dans [research.md](./research.md)) :
- Toute la décision est une **fonction pure** (`Decide`) qui reçoit un instantané (cible, pistage actif, combat, réglages) et renvoie « ne rien faire » ou « activer le sort X ». Elle ne touche à aucune API WoW : elle est vérifiable séparément du reste du code et réutilisée par `/at test`.
- Une couche **adaptateur** fine lit l'état réel du jeu (`UnitCreatureType`, `UnitReaction`, `C_Minimap.GetTrackingInfo`) pour construire l'instantané, et applique la décision avec `C_Minimap.SetTracking`.
- Réaction **uniquement par événements** : `PLAYER_TARGET_CHANGED`, `PLAYER_REGEN_DISABLED/ENABLED`, `MINIMAP_UPDATE_TRACKING`.

## Technical Context

**Language/Version**: Lua 5.1 (client WoW Forever, build 1.60.1)

**Primary Dependencies**: Aucune bibliothèque externe. API Blizzard : `C_Minimap`, `Unit*`, `C_SpellBook`, `Settings`, `C_Timer` (voir research.md)

**Storage**: SavedVariables `AutoTrackDB` (réglages) ; état de combat uniquement en mémoire

**Testing**: Uniquement en jeu : commande `/at test` (logique + changements réels de pistage) et checklist du quickstart, avec `/console scriptErrors 1` pour révéler les erreurs Lua

**Target Platform**: World of Warcraft: Forever (Windows/macOS), dossier `Interface/AddOns/AutoTrack`

**Project Type**: Addon de jeu (un seul dossier, fichiers à la racine du dépôt)

**Performance Goals**: Changement de pistage appliqué moins d'une seconde après la prise de cible (SC-001) ; `/at test` terminé en moins de 90 s, avec 3 s entre deux cas (SC-008)

**Constraints**: Aucun `OnUpdate` ; aucune modification de frame Blizzard ; au plus un message de chat par changement ; fonctionne en combat

**Scale/Scope**: 1 fonctionnalité, ~7 fichiers Lua, 7 pistages, 14 types de créature

## Constitution Check

*GATE: évalué avant la phase 0 et réévalué après la phase 1.*

| Principe | Statut | Justification |
|---|---|---|
| I. API vérifiée | Conforme sous réserve | Chaque API est tracée dans [research.md](./research.md). Les points non démontrables hors client (O1 à O4) sont listés et validés par la checklist en jeu ; aucune API inventée. |
| II. Simplicité | Conforme | Une fonction de décision, un adaptateur, aucune bibliothèque. |
| III. Combat, taint, silence | Conforme | `SetTracking` n'est pas marquée protégée ; aucun hook ni frame Blizzard touché ; un message maximum, désactivé par défaut. |
| IV. Configurable | Conforme | Pause par touches et message dans les options ; activation par `/at on` / `/at off`. |
| V. Code isolé | Conforme | Namespace privé `ns`, données déclaratives dans `data.lua`, un fichier par module. |
| VI. Localisation | Conforme | enUS + frFR ; pistages identifiés par `spellID`, types par `id` numérique. |
| VII. Vérifiable | Conforme | `Decide` pure + `/at test` + checklist en jeu (constitution 1.2.0 : tests en jeu uniquement). |

**Écart de structure (documenté)** : la constitution parlait de `AutoTrack/AutoTrack.toc`. Les fichiers de l'addon sont à la **racine du dépôt**, comme l'attendent `sync.sh` et le workflow de release, et sont copiés sous `Interface/AddOns/AutoTrack/`. La constitution est amendée en 1.1.1 pour le dire. Aucune autre violation : section Complexity Tracking vide.

**Réévaluation après conception** : inchangée. Le repli du talent (R5) et les points O1 à O4 sont des risques de vérification, pas des violations.

## Project Structure

### Documentation (this feature)

```text
specs/001-auto-hunter-tracking/
├── plan.md              # Ce fichier
├── research.md          # Phase 0 : API vérifiées, décisions, points ouverts
├── data-model.md        # Phase 1 : entités, états, transitions
├── quickstart.md        # Phase 1 : validation en jeu
├── contracts/
│   ├── slash-commands.md    # Contrat des commandes /at
│   └── decision-engine.md   # Contrat interne de Decide / DecideRestore
├── checklists/requirements.md
└── tasks.md             # Phase 2 (/speckit-tasks, non créé ici)
```

### Source Code (repository root)

```text
AutoTrack.toc            # Interface, titre, SavedVariables, ordre de chargement
core.lua                 # namespace, defaults, DB, dispatcher d'événements, Print, IsPaused
data.lua                 # tables déclaratives : type de créature -> spellID, types sans pistage, jeux de cas de test
options.lua              # panneau Settings (touches de pause, message de chat)
slash.lua                # /at on | off | test | aide
modules/
├── logic.lua            # Decide, DecideRestore (pures, sans API WoW)
├── target.lua           # lit la cible (type, attitude, mort) -> instantané ; gère secret values
├── tracking.lua         # lit les pistages, applique SetTracking, mémorise le pistage d'avant combat
├── eligibility.lua      # classe chasseur + talent (HasTalent isolé, voir R5)
├── controller.lua       # branche les événements sur Decide / DecideRestore
└── selftest.lua         # /at test : simulation séquentielle des types
locale/
├── enUS.lua             # source de vérité
└── frFR.lua
```

**Structure Decision**: un seul addon à la racine, un module par responsabilité, aucun dossier de tests : la vérification se fait en jeu. `specs/`, `.specify/` et `old-exemple/` ne doivent pas être copiés en jeu : `sync.sh` et le workflow de release seront mis à jour dans les tâches.

## Design Highlights

### Règles de `Decide` (ordre d'évaluation)

1. Addon désactivé, en pause (touche maintenue) ou personnage non éligible → ne rien faire.
2. Pas de cible, cible morte, cible amicale ou type illisible → ne rien faire.
3. Type sans pistage utile → ne rien faire.
4. Pistage voulu indisponible (sort non appris) → ne rien faire.
5. Pistage voulu déjà actif → ne rien faire.
6. Hors combat et pistage de récolte actif → ne rien faire.
7. Sinon → activer le pistage voulu.

`DecideRestore` : à la fin du combat, rétablir le pistage mémorisé au début du combat, sauf si l'addon est désactivé par `/at off` (la pause par touche est ignorée, FR-022), si rien n'avait été mémorisé, s'il n'est plus disponible, s'il est déjà actif, ou si le joueur a changé de pistage lui-même pendant le combat.

### Mémorisation et changement manuel

Au début du combat, l'adaptateur mémorise le `spellID` du pistage « sort » actif, puis le contrôleur évalue la cible actuelle. À chaque `MINIMAP_UPDATE_TRACKING`, si le pistage réel diffère du dernier pistage appliqué par l'addon, c'est un changement manuel : la restauration est annulée. Cette comparaison de l'état réel évite de dépendre du comportement de l'événement pour les changements faits par un addon (point O2).

### `/at test`

Phase 1 « logique » : tous les cas de `TestCases` passent dans `Decide` / `DecideRestore`, sans toucher au pistage du joueur. Phase 2 « réelle » : pour chaque type de créature (7 avec pistage, 7 sans) puis une cible amicale et une cible morte simulées, le test construit un instantané fictif, appelle la même `Decide`, applique réellement le résultat avec `SetTracking`, relit le pistage actif toutes les 0,1 s (`C_Timer.After`, 3 s au maximum, sans `OnUpdate`) jusqu'à obtenir l'attendu, puis attend 3 s avant le cas suivant et affiche une ligne : réussi, indisponible ou échec. Il construit son instantané avec `enabled = true`, `paused = false`, `inCombat = false` et sans pistage de récolte actif, pour ignorer l'état activé ou en pause. Il mémorise le pistage de départ (ou « aucun ») et le rétablit en fin de test, avec `ns.Tracking.Clear()` si c'était « aucun » ; il refuse de démarrer en combat, et s'arrête si le joueur change de pistage ou entre en combat. Comme il n'y a pas de tests hors jeu, c'est le garde-fou principal de la logique.

### Réglages (`AutoTrackDB`)

`enabled = true`, `pause = { shift = false, ctrl = false, alt = false }`, `announce = false` (valeurs par défaut fusionnées à `ADDON_LOADED`, sans écraser l'existant).

## Complexity Tracking

Aucune violation de la constitution à justifier.
