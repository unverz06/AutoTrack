# Contract: moteur de décision (interne)

**Spec**: [../spec.md](../spec.md) | **Données**: [../data-model.md](../data-model.md)

Contrat entre `modules/logic.lua` (pur) et ses appelants (`controller.lua`, `selftest.lua`). Le module ne lit aucune API WoW et ne modifie aucun état : mêmes entrées, mêmes sorties.

## `ns.Logic.Decide(ctx) -> result`

- **Entrée** : `ctx` décrit dans [data-model.md](../data-model.md#instantané-dentrée-de-decide). Les champs absents sont traités comme « inconnu » : `target == nil` donne `no-target`.
- **Sortie** : `{ kind = "none" | "switch", spellID = number|nil, reason = string }`.
- **Ordre d'évaluation** (le premier qui s'applique gagne) :

| # | Condition | Résultat |
|---|---|---|
| 1 | `enabled == false` | none / `disabled` |
| 2 | `paused == true` | none / `paused` |
| 3 | `eligible == false` | none / `ineligible` |
| 4 | `target == nil` ou `exists == false` | none / `no-target` |
| 5 | `target.dead` | none / `dead` |
| 6 | `target.hostile ~= true` | none / `not-hostile` |
| 7 | `creatureTypeID == nil` | none / `unknown-type` |
| 8 | type absent de `CreatureTracking` | none / `no-useful-tracking` |
| 9 | pistage voulu absent de `available` | none / `unavailable` |
| 10 | `active.hunterSpellID == voulu` | none / `already-active` |
| 11 | `inCombat == false` et `active.gatheringSpellID ~= nil` | none / `gathering-protected` |
| 12 | sinon | switch / `switch`, `spellID = voulu` |

## `ns.Logic.DecideRestore(ctx) -> result`

- **Entrée** : `{ enabled, preCombatSpellID, restoreCancelled, activeSpellID, available }` (pas de `paused` : la pause par touche ne concerne pas la restauration, FR-022).
- **Sortie** : même forme que `Decide`.

| # | Condition | Résultat |
|---|---|---|
| 1 | `enabled == false` | none / `disabled` |
| 2 | `restoreCancelled` | none / `manual-change` |
| 3 | `preCombatSpellID == nil` | none / `no-snapshot` |
| 4 | `preCombatSpellID` absent de `available` | none / `unavailable` |
| 5 | `activeSpellID == preCombatSpellID` | none / `already-active` |
| 6 | sinon | switch / `restore`, `spellID = preCombatSpellID` |

## Garanties vérifiées par `/at test` (phase logique)

- Chaque ligne des deux tables a au moins un cas dans `TestCases` (voir [data-model.md](../data-model.md#testcases)).
- `Decide` ne produit jamais `switch` pour une cible amicale, morte, ou d'un type sans pistage utile.
- `Decide` ne produit jamais `switch` pour un pistage de récolte hors combat.
- Les 7 types avec pistage donnent exactement le `spellID` de [data-model.md](../data-model.md#creaturetracking).
