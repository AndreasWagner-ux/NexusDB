-- NexusDB [Forever] - the interface: the parts of the data are loaded when an addon first asks for them.
-- License: GPL-3.0-or-later
--
-- For the addons of Andreas Wagner. The functions may change at any time.
-- Addons never read the tables of the parts themselves, they only call the functions of NexusDB_AW_API.
-- The global names are long on purpose: other addons may call their saved data "NexusDB".

local ADDON, ns = ...

local DB = { VERSION = 3 } -- goes up when a function changes; an addon checks it at login
local DATE, GAME = "2026-12-21", "1.60.1.71542" -- of the data: day, and the game version it comes from
NexusDB_AW_API = DB
ns.DB = DB

local parts = {}
ns.parts = parts

-- called by the parts themselves
function DB.Register(name, data) parts[name] = data end

local load = (C_AddOns and C_AddOns.LoadAddOn) or LoadAddOn

-- "Professions", "Vendors", "Classes", "Items"; true when the part is there
function DB.Load(name)
    if parts[name] then return true end
    local ok, done, why = pcall(load, "NexusDB_" .. name)
    if not ok then why = done end
    if not parts[name] and not (ns.failed or {})[name] then
        ns.failed = ns.failed or {}
        ns.failed[name] = true
        print("|cff80d4ffNexusDB|r " .. (GetLocale() == "deDE" and "Der Teil %s fehlt oder ist ausgeschaltet. Bitte NexusDB neu installieren." or "The part %s is missing or switched off. Please install NexusDB again."):format(name)
            .. (why and (" (" .. tostring(why) .. ")") or ""))
    end
    return parts[name] ~= nil
end

function ns.Part(name)
    DB.Load(name)
    return parts[name] or {}
end

-- own side: "A" or "H"
function ns.Side() return UnitFactionGroup("player") == "Horde" and "H" or "A" end

-- build number of the game and of a part's data ("1.60.1.71542" -> 71542)
function ns.ClientBuild() return tonumber((select(2, GetBuildInfo()))) or 0 end
function ns.DataBuild(name) return tonumber((ns.Part(name).build or ""):match("(%d+)$")) or 0 end

-- { version, date = "2026-12-19" and game of the data, trainers, vendors = how many you visited, last = time of the last visit to a trainer }
function DB.Info()
    local get = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local i = { version = get and get(ADDON, "Version") or "?", date = DATE, game = GAME, trainers = 0, vendors = 0 }
    for _ in pairs(ns.Memory().vendors or {}) do i.vendors = i.vendors + 1 end
    for _, t in pairs(ns.Memory().trainers) do
        i.trainers = i.trainers + 1
        if t.time and t.time > (i.last or 0) then i.last = t.time end
    end
    return i
end

------------------------------------------------------------
-- Tell the addons when something new was seen: func(what), what = "trainer", "vendor", "station", "color"
------------------------------------------------------------
local listeners = {}
function DB.OnChange(func) listeners[#listeners + 1] = func end
function ns.Changed(what)
    if what == "trainer" or what == "color" then ns.ApplySeen() end
    for _, f in ipairs(listeners) do
        local ok, err = pcall(f, what)
        if not ok then geterrorhandler()(err) end
    end
end
