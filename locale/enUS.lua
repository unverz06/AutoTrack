local ADDON_NAME, ns = ...

-- enUS is the source of truth: every key is defined here, other locales override it.
local L = setmetatable({}, { __index = function(_, key) return key end })
ns.L = L

L["ADDON_PREFIX"] = "AutoTrack"

L["MSG_ENABLED"] = "enabled."
L["MSG_DISABLED"] = "disabled."
L["MSG_HELP"] = "commands: /at on, /at off, /at test"
L["MSG_TRACKING"] = "tracking: %s"

L["OPT_PAUSE_SHIFT"] = "Pause while Shift is held"
L["OPT_PAUSE_SHIFT_TT"] = "AutoTrack does not change the tracking while Shift is held."
L["OPT_PAUSE_CTRL"] = "Pause while Ctrl is held"
L["OPT_PAUSE_CTRL_TT"] = "AutoTrack does not change the tracking while Ctrl is held."
L["OPT_PAUSE_ALT"] = "Pause while Alt is held"
L["OPT_PAUSE_ALT_TT"] = "AutoTrack does not change the tracking while Alt is held."
L["OPT_ANNOUNCE"] = "Chat message on tracking change"
L["OPT_ANNOUNCE_TT"] = "Prints one line in the chat each time AutoTrack changes your tracking."
