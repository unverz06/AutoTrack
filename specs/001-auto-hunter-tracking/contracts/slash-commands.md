# Contract: commandes `/at`

**Spec**: [../spec.md](../spec.md) (FR-009, FR-009b, FR-015 à FR-020)

Interface utilisateur de l'addon. Toutes les sorties vont dans le chat par défaut, préfixées `AutoTrack:`. Les textes existent en enUS et frFR.

| Commande | Effet | Sortie |
|---|---|---|
| `/at on` | `AutoTrackDB.enabled = true`, persisté | une ligne « activé » |
| `/at off` | `AutoTrackDB.enabled = false`, persisté | une ligne « désactivé » |
| `/at test` | lance la suite de simulation (voir ci-dessous) | une ligne par cas + récapitulatif |
| `/at` (vide) ou argument inconnu | n'a aucun effet sur l'état | aide : `/at on`, `/at off`, `/at test` |

Les arguments sont insensibles à la casse et aux espaces autour.

## `/at test`

**Préconditions**
- Refusé si le joueur est en combat : une ligne explicite, rien ne change.
- Refusé si un test est déjà en cours : une ligne explicite, le test en cours continue.
- Si le personnage n'est pas chasseur ou n'a pas le talent : une ligne « non éligible », rien ne change.
- S'exécute même si l'addon est désactivé ou en pause, sans modifier cet état.

**Déroulement** (en deux phases)

*Phase 1 — logique (instantanée, aucun changement de pistage)* : tous les cas de `TestCases` passent dans `Decide` / `DecideRestore` et sont comparés à l'attendu, y compris la protection du pistage de récolte hors combat, le remplacement en combat et la restauration de fin de combat. Une ligne par cas en échec ; un compteur pour les réussis.

*Phase 2 — réelle (3 s entre deux cas ; au sein d'un cas, relecture toutes les 0,1 s, 3 s au maximum)*
1. Mémoriser le pistage « sort » actif (ou « aucun »).
2. Pour chaque type de créature ayant un pistage (7), puis chaque type sans pistage utile (7), puis « cible amicale » et « cible morte » : construire un instantané avec `enabled = true`, `paused = false`, `inCombat = false` et sans pistage de récolte actif, appeler `Decide`, appliquer le résultat avec `SetTracking`, relire le pistage actif, comparer à l'attendu.
3. Afficher à chaque cas : `réussi`, `pistage non disponible` (sort non appris, test continue) ou `échec` (avec attendu et obtenu).
4. Rétablir le pistage mémorisé à l'étape 1 ; si l'état d'origine était « aucun pistage », désactiver le pistage « sort » actif (`ns.Tracking.Clear()`).
5. Afficher le récapitulatif : nombre de réussis, non disponibles, échecs, phases 1 et 2 confondues.

**Arrêt anticipé** : si le joueur change lui-même de pistage ou entre en combat pendant le test, le test s'arrête, l'indique, et ne restaure pas de force un pistage choisi par le joueur.

**Postconditions** : `AutoTrackDB.enabled` et les réglages de pause sont inchangés ; le pistage d'origine est rétabli sauf arrêt anticipé.

## Exemple de sortie (enUS)

```text
AutoTrack: test started.
AutoTrack: logic checks: 24 OK, 0 failed
AutoTrack: Beast -> Track Beasts ... OK
AutoTrack: Dragonkin -> tracking not available
AutoTrack: Mechanical -> unchanged ... OK
AutoTrack: friendly target -> unchanged ... OK
AutoTrack: test finished: 39 OK, 1 unavailable, 0 failed
```
