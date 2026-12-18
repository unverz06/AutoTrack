# Validation en jeu : Pistage automatique du chasseur

**Spec**: [spec.md](./spec.md) | **Tâches**: [tasks.md](./tasks.md) | **Procédures**: [quickstart.md](./quickstart.md)

À cocher à la main (`[ ]` → `[x]`) pendant les tests dans le client Forever. Les identifiants entre parenthèses renvoient aux tâches (T0xx), exigences (FR-xxx) et critères (SC-xxx).

**Personnage de test** : chasseur avec le talent « Improved Tracking », pistages de créature appris.
**Avant de commencer** : `./sync.sh`, `/console scriptErrors 1`, `/reload`. Toute erreur Lua affichée = échec du point en cours (la noter dans les remarques).

- Date du test : 2026-12-18
- Version de l'addon (`AutoTrack.toc`) : 0.1.0
- Build du client : ____________

---

## 0. Chargement (T011)

- [x] `/reload` sans aucune erreur Lua sur le chasseur
- [ ] Connexion avec un personnage non-chasseur : aucune erreur, aucun message
- [x] `/dump AutoTrackDB` affiche `enabled = true`, `announce = false`, `pause.shift/ctrl/alt = false`
- [x] Le panneau Échap > Options > Addons > AutoTrack existe

## 1. Relevés à faire une fois (T010, points ouverts O1 et O4)

- [x] Valeur d'Interface relevée avec `/dump (select(4, GetBuildInfo()))` : 16001 et reportée dans `AutoTrack.toc`
- [x] Identifiant du talent « Improved Tracking » relevé (procédure du quickstart) : 24293 et reporté dans `data.lua` (`ImprovedTrackingSpellIDs`)
- [x] `/run print(C_SpellBook.IsSpellKnown(ID))` affiche `true` avec le talent, `false` sans
- [x] Changer de pistage de chasseur désactive bien un pistage de récolte actif (R6)

## 2. `/at test` (US5, T034)

Hors combat, avec un pistage de récolte actif (par exemple Trouver les minerais) :

- [x] La commande affiche « test démarré » puis le bilan de la logique, **0 en échec**
- [x] Une ligne « réussi » pour chacun des 7 types avec pistage : Bête, Draconien, Démon, Élémentaire, Géant, Mort-vivant, Humanoïde
- [x] Les 7 types sans pistage (Bestiole, Machine, Non spécifié, Totem, Familier pacifique, Nuage de gaz, Mascotte sauvage) affichent « inchangé »
- [x] « cible amicale » et « cible morte » affichent « inchangé »
- [x] Récapitulatif final sans échec, durée inférieure à 90 secondes (SC-008)
- [x] Le pistage de départ est rétabli à la fin (SC-009)
- [x] Même chose en partant de **aucun pistage** : il est bien désactivé à la fin
- [x] En combat : `/at test` est refusé avec un message, rien ne change
- [x] Deux `/at test` de suite : le second est refusé (« déjà en cours »)
- [x] Pendant le test, changer de pistage à la main : le test s'arrête et le signale
- [x] Après `/at off`, `/at test` s'exécute quand même, et l'addon reste désactivé
- [x] Un pistage non appris est signalé « non disponible » sans erreur (si applicable)
- [x] Sur un non-chasseur : message « non éligible », rien ne change

## 3. Le pistage suit la cible (US1, T014)

Hors combat, sans pistage de récolte actif :

