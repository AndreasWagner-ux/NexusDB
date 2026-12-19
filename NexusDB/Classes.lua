-- NexusDB [Forever] - classes: spells, ranks, the quests that lead to spells, and the class trainers.
-- License: GPL-3.0-or-later

local ADDON, ns = ...
local DB = ns.DB
local DE = GetLocale() == "deDE"

-- { { id, level, cost, req = { needed spells }, talent, skills = { { skill line, rank } }, race, faction, pet, portal }, ... }
function DB.ClassSpells(class)
    local out = {}
    for i, e in ipairs((ns.Part("Classes").spells or {})[class] or {}) do
        local s = ns.Seen(e[2])
        out[i] = {
            id = e[2], level = s and s.level or e[1], cost = s and s.cost or e[3], req = e.r, talent = e.t, skills = e.s,
            race = e.race, faction = e.f, pet = e.pet, portal = e.portal,
        }
    end
    return out
end

-- { { id, level = of the first quest, races = { ... }, areas = { ... }, quests = { ... } }, ... }
function DB.QuestSpells(class)
    local out = {}
    for i, e in ipairs((ns.Part("Classes").questSpells or {})[class] or {}) do
        out[i] = { id = e[2], level = e[1], races = e[3], areas = e.areas, quests = e.q }
    end
    return out
end

-- one quest that leads to a class spell, see NexusDB_Classes/Quests.lua
function DB.Quest(id) return (ns.Part("Classes").quests or {})[id] end

-- groups of spells where a higher known one means that the lower ones are done: { { lowest, ..., highest }, ... }
function DB.ReplacedSpells(class) return (ns.Part("Classes").replaced or {})[class] or {} end

-- All ranks of spells whose ranks do not share one name in every language (German Smite: rank 1
-- "Heilige Pein", from rank 2 on "Göttliche Pein").
local SAME = { { 585, 591, 598, 984, 1004, 6060, 10933, 10934 } }
function DB.SameSpell(id)
    for _, g in ipairs(SAME) do
        for _, s in ipairs(g) do if s == id then return g end end
    end
end

-- trainers of your side: { { npc, map, x, y, name, top = highest level taught (nil = no limit) }, ... }
-- kind = a class, "PET", "DEMON", "PORTAL" or "WEAPON"
function DB.ClassTrainers(kind)
    local side, out, have = ns.Side(), {}, {}
    local met = ns.Memory().trainers
    for _, t in ipairs((ns.Part("Classes").trainers or {})[kind] or {}) do
        have[t[1]] = true
        if t[5] == side or t[5] == "B" then
            local m = met[t[1]]
            out[#out + 1] = { npc = t[1], map = t[2], x = t[3], y = t[4], top = t[6], name = m and m.name or (DE and t[8]) or t[7] }
        end
    end
    -- trainers you met that the data does not have
    for npc, m in pairs(met) do
        if not have[npc] and m.class == kind and m.side == side and m.map and m.x then
            out[#out + 1] = { npc = npc, map = m.map, x = m.x, y = m.y, top = m.top or 0, name = m.name }
        end
    end
    return out
end
