-- NexusDB [Forever] - professions: recipes, ranks and the trainers who teach them.
-- License: GPL-3.0-or-later

local ADDON, ns = ...
local DB = ns.DB
local DE = GetLocale() == "deDE"

local byKey, bySpell
local function Data()
    local P = ns.Part("Professions")
    if not byKey and P.professions then
        byKey, bySpell = {}, {}
        for _, p in ipairs(P.professions) do
            byKey[p.key] = p
            for id, r in pairs(p.recipes) do bySpell[id] = { r[26], r[27], p.key } end
            for _, r in ipairs(p.ranks) do bySpell[r[1]] = { r[6], r[7], p.key, true } end
        end
        ns.ApplySeen()
    end
    return P
end

-- What you saw goes into the recipes: the skill a trainer asked for, and where the colours change.
-- Orange starts at the learn skill, and no colour starts before the one ahead of it.
function ns.ApplySeen()
    if not byKey then return end -- nobody asked for the recipes yet
    local M, build = ns.Memory(), ns.DataBuild("Professions")
    local function Recipe(id)
        local e = bySpell[id]
        return e and not e[4] and byKey[e[3]].recipes[id]
    end
    local function Order(r)
        for i = 6, 8 do if r[i] and r[i - 1] and r[i] < r[i - 1] then r[i] = r[i - 1] end end
    end
    for id in pairs(M.spells) do
        local r = Recipe(id)
        local s = r and ns.Seen(id, build, r[29])
        if s and s.skill and s.skill > 0 then
            r[9] = s.skill
            if not r[5] or r[5] > s.skill then r[5] = s.skill end
            Order(r)
        end
    end
    for id, c in pairs(M.colors) do
        local r = Recipe(id)
        if r and r[6] and r[7] and r[8] then
            for i, t in pairs({ [6] = "y", [7] = "g", [8] = "gr" }) do
                if c[t .. "Lo"] and r[i] < c[t .. "Lo"] then r[i] = c[t .. "Lo"] end
                if c[t .. "Hi"] and r[i] > c[t .. "Hi"] then r[i] = c[t .. "Hi"] end
            end
            Order(r)
        end
    end
end

-- { { key, line = skill line, name = English, de = German, second, gather }, ... }
function DB.Professions()
    local out = {}
    for i, p in ipairs(Data().professions or {}) do
        out[i] = { key = p.key, line = p.line, name = p.name, de = p.de, second = p.second, gather = p.gather }
    end
    return out
end

-- { { id, skill, cost, max = new highest skill, level, name = English ("Journeyman") }, ... }
function DB.ProfessionRanks(key)
    Data()
    local out = {}
    for i, r in ipairs(byKey and byKey[key] and byKey[key].ranks or {}) do
        local s = ns.Seen(r[1])
        out[i] = { id = r[1], skill = r[2], cost = s and s.cost or r[3], max = r[4], level = s and s.level or r[5], name = r[8] }
    end
    return out
end

-- every recipe that trainers teach: { { id, skill, cost, level, item, est = skill only estimated }, ... }
function DB.TrainerRecipes(key)
    Data()
    local build, out = ns.DataBuild("Professions"), {}
    for id, r in pairs(byKey and byKey[key] and byKey[key].recipes or {}) do
        if r[25] then
            local s = ns.Seen(id, build, r[29])
            out[#out + 1] = {
                id = id, skill = s and s.skill or r[9], cost = s and s.cost or r[25], level = s and s.level,
                item = r[2] and r[2] > 0 and r[2] or nil, est = r[28] and not (s and s.skill) or nil,
            }
        end
    end
    table.sort(out, function(a, b) if a.skill ~= b.skill then return a.skill < b.skill end return a.id < b.id end)
    return out
end

-- who teaches a recipe or a rank on your side: { { npc, sure }, ... }
function DB.Teachers(id)
    local P = Data()
    local e = bySpell and bySpell[id]
    if not e then return {} end
    local side, out, have = ns.Side(), {}, {}
    local met = ns.Memory().trainers
    for _, n in ipairs((P.teams or {})[side == "H" and e[2] or e[1] or 0] or {}) do
        local npc = math.abs(n)
        local m, sure = met[npc], n > 0
        have[npc] = true
        -- you were there: he showed it, or he showed others of this profession but not this one
        if m and m.teach then
            if m.teach[id] then sure = true elseif not e[4] and m.shown and m.shown[e[3]] then sure = false end
        end
        out[#out + 1] = { npc, sure }
    end
    for npc, m in pairs(met) do
        if not have[npc] and m.side == side and m.map and m.x and m.teach and m.teach[id] then out[#out + 1] = { npc, true } end
    end
    return out
end

-- { npc, map, x, y, name } of a profession trainer
function DB.Trainer(npc)
    local t, m = (Data().trainers or {})[npc], ns.Memory().trainers[npc]
    local name = m and m.name or t and (DE and t[8] or t[5]) or "?"
    if m and m.map and m.x then return { npc = npc, map = m.map, x = m.x, y = m.y, name = name } end
    if t then return { npc = npc, map = t[1], x = t[2], y = t[3], name = name } end
end

------------------------------------------------------------
-- Whole tables, for addons that show everything. They belong to the database: only read them.
------------------------------------------------------------
-- { [spell] = recipe }, the fields are explained in NexusDB_Professions/Recipes.lua; nil = no such profession
function DB.Recipes(key)
    Data()
    return byKey and byKey[key] and byKey[key].recipes
end

-- what you saw of a recipe, a rank or a class spell at trainers: { skill, level, cost } or nil
function DB.SeenSpell(id)
    Data()
    local e = bySpell and bySpell[id]
    local r = e and not e[4] and byKey[e[3]].recipes[id]
    return ns.Seen(id, r and ns.DataBuild("Professions"), r and r[29])
end

-- who teaches a team of recipes (fields 26 and 27): { npcId, ... }, negative = not seen teaching it in Forever yet
function DB.Team(n) return (Data().teams or {})[n or 0] or {} end

-- { { npcId, trains up to skill (0 = unknown) }, ... }
function DB.ProfessionTrainers(key)
    Data()
    return byKey and byKey[key] and byKey[key].trainers or {}
end

-- { [English rank name] = { npcId, ... } }, both sides
function DB.RankTeachers(key)
    local out = {}
    Data()
    for _, r in ipairs(byKey and byKey[key] and byKey[key].ranks or {}) do
        local ids, have = {}, {}
        for i = 6, 7 do
            for _, n in ipairs(DB.Team(r[i])) do
                n = math.abs(n)
                if not have[n] then have[n] = true; ids[#ids + 1] = n end
            end
        end
        out[r[8]] = ids
    end
    return out
end

-- { [npcId] = { map, x, y, side, name, seen in Forever, zone, German name } }
function DB.Trainers() return Data().trainers or {} end
-- who sells recipes: { [npcId] = { name, map, x, y, side, seen in Forever, zone } }
function DB.Sellers() return Data().sellers or {} end
-- who drops recipes: { [npcId] = { name, continent, world x, world y, min level, max level } }
function DB.Creatures() return Data().creatures or {} end
-- game version of a part's data
function DB.Build(name) return ns.Part(name).build or "?" end
