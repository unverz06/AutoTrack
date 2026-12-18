# Feature Specification: Pistage automatique du chasseur

**Feature Branch**: `001-auto-hunter-tracking` (nom du dossier de spec ; branche git de travail : `develop`)

**Created**: 2026-12-15

**Status**: Draft

**Input**: User description: "L'addon est destiné au joueur chasseur qui possède le talent « +5 % de dégâts selon le pistage ». Le joueur doit changer de pistage selon le type de créature, ce qui est complexe car il existe plusieurs pistages différents. L'addon récupère le type de la créature ciblée et active automatiquement le pistage le plus intéressant pour obtenir les 5 % de dégâts. Si aucun pistage n'est utile, on garde le pistage actuel. L'addon doit aussi réagir aux changements de cible en combat."

## Clarifications

### Session 2026-12-15

- Q: Quand un pistage de récolte (Minerai, Herbes, Trésors…) est actif et que la cible a un pistage utile, doit-il être remplacé ? → A: Seulement en combat ; hors combat, le pistage de récolte est respecté.
- Q: À la fin d'un combat, vers quel pistage revenir ? → A: Vers le pistage qui était actif juste avant le combat (récolte ou chasseur, par exemple Humanoïdes pour repérer les joueurs ennemis en PvP).
- Q: Cible morte (cadavre) : changer de pistage ? → A: Non, la cible morte est ignorée et le pistage actuel est gardé.
- Fait vérifié (wiki) : le talent est « Improved Tracking » (Survie) ; il s'applique aux 7 pistages de chasseur de Forever (Bêtes, Démons, Draconiens, Élémentaires, Géants, Humanoïdes, Morts-vivants). Le pistage « Cachés » n'existe pas sur Forever.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Le pistage suit ma cible (Priority: P1)

En tant que chasseur ayant le talent de dégâts liés au pistage, je sélectionne une créature neutre ou hostile et l'addon active automatiquement le pistage qui correspond à son type, sans que j'aie à ouvrir le menu de pistage. Cela fonctionne dans la majorité des situations de jeu : monde ouvert, donjon, raid et champ de bataille.

**Why this priority**: C'est la raison d'être de l'addon. Seule, cette histoire fournit déjà un produit utilisable : le bonus de 5 % est obtenu sans effort.

**Independent Test**: Se connecter avec un chasseur ayant le talent, cibler successivement une bête, un mort-vivant et un humanoïde (neutres ou hostiles), et vérifier que le pistage actif change à chaque fois vers celui du type correspondant. Refaire le même test en monde ouvert, en donjon, en raid et en champ de bataille.

**Acceptance Scenarios**:

1. **Given** un chasseur avec le talent et un pistage différent de celui de la bête, **When** il cible une bête, **Then** le pistage « Bêtes » devient actif.
2. **Given** un chasseur avec le pistage « Bêtes » actif, **When** il cible un mort-vivant, **Then** le pistage « Morts-vivants » devient actif.
3. **Given** un chasseur dont le pistage correspond déjà au type de la cible, **When** il cible cette créature, **Then** rien ne change et aucun message n'est affiché.
4. **Given** un chasseur en donjon, en raid ou en champ de bataille, **When** il cible une créature neutre ou hostile, **Then** le pistage correspondant devient actif, comme en monde ouvert.

---

### User Story 2 - Fonctionne aussi en combat (Priority: P1)

