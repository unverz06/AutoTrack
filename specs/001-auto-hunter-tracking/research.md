# Research: Pistage automatique du chasseur

**Date**: 2026-12-15 | **Spec**: [spec.md](./spec.md)

Sources : warcraft.wiki.gg (API / Event / pages de sorts) et la branche `forever` de `Gethe/wow-ui-source` (build 1.60.1, 71427). Forever s'appelle « Camelot » dans le code Blizzard. Statut : **Vérifié** = lu dans une source ; **À valider en jeu** = non démontrable hors client.

## R1 — API de pistage sur Forever

- **Decision**: Utiliser `C_Minimap.GetNumTrackingTypes()`, `C_Minimap.GetTrackingInfo(index)` et `C_Minimap.SetTracking(index, enabled)`.
- **Statut**: Vérifié (`MinimapDocumentation.lua` de la branche `forever`). Forever charge le menu de pistage Retail (`Mainline/Minimap.lua`) et ses réglages appellent déjà `C_Minimap.SetTracking(filterIndex, value)` (`Camelot/InterfaceOverrides.lua`).
- **Détails**: `GetTrackingInfo` renvoie une table `{ name, texture, active, type, subType, spellID }`. `SetTracking` n'est pas marquée protégée dans la documentation.
- **Rationale**: Les anciennes globales (`SetTracking`, `GetTrackingInfo` retournant plusieurs valeurs) sont des API Classic ; Forever expose la version `C_Minimap`.
- **Alternatives**: `CastSpellByName("Track Beasts")` — rejetée : protégée (`CastSpellByName` est restreinte depuis 2.0.1) et dépendante de la langue.
- **À valider en jeu**: que `SetTracking` fonctionne en combat sur Forever (confirmé par l'expérience du propriétaire du projet, pas par une source écrite).
- **Repli si O2 échoue**: si le jeu refuse ou ignore `SetTracking` en combat, l'addon ne force rien : il garde son comportement hors combat, applique le changement à `PLAYER_REGEN_ENABLED`, et la spec (FR-004) est à revoir avec le propriétaire avant de continuer.

## R2 — Pistages de chasseur disponibles sur Forever

- **Decision**: 7 pistages, identifiés par `spellID` (indépendant de la langue). « Track Hidden » n'a pas de version Forever sur le wiki : hors périmètre.
- **Statut**: Vérifié (liens `Elinks-spell ... sub=forever` des pages wiki).

| Type de créature (`UnitCreatureType` id) | Pistage | spellID |
|---|---|---|
| 1 Beast | Track Beasts | 1494 |
| 2 Dragonkin | Track Dragonkin | 19879 |
| 3 Demon | Track Demons | 19878 |
| 4 Elemental | Track Elementals | 19880 |
| 5 Giant | Track Giants | 19882 |
| 6 Undead | Track Undead | 19884 |
| 7 Humanoid | Track Humanoids | 19883 |

- **Rationale**: Les identifiants numériques évitent toute dépendance aux noms localisés (principe VI de la constitution). L'index dans la liste de pistage change selon les sorts connus : il est donc recalculé en cherchant le `spellID` dans `GetTrackingInfo`.
- **Alternatives**: Comparer les noms — rejetée (dépend de la langue du client).

## R3 — Type de créature et attitude de la cible

- **Decision**: `UnitCreatureType("target")` → `name, id` ; on utilise uniquement `id`. Attitude : cible considérée hostile ou neutre si `UnitReaction("player", "target")` vaut 1 à 4 ; si `UnitReaction` renvoie `nil`, repli sur `UnitCanAttack("player", "target")`. Cible morte : `UnitIsDead("target")`.
- **Statut**: Vérifié (signatures dans `UnitDocumentation.lua`, branche `forever`). Réaction 1 Hated, 2 Hostile, 3 Unfriendly, 4 Neutral, 5+ amical (wiki `API:UnitReaction`).
- **Types sans pistage utile**: 8 Critter, 9 Mechanical, 10 Not specified, 11 Totem, 12 Non-combat Pet, 13 Gas Cloud, 14 Wild Pet (wiki `API:UnitCreatureType`).
- **Points d'attention**:
  - `UnitCreatureType` est marquée `SecretWhenUnitIdentityRestricted`. Dans un contexte restreint, la valeur peut être « secrète » : toute valeur est testée avec `issecretvalue` (fonction présente dans `FrameScriptDocumentation.lua`) avant usage, et la cible est alors ignorée.
  - Le wiki signale que `UnitReaction` ne reflète pas toujours une agressivité de la créature : sans incidence ici (neutre et hostile sont traités pareil).
- **À valider en jeu**: que le type reste lisible en donjon, raid et champ de bataille (critère SC-006).
- **Alternatives**: `UnitIsEnemy` / `UnitIsFriend` — rejetées comme critère principal : ne distinguent pas « neutre » de « hostile », ce que la spec traite pareil mais que `UnitReaction` permet de vérifier directement.

## R4 — Événements

- **Decision**: `PLAYER_TARGET_CHANGED` (changement de cible, y compris perte), `PLAYER_REGEN_DISABLED` (début de combat), `PLAYER_REGEN_ENABLED` (fin de combat), `MINIMAP_UPDATE_TRACKING` (changement de pistage), `PLAYER_ENTERING_WORLD`, `SPELLS_CHANGED`. Les événements de talent (`TRAIT_CONFIG_UPDATED`, `PLAYER_TALENT_UPDATE`) ne sont pas utilisés : `HasTalent()` est recalculée à chaque évaluation, sans cache.
- **Statut**: Vérifié — chacun est présent dans la documentation `forever` et/ou le wiki.
- **Rationale**: Aucun `OnUpdate` (principe constitution : réagir aux événements). `PLAYER_REGEN_DISABLED` se déclenche au début du combat, avant tout changement de notre part : c'est le bon moment pour mémoriser le pistage d'avant combat (FR-022) et réévaluer la cible (FR-023).
- **À valider en jeu**: que `MINIMAP_UPDATE_TRACKING` se déclenche aussi pour un changement fait par `SetTracking` depuis un addon. Le wiki ne décrit que le menu de la minimap. L'addon doit donc comparer l'état réel (`GetTrackingInfo`) à celui qu'il attend, sans dépendre de cet événement seul.

## R5 — Détection du talent « Improved Tracking »

- **Decision**: Isoler la détection dans une seule fonction `ns.Eligibility.HasTalent()`. Test : `C_SpellBook.IsSpellKnown(spellID)` pour chacun des identifiants de rang listés dans `data.lua`. L'identifiant Forever du talent n'est pas publié sur le wiki ; il a été relevé en jeu : **24293**.
- **Statut**: Confirmé en jeu (`C_SpellBook.IsSpellKnown(24293)` vaut `true` avec le talent, `false` sans). Forever utilise le système de talents à base de « traits » (`Enum.TraitConfigType.CamelotCombat`, `C_ClassTalents.GetActiveConfigID`, `C_Traits.GetNodeInfo` → `activeEntry` → `C_Traits.GetEntryInfo` → `definitionID` → `C_Traits.GetDefinitionInfo` → `spellID`). La procédure de relevé passe par ces API.
- **Repli retiré**: le mode dégradé provisoire (chasseur connaissant un pistage) a été supprimé une fois l'identifiant confirmé.
- **Alternatives**: comparer le nom du talent — rejetée (dépend de la langue).

## R6 — Pistage de récolte et état « un seul pistage »

- **Decision**: Est un « pistage de récolte » tout pistage qui a un `spellID` (champ nilable de `GetTrackingInfo`) et dont le `spellID` n'est pas l'un des 7 pistages de chasseur. Les filtres statiques de la minimap (points d'intérêt de quêtes, banquiers, etc.) n'ont pas de `spellID` et sont toujours ignorés. L'implémentation s'appuie sur la présence du `spellID` plutôt que sur la valeur du champ `type`, dont les valeurs exactes ne sont pas documentées pour Forever.
- **Statut**: Vérifié pour la structure de `GetTrackingInfo` ; wiki : « Only one form of tracking can be active at a time » sur les sorts de pistage Forever.
- **Rationale**: Évite de traiter un filtre de minimap comme un pistage à protéger.
- **À valider en jeu**: que changer vers un pistage de chasseur désactive bien le pistage de récolte actif. **Confirmé en jeu** : changer de pistage à la main remplace bien le pistage de récolte actif. **Constaté en jeu (`/at test`)** : le jeu remplace lui-même l'ancien pistage ; désactiver ensuite l'ancien annule aussi le nouveau. `Apply` active donc uniquement le pistage voulu, sans désactiver les autres.

## R7 — Délai global et coût du changement

- **Decision**: Aucun délai artificiel entre deux changements en jeu normal. `/at test` relit le pistage actif toutes les 0,1 s après chaque changement, jusqu'à obtenir l'attendu ou 3 s au maximum, avec `C_Timer.After`, puis attend 3 s avant le cas suivant, à la demande du propriétaire du projet (pas d'`OnUpdate`, et pas de dépendance à l'événement `MINIMAP_UPDATE_TRACKING`, point O2).
- **Statut**: Les pages wiki Forever des 7 sorts ne mentionnent aucun temps de recharge (alors que les versions Wrath indiquent 1,5 s). À valider en jeu.

## R8 — Cadre d'addon (TOC, options, commandes)

- **Decision**: `## Interface: 16001` (build Forever 1.60.1, valeur à confirmer avec `/dump (select(4, GetBuildInfo()))`), SavedVariables `AutoTrackDB`, panneau d'options via `Settings.RegisterVerticalLayoutCategory` (déjà utilisé par l'UI Forever), commande `SLASH_AUTOTRACK1 = "/at"`.
- **Statut**: Vérifié dans le skill projet `.github/wow-addon-development/SKILL.md` et dans les sources Forever.

## R9 — Stratégie de test

- **Decision**: Tests en jeu uniquement (décision du propriétaire du projet). Aucun Lua installé hors du client, aucun harnais de mocks. `Decide` et `DecideRestore` restent des fonctions pures pour être vérifiées proprement par `/at test` : phase 1 « logique » (tous les cas de `TestCases`, y compris récolte, combat et restauration, sans changer de pistage) puis phase 2 « réelle » (changements effectifs de pistage).
- **Rationale**: Les points ouverts O1 à O4 ne sont de toute façon vérifiables que dans le client ; un harnais hors jeu ne les couvrirait pas et ajouterait une dépendance (principe II).
- **Contrepartie**: les erreurs de syntaxe ne sont détectées qu'au chargement ; `/console scriptErrors 1` est obligatoire pendant le développement.

## R10 — Autres API utilisées

- **Statut**: Vérifié dans la branche `forever` de `wow-ui-source`.

| API | Usage | Source |
|---|---|---|
| `UnitExists(unit)`, `UnitClass(unit)`, `UnitAffectingCombat(unit)` | existence de la cible, classe du joueur, état de combat au chargement | `UnitDocumentation.lua` |
| `IsShiftKeyDown()`, `IsControlKeyDown()`, `IsAltKeyDown()` | touches de pause | `InputDocumentation.lua` |
| `C_Timer.After(seconds, callback)` | relectures de `/at test` | `UITimerDocumentation.lua` |
| `GetLocale()` | choix de la locale | `LocaleDocumentation.lua` |
| `Settings.RegisterVerticalLayoutCategory`, `Settings.RegisterAddOnSetting`, `Settings.CreateCheckbox` | panneau d'options | `Blizzard_Settings_Shared/Blizzard_Settings.lua` |
| `SLASH_<NOM>1`, `SlashCmdList` | commande `/at` | usage standard, présent dans l'UI Forever (`PaperDollFrame.lua`) |

## Points ouverts (à traiter à l'implémentation)

| # | Point | Où le résoudre |
|---|---|---|
| O1 | Identifiants du talent « Improved Tracking » sur Forever | **Résolu** : 24293 |
| O2 | `SetTracking` en combat et événement `MINIMAP_UPDATE_TRACKING` pour les changements par addon | **Résolu** : le changement en combat et la restauration fonctionnent ; un changement manuel en combat annule bien la restauration |
| O3 | Type de créature lisible en donjon, raid et champ de bataille | **Partiel** : validé en monde ouvert ; **KO en donjon** (raid probablement aussi), valeur secrète suspectée (`SecretWhenUnitIdentityRestricted`, carte restreinte), diagnostic en cours dans validation.md |
| O4 | Valeur exacte du TOC Interface de Forever | **Résolu** : 16001 |
