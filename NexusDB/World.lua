-- NexusDB [Forever] - where animals to skin, herbs and ore are (25 Dec 2026).
-- License: GPL-3.0-or-later

local ADDON, ns = ...
local DB = ns.DB

-- The tables belong to the database: only read them.
-- { [npcId] = { kind, lowest level, highest level, model, name, item, chance in %, item, chance ... } }
function DB.Animals() return ns.Part("World").animals or {} end
-- { [kind] = { English, German } }
function DB.AnimalKinds() return ns.Part("World").kinds or {} end
-- { [map] = { [npcId] = places } }, places: three digits x and three digits y each, thousandths of the map
function DB.AnimalSpots() return ns.Part("World").spawns or {} end
-- { [map] = places } of a herb or an ore
function DB.NodeSpots(item) return (ns.Part("World").nodes or {})[item] or {} end
-- best places for what normal enemies drop: { { map, who, lowest level, highest level, chance in %, enemies, model,
-- side ("A", "H" or "" for both), spots, places }, ... } or nil; second value: the item it is inside of (a clam)
function DB.Drops(item)
    local P = ns.Part("World")
    local inside = P.inside and P.inside[item]
    return P.drops and P.drops[inside or item], inside
end
-- { [who] = { English, German } }
function DB.DropNames() return ns.Part("World").who or {} end
-- { [item] = the item it is always inside of }
function DB.Inside() return ns.Part("World").inside or {} end
