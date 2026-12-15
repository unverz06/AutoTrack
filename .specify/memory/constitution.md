# AutoTrack Constitution

Addon World of Warcraft (Classic Era / Forever) qui sélectionne automatiquement le pistage du chasseur le plus rentable selon le type de la créature ciblée.

## Core Principles

### I. API vérifiée, jamais inventée
Toute API ou tout événement WoW utilisé doit être vérifié sur warcraft.wiki.gg (`API:<Nom>` / `Event:<NOM>`) ou dans `wow-ui-source` avant d'être spécifié ou codé. Si une API n'existe pas sur le client Forever, la fonctionnalité est adaptée ou retirée, jamais devinée. Les APIs facultatives sont protégées par détection de fonctionnalité (`if Foo and Foo.Bar then`), pas par `WOW_PROJECT_ID`.

### II. Simplicité et périmètre étroit
L'addon fait une seule chose : choisir le bon pistage pour le bonus de dégâts du talent. Pas de fonctionnalité spéculative (YAGNI). Le plus petit changement qui satisfait la spec l'emporte.

### III. Respect du jeu et de l'UI (combat, taint, silence)
Aucune action protégée en combat : vérifier `InCombatLockdown()` et différer à `PLAYER_REGEN_ENABLED`. Pas de modification des frames Blizzard ; préférer `hooksecurefunc` si un hook est indispensable. Pas de spam de chat : au plus une ligne par changement de pistage, désactivable.

### IV. Configurable et non intrusif
Chaque comportement utilisateur est une option avec une valeur par défaut dans `ns.defaults`, réglable dans le panneau Options > AddOns ou, pour l'activation, par la commande slash `/at on` / `/at off`. L'utilisateur peut mettre l'addon en pause (touches Shift / Ctrl / Alt configurables) et le désactiver complètement. L'addon ne doit jamais écraser un choix manuel de pistage de façon surprenante (comportement défini dans la spec).

### V. Code lisible et isolé
Namespace privé (`local ADDON_NAME, ns = ...`), aucun global accidentel hormis les commandes slash et la table SavedVariables. Un fichier par module, enregistrement via le namespace. Données de jeu (types de créature, pistages, priorités) séparées de la logique, sous forme de tables déclaratives.

### VI. Localisation
Chaînes utilisateur en `enUS` (source de vérité) et `frFR`. Les noms de pistage et de types de créature viennent des APIs du jeu quand c'est possible, pas de textes codés en dur dépendant de la langue du client.

### VII. Vérifiable
La logique de décision (type de créature → pistage) est isolée dans une fonction pure, sans appel aux API WoW, afin d'être vérifiée directement dans le client par la commande `/at test`. Les tests se font en jeu uniquement ; aucun outillage hors du jeu n'est requis. Chaque livraison est accompagnée d'une checklist de tests en jeu (`/reload`, `/console scriptErrors 1`) et de `/at test`, qui simule chaque type de créature directement dans le client.

## Contraintes techniques

- **Cible** : client Classic Era / Forever (`_forever_`). Retail hors périmètre sauf décision explicite dans une spec.
- **Langage** : Lua 5.1 (API WoW), aucune dépendance externe obligatoire (pas de bibliothèques embarquées sauf justification).
- **Structure** : les fichiers de l'addon sont à la racine du dépôt (`AutoTrack.toc`, `core.lua`, `options.lua`, `modules/*.lua`, `locale/*.lua`) et sont copiés sous `Interface/AddOns/AutoTrack/`. Le nom du dossier installé, du TOC et du préfixe SavedVariables doivent correspondre.
- **Données persistantes** : SavedVariables créées à `ADDON_LOADED`, valeurs manquantes fusionnées depuis `ns.defaults`, valeurs utilisateur jamais écrasées.
- **Performance** : aucun traitement par frame (`OnUpdate`) ; réagir uniquement aux événements.

## Workflow de développement (SDD)

1. `/speckit-constitution` → principes du projet (ce document).
2. `/speckit-specify` → le **quoi** et le **pourquoi** (pas de détails techniques).
3. `/speckit-clarify` → lever les ambiguïtés avant de planifier.
4. `/speckit-plan` → le **comment** (APIs WoW vérifiées, structure des fichiers).
5. `/speckit-tasks` puis `/speckit-analyze` → tâches et contrôle de cohérence.
6. `/speckit-implement` → code, puis validation en jeu.

Aucune implémentation sans spec validée. Toute modification de comportement passe d'abord par la spec.

## Governance

Cette constitution prime sur les autres pratiques du projet. Tout amendement est documenté ici avec incrémentation de version. Les plans et revues vérifient la conformité aux principes ; toute complexité ajoutée doit être justifiée. Le guide de développement WoW de référence est `.github/wow-addon-development/SKILL.md`.

**Version**: 1.2.0 | **Ratified**: 2026-12-15 | **Last Amended**: 2026-12-15
