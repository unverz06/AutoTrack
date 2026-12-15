local ADDON_NAME, ns = ...

-- Pure decision functions: no WoW API is called here, only ns.data tables.
local Logic = {}
ns.Logic = Logic

local function None(reason)
    return { kind = "none", reason = reason }
end

-- ctx = { enabled, paused, eligible, inCombat, target, active, available }
-- (see specs/001-auto-hunter-tracking/contracts/decision-engine.md)
function Logic.Decide(ctx)
    if not ctx.enabled then return None("disabled") end
    if ctx.paused then return None("paused") end
    if not ctx.eligible then return None("ineligible") end

    local target = ctx.target
    if not target or not target.exists then return None("no-target") end
    if target.dead then return None("dead") end
    if target.hostile ~= true then return None("not-hostile") end
    if target.creatureTypeID == nil then return None("unknown-type") end

    local wanted = ns.data.CreatureTracking[target.creatureTypeID]
    if not wanted then return None("no-useful-tracking") end
    if not (ctx.available and ctx.available[wanted]) then return None("unavailable") end

    local active = ctx.active or {}
    if active.hunterSpellID == wanted then return None("already-active") end

    return { kind = "switch", spellID = wanted, reason = "switch" }
end
