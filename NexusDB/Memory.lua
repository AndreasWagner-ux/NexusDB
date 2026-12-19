-- NexusDB [Forever] - the shared memory: what you saw at trainers, for all characters and all addons.
-- License: GPL-3.0-or-later

local ADDON, ns = ...
local DB = ns.DB

-- NexusDB_AW_Saved = {
--   trainers = { [npcId] = { name, side, map, x, y, time, build, class, top,
--                teach = { [spell] = true }, shown = { [profession] = true } } },
--   spells   = { [spell] = { skill, level, cost, build } },   class spells and recipes
--   taken    = { [addon] = true } }                           whose older visits are already in here
local M = { trainers = {}, spells = {} } -- until the saved data is there
ns.Memory = function() return M end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent", function(_, _, name)
    if name ~= ADDON then return end
    ev:UnregisterEvent("ADDON_LOADED")
    NexusDB_AW_Saved = NexusDB_AW_Saved or {}
    M = NexusDB_AW_Saved
    M.test = nil -- left over from the loading test
    M.trainers, M.spells, M.taken = M.trainers or {}, M.spells or {}, M.taken or {}
end)

-- v = { npc, name, side, map, x, y, time, build, class = "PRIEST" (class trainer), top = highest level taught,
--       shown = { [profession key] = true } (profession trainer), teach = { [spell] = true },
--       spells = { [spell] = { skill, level, cost } } (cost only without a reputation discount) }
local function Keep(v)
    local build = v.build or ns.ClientBuild()
    if v.npc then
        local t = M.trainers[v.npc] or {}
        if not t.time or (v.time or 0) >= t.time then
            t.name, t.side, t.class = v.name or t.name, v.side or t.side, v.class or t.class
            if v.map and v.x and v.y then t.map, t.x, t.y = v.map, v.x, v.y end
            t.time, t.build = v.time or time(), build
        end
        if v.top then t.top = math.max(v.top, t.top or 0) end
        for _, k in ipairs({ "teach", "shown" }) do
            if v[k] then
                t[k] = t[k] or {}
                for id in pairs(v[k]) do t[k][id] = true end
            end
        end
        M.trainers[v.npc] = t
    end
    for id, s in pairs(v.spells or {}) do
        local o = M.spells[id] or {}
        if build >= (o.build or 0) then
            o.skill, o.level, o.cost, o.build = s.skill or o.skill, s.level or o.level, s.cost or o.cost, build
            M.spells[id] = o
        end
    end
end

-- a visit, seen just now
function DB.SeeTrainer(v)
    Keep(v)
    ns.Changed()
end

-- visits an addon kept before NexusDB, once per addon
function DB.TakeOver(addon, visits)
    if M.taken and M.taken[addon] then return false end
    for _, v in ipairs(visits) do
        v.build = v.build or 1 -- an unknown, older game version
        Keep(v)
    end
    if M.taken then M.taken[addon] = true end
    ns.Changed()
    return true
end

-- What you saw of this spell. Seen in the game wins, unless the data is newer and was
-- itself seen in Forever (sure).
function ns.Seen(id, dataBuild, sure)
    local s = M.spells[id]
    if s and not (sure and (s.build or 0) < (dataBuild or 0)) then return s end
end