En tant que chasseur, quand je change de cible pendant un combat (par exemple en passant d'un adversaire humanoïde à une bête), le pistage s'adapte aussi, car c'est précisément là que le bonus de dégâts compte.

**Why this priority**: Le bonus est utile surtout en combat. Un addon qui ne réagirait qu'hors combat perdrait l'essentiel de sa valeur.

**Independent Test**: Engager un combat contre une cible humanoïde, puis cibler une bête alors que le combat est en cours, et vérifier que le pistage passe à « Bêtes ».

**Acceptance Scenarios**:

1. **Given** un chasseur en combat avec le pistage « Humanoïdes », **When** il cible une bête, **Then** le pistage « Bêtes » devient actif.
2. **Given** un chasseur en combat, **When** il change de cible plusieurs fois rapidement, **Then** le pistage final correspond à la dernière cible et le jeu n'affiche aucune erreur.
3. **Given** un chasseur avec le pistage « Minerai » actif et une cible hostile déjà sélectionnée, **When** le combat commence, **Then** le pistage correspondant au type de cette cible devient actif sans nouveau ciblage.
4. **Given** un combat commencé avec le pistage « Minerai » actif et remplacé pendant le combat, **When** le combat se termine, **Then** le pistage « Minerai » redevient actif.
5. **Given** un combat commencé avec le pistage « Humanoïdes » actif et remplacé par « Bêtes » pendant le combat, **When** le combat se termine, **Then** le pistage « Humanoïdes » redevient actif.
6. **Given** un combat pendant lequel le joueur a changé lui-même de pistage, **When** le combat se termine, **Then** son choix manuel est conservé et rien n'est restauré.

---

### User Story 3 - Garder le pistage quand rien n'est utile (Priority: P2)

En tant que chasseur, quand je cible une créature pour laquelle aucun pistage ne donne de bonus (mécanique, bestiole, totem, etc.), une cible morte, ou une cible non hostile et non neutre (PNJ amical, joueur ou membre du groupe ami), mon pistage actuel reste en place. Hors combat, mon pistage de récolte (Minerai, Herbes, Trésors…) est aussi respecté, car je l'ai choisi volontairement.

**Why this priority**: Évite les changements inutiles ou gênants, mais n'est pas indispensable au premier usage.

**Independent Test**: Activer un pistage quelconque, cibler une créature mécanique, un PNJ amical (par exemple un garde de ville) et un joueur ami, et vérifier que le pistage ne change pas.

**Acceptance Scenarios**:

1. **Given** le pistage « Minerai » actif, **When** le chasseur cible une créature mécanique, **Then** « Minerai » reste actif.
2. **Given** un pistage actif, **When** le chasseur n'a aucune cible, **Then** le pistage reste inchangé.
3. **Given** le pistage « Bêtes » actif, **When** le chasseur cible un PNJ amical de type humanoïde, **Then** « Bêtes » reste actif.
4. **Given** le pistage « Bêtes » actif, **When** le chasseur cible une créature neutre de type mort-vivant, **Then** le pistage « Morts-vivants » devient actif.
5. **Given** le pistage « Minerai » actif et le chasseur hors combat, **When** il cible une bête hostile, **Then** « Minerai » reste actif.
6. **Given** le pistage « Bêtes » actif, **When** le chasseur cible un cadavre de mort-vivant, **Then** « Bêtes » reste actif.

---

### User Story 4 - Je garde la main (Priority: P2)

En tant que joueur, je peux activer ou désactiver l'addon avec les commandes `/at on` et `/at off`, le mettre en pause temporairement avec une touche (Maj, Ctrl ou Alt, au choix), et choisir de recevoir ou non un message à chaque changement de pistage.

**Why this priority**: Rend l'addon non intrusif, mais le cœur de la fonctionnalité fonctionne sans.

**Independent Test**: Activer l'option de pause avec Maj, cibler une créature en maintenant Maj, et vérifier que le pistage ne change pas ; relâcher Maj et re-cibler, le pistage change.

**Acceptance Scenarios**:

1. **Given** l'addon désactivé par `/at off`, **When** le chasseur cible une créature, **Then** le pistage ne change jamais.
2. **Given** l'addon désactivé, **When** le joueur saisit `/at on`, **Then** l'addon se réactive, une ligne de confirmation s'affiche, et le pistage suit de nouveau les cibles.
3. **Given** l'addon désactivé puis une déconnexion et une reconnexion, **When** le joueur revient en jeu, **Then** l'addon est toujours désactivé.
4. **Given** la touche de pause choisie maintenue, **When** le chasseur change de cible, **Then** le pistage ne change pas.
5. **Given** l'option de message activée, **When** le pistage change, **Then** une seule ligne indique le nouveau pistage.

---

### User Story 5 - Vérifier que tout fonctionne avec `/at test` (Priority: P2)

En tant que joueur, je saisis `/at test` et l'addon simule, l'un après l'autre, chaque type de créature : pour chacun, il applique le pistage qui serait choisi et m'indique le résultat. Je peux ainsi vérifier en quelques secondes, sans chercher de créatures en jeu, que l'addon fonctionne sur mon client et que mon personnage connaît les bons pistages.

**Why this priority**: C'est la suite de tests de la V1. Elle valide la logique et l'accès aux pistages sans dépendre d'une cible réelle, et aide à diagnostiquer un problème signalé par un joueur.

**Independent Test**: Hors combat, saisir `/at test` et vérifier qu'une ligne de résultat s'affiche pour chaque type de créature, suivie d'un récapitulatif, et que le pistage d'origine est rétabli à la fin.

**Acceptance Scenarios**:

1. **Given** un chasseur avec le talent et tous les pistages connus, **When** il saisit `/at test`, **Then** chaque type de créature ayant un pistage utile est simulé, le pistage correspondant devient actif, et une ligne « réussi » s'affiche pour chacun.
2. **Given** un chasseur qui ne connaît pas un des pistages, **When** il saisit `/at test`, **Then** la ligne de ce type indique « pistage non disponible » sans erreur, et le test continue avec les types suivants.
3. **Given** un test terminé, **When** le récapitulatif s'affiche, **Then** il indique le nombre de types réussis, non disponibles et en échec, et le pistage d'origine du joueur est rétabli.
4. **Given** le test simule aussi les types sans pistage utile (mécanique, bestiole, totem...) et les cibles amicales, **When** il s'exécute, **Then** il vérifie que le pistage reste inchangé pour eux et l'indique.
5. **Given** l'addon désactivé par `/at off`, **When** le joueur saisit `/at test`, **Then** le test s'exécute quand même, sans réactiver l'addon.
6. **Given** le joueur est en combat, **When** il saisit `/at test`, **Then** le test est refusé avec un message explicite et rien ne change.

---

### Edge Cases

- Le personnage n'est pas un chasseur, ou n'a pas le talent : l'addon ne fait rien, sans erreur ni message.
- Le chasseur ne connaît pas encore le pistage correspondant au type de la cible (sort non appris) : le pistage actuel est gardé.
- Cible dont le type est inconnu ou non spécifié : le pistage actuel est gardé.
- Cible amicale (PNJ ami, joueur ami, membre du groupe ou du raid, soi-même) : ignorée, le pistage actuel est gardé, même si son type a un pistage utile.
- Cible neutre : traitée comme une cible hostile.
- Cible morte : ignorée, le pistage actuel est gardé.
- Combat commencé sur une cible déjà sélectionnée : le pistage est évalué pour cette cible dès le début du combat.
- Pistage actif avant le combat : mémorisé au début du combat, avant tout changement par l'addon ; restauré à la fin du combat. S'il n'y avait aucun pistage, ou si le pistage n'est plus disponible, le pistage actuel est gardé.
- Le joueur change lui-même de pistage pendant le combat : la restauration de fin de combat est annulée.
- Pause par touche maintenue au moment où le combat se termine : le pistage d'avant combat est tout de même rétabli ; `/at off` pendant le combat suspend la restauration.
- Hors combat, un pistage de chasseur actif est remplacé normalement ; seul un pistage de récolte est protégé.
- Cible qui change d'attitude (par exemple une créature neutre qui devient hostile) : le pistage n'est réévalué qu'au prochain changement de cible.
- Commande `/at` inconnue ou sans argument valide : une courte aide indique `/at on`, `/at off` et `/at test`, sans modifier l'état de l'addon.
- `/at test` lancé par un personnage qui n'est pas chasseur ou n'a pas le talent : le test indique que le personnage n'est pas éligible et ne change rien.
- `/at test` lancé alors qu'un test est déjà en cours : la deuxième demande est ignorée avec un message.
- Le joueur change manuellement de pistage ou entre en combat pendant `/at test` : le test s'arrête proprement et le signale.
- Changement manuel du pistage par le joueur : son choix est respecté jusqu'au prochain changement de cible vers un type qui a un pistage utile.
- Changements de cible très rapprochés : seul le dernier type ciblé compte, sans changements parasites ni messages en rafale.
- Le changement de pistage est refusé par le jeu (par exemple pendant une incantation ou lorsque le personnage est mort) : l'addon n'insiste pas en boucle et réessaie au prochain changement de cible.
- Connexion ou rechargement de l'interface avec une cible déjà sélectionnée : le pistage est évalué à nouveau pour cette cible.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: L'addon DOIT détecter le type de la créature actuellement ciblée à chaque changement de cible.
- **FR-002**: L'addon DOIT activer le pistage correspondant au type de la cible lorsqu'un pistage donne le bonus de dégâts du talent pour ce type, uniquement si la cible est neutre ou hostile et vivante.
- **FR-002b**: L'addon DOIT ignorer toute cible amicale (PNJ ami, joueur ami, membre du groupe ou du raid, soi-même) et conserver le pistage actuel.
- **FR-003**: L'addon DOIT conserver le pistage actuel lorsque la cible n'a aucun pistage utile, n'existe pas, ou que son type est inconnu.
- **FR-004**: L'addon DOIT réagir aux changements de cible aussi bien hors combat qu'en combat.
- **FR-004b**: L'addon DOIT fonctionner de la même manière en monde ouvert, en donjon, en raid et en champ de bataille.
- **FR-005**: L'addon DOIT rester inactif et silencieux si le personnage n'est pas un chasseur ou n'a pas le talent « Improved Tracking ».
- **FR-006**: L'addon DOIT ne pas changer le pistage lorsque celui-ci correspond déjà au type de la cible.
- **FR-007**: L'addon DOIT conserver le pistage actuel si le pistage voulu n'est pas disponible pour le personnage.
- **FR-008**: L'addon DOIT respecter un changement manuel de pistage jusqu'au prochain changement de cible pertinent, et ne jamais réagir en boucle sans événement de ciblage.
- **FR-009**: Le joueur DOIT pouvoir activer l'addon avec la commande `/at on` et le désactiver avec `/at off`. Chaque commande affiche une ligne de confirmation, et l'état est conservé entre les sessions.
- **FR-009b**: Une commande `/at` invalide DOIT afficher une courte aide (`/at on`, `/at off`, `/at test`) sans changer l'état de l'addon.
- **FR-010**: Le joueur DOIT pouvoir choisir une ou plusieurs touches (Maj, Ctrl, Alt) qui mettent l'addon en pause tant qu'elles sont maintenues.
- **FR-011**: Le joueur DOIT pouvoir activer ou désactiver un message de chat unique à chaque changement de pistage ; par défaut, ce message est désactivé.
- **FR-012**: Les réglages du joueur DOIVENT être conservés d'une session à l'autre.
- **FR-013**: Tous les textes visibles par le joueur DOIVENT être disponibles en anglais et en français.
- **FR-014**: L'addon DOIT supporter le client Classic Era / Forever.
- **FR-015**: Le joueur DOIT pouvoir lancer `/at test` pour exécuter une suite de tests intégrée, sans cible réelle, qui simule chaque type de créature.
- **FR-016**: Pour chaque type simulé, le test DOIT appliquer la même logique de décision que l'addon en jeu, changer réellement le pistage lorsqu'un pistage utile existe, puis afficher une ligne de résultat : réussi, pistage non disponible ou échec. Le test DOIT aussi vérifier, sans changer le pistage, les règles de protection de la récolte, de remplacement en combat et de restauration, et en afficher le bilan.
- **FR-017**: Le test DOIT aussi simuler les types sans pistage utile et les cibles amicales, et vérifier que le pistage reste inchangé.
- **FR-018**: À la fin, le test DOIT afficher un récapitulatif (réussis, non disponibles, échecs) et rétablir le pistage que le joueur avait avant le test.
- **FR-019**: Le test DOIT être refusé en combat, ne pas être relancé pendant qu'il tourne, et s'arrêter proprement si le joueur change de pistage ou entre en combat.
- **FR-020**: Le test DOIT s'exécuter même si l'addon est désactivé ou en pause, sans modifier cet état.
- **FR-021**: Hors combat, l'addon DOIT conserver un pistage de récolte actif (tout pistage qui n'est pas un pistage de chasseur : Minerai, Herbes, Trésors…) ; en combat, il DOIT le remplacer si la cible a un pistage utile.
- **FR-022**: L'addon DOIT mémoriser le pistage actif au début du combat, avant tout changement de sa part, et le rétablir à la fin du combat, sauf si le joueur a changé de pistage lui-même pendant le combat. La restauration est suspendue si l'addon est désactivé par `/at off` ; elle n'est pas affectée par la pause par touche, qui ne concerne que les changements de pistage déclenchés par le ciblage.
- **FR-023**: L'addon DOIT évaluer la cible actuelle dès le début d'un combat, même sans nouveau ciblage.
- **FR-024**: L'addon DOIT ignorer les cibles mortes et conserver le pistage actuel.

