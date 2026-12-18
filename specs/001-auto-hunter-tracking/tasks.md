# Tasks: Pistage automatique du chasseur

**Input**: documents de conception dans `specs/001-auto-hunter-tracking/` — [plan.md](./plan.md), [spec.md](./spec.md), [research.md](./research.md), [data-model.md](./data-model.md), [contracts/](./contracts/), [quickstart.md](./quickstart.md)

**Tests**: pas de tâches de tests automatisés (décision : tests en jeu uniquement, constitution 1.2.0). La vérification passe par `/at test` (histoire US5) et par des tâches « Valider en jeu » à la fin de chaque histoire, qui renvoient à la [checklist du quickstart](./quickstart.md).

**Organisation**: tâches regroupées par histoire utilisateur pour livrer et tester chaque incrément.

## Format: `[ID] [P?] [Story] Description`

- **[P]** : parallélisable (fichiers différents, aucune dépendance en attente)
- **[Story]** : US1 à US5, correspondant aux histoires de la spec
- Chemins relatifs à la racine du dépôt (les fichiers de l'addon y sont directement, voir plan.md)
- Chaque nouveau fichier Lua est ajouté à `AutoTrack.toc` dans la tâche qui le crée. Ordre de chargement : `locale/enUS.lua`, `locale/frFR.lua`, `data.lua`, `core.lua`, `modules/logic.lua`, `modules/target.lua`, `modules/tracking.lua`, `modules/eligibility.lua`, `modules/controller.lua`, `modules/selftest.lua`, `options.lua`, `slash.lua`
- Chaque fichier reçoit `local ADDON_NAME, ns = ...` (namespace privé, aucun global accidentel)
- Pendant tout le développement : `/console scriptErrors 1` actif, déploiement avec `./sync.sh`

---

## Phase 1: Setup

**But**: squelette de l'addon chargeable.

- [x] T001 Créer `AutoTrack.toc` : `## Interface: 16001` (provisoire, voir T010), Title, Notes (enUS + frFR), Version 0.1.0, Category, `## SavedVariables: AutoTrackDB`, liste des fichiers dans l'ordre de chargement ci-dessus (ne lister que les fichiers déjà créés)
- [x] T002 [P] Créer `locale/enUS.lua` : table `ns.L` avec métatable `__index = function(_, k) return k end`, définit toutes les clés sans condition (source de vérité), clé du préfixe de chat `AutoTrack`
- [x] T003 [P] Créer `locale/frFR.lua` : ne s'exécute que si `GetLocale() == "frFR"` et surcharge les clés de `ns.L`
- [x] T004 [P] Modifier `sync.sh` : ajouter `--exclude='specs/' --exclude='.specify/' --exclude='old-exemple/'` à la commande `rsync` (le nom `AutoTrack` est déjà en place)

---

## Phase 2: Foundational (bloque toutes les histoires)

**But**: données, état, et lecture/écriture de l'état du jeu.

**⚠️ CRITIQUE**: aucune histoire ne commence avant la fin de cette phase.

- [x] T005 Créer `data.lua` : table `ns.data.CreatureTracking` (créature id 1 à 7 → `spellID` 1494, 19879, 19878, 19880, 19882, 19884, 19883) et ensemble dérivé `ns.data.HunterTrackingSet`, selon `data-model.md` › `CreatureTracking.trackingSpellID` et `HunterTrackingSet` ; liste `ns.data.ImprovedTrackingSpellIDs` vide (`ImprovedTrackingSpellIDs`) ; tables en lecture seule ; ajouter au TOC
- [x] T006 Créer `core.lua` : `ns.defaults` et initialisation de `AutoTrackDB` à `ADDON_LOADED` selon `data-model.md` › `AutoTrackDB.enabled`, `AutoTrackDB.pause.shift`, `AutoTrackDB.pause.ctrl`, `AutoTrackDB.pause.alt`, `AutoTrackDB.announce` (fusion des clés manquantes, jamais d'écrasement, remplacement d'une valeur de mauvais type) ; helper `ns.Print` avec le préfixe ; dispatcher d'événements par table `handlers[event]` sur un frame caché ; état d'exécution `ns.state.inCombat` (initialisé à `PLAYER_ENTERING_WORLD`, mis à jour par `PLAYER_REGEN_DISABLED/ENABLED`) selon `data-model.md` › état d'exécution ; ajouter au TOC
- [x] T007 [P] Créer `modules/tracking.lua` : `ns.Tracking.Refresh()` (parcourt `C_Minimap.GetNumTrackingTypes` / `GetTrackingInfo`, construit `index` par `spellID` et l'ensemble `available` des pistages de type `"spell"`), `GetActive()` → `{ hunterSpellID, gatheringSpellID }` (hunter = `HunterTrackingSet`, récolte = `type == "spell"` hors chasseur, selon research.md R6 ; les filtres de minimap qui ne sont pas des « sorts » sont toujours ignorés), `Apply(spellID)` (`C_Minimap.SetTracking(index, true)`, désactive tout autre pistage « sort » encore actif, mémorise `lastAppliedSpellID` selon `data-model.md` › état d'exécution `lastAppliedSpellID`, protège l'appel par `if C_Minimap and C_Minimap.SetTracking`, ne réessaie jamais seule ; n'active que le pistage voulu, le jeu désactive l'ancien, cf. research.md R6) et `Clear()` (désactive le pistage « sort » actif ; utilisée seulement pour rétablir un état « aucun pistage », voir T032) ; recalcul sur `PLAYER_ENTERING_WORLD` et `SPELLS_CHANGED` ; le module expose un rappel `ns.Tracking.OnRefreshed` appelé après chaque `Refresh` ; ajouter au TOC
- [x] T008 [P] Créer `modules/target.lua` : `ns.Target.Build()` → `{ exists, dead, hostile, creatureTypeID }` via `UnitExists`, `UnitIsDead`, `UnitCreatureType("target")` (garder uniquement l'`id`), `UnitReaction("player","target") <= 4` avec repli `UnitCanAttack` si `nil` (research.md R3) ; toute valeur renvoyée est testée avec `issecretvalue` (si secrète : `creatureTypeID = nil`) ; ajouter au TOC
- [x] T009 [P] Créer `modules/eligibility.lua` : `ns.Eligibility.IsHunter()` (classe via `UnitClass("player")`), `HasTalent()` isolée : si `ImprovedTrackingSpellIDs` est vide, repli = le joueur connaît au moins un pistage de `HunterTrackingSet` (research.md R5) ; sinon `C_SpellBook.IsSpellKnown` sur chaque identifiant ; `IsEligible()` = chasseur et talent ; ajouter au TOC
- [ ] T010 [P] (manuel, en jeu) Relever les points ouverts O1 et O4 : l'identifiant des rangs du talent « Improved Tracking » (procédure de research.md R5, via les API `C_Traits`) puis les renseigner dans `ns.data.ImprovedTrackingSpellIDs` de `data.lua` ; relever `/dump (select(4, GetBuildInfo()))` et corriger `## Interface:` dans `AutoTrack.toc`
- [ ] T011 Valider en jeu la fondation : `./sync.sh`, `/reload` avec `/console scriptErrors 1` sur un chasseur puis sur une autre classe → aucune erreur Lua, `AutoTrackDB` créée avec les défauts (`/dump AutoTrackDB`)

**Checkpoint**: l'addon se charge sans erreur ; les modules de lecture/écriture existent.

---

## Phase 3: User Story 1 — Le pistage suit ma cible (P1) 🎯 MVP

**But**: changer automatiquement de pistage selon le type de la cible hostile.

**Test indépendant**: cibler une bête, un mort-vivant, un humanoïde hostiles → le pistage correspondant devient actif (checklist quickstart 1, 2, 14).

- [x] T012 [US1] Créer `modules/logic.lua` avec `ns.Logic.Decide(ctx)` pour les lignes 1 à 10 et 12 de `contracts/decision-engine.md` (désactivé, pause, non éligible, pas de cible, cible morte, cible non hostile, type inconnu, type sans pistage utile, pistage indisponible, déjà actif, sinon activer) ; seule la ligne 11 (pistage de récolte protégé hors combat) est laissée à US3 ; fonction pure sans API WoW ; ajouter au TOC
- [x] T013 [US1] Créer `modules/controller.lua` : sur `PLAYER_TARGET_CHANGED`, construire `ctx` (réglages de `AutoTrackDB`, `ns.Eligibility.IsEligible()`, `ns.state.inCombat`, `ns.Target.Build()`, `ns.Tracking.GetActive()`, `available`), appeler `ns.Logic.Decide` puis `ns.Tracking.Apply` ; une évaluation aussi à `PLAYER_ENTERING_WORLD` pour une cible déjà sélectionnée (cas limite du rechargement) **et** à chaque appel de `ns.Tracking.OnRefreshed` (la liste de pistage n'est lisible qu'après le chargement du grimoire, research.md R1) ; réagit uniquement aux événements, aucun `OnUpdate` ; ajouter au TOC
- [ ] T014 [US1] Valider en jeu (quickstart 3 points 1, 2, 3 et 14) : changement vers le bon pistage en moins d'une seconde (SC-001), aucun changement si déjà actif, aucun changement pour un garde amical ou un cadavre, aucune erreur ni message sur un non-chasseur

**Checkpoint**: US1 seule donne déjà un addon utilisable.

---

## Phase 4: User Story 2 — Fonctionne aussi en combat (P1)

**But**: s'adapter en combat, évaluer la cible au début du combat et rétablir le pistage d'avant combat.

**Test indépendant**: en combat, passer d'un humanoïde à une bête → « Bêtes » ; à la fin, le pistage d'avant combat revient (quickstart 5, 6, 7, 8, 9).

- [x] T015 [US2] Ajouter `ns.Logic.DecideRestore(ctx)` dans `modules/logic.lua` selon les lignes 1 à 6 de `contracts/decision-engine.md` (la restauration respecte `/at off` mais ignore la pause par touche, FR-022)
- [x] T016 [US2] Dans `modules/tracking.lua` : état `preCombatSpellID` et `restoreCancelled` selon `data-model.md` › état d'exécution ; `SnapshotPreCombat()` (mémorise le `spellID` « sort » actif ou `nil`, et **initialise `lastAppliedSpellID` à cette valeur**), `ClearSnapshot()` ; handler `MINIMAP_UPDATE_TRACKING` : pendant un combat, si le pistage « sort » actif (les filtres qui ne sont pas des « sorts » sont ignorés) diffère de `lastAppliedSpellID`, `restoreCancelled = true` (changement manuel, research.md R4 et O2)
- [x] T017 [US2] Dans `modules/controller.lua` : `PLAYER_REGEN_DISABLED` → `SnapshotPreCombat()` puis évaluer la cible actuelle avec `Decide` (FR-023) ; `PLAYER_REGEN_ENABLED` → `DecideRestore` puis `Apply`, puis `ClearSnapshot()`
- [ ] T018 [US2] Valider en jeu (quickstart 3 points 5 à 9) : changement en combat, pistage de récolte puis Humanoïdes rétablis après combat, aucune restauration après un changement manuel, début de combat sur cible déjà sélectionnée, comportement en donjon, raid et champ de bataille, et aucun changement de pistage sans événement de ciblage ni début de combat (FR-008) ; consigner le résultat des points O2 et O3 dans `research.md` (si O2 échoue, appliquer le repli décrit dans research.md R1)

**Checkpoint**: US1 et US2 fonctionnent ensemble.

---

## Phase 5: User Story 3 — Garder le pistage quand rien n'est utile (P2)

**But**: ignorer les cibles inutiles et protéger la récolte hors combat.

**Test indépendant**: cibler garde amical, joueur ami, cadavre, créature mécanique, avec Minerai actif hors combat → rien ne change (quickstart 3, 4).

- [x] T019 [US3] Compléter `ns.Logic.Decide` dans `modules/logic.lua` avec la ligne 11 de `contracts/decision-engine.md` (pistage de récolte protégé hors combat) ; les lignes 5 et 6 (cible morte, cible non hostile) sont déjà en place depuis T012
- [ ] T020 [US3] Valider en jeu (quickstart 3 points 3 et 4) : garde de ville, joueur ami, cadavre, créature mécanique, bestiole, créature neutre (jaune) qui déclenche bien le changement, pistage de récolte intact hors combat ; confirmer que le critère « hostile ou neutre » de `target.lua` est correct (research.md R3)

**Checkpoint**: US1 à US3 couvrent le cœur du comportement.

---

## Phase 6: User Story 4 — Je garde la main (P2)

**But**: `/at on`, `/at off`, touches de pause, message de chat.

**Test indépendant**: `/at off` bloque tout, `/at on` réactive, la touche de pause fige, l'option de message affiche une ligne (quickstart 10, 11, 12).

- [x] T021 [US4] Dans `core.lua` : `ns.IsPaused()` lit `IsShiftKeyDown`, `IsControlKeyDown`, `IsAltKeyDown` au moment de l'événement selon `AutoTrackDB.pause.shift`, `AutoTrackDB.pause.ctrl`, `AutoTrackDB.pause.alt` de `data-model.md` ; utilisé par `controller.lua` pour `ctx.paused`
- [x] T022 [P] [US4] Ajouter dans `locale/enUS.lua` les clés : confirmations `/at on` et `/at off`, aide `/at`, libellés et infobulles des options (touches de pause, message), ligne de changement de pistage
- [x] T023 [P] [US4] Ajouter les mêmes clés traduites dans `locale/frFR.lua`
- [x] T024 [US4] Créer `slash.lua` : `SLASH_AUTOTRACK1 = "/at"` ; `on` / `off` modifient `AutoTrackDB.enabled` (persisté) et affichent une ligne de confirmation ; commande vide ou inconnue → aide listant `/at on`, `/at off`, `/at test` sans rien modifier ; arguments insensibles à la casse et aux espaces, selon `contracts/slash-commands.md` ; ajouter au TOC
- [x] T025 [US4] Créer `options.lua` : catégorie `Settings.RegisterVerticalLayoutCategory("AutoTrack")` pilotée par une table de définitions (3 cases de pause, 1 case de message), liée à `AutoTrackDB.pause.*` et `AutoTrackDB.announce`, widgets optionnels protégés par `if ... then` ; ajouter au TOC
- [x] T026 [US4] Dans `modules/controller.lua` : si `AutoTrackDB.announce` est vrai, afficher une seule ligne par changement de pistage effectif (changement ou restauration), jamais en rafale ; le nom du pistage affiché vient de `C_Minimap.GetTrackingInfo(index).name` (principe VI)
- [ ] T027 [US4] Valider en jeu (quickstart 3 points 10, 11 et 12) : `/at off` / `/at on` / `/reload`, aide sur commande invalide, pause par Maj, Ctrl, Alt, message unique, panneau d'options accessible en moins de 30 secondes (SC-005)

**Checkpoint**: l'addon est configurable et non intrusif.

---

## Phase 7: User Story 5 — Vérifier avec `/at test` (P2)

**But**: suite de tests intégrée qui simule chaque type de créature.

**Test indépendant**: hors combat, `/at test` affiche logique + une ligne par type + récapitulatif, et rétablit le pistage d'origine (quickstart 13).

- [x] T028 [US5] Dans `data.lua` : `ns.data.TestCases` selon `data-model.md` › `TestCases` (7 types avec pistage, 7 sans, cible amicale, cible morte, pas de cible, plus les cas de récolte, combat et restauration de la phase logique), chaque cas avec `name`, instantané fictif et résultat attendu
- [x] T029 [P] [US5] Ajouter dans `locale/enUS.lua` les clés de `/at test` (démarrage, ligne par cas, réussi, pistage non disponible, échec, récapitulatif, refus en combat, déjà en cours, non éligible, arrêt anticipé) et les noms des 14 types de créature simulés, car une cible fictive n'a pas d'appel `UnitCreatureType` possible
- [x] T030 [P] [US5] Ajouter les mêmes clés traduites dans `locale/frFR.lua`, y compris les 14 noms de types de créature
- [x] T031 [US5] Créer `modules/selftest.lua` partie 1 : préconditions (refus en combat, refus si déjà en cours (état `testRunning` de `data-model.md` › état d'exécution `testRunning`), « non éligible » si pas chasseur ou sans talent, s'exécute même si l'addon est désactivé ou en pause sans modifier cet état) et phase logique : passe chaque cas de `TestCases` dans `ns.Logic.Decide` / `DecideRestore` sans toucher au pistage et affiche le nombre de réussis et chaque échec ; ajouter au TOC
- [x] T032 [US5] Dans `modules/selftest.lua` partie 2, phase réelle : mémoriser le pistage « sort » actif (ou « aucun ») ; pour chaque cas, construire le `ctx` avec `enabled = true`, `paused = false`, `inCombat = false` et `active.gatheringSpellID = nil` (le test ignore l'état activé/pause et la protection de récolte, FR-020), appeler `Decide`, appliquer avec `ns.Tracking.Apply`, puis relire le pistage actif toutes les 0,1 s avec `C_Timer.After` jusqu'à obtention de l'attendu ou 3 s au maximum, puis attendre 3 s avant le cas suivant (pas d'`OnUpdate`, pas de dépendance à `MINIMAP_UPDATE_TRACKING`) ; afficher réussi / pistage non disponible / échec ; arrêt anticipé si le joueur change de pistage ou entre en combat (sans restaurer de force) ; sinon rétablir le pistage d'origine, avec `ns.Tracking.Clear()` si l'état d'origine était « aucun pistage » (SC-009) ; récapitulatif final selon `contracts/slash-commands.md`
- [x] T033 [US5] Dans `slash.lua` : brancher `/at test` sur `ns.SelfTest.Run()`
- [ ] T034 [US5] Valider en jeu (quickstart 3 point 13) : `/at test` complet en moins de 90 secondes (3 s entre deux cas) sans erreur Lua (SC-008), pistage d'origine rétabli (SC-009), refus en combat, exécution possible après `/at off`, sort non appris signalé sans erreur

**Checkpoint**: toutes les histoires sont livrées.

---

## Phase 8: Polish & transversal

- [x] T035 [P] Mettre à jour `README.md` : description, installation, commandes `/at on`, `/at off`, `/at test`, options
- [x] T036 [P] Créer `CHANGELOG.md` avec la version 0.1.0 (la version est lue par le workflow de release)
- [x] T037 [P] Adapter `.github/workflows/release-master.yml` : remplacer `AutoQuests` par `AutoTrack`, lire la version dans `AutoTrack.toc`, packager `AutoTrack.toc`, `core.lua`, `data.lua`, `options.lua`, `slash.lua`, `modules` et `locale`
- [ ] T038 Retirer le repli de `HasTalent()` dans `modules/eligibility.lua` une fois les identifiants du talent renseignés (dépend de T010)
- [x] T039 Relecture du code : aucun global accidentel, aucun `print` de débogage, aucune API non listée dans `research.md`, aucun `OnUpdate`, textes présents en enUS et frFR
- [ ] T040 Validation finale : toute la checklist du [quickstart](./quickstart.md), puis une session de jeu de 30 minutes avec combats et changements de cible rapides sans erreur Lua ni message parasite (SC-003)

---

## Dépendances et ordre d'exécution

### Entre phases

- **Setup (1)** → **Foundational (2)** → histoires (3 à 7) → **Polish (8)**
- Les histoires dépendent toutes de la phase 2.

### Entre histoires

- **US1** : après la phase 2, aucune dépendance.
- **US2** : après US1 (réutilise `Decide`, `controller.lua` et `tracking.lua`).
- **US3** : après US1 (complète `Decide`) ; la protection hors combat s'appuie sur `ns.state.inCombat` de T006.
- **US4** : après US1 (`controller.lua`) ; indépendante d'US2 et d'US3.
- **US5** : après US2 et US3 (le test couvre les règles de combat, de récolte et de restauration) et US4 (`slash.lua`).

### Dans chaque histoire

Logique pure → branchement dans `controller.lua` → validation en jeu. Les fichiers partagés (`logic.lua`, `controller.lua`, `slash.lua`, `data.lua`, locales) sont modifiés en séquence, jamais en parallèle.

## Opportunités de parallélisme

- Phase 1 : T002, T003 et T004 ensemble (après T001).
- Phase 2 : T007, T008, T009 et T010 ensemble (après T005 et T006 ; T010 est manuel et indépendant du code).
- Phase 6 : T022 et T023 ensemble.
- Phase 7 : T029 et T030 ensemble.
- Phase 8 : T035, T036 et T037 ensemble.

```text
# Exemple : lecture/écriture de l'état du jeu (phase 2)
T007 modules/tracking.lua
T008 modules/target.lua
T009 modules/eligibility.lua
T010 relevé en jeu (talent + TOC)
```

## Stratégie de mise en œuvre

### MVP d'abord (US1)

1. Phases 1 et 2, puis US1.
2. **S'arrêter et valider en jeu** (T014) : le chasseur obtient déjà le bonus sans manipulation.
3. Enchaîner US2 (combat, restauration), puis US3 (cibles ignorées, récolte).

### Livraison incrémentale

1. Fondation prête → US1 (MVP) → US2 → US3 : comportement complet.
2. US4 : réglages et commandes.
3. US5 : `/at test`, qui sert ensuite de filet de sécurité à chaque évolution.
4. Polish : documentation, release, validation finale.

### Notes

- Commiter après chaque tâche ou groupe logique, sur la branche `develop`.
- Les tâches manuelles (T010 et les validations « en jeu ») sont à faire par toi dans le client ; je prépare le code et la marche à suivre.
- Si une validation en jeu révèle un écart avec `research.md` (O1 à O4), corriger d'abord le document, puis le code.
