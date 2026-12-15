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

-- Looks at the current target and switches the tracking when the decision says so.
function Controller.Evaluate()
    if not ns.db or ns.state.testRunning then return end

    local result = ns.Logic.Decide(BuildContext())
    if result.kind == "switch" then
        ns.Tracking.Apply(result.spellID)
    end
end

ns.On("PLAYER_TARGET_CHANGED", Controller.Evaluate)

-- The tracking list is only readable once the spellbook is loaded, so the target that is
-- already selected after a login or a reload is evaluated when the list has been rebuilt.
ns.Tracking.OnRefreshed = Controller.Evaluate
