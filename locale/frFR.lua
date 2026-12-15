local ADDON_NAME, ns = ...

if GetLocale() ~= "frFR" then return end

local L = ns.L

L["ADDON_PREFIX"] = "AutoTrack"

L["MSG_ENABLED"] = "activé."
L["MSG_DISABLED"] = "désactivé."
L["MSG_HELP"] = "commandes : /at on, /at off, /at test"
L["MSG_TRACKING"] = "pistage : %s"

L["OPT_PAUSE_SHIFT"] = "Pause tant que Maj est enfoncée"
L["OPT_PAUSE_SHIFT_TT"] = "AutoTrack ne change pas le pistage tant que Maj est enfoncée."
L["OPT_PAUSE_CTRL"] = "Pause tant que Ctrl est enfoncée"
L["OPT_PAUSE_CTRL_TT"] = "AutoTrack ne change pas le pistage tant que Ctrl est enfoncée."
L["OPT_PAUSE_ALT"] = "Pause tant que Alt est enfoncée"
L["OPT_PAUSE_ALT_TT"] = "AutoTrack ne change pas le pistage tant que Alt est enfoncée."
L["OPT_ANNOUNCE"] = "Message dans le chat à chaque changement"
L["OPT_ANNOUNCE_TT"] = "Affiche une ligne dans le chat chaque fois qu'AutoTrack change votre pistage."

L["NONE"] = "aucun"
L["TEST_START"] = "test démarré."
L["TEST_LOGIC_SUMMARY"] = "vérifications de la logique : %d réussies, %d en échec"
L["TEST_LOGIC_FAIL"] = "vérification de la logique en échec : %s (attendu %s, obtenu %s)"
L["TEST_LINE_SWITCH"] = "%s -> %s ... réussi"
L["TEST_LINE_UNCHANGED"] = "%s -> inchangé ... réussi"
L["TEST_LINE_UNAVAILABLE"] = "%s -> pistage non disponible"
L["TEST_LINE_FAIL"] = "%s ... ÉCHEC (%s)"
L["TEST_EXPECTED_GOT"] = "attendu %s, obtenu %s"
L["TEST_SUMMARY"] = "test terminé : %d réussis, %d non disponibles, %d en échec"
L["TEST_REFUSED_COMBAT"] = "le test ne peut pas être lancé en combat."
L["TEST_ALREADY_RUNNING"] = "un test est déjà en cours."
L["TEST_NOT_ELIGIBLE"] = "ce personnage n'est pas un chasseur ayant le talent Improved Tracking : rien à tester."
L["TEST_ABORTED_COMBAT"] = "test arrêté : vous êtes entré en combat."
L["TEST_ABORTED_MANUAL"] = "test arrêté : le pistage a été changé manuellement."
L["TEST_CASE_FRIENDLY"] = "cible amicale"
L["TEST_CASE_DEAD"] = "cible morte"

L["CREATURE_BEAST"] = "Bête"
L["CREATURE_DRAGONKIN"] = "Draconien"
L["CREATURE_DEMON"] = "Démon"
L["CREATURE_ELEMENTAL"] = "Élémentaire"
L["CREATURE_GIANT"] = "Géant"
L["CREATURE_UNDEAD"] = "Mort-vivant"
L["CREATURE_HUMANOID"] = "Humanoïde"
L["CREATURE_CRITTER"] = "Bestiole"
L["CREATURE_MECHANICAL"] = "Machine"
L["CREATURE_NOT_SPECIFIED"] = "Non spécifié"
L["CREATURE_TOTEM"] = "Totem"
L["CREATURE_NON_COMBAT_PET"] = "Familier pacifique"
L["CREATURE_GAS_CLOUD"] = "Nuage de gaz"
L["CREATURE_WILD_PET"] = "Mascotte sauvage"