### Key Entities

- **Type de créature**: catégorie de la cible (bête, humanoïde, mort-vivant, démon, élémentaire, géant, draconien, etc.).
- **Pistage**: mode de détection. Les pistages de chasseur sont au nombre de 7 sur Forever (Bêtes, Démons, Draconiens, Élémentaires, Géants, Humanoïdes, Morts-vivants) et donnent chacun le bonus du talent pour un type précis. Les autres pistages de type sort (Minerai, Herbes, Trésors…) sont des pistages de récolte.
- **Pistage avant combat**: pistage actif au début d'un combat, rétabli à la fin du combat.
- **Règle de correspondance**: association entre un type de créature et le pistage qui donne le bonus de 5 %, ou absence de pistage utile pour ce type.
- **Attitude de la cible**: hostile, neutre ou amicale ; seules les cibles hostiles et neutres sont prises en compte.
- **Réglages du joueur**: addon actif ou non (commandes `/at on` et `/at off`), touches de pause, affichage du message.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Pour chaque type de créature ayant un pistage utile, le bon pistage est actif moins d'une seconde après la prise de cible, dans 100 % des cas où le sort est connu.
- **SC-002**: Le chasseur n'a plus besoin d'ouvrir le menu de pistage pour profiter du bonus : 0 manipulation manuelle sur une session de jeu standard.
- **SC-003**: Sur une session de 30 minutes comprenant des combats et des changements de cible rapides, aucune erreur Lua n'est affichée et aucun message parasite n'est généré.
- **SC-004**: Pour les cibles sans pistage utile, le pistage du joueur est conservé dans 100 % des cas.
- **SC-005**: Un joueur peut désactiver l'addon en une seule commande (`/at off`) et régler sa touche de pause en moins de 30 secondes depuis le panneau d'options.
- **SC-006**: Le comportement attendu est identique dans les quatre contextes : monde ouvert, donjon, raid et champ de bataille.
- **SC-007**: Sur les cibles amicales, le pistage du joueur est conservé dans 100 % des cas.
- **SC-008**: `/at test` parcourt tous les types de créature et affiche son récapitulatif en moins de 90 secondes (environ 3 secondes par cas pour laisser le temps au jeu d'appliquer chaque changement), sans erreur Lua.
- **SC-009**: Après `/at test`, le pistage du joueur est identique à celui qu'il avait avant le test dans 100 % des cas.
- **SC-010**: À la fin d'un combat, le pistage d'avant combat est rétabli en moins de 2 secondes dans 100 % des cas où le joueur n'a pas changé de pistage lui-même.
- **SC-011**: Hors combat, un pistage de récolte actif n'est jamais remplacé par l'addon.

## Assumptions

- Le client visé est Classic Era / Forever ; Retail est hors périmètre.
- Le chasseur dispose de 7 pistages de créature sur Forever : Bêtes, Humanoïdes, Morts-vivants, Démons, Élémentaires, Géants et Draconiens. Tous donnent le bonus du talent « Improved Tracking ». Le pistage « Cachés » existe en Classic mais pas sur Forever (vérifié sur le wiki) ; il est donc hors périmètre.
- La présence du talent « Improved Tracking » (Survie, 5 rangs ; 5 % au rang 5), quel que soit son rang, suffit à activer l'addon.
- Le talent n'apporte son bonus que pour le pistage actif correspondant au type de la cible ; aucune autre mécanique n'est gérée.
- L'addon agit uniquement sur un événement de changement de cible, jamais en continu.
- Le changement de pistage par un addon est possible en combat sur le client visé (confirmé par le propriétaire du projet) ; les détails techniques sont à valider à l'étape de planification.
- Par défaut, l'addon est activé, aucune touche de pause n'est configurée et aucun message de changement de pistage n'est affiché.
- Les joueurs ennemis (champ de bataille, PvP) sont de type humanoïde et hostiles : ils sont donc pris en compte comme toute cible hostile.
- La pause par touche et le message de chat restent réglables dans le panneau d'options ; seule l'activation et la désactivation passent par `/at on` et `/at off`.
- `/at test` est un outil de vérification en jeu pour la V1 : il simule les types de créature sans cible réelle et change réellement le pistage. Les tests se font uniquement en jeu, sans outillage externe.
- Les messages de `/at test` s'affichent toujours dans le chat, indépendamment de l'option de message de changement de pistage.
- Le test attend un court délai entre deux changements de pistage pour que le jeu les prenne en compte, d'où une durée de quelques secondes.
- Le pistage « actuel » peut être un pistage de chasseur ou de récolte ; seul le pistage de récolte est protégé hors combat (voir FR-021).
