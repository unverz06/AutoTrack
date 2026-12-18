# Validation en jeu : Pistage automatique du chasseur

**Spec**: [spec.md](./spec.md) | **Tâches**: [tasks.md](./tasks.md) | **Procédures**: [quickstart.md](./quickstart.md)

À cocher à la main (`[ ]` → `[x]`) pendant les tests dans le client Forever. Les identifiants entre parenthèses renvoient aux tâches (T0xx), exigences (FR-xxx) et critères (SC-xxx).

**Personnage de test** : chasseur avec le talent « Improved Tracking », pistages de créature appris.
**Avant de commencer** : `./sync.sh`, `/console scriptErrors 1`, `/reload`. Toute erreur Lua affichée = échec du point en cours (la noter dans les remarques).

- Date du test : ____________
- Version de l'addon (`AutoTrack.toc`) : ____________
- Build du client : ____________

---

## 0. Chargement (T011)

- [ ] `/reload` sans aucune erreur Lua sur le chasseur
- [ ] Connexion avec un personnage non-chasseur : aucune erreur, aucun message
- [ ] `/dump AutoTrackDB` affiche `enabled = true`, `announce = false`, `pause.shift/ctrl/alt = false`
- [ ] Le panneau Échap > Options > Addons > AutoTrack existe

## 1. Relevés à faire une fois (T010, points ouverts O1 et O4)

- [ ] Valeur d'Interface relevée avec `/dump (select(4, GetBuildInfo()))` : ____________ et reportée dans `AutoTrack.toc`
- [ ] Identifiant du talent « Improved Tracking » relevé (procédure du quickstart) : ____________ et reporté dans `data.lua` (`ImprovedTrackingSpellIDs`)
- [ ] `/run print(C_SpellBook.IsSpellKnown(ID))` affiche `true` avec le talent, `false` sans
- [ ] Changer de pistage de chasseur désactive bien un pistage de récolte actif (R6)

## 2. `/at test` (US5, T034)

Hors combat, avec un pistage de récolte actif (par exemple Trouver les minerais) :

- [ ] La commande affiche « test démarré » puis le bilan de la logique, **0 en échec**
- [ ] Une ligne « réussi » pour chacun des 7 types avec pistage : Bête, Draconien, Démon, Élémentaire, Géant, Mort-vivant, Humanoïde
- [ ] Les 7 types sans pistage (Bestiole, Machine, Non spécifié, Totem, Familier pacifique, Nuage de gaz, Mascotte sauvage) affichent « inchangé »
- [ ] « cible amicale » et « cible morte » affichent « inchangé »
- [ ] Récapitulatif final sans échec, durée inférieure à 90 secondes (SC-008)
- [ ] Le pistage de départ est rétabli à la fin (SC-009)
- [ ] Même chose en partant de **aucun pistage** : il est bien désactivé à la fin
- [ ] En combat : `/at test` est refusé avec un message, rien ne change
- [ ] Deux `/at test` de suite : le second est refusé (« déjà en cours »)
- [ ] Pendant le test, changer de pistage à la main : le test s'arrête et le signale
- [ ] Après `/at off`, `/at test` s'exécute quand même, et l'addon reste désactivé
- [ ] Un pistage non appris est signalé « non disponible » sans erreur (si applicable)
- [ ] Sur un non-chasseur : message « non éligible », rien ne change

## 3. Le pistage suit la cible (US1, T014)

Hors combat, sans pistage de récolte actif :

