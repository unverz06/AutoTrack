local ADDON_NAME, ns = ...

local Controller = {}
ns.Controller = Controller

local function BuildContext()
    local snapshot = ns.Tracking.GetSnapshot()
    return {
        enabled = ns.db.enabled,
        paused = ns.IsPaused(),
        eligible = ns.Eligibility.IsEligible(),
        inCombat = ns.state.inCombat,
        target = ns.Target.Build(),
        active = snapshot.active,
        available = snapshot.available,
    }
end

-- At most one chat line per tracking change, only when the option is on.
local function Apply(spellID)
    if ns.Tracking.Apply(spellID) and ns.db.announce then
        local name = ns.Tracking.GetName(spellID) or tostring(spellID)
        ns.Print(ns.L["MSG_TRACKING"]:format(name))
    end
end

-- Looks at the current target and switches the tracking when the decision says so.
function Controller.Evaluate()
    if not ns.db or ns.state.testRunning then return end

    local result = ns.Logic.Decide(BuildContext())
    if result.kind == "switch" then
        Apply(result.spellID)
    end
end

ns.On("PLAYER_TARGET_CHANGED", Controller.Evaluate)

-- The tracking that was active at the start of a combat is remembered before the addon
-- changes anything, then the target that is already selected is evaluated.
ns.On("PLAYER_REGEN_DISABLED", function()
    if not ns.db or ns.state.testRunning then return end
    ns.Tracking.SnapshotPreCombat()
    Controller.Evaluate()
end)

ns.On("PLAYER_REGEN_ENABLED", function()
    if not ns.db or ns.state.testRunning then return end

    local snapshot = ns.Tracking.GetSnapshot()
    local result = ns.Logic.DecideRestore({
        enabled = ns.db.enabled,
        preCombatSpellID = ns.state.preCombatSpellID,
        restoreCancelled = ns.state.restoreCancelled,
        activeSpellID = snapshot.active.hunterSpellID or snapshot.active.gatheringSpellID,
        available = snapshot.available,
    })
    if result.kind == "switch" then
        Apply(result.spellID)
    end
    ns.Tracking.ClearSnapshot()
end)

-- The tracking list is only readable once the spellbook is loaded, so the target that is
-- already selected after a login or a reload is evaluated when the list has been rebuilt.
ns.Tracking.OnRefreshed = Controller.Evaluate
