local ADDON_NAME, ns = ...
local L = ns.L

-- One entry per option: adding an option is one more line here.
local function Registry()
    local defaults = ns.defaults
    return {
        { variable = "AUTOTRACK_PAUSE_SHIFT", table = ns.db.pause, key = "shift", default = defaults.pause.shift,
          label = L["OPT_PAUSE_SHIFT"], tooltip = L["OPT_PAUSE_SHIFT_TT"] },
        { variable = "AUTOTRACK_PAUSE_CTRL", table = ns.db.pause, key = "ctrl", default = defaults.pause.ctrl,
          label = L["OPT_PAUSE_CTRL"], tooltip = L["OPT_PAUSE_CTRL_TT"] },
        { variable = "AUTOTRACK_PAUSE_ALT", table = ns.db.pause, key = "alt", default = defaults.pause.alt,
          label = L["OPT_PAUSE_ALT"], tooltip = L["OPT_PAUSE_ALT_TT"] },
        { variable = "AUTOTRACK_ANNOUNCE", table = ns.db, key = "announce", default = defaults.announce,
          label = L["OPT_ANNOUNCE"], tooltip = L["OPT_ANNOUNCE_TT"] },
    }
end

local function Build()
    if not (Settings and Settings.RegisterVerticalLayoutCategory and Settings.RegisterAddOnSetting
        and Settings.CreateCheckbox and Settings.RegisterAddOnCategory and Settings.VarType) then
        return
    end

    local category = Settings.RegisterVerticalLayoutCategory(L["ADDON_PREFIX"])
    for _, entry in ipairs(Registry()) do
        local setting = Settings.RegisterAddOnSetting(category, entry.variable, entry.key, entry.table,
            Settings.VarType.Boolean, entry.label, entry.default)
        Settings.CreateCheckbox(category, setting, entry.tooltip)
    end
    Settings.RegisterAddOnCategory(category)
end

ns.On("ADDON_LOADED", function(loadedName)
    if loadedName == ADDON_NAME and ns.db then
        Build()
    end
end)