- [ ] Cibler une bête hostile → « Bêtes » (moins d'une seconde, SC-001)
- [ ] Cibler un mort-vivant hostile → « Morts-vivants »
- [ ] Cibler un humanoïde hostile → « Humanoïdes »
- [ ] Cibler un élémentaire hostile → « Élémentaires »
- [ ] Cibler un démon, un géant et un draconien (si trouvés) → pistage correspondant
- [ ] Recibler le même type : aucun changement, aucun message
- [ ] Cibler une créature **neutre** (nom jaune) d'un type utile → le pistage change
- [ ] Sans aucune cible : le pistage reste inchangé
- [ ] Se connecter ou `/reload` avec une cible déjà sélectionnée : le pistage s'ajuste à cette cible

## 4. Cibles ignorées et récolte (US3, T020)

- [ ] Garde de ville ou PNJ amical : le pistage reste
- [ ] Joueur ami ou membre du groupe : le pistage reste
- [ ] Cadavre (monstre mort) : le pistage reste
- [ ] Créature mécanique, bestiole ou totem : le pistage reste (SC-004)
- [ ] Avec « Trouver les minerais » actif, hors combat, cibler une bête hostile : il reste actif (SC-011)

## 5. Combat (US2, T018)

- [ ] En combat, passer d'une cible humanoïde à une bête → « Bêtes » (valide O2 : le jeu accepte le changement en combat)
- [ ] Changer de cible plusieurs fois rapidement en combat : le pistage final correspond à la dernière cible, aucune erreur
- [ ] Avec « Minerai » actif avant le combat : remplacé pendant le combat, **rétabli à la fin** (SC-010)
- [ ] Avec « Humanoïdes » actif avant le combat : rétabli à la fin après être passé sur d'autres types
- [ ] Changer de pistage à la main pendant le combat : rien n'est restauré à la fin
- [ ] Être attaqué avec une cible déjà sélectionnée : le pistage s'ajuste au début du combat
- [ ] Aucun changement de pistage sans changement de cible ni début de combat (FR-008)
- [ ] Sans aucun pistage avant le combat : le pistage de chasseur reste après le combat

Contextes (O3, FR-004b, SC-006) : refaire les points « bête » et « changement en combat » dans :

- [ ] Monde ouvert
- [ ] Donjon
- [ ] Raid
- [ ] Champ de bataille (joueurs ennemis = humanoïdes hostiles)

## 6. Commandes, options, message (US4, T027)

- [ ] `/at off` : confirmation affichée, puis aucun changement de pistage en ciblant
- [ ] `/at on` : confirmation affichée, le pistage suit de nouveau (et s'ajuste à la cible actuelle)
- [ ] `/at off` puis `/reload` : l'addon reste désactivé
- [ ] `/at` seul et `/at xyz` : aide affichée (`/at on`, `/at off`, `/at test`), état inchangé
- [ ] `/at ON` (majuscules) et `/at  on ` (espaces) fonctionnent
- [ ] Option « Pause tant que Maj est enfoncée » : maintenir Maj en ciblant → pas de changement ; relâcher et recibler → changement
- [ ] Idem avec Ctrl
- [ ] Idem avec Alt
- [ ] Pause par touche maintenue à la fin du combat : le pistage d'avant combat est tout de même rétabli
- [ ] Option message désactivée (défaut) : aucune ligne dans le chat lors des changements
- [ ] Option message activée : une seule ligne par changement, avec le nom du pistage
- [ ] Les réglages sont conservés après `/reload`
- [ ] Désactiver l'addon ou régler une touche de pause prend moins de 30 secondes (SC-005)

## 7. Langues (FR-013)

- [ ] Client en français : messages, options et noms de types en français
- [ ] Client en anglais : tout en anglais (si testable)

## 8. Session finale (T040)

- [ ] Session de jeu de 30 minutes avec combats et changements de cible rapides : aucune erreur Lua (SC-003)
- [ ] Aucun message parasite pendant cette session
- [ ] Le chasseur n'a plus eu besoin d'ouvrir le menu de pistage (SC-002)

## 9. Après les relevés (T038)

- [ ] Identifiants du talent renseignés : le repli de `HasTalent()` (modules/eligibility.lua) est retiré
- [ ] Un chasseur **sans** le talent reste inactif et silencieux (FR-005)

---

## Remarques et anomalies

| # | Point de la checklist | Constat (message d'erreur, capture, contexte) |
|---|---|---|
| 1 | | |
| 2 | | |
| 3 | | |

## Bilan

- [ ] Tous les points ci-dessus sont cochés → la version 0.1.0 peut être publiée (fusion `develop` → `master`, le workflow de release crée la version)
