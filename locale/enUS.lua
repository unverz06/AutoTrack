local ADDON_NAME, ns = ...

-- enUS is the source of truth: every key is defined here, other locales override it.
local L = setmetatable({}, { __index = function(_, key) return key end })
ns.L = L

L["ADDON_PREFIX"] = "AutoTrack"
