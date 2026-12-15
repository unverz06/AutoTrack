# Quickstart: valider l'addon

**Spec**: [spec.md](./spec.md) | **Plan**: [plan.md](./plan.md)

Guide de validation. Les détails de code relèvent des tâches ; ici, ce qu'il faut lancer et ce qu'il faut observer.

## 1. Installer dans le jeu

```bash
./sync.sh            # copie vers _forever_/Interface/AddOns/AutoTrack
./sync.sh --watch    # re-copie à chaque modification (nécessite inotify-tools)
```

Puis dans le jeu : `/console scriptErrors 1` (pour afficher toute erreur Lua) et `/reload`. Il n'y a pas de test hors jeu : tout se vérifie dans le client.

## 2. Relevés à faire une fois (points ouverts de la recherche)

| Point | Commande / action | À noter |
|---|---|---|
| O4 TOC | `/dump (select(4, GetBuildInfo()))` | valeur pour `## Interface:` |
| O1 talent | relever l'identifiant du talent « Improved Tracking » (procédure ci-dessous) | renseigner `ImprovedTrackingSpellIDs` dans `data.lua` |
| R6 pistage unique | activer Minerai puis, via le menu, un pistage de chasseur | l'ancien est-il désactivé ? |

### Relever l'identifiant du talent (O1)

À faire sur un chasseur qui a appris « Improved Tracking » (Survie). Les API utilisées sont celles de la documentation Forever (`C_ClassTalents`, `C_Traits`, `C_Spell`) ; si une ligne renvoie une erreur, la noter telle quelle. Coller les trois lignes l'une après l'autre dans le chat (chacune tient dans la limite de 255 caractères) :

```text
/run C=C_ClassTalents.GetActiveConfigID()ATS={}
/run for _,t in ipairs(C_Traits.GetConfigInfo(C).treeIDs)do for _,n in ipairs(C_Traits.GetTreeNodes(t))do for _,e in ipairs(C_Traits.GetNodeInfo(C,n).entryIDs)do tinsert(ATS,e)end end end
/run for _,e in ipairs(ATS)do local s=C_Traits.GetDefinitionInfo(C_Traits.GetEntryInfo(C,e).definitionID).spellID local n=(s and C_Spell.GetSpellName(s)or""):lower()if n:find("track")or n:find("pistage")then print(s,n)end end
```

Le chat liste les talents dont le nom contient « track » ou « pistage » : repérer « Improved Tracking » (ou son nom français) et noter son identifiant. Vérifier ensuite qu'il sert bien à détecter le talent : `/run print(C_SpellBook.IsSpellKnown(ID))` doit afficher `true` avec le talent appris, `false` sans (si ce n'est pas le cas, le dire : la détection devra passer par les rangs `C_Traits`).

## 3. Checklist en jeu (chasseur avec le talent)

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
