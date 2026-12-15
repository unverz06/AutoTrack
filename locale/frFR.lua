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
