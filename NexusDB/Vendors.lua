-- NexusDB [Forever] - vendors, what they sell, and anvils, forges and cooking fires.
-- License: GPL-3.0-or-later

local ADDON, ns = ...
local DB = ns.DB

-- The tables belong to the database: only read them.
-- npcs  = { [npcId] = { name, map, x, y, side, seen in Forever, title, repairs } }
-- stock = { [npcId] = { item, price per stack, stack, flags, ... } }
-- names = { [item] = German name }; all explained in NexusDB_Vendors/Vendors.lua
function DB.Vendors()
    local P = ns.Part("Vendors")
    return P.npcs or {}, P.stock or {}, P.names or {}
end

-- { [item] = price in Favor }, for what the profession vendors in Redridge and the Barrens sell
function DB.FavorPrices() return ns.Part("Vendors").favor or {} end

-- kind = "anvil", "forge" or "fire": { continent, world x, world y, ... }
function DB.Stations(kind) return (ns.Part("Vendors").stations or {})[kind] or {} end