- [x] Cibler une bête hostile → « Bêtes » (moins d'une seconde, SC-001)
- [ ] Cibler un mort-vivant hostile → « Morts-vivants »
- [x] Cibler un humanoïde hostile → « Humanoïdes »
- [x] Cibler un élémentaire hostile → « Élémentaires »
- [ ] Cibler un démon, un géant et un draconien (si trouvés) → pistage correspondant
- [x] Recibler le même type : aucun changement, aucun message
- [x] Cibler une créature **neutre** (nom jaune) d'un type utile → le pistage change
- [x] Sans aucune cible : le pistage reste inchangé
- [x] Se connecter ou `/reload` avec une cible déjà sélectionnée : le pistage s'ajuste à cette cible

## 4. Cibles ignorées et récolte (US3, T020)

- [x] Garde de ville ou PNJ amical : le pistage reste
- [ ] Joueur ami ou membre du groupe : le pistage reste
- [x] Cadavre (monstre mort) : le pistage reste
- [ ] Créature mécanique, bestiole ou totem : le pistage reste (SC-004)
- [x] Avec « Trouver les minerais » actif, hors combat, cibler une bête hostile : il reste actif (SC-011)

## 5. Combat (US2, T018)

- [x] En combat, passer d'une cible humanoïde à une bête → « Bêtes » (valide O2 : le jeu accepte le changement en combat)
- [x] Changer de cible plusieurs fois rapidement en combat : le pistage final correspond à la dernière cible, aucune erreur
- [x] Avec « Minerai » actif avant le combat : remplacé pendant le combat, **rétabli à la fin** (SC-010)
- [x] Avec « Humanoïdes » actif avant le combat : rétabli à la fin après être passé sur d'autres types
- [x] Changer de pistage à la main pendant le combat : rien n'est restauré à la fin
- [x] Être attaqué avec une cible déjà sélectionnée : le pistage s'ajuste au début du combat
- [x] Aucun changement de pistage sans changement de cible ni début de combat (FR-008)
- [x] Sans aucun pistage avant le combat : le pistage de chasseur reste après le combat

Contextes (O3, FR-004b, SC-006) : refaire les points « bête » et « changement en combat » dans :

- [x] Monde ouvert
- [ ] Donjon (KO constaté, voir remarque 3 et diagnostic ci-dessous)
- [ ] Raid (probablement KO aussi)
- [ ] Champ de bataille (joueurs ennemis = humanoïdes hostiles)

## 6. Commandes, options, message (US4, T027)

- [x] `/at off` : confirmation affichée, puis aucun changement de pistage en ciblant
- [x] `/at on` : confirmation affichée, le pistage suit de nouveau (et s'ajuste à la cible actuelle)
- [x] `/at off` puis `/reload` : l'addon reste désactivé
- [x] `/at` seul et `/at xyz` : aide affichée (`/at on`, `/at off`, `/at test`), état inchangé
- [x] `/at ON` (majuscules) et `/at  on ` (espaces) fonctionnent
- [x] Option « Pause tant que Maj est enfoncée » : maintenir Maj en ciblant → pas de changement ; relâcher et recibler → changement
- [x] Idem avec Ctrl
- [x] Idem avec Alt
- [x] Pause par touche maintenue à la fin du combat : le pistage d'avant combat est tout de même rétabli
- [x] Option message désactivée (défaut) : aucune ligne dans le chat lors des changements
- [x] Option message activée : une seule ligne par changement, avec le nom du pistage
- [x] Les réglages sont conservés après `/reload`
- [x] Désactiver l'addon ou régler une touche de pause prend moins de 30 secondes (SC-005)

## 7. Langues (FR-013)

- [x] Client en français : messages, options et noms de types en français
- [x] Client en anglais : tout en anglais (si testable)

## 8. Session finale (T040)

- [x] Session de jeu de 30 minutes avec combats et changements de cible rapides : aucune erreur Lua (SC-003)
- [x] Aucun message parasite pendant cette session
- [x] Le chasseur n'a plus eu besoin d'ouvrir le menu de pistage (SC-002)

## 9. Après les relevés (T038)

- [x] Identifiants du talent renseignés : le repli de `HasTalent()` (modules/eligibility.lua) est retiré
- [ ] Un chasseur **sans** le talent reste inactif et silencieux (FR-005)

---

## Remarques et anomalies

| # | Point de la checklist | Constat (message d'erreur, capture, contexte) |
|---|---|---|
| 1 |T010.2|Je confirme que l'identifiant du talent est **24293**|
| 2 |T010.4|*Changer de pistage de chasseur désactive bien un pistage de récolte actif (R6)* oui mais seulement manuellement. Si je cible une créature, le pistage ne change pas.|
| 3 |US2, T018|KO Donjon et probablement raid également|

**Réponse (Copilot)**

- **Remarque 3 (donjon KO)** : hypothèse principale, à confirmer. La documentation Forever indique que `UnitCreatureType` renvoie une **valeur secrète** quand l'unité n'est ni un joueur ni dans le groupe ou le raid, sur les cartes soumises aux restrictions d'addons (le type « Map » : donjons, raids, champs de bataille). L'addon traite alors le type comme inconnu et ne change rien, par prudence. Si c'est confirmé, aucun addon ne peut lire le type de créature à cet endroit (le nom, le GUID et l'identifiant de créature sont restreints de la même façon) : c'est une limite de Blizzard, pas un bug.
  - **Diagnostic à lancer en donjon, avec une créature hostile ciblée**, une ligne à la fois dans le chat :
    `/run local _,t=UnitCreatureType("target");print("type:",issecretvalue(t) and "SECRET" or t,"identity secret:",C_Secrets.ShouldUnitIdentityBeSecret("target"))`
    `/run for i=0,5 do print(i,C_RestrictedActions.GetAddOnRestrictionState(i))end`
  - **Résultat attendu si l'hypothèse est vraie** : `type: SECRET identity secret: true`, et l'état 4 (Map) à `2` (actif). Notez les deux lignes de résultat dans le tableau ci-dessus.

- **Remarque 1** : prise en compte. `24293` est dans `data.lua` et le repli provisoire du talent est retiré (T038).
- **Remarque 2** : c'est le comportement voulu. Hors combat, un pistage de récolte est protégé (FR-021) : cibler une créature ne le remplace pas. En combat, il est remplacé puis rétabli à la fin. Le point R6 portait sur le fonctionnement du jeu (un seul pistage à la fois), qui est confirmé par votre changement manuel.
- **Non testés, à faire plus tard** : connexion avec un non-chasseur ; mort-vivant, démon, géant et draconien sur de vraies cibles ; joueur ami ; mécanique, bestiole et totem sur de vraies cibles ; donjon, raid, champ de bataille ; chasseur sans le talent. La logique de ces cas est couverte par `/at test` (qui passe), mais pas la lecture réelle du type en jeu.

## Bilan

- [ ] Tous les points ci-dessus sont cochés → la version 0.1.0 peut être publiée (fusion `develop` → `master`, le workflow de release crée la version)
