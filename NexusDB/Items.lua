-- NexusDB [Forever] - consumables: food, armor kits, stat elixirs and scrolls, stones, ammo,
-- bandages and potions, and the colour of the liquid in potion icons.
-- License: GPL-3.0-or-later

local ADDON, ns = ...
local DB = ns.DB

-- The tables belong to the database: only read them. All explained in NexusDB_Items/Items.lua.
-- { [itemId] = { kind = "food", "kit", "boost", "scroll", "stone" or "ammo", lvl, ilvl, ... } }
function DB.Items() return ns.Part("Items").items or {} end

-- { [itemId] = { heal, First Aid needed to use it } }
function DB.Bandages() return ns.Part("Items").bandages or {} end

-- kind = "heal" or "mana": { [itemId] = { amount, required level } }
function DB.Potions(kind)
    local out = {}
    for id, p in pairs(ns.Part("Items").potions or {}) do
        if p[1] == kind then out[id] = { p[2], p[3] } end
    end
    return out
end

-- { [icon file ID] = { r, g, b } } of potions, elixirs and flasks
function DB.LiquidColors() return ns.Part("Items").colors or {} end
