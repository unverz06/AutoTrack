local ADDON_NAME, ns = ...
local L = ns.L

-- /at test: simulates every creature type, first on the decision logic only, then for real
-- by switching the tracking. It does not depend on the enabled state or the pause keys.
local SelfTest = {}
ns.SelfTest = SelfTest

local POLL_STEP = 0.1
-- Longest wait for the game to apply one change before the case is reported as failed.
local POLL_MAX = 3
-- Pause between two cases, so each change can be seen and the game has time to apply it.
local CASE_DELAY = 3

local counts

-- A Lua error must never leave the test marked as running.
local function Guard(fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            ns.state.testRunning = false
            error(err, 0)
        end
    end
end

local function After(seconds, fn)
    C_Timer.After(seconds, Guard(fn))
end

local function Count(kind)
    counts[kind] = counts[kind] + 1
end

local function Describe(result)
    return ("%s/%s/%s"):format(tostring(result.kind), tostring(result.reason), tostring(result.spellID))
end

local function Matches(result, expect)
    return result.kind == expect.kind
        and (expect.reason == nil or result.reason == expect.reason)
        and (expect.spellID == nil or result.spellID == expect.spellID)
end

local function ApplyOverrides(ctx, overrides)
    for key, value in pairs(overrides) do
        if key == "availableExcept" then
            ctx.available[value] = nil
        elseif value == false then
            ctx[key] = nil
        else
            ctx[key] = value
        end
    end
    return ctx
end

local function AllHunterTrackings()
    local available = {}
    for _, spellID in pairs({ 1494, 19879, 19878, 19880, 19882, 19884, 19883 }) do
        available[spellID] = true
    end
    return available
end

local function RunLogicPhase()
    local ok, failed = 0, 0

    local function Run(case, fn, base)
        local result = fn(ApplyOverrides(base, case.ctx))
        if Matches(result, case.expect) then
            ok = ok + 1
        else
            failed = failed + 1
            ns.Print(L["TEST_LOGIC_FAIL"]:format(case.name, Describe(case.expect), Describe(result)))
        end
    end

    for _, case in ipairs(ns.data.TestCases.decide) do
        Run(case, ns.Logic.Decide, {
            enabled = true, paused = false, eligible = true, inCombat = false,
            target = { exists = true, dead = false, hostile = true, creatureTypeID = 1 },
            active = {}, available = AllHunterTrackings(),
        })
    end
    for _, case in ipairs(ns.data.TestCases.restore) do
        local available = AllHunterTrackings()
        available[2580] = true
        Run(case, ns.Logic.DecideRestore, {
            enabled = true, preCombatSpellID = 2580, restoreCancelled = false,
            activeSpellID = 1494, available = available,
        })
    end

    ns.Print(L["TEST_LOGIC_SUMMARY"]:format(ok, failed))
    counts.ok = counts.ok + ok
    counts.failed = counts.failed + failed
end

-- One real case per creature type, then the extra targets (friendly, dead).
local function BuildRealCases()
    local cases = {}
    for _, creature in ipairs(ns.data.CreatureTypes) do
        table.insert(cases, {
            label = L[creature.key],
            target = { exists = true, dead = false, hostile = true, creatureTypeID = creature.id },
        })
    end
    for _, extra in ipairs(ns.data.TestCases.realTargets) do
        table.insert(cases, { label = L[extra.key], target = extra.target, expectedReason = extra.reason })
    end
    return cases
end

local function WaitFor(condition, done)
    local waited = 0
    local function Step()
        if condition() then
            done(true)
        elseif waited >= POLL_MAX then
            done(false)
        else
            waited = waited + POLL_STEP
            After(POLL_STEP, Step)
        end
    end
    Step()
end

local function NameOf(spellID)
    return spellID and (ns.Tracking.GetName(spellID) or tostring(spellID)) or L["NONE"]
end

-- Name and spell ID, for failure lines where the exact tracking matters.
local function DetailOf(spellID)
    return spellID and ("%s [%d]"):format(NameOf(spellID), spellID) or L["NONE"]
end

local function RunRealPhase()
    local original = ns.Tracking.GetActiveSpellID()
    local expectedActive = original
    local cases = BuildRealCases()
    local index = 0

    local function Finish(abortKey)
        ns.state.testRunning = false
        if abortKey then
            ns.Print(L[abortKey])
            return
        end
        if ns.Tracking.GetActiveSpellID() ~= original then
            if original then
                ns.Tracking.Apply(original)
            else
                ns.Tracking.Clear()
            end
        end
        ns.Print(L["TEST_SUMMARY"]:format(counts.ok, counts.unavailable, counts.failed))
    end

    local Step

    local function Next()
        After(CASE_DELAY, Step)
    end

    local function Fail(label, expected, got)
        Count("failed")
        ns.Print(L["TEST_LINE_FAIL"]:format(label, L["TEST_EXPECTED_GOT"]:format(expected, got)))
        expectedActive = ns.Tracking.GetActiveSpellID()
    end

    Step = function()
        index = index + 1
        if index > #cases then return Finish() end
        if ns.state.inCombat then return Finish("TEST_ABORTED_COMBAT") end
        if ns.Tracking.GetActiveSpellID() ~= expectedActive then return Finish("TEST_ABORTED_MANUAL") end

        local case = cases[index]
        local snapshot = ns.Tracking.GetSnapshot()
        local ctx = {
            enabled = true, paused = false, eligible = true, inCombat = false,
            target = case.target,
            active = { hunterSpellID = snapshot.active.hunterSpellID },
            available = snapshot.available,
        }
        local result = ns.Logic.Decide(ctx)

        if result.kind == "switch" then
            local applied = ns.Tracking.Apply(result.spellID)
            WaitFor(function() return ns.Tracking.GetActiveSpellID() == result.spellID end, function(reached)
                if reached then
                    Count("ok")
                    expectedActive = result.spellID
                    ns.Print(L["TEST_LINE_SWITCH"]:format(case.label, NameOf(result.spellID)))
                else
                    Fail(case.label, DetailOf(result.spellID),
                        DetailOf(ns.Tracking.GetActiveSpellID()) .. (applied and "" or ", SetTracking refused"))
                end
                Next()
            end)
        elseif result.reason == "unavailable" then
            Count("unavailable")
            ns.Print(L["TEST_LINE_UNAVAILABLE"]:format(case.label))
            Next()
        elseif result.reason == "already-active" then
            Count("ok")
            ns.Print(L["TEST_LINE_SWITCH"]:format(case.label, NameOf(ns.data.CreatureTracking[case.target.creatureTypeID])))
            Next()
        else
            local expectedReason = case.expectedReason or "no-useful-tracking"
            if result.reason ~= expectedReason then
                Fail(case.label, expectedReason, tostring(result.reason))
                Next()
            else
                -- Nothing was asked of the game: the tracking must still be the same afterwards.
                After(POLL_STEP, function()
                    if ns.Tracking.GetActiveSpellID() == expectedActive then
                        Count("ok")
                        ns.Print(L["TEST_LINE_UNCHANGED"]:format(case.label))
                    else
                        Fail(case.label, NameOf(expectedActive), NameOf(ns.Tracking.GetActiveSpellID()))
                    end
                    Next()
                end)
            end
        end
    end

    Step()
end

function SelfTest.Run()
    if ns.state.testRunning then
        return ns.Print(L["TEST_ALREADY_RUNNING"])
    end
    if ns.state.inCombat then
        return ns.Print(L["TEST_REFUSED_COMBAT"])
    end
    if not ns.Eligibility.IsEligible() then
        return ns.Print(L["TEST_NOT_ELIGIBLE"])
    end

    counts = { ok = 0, unavailable = 0, failed = 0 }
    ns.state.testRunning = true
    ns.Print(L["TEST_START"])

    Guard(function()
        RunLogicPhase()
        RunRealPhase()
    end)()
end
