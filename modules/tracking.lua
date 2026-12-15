local ADDON_NAME, ns = ...

local Tracking = {}
ns.Tracking = Tracking

-- Set by the controller: called after the tracking list was rebuilt by a game event.
Tracking.OnRefreshed = nil

local applying = false

-- Reads every tracking entry that comes from a spell (hunter tracking, Find Minerals...).
-- Minimap filters that are not spells have no spellID and are ignored.
local function Scan()
    local scan = { indexBySpell = {}, available = {}, activeBySpell = {}, nameBySpell = {}, hunterSpellID = nil, gatheringSpellID = nil }
    if not (C_Minimap and C_Minimap.GetNumTrackingTypes and C_Minimap.GetTrackingInfo) then
        return scan
    end
    for index = 1, C_Minimap.GetNumTrackingTypes() do
        local info = C_Minimap.GetTrackingInfo(index)
        local spellID = info and info.spellID
        if spellID then
            scan.indexBySpell[spellID] = index
            scan.available[spellID] = true
            scan.nameBySpell[spellID] = info.name
            if info.active then
                scan.activeBySpell[spellID] = true
                if ns.data.HunterTrackingSet[spellID] then
                    scan.hunterSpellID = scan.hunterSpellID or spellID
                else
                    scan.gatheringSpellID = scan.gatheringSpellID or spellID
                end
            end
        end
    end
    return scan
end

-- { active = { hunterSpellID, gatheringSpellID }, available = { [spellID] = true } }
function Tracking.GetSnapshot()
    local scan = Scan()
    return {
        active = { hunterSpellID = scan.hunterSpellID, gatheringSpellID = scan.gatheringSpellID },
        available = scan.available,
    }
end

-- spellID of the active spell tracking (hunter or gathering), nil when there is none.
function Tracking.GetActiveSpellID()
    local scan = Scan()
    return scan.hunterSpellID or scan.gatheringSpellID
end

function Tracking.GetName(spellID)
    return Scan().nameBySpell[spellID]
end

-- Turns the wanted spell tracking on and any other spell tracking off.
function Tracking.Apply(spellID)
    if not (C_Minimap and C_Minimap.SetTracking) then return false end
    local scan = Scan()
    local index = scan.indexBySpell[spellID]
    if not index then return false end

    applying = true
    ns.state.lastAppliedSpellID = spellID
    local ok = pcall(C_Minimap.SetTracking, index, true)
    if ok then
        for otherID in pairs(scan.activeBySpell) do
            if otherID ~= spellID then
                pcall(C_Minimap.SetTracking, scan.indexBySpell[otherID], false)
            end
        end
    end
    applying = false
    return ok
end

-- Turns every spell tracking off.
function Tracking.Clear()
    if not (C_Minimap and C_Minimap.SetTracking) then return false end
    local scan = Scan()
    applying = true
    for spellID in pairs(scan.activeBySpell) do
        pcall(C_Minimap.SetTracking, scan.indexBySpell[spellID], false)
    end
    ns.state.lastAppliedSpellID = nil
    applying = false
    return true
end

-- Remembers the tracking that was active when the combat started.
function Tracking.SnapshotPreCombat()
    local spellID = Tracking.GetActiveSpellID()
    ns.state.preCombatSpellID = spellID
    ns.state.restoreCancelled = false
    ns.state.lastAppliedSpellID = spellID
end

function Tracking.ClearSnapshot()
    ns.state.preCombatSpellID = nil
    ns.state.restoreCancelled = false
end

-- A change of the tracking that the addon did not make, during a combat, is a manual choice
-- of the player: the end-of-combat restoration is cancelled.
ns.On("MINIMAP_UPDATE_TRACKING", function()
    if applying or not ns.state.inCombat or ns.state.testRunning then return end
    if Tracking.GetActiveSpellID() ~= ns.state.lastAppliedSpellID then
        ns.state.restoreCancelled = true
    end
end)

local function Refresh()
    if Tracking.OnRefreshed then
        Tracking.OnRefreshed()
    end
end

ns.On("PLAYER_ENTERING_WORLD", Refresh)
ns.On("SPELLS_CHANGED", Refresh)
