local ADDON_NAME, ns = ...
local L = ns.L

local commands = {
    on = function()
        ns.db.enabled = true
        ns.Print(L["MSG_ENABLED"])
        ns.Controller.Evaluate()
    end,
    off = function()
        ns.db.enabled = false
        ns.Print(L["MSG_DISABLED"])
    end,
    test = function()
        ns.SelfTest.Run()
    end,
}

SLASH_AUTOTRACK1 = "/at"
SlashCmdList["AUTOTRACK"] = function(message)
    local command = (message or ""):match("^%s*(.-)%s*$"):lower()
    local handler = commands[command]
    if handler and ns.db then
        handler()
    else
        ns.Print(L["MSG_HELP"])
    end
end
