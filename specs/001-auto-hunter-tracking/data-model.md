# Data Model: Pistage automatique du chasseur

**Spec**: [spec.md](./spec.md) | **Plan**: [plan.md](./plan.md)

## Données statiques (`data.lua`)

### CreatureTracking

Associe un type de créature (id renvoyé par `UnitCreatureType`) au `spellID` du pistage de chasseur.

| creatureTypeID | Type | trackingSpellID |
|---|---|---|
| 1 | Beast | 1494 |
| 2 | Dragonkin | 19879 |
| 3 | Demon | 19878 |
| 4 | Elemental | 19880 |
| 5 | Giant | 19882 |
| 6 | Undead | 19884 |
| 7 | Humanoid | 19883 |

Règles : table en lecture seule ; un type absent de la table n'a **pas** de pistage utile (8 Critter, 9 Mechanical, 10 Not specified, 11 Totem, 12 Non-combat Pet, 13 Gas Cloud, 14 Wild Pet, ou id inconnu).

### HunterTrackingSet

Ensemble des 7 `trackingSpellID` ci-dessus, dérivé de `CreatureTracking`. Sert à distinguer un pistage de chasseur d'un pistage de récolte.

### ImprovedTrackingSpellIDs

Liste des identifiants de rang du talent « Improved Tracking » sur Forever. **Vide tant que non relevée en jeu** (voir research.md R5, point O1).

### TestCases

Jeu de cas utilisé par `/at test` : une ligne par type de créature, plus « cible amicale », « cible morte », « pas de cible », et les situations de récolte, de combat et de restauration de la phase logique. Chaque cas porte `name`, un instantané fictif et le résultat attendu (`switch` vers un `spellID`, ou `none` avec sa raison).

## Réglages (`AutoTrackDB`, SavedVariables)

| Champ | Type | Défaut | Notes |
|---|---|---|---|
| `enabled` | booléen | `true` | modifié par `/at on` / `/at off` |
| `pause.shift` | booléen | `false` | touche Maj met l'addon en pause |
| `pause.ctrl` | booléen | `false` | touche Ctrl met l'addon en pause |
| `pause.alt` | booléen | `false` | touche Alt met l'addon en pause |
| `announce` | booléen | `false` | une ligne de chat par changement de pistage |

Validation : à `ADDON_LOADED`, les clés manquantes sont ajoutées depuis `ns.defaults` ; les valeurs existantes ne sont jamais écrasées ; toute valeur de mauvais type est remplacée par le défaut.

## État d'exécution (mémoire, non sauvegardé)

| Champ | Description |
|---|---|
| `inCombat` | booléen, tenu à jour par `PLAYER_REGEN_DISABLED/ENABLED`, initialisé à `PLAYER_ENTERING_WORLD` |
| `preCombatSpellID` | `spellID` du pistage « sort » actif au début du combat, ou `nil` s'il n'y en avait pas |
| `restoreCancelled` | vrai si le joueur a changé de pistage pendant le combat |
| `lastAppliedSpellID` | dernier pistage « sort » appliqué par l'addon, pour distinguer changement manuel et changement de l'addon ; réinitialisé à `preCombatSpellID` au début de chaque combat |
| `testRunning` | vrai pendant `/at test` (empêche un second lancement) |

## Instantané d'entrée de `Decide`

```text
ctx = {
  enabled   = boolean,
  paused    = boolean,
  eligible  = boolean,
  inCombat  = boolean,
  target    = nil | { exists=boolean, dead=boolean, hostile=boolean, creatureTypeID=number|nil },
  active    = { hunterSpellID = number|nil, gatheringSpellID = number|nil },
  available = { [spellID] = true },   -- tous les pistages de type « sort » présents dans la liste de pistage (chasseur et récolte)
}
```

Sortie : `{ kind = "none" | "switch", spellID = number|nil, reason = string }`. `reason` ∈ `disabled, paused, ineligible, no-target, dead, not-hostile, unknown-type, no-useful-tracking, unavailable, already-active, gathering-protected, switch`.

## Transitions d'état

```text
HORS COMBAT ──PLAYER_REGEN_DISABLED──▶ EN COMBAT
   (preCombat = nil)                    preCombat = pistage actif ; restoreCancelled = false
                                        évaluer la cible actuelle (FR-023)
EN COMBAT ──PLAYER_TARGET_CHANGED──▶ EN COMBAT   (Decide, récolte non protégée)
EN COMBAT ──pistage manuel détecté──▶ EN COMBAT  (restoreCancelled = true)
EN COMBAT ──PLAYER_REGEN_ENABLED──▶ HORS COMBAT  (DecideRestore, puis effacer preCombat)
HORS COMBAT ──PLAYER_TARGET_CHANGED──▶ HORS COMBAT (Decide, récolte protégée)
```
