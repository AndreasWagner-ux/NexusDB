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
    end
    return P
end

-- { { key, line = skill line, name = English, de = German, second, gather }, ... }
function DB.Professions()
    local out = {}
    for i, p in ipairs(Data().professions or {}) do
        out[i] = { key = p.key, line = p.line, name = p.name, de = p.de, second = p.second, gather = p.gather }
    end
    return out
end

-- { { id, skill, cost, max = new highest skill, level }, ... }
function DB.ProfessionRanks(key)
    Data()
    local out = {}
    for i, r in ipairs(byKey and byKey[key] and byKey[key].ranks or {}) do
        local s = ns.Seen(r[1])
        out[i] = { id = r[1], skill = r[2], cost = s and s.cost or r[3], max = r[4], level = s and s.level or r[5] }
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
