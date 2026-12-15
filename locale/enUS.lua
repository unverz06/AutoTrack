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

L["NONE"] = "none"
L["TEST_START"] = "test started."
L["TEST_LOGIC_SUMMARY"] = "logic checks: %d OK, %d failed"
L["TEST_LOGIC_FAIL"] = "logic check failed: %s (expected %s, got %s)"
L["TEST_LINE_SWITCH"] = "%s -> %s ... OK"
L["TEST_LINE_UNCHANGED"] = "%s -> unchanged ... OK"
L["TEST_LINE_UNAVAILABLE"] = "%s -> tracking not available"
L["TEST_LINE_FAIL"] = "%s ... FAILED (%s)"
L["TEST_EXPECTED_GOT"] = "expected %s, got %s"
L["TEST_SUMMARY"] = "test finished: %d OK, %d unavailable, %d failed"
L["TEST_REFUSED_COMBAT"] = "the test cannot run in combat."
L["TEST_ALREADY_RUNNING"] = "a test is already running."
L["TEST_NOT_ELIGIBLE"] = "this character is not a hunter with the Improved Tracking talent: nothing to test."
L["TEST_ABORTED_COMBAT"] = "test stopped: you entered combat."
L["TEST_ABORTED_MANUAL"] = "test stopped: the tracking was changed manually."
L["TEST_CASE_FRIENDLY"] = "friendly target"
L["TEST_CASE_DEAD"] = "dead target"

L["CREATURE_BEAST"] = "Beast"
L["CREATURE_DRAGONKIN"] = "Dragonkin"
L["CREATURE_DEMON"] = "Demon"
L["CREATURE_ELEMENTAL"] = "Elemental"
L["CREATURE_GIANT"] = "Giant"
L["CREATURE_UNDEAD"] = "Undead"
L["CREATURE_HUMANOID"] = "Humanoid"
L["CREATURE_CRITTER"] = "Critter"
L["CREATURE_MECHANICAL"] = "Mechanical"
L["CREATURE_NOT_SPECIFIED"] = "Not specified"
L["CREATURE_TOTEM"] = "Totem"
L["CREATURE_NON_COMBAT_PET"] = "Non-combat Pet"
L["CREATURE_GAS_CLOUD"] = "Gas Cloud"
L["CREATURE_WILD_PET"] = "Wild Pet"
