# Quickstart: valider l'addon

**Spec**: [spec.md](./spec.md) | **Plan**: [plan.md](./plan.md)

Guide de validation. Les détails de code relèvent des tâches ; ici, ce qu'il faut lancer et ce qu'il faut observer.

## 1. Hors jeu (logique)

Prérequis : Lua 5.1 (`sudo apt install lua5.1`, à faire une fois).

```bash
luac5.1 -p *.lua modules/*.lua locale/*.lua   # contrôle de syntaxe
lua5.1 tests/run.lua                          # tests de logique et d'adaptateur
```

Attendu : aucune erreur de syntaxe ; tous les cas de `test_logic`, `test_tracking` et `test_selftest` réussissent (voir [contracts/decision-engine.md](./contracts/decision-engine.md)).

## 2. Installer dans le jeu

```bash
./sync.sh            # copie vers _forever_/Interface/AddOns/AutoTrack
./sync.sh --watch    # re-copie à chaque modification (nécessite inotify-tools)
```

Puis dans le jeu : `/reload` et `/console scriptErrors 1`.

## 3. Relevés à faire une fois (points ouverts de la recherche)

| Point | Commande / action | À noter |
|---|---|---|
| O4 TOC | `/dump (select(4, GetBuildInfo()))` | valeur pour `## Interface:` |
| O1 talent | relever l'identifiant du talent « Improved Tracking » (procédure dans la tâche dédiée) | renseigner `ImprovedTrackingSpellIDs` dans `data.lua` |
| R6 pistage unique | activer Minerai puis, via le menu, un pistage de chasseur | l'ancien est-il désactivé ? |

## 4. Checklist en jeu (chasseur avec le talent)

1. **Suivi de cible (US1)** : cibler une bête, un mort-vivant, un humanoïde hostiles → le pistage correspondant devient actif, sans message (option désactivée).
2. **Déjà actif** : recibler la même sorte de créature → aucun changement.
3. **Cibles ignorées (US3)** : cibler un garde de ville, un joueur ami, un cadavre, une créature mécanique → le pistage reste.
4. **Récolte hors combat** : activer Minerai, cibler une bête hostile sans combattre → Minerai reste.
5. **Combat (US2)** : attaquer une cible humanoïde, puis cibler une bête en combat → « Bêtes » devient actif (valide O2).
6. **Restauration** : avec Minerai actif avant le combat → Minerai revient après le combat ; avec Humanoïdes avant le combat → Humanoïdes revient.
7. **Changement manuel en combat** : changer soi-même de pistage pendant le combat → rien n'est restauré à la fin.
8. **Début de combat sur cible déjà sélectionnée** : cibler un monstre, être attaqué → le pistage s'ajuste au début du combat.
9. **Contextes (US1, SC-006)** : refaire 1 et 5 en donjon, en raid et en champ de bataille (valide O3).
10. **Commandes (US4)** : `/at off` puis cibler → pas de changement ; `/at on` → réactivé ; `/reload` → l'état est conservé ; `/at xyz` → aide.
11. **Pause** : activer la touche Maj dans les options, cibler en la maintenant → pas de changement ; la relâcher, recibler → changement.
12. **Message** : activer l'option, provoquer un changement → une seule ligne de chat.
13. **Auto-test (US5)** : hors combat, `/at test` → une ligne par cas, récapitulatif, pistage d'origine rétabli ; `/at test` en combat → refusé ; `/at off` puis `/at test` → s'exécute quand même.
14. **Non-chasseur** : se connecter avec une autre classe → aucun message, aucune erreur.

Attendu global : aucune erreur Lua sur 30 minutes (SC-003), pistage rétabli à la fin des combats (SC-010).
