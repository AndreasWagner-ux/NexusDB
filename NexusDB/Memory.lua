-- NexusDB [Forever] - the shared memory: what you saw in the game, for all characters and all addons.
-- License: GPL-3.0-or-later

local ADDON, ns = ...
local DB = ns.DB

-- NexusDB_AW_Saved = {
--   trainers = { [npcId] = { name, side, map, x, y, time, build, class, top,
--                teach = { [spell] = true }, shown = { [profession] = true } } },
--   spells   = { [spell] = { skill, level, cost, build } },   class spells and recipes
--   colors   = { [spell] = { yLo, yHi, gLo, gHi, grLo, grHi } }  where yellow, green, grey start: at least / at most
--   vendors  = { [npcId] = { name, side, map, x, y, time, build, repair, items = { [item] = true }, prices = { [item] = { price, stack } } } },
--   prices   = { [item] = price of one piece at a vendor },
--   stations = { [kind] = { { continent, world x, world y, time }, ... } },   kind = "anvil", "forge", "fire"
--   taken    = { [addon] = true } }                           whose older visits are already in here
local PARTS = { "trainers", "spells", "colors", "vendors", "prices", "stations", "taken" }
local M = {} -- until the saved data is there
for _, k in ipairs(PARTS) do M[k] = {} end
ns.Memory = function() return M end

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent", function(_, _, name)
    if name ~= ADDON then return end
    ev:UnregisterEvent("ADDON_LOADED")
    NexusDB_AW_Saved = NexusDB_AW_Saved or {}
    M = NexusDB_AW_Saved
    M.test = nil -- left over from the loading test
    for _, k in ipairs(PARTS) do M[k] = M[k] or {} end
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
    ns.Changed("trainer")
end

-- your visits: { [npcId] = { name, side, map, x, y, time, teach = { [spell] = true }, shown = { [profession key] = true } } }; only read
function DB.TrainerVisits() return M.trainers end

-- v = { npc, name, side, map, x, y, time, build, repair = true / false, items = { [item] = true },
--       prices = { [item] = { price, stack } }, discount = true (the prices are lower because of your reputation) }
local function KeepVendor(v)
    local old = M.vendors[v.npc]
    if old and (old.time or 0) > (v.time or 0) then return end
    local t = { name = v.name, side = v.side, map = v.map, x = v.x, y = v.y, time = v.time or time(),
        build = v.build or ns.ClientBuild(), repair = v.repair, items = {}, prices = {} }
    for id in pairs(v.items or {}) do
        t.items[id] = true
        local p = v.prices and v.prices[id]
        -- a price with a discount only counts while no other is known
        if v.discount then p = old and old.prices and old.prices[id] or p end
        t.prices[id] = p
        if p and not (v.discount and M.prices[id]) then M.prices[id] = p[1] / math.max(1, p[2] or 1) end
    end
    M.vendors[v.npc] = t
end
function DB.SeeVendor(v)
    KeepVendor(v)
    ns.Changed("vendor")
end
function DB.VendorVisits() return M.vendors end -- only read
function DB.VendorPrices() return M.prices end -- { [item] = price of one piece }, only read

-- an anvil, a forge or a cooking fire was used here (world position); one per 25 yards
local function KeepStation(kind, c, x, y, when)
    local list = M.stations[kind] or {}
    M.stations[kind] = list
    for _, p in ipairs(list) do
        if p[1] == c and (p[2] - x) ^ 2 + (p[3] - y) ^ 2 < 25 * 25 then return end
    end
    list[#list + 1] = { c, math.floor(x * 10 + 0.5) / 10, math.floor(y * 10 + 0.5) / 10, when or time() }
    return true
end
function DB.SeeStation(kind, c, x, y)
    if KeepStation(kind, c, x, y) then ns.Changed("station") end
end
function DB.StationVisits(kind) return M.stations[kind] or {} end

-- The colours of recipes at your skill: list = { [spell] = 0 orange, 1 yellow, 2 green, 3 grey }.
-- Each sighting narrows where the colour changes: orange at skill 40 means yellow starts above 40.
local STEPS = { y = 1, g = 2, gr = 3 }
function DB.SeeColors(rank, list)
    local new = false
    for id, step in pairs(list) do
        local c = M.colors[id] or {}
        M.colors[id] = c
        for t, at in pairs(STEPS) do
            local lo, hi = t .. "Lo", t .. "Hi"
            local oldLo, oldHi = c[lo], c[hi]
            if step < at then c[lo] = math.max(oldLo or 0, rank + 1) else c[hi] = math.min(oldHi or rank, rank) end
            -- against an older sighting (the game changed the recipe): start again from this one
            if c[lo] and c[hi] and c[lo] > c[hi] then if step < at then c[lo], c[hi] = rank + 1, nil else c[lo], c[hi] = nil, rank end end
            if c[lo] ~= oldLo or c[hi] ~= oldHi then new = true end
        end
    end
    if new then ns.Changed("color") end
end

-- What an addon kept before NexusDB, once per addon. more = { vendors = { v, ... }, prices = { [item] = price },
-- stations = { [kind] = { { c, x, y, time }, ... } }, colors = { [spell] = c }, skills = { [spell] = skill } }
function DB.TakeOver(addon, visits, more)
    if M.taken[addon] then return false end
    for _, v in ipairs(visits) do
        v.build = v.build or 1 -- an unknown, older game version
        Keep(v)
    end
    more = more or {}
    for id, skill in pairs(more.skills or {}) do
        if not (M.spells[id] and M.spells[id].skill) then
            M.spells[id] = M.spells[id] or { build = 1 }
            M.spells[id].skill = skill
        end
    end
    for _, v in ipairs(more.vendors or {}) do
        v.build, v.time = v.build or 1, v.time or 1 -- unknown: every new visit is newer
        KeepVendor(v)
    end
    for id, p in pairs(more.prices or {}) do M.prices[id] = M.prices[id] or p end
    for kind, list in pairs(more.stations or {}) do
        for _, p in ipairs(list) do KeepStation(kind, p[1], p[2], p[3], p[4]) end
    end
    for id, c in pairs(more.colors or {}) do
        if not M.colors[id] then
            M.colors[id] = {}
            for k, v in pairs(c) do M.colors[id][k] = v end
        end
    end
    M.taken[addon] = true
    ns.Changed("trainer")
    return true
end

-- What you saw of this spell. Seen in the game wins, unless the data is newer and was
-- itself seen in Forever (sure).
function ns.Seen(id, dataBuild, sure)
    local s = M.spells[id]
    if s and not (sure and (s.build or 0) < (dataBuild or 0)) then return s end
end
