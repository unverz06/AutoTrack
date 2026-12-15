local ADDON_NAME, ns = ...

ns.defaults = {
    enabled = true,
    pause = { shift = false, ctrl = false, alt = false },
    announce = false,
}

-- Runtime state, never saved.
ns.state = {
    inCombat = false,
    preCombatSpellID = nil,
    restoreCancelled = false,
    lastAppliedSpellID = nil,
    testRunning = false,
}

local function MergeDefaults(db, defaults)
    for key, default in pairs(defaults) do
        if type(default) == "table" then
            if type(db[key]) ~= "table" then
                db[key] = {}
            end
            MergeDefaults(db[key], default)
        elseif type(db[key]) ~= type(default) then
            db[key] = default
        end
    end
end

function ns.Print(message)
    print(("|cff33ff99%s|r: %s"):format(ns.L["ADDON_PREFIX"], message))
end

-- True while one of the pause keys chosen in the options is held.
function ns.IsPaused()
    local pause = ns.db and ns.db.pause
    if not pause then return false end
    return (pause.shift and IsShiftKeyDown())
        or (pause.ctrl and IsControlKeyDown())
        or (pause.alt and IsAltKeyDown())
        or false
end

-- Event dispatcher: several modules can listen to the same event.
local frame = CreateFrame("Frame")
local listeners = {}

function ns.On(event, callback)
    if not listeners[event] then
        listeners[event] = {}
        frame:RegisterEvent(event)
    end
    table.insert(listeners[event], callback)
end

frame:SetScript("OnEvent", function(_, event, ...)
    local list = listeners[event]
    if not list then return end
    for i = 1, #list do
        list[i](...)
    end
end)

ns.On("ADDON_LOADED", function(loadedName)
    if loadedName ~= ADDON_NAME then return end
    AutoTrackDB = type(AutoTrackDB) == "table" and AutoTrackDB or {}
    MergeDefaults(AutoTrackDB, ns.defaults)
    ns.db = AutoTrackDB
end)

ns.On("PLAYER_ENTERING_WORLD", function()
    ns.state.inCombat = UnitAffectingCombat("player") and true or false
end)

ns.On("PLAYER_REGEN_DISABLED", function()
    ns.state.inCombat = true
end)

ns.On("PLAYER_REGEN_ENABLED", function()
    ns.state.inCombat = false
end)
