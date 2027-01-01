-- The adapter must turn every missing or throwing game function into "no data", never an error.
package.path = "tests/?.lua;" .. package.path
local H = require("harness")
local eq = H.eq

-- Load Triggers + Adapter with a fake game. `game` holds the fake globals.
local function boot(game)
    local errors = {}
    local env = setmetatable(game or {}, { __index = _G })
    local ns = {LTTProvider=function()
        return {NewStatus=function(parent)
            local text=parent:CreateFontString()
            return {frame=parent,Render=function(_,_,_,value) text:SetText(value);return 40 end}
        end}
    end}
    require("harness").locale(ns)
    for _, f in ipairs({ "Triggers", "Ammo", "Reagents", "Supplies", "Professions", "Adapter" }) do
        local chunk = assert(loadfile("ClosestVendor/" .. f .. ".lua"))
        setfenv(chunk, env)
        chunk("ClosestVendor", ns)
    end
    ns.PetFamilies = { [1] = 4, [2] = 12, [4] = 252, [21] = 200 } -- Wolf Meat, Cat Meat+Fish, Bear all, Turtle Fish+Fungus+Fruit
    ns.SupplyItems = { [300] = 1 + 16, [200] = 2, [17020] = 1 } -- food + Bread, drink, food (fixture ids)
    ns.Adapter.onError = function(name, err) errors[#errors + 1] = name .. ": " .. err end
    return ns.Adapter, errors, ns
end

local function boom() error("kaboom", 0) end

do
    local flags = {}
    local game = {
        UnitName = function() return "First" end,
        UnitNameUnmodified = function() return "First", "Last" end,
        GetRealmName = function() return "Existing Realm" end,
        RegionalUniqueNamesEnabled = function() return true end,
        Enum = { GameRule = { HardcoreRuleset=1, RPRuleset=2, PvPRuleset=3 } },
        C_GameRules = { IsGameRuleActive=function(rule) return flags[rule] == true end },
    }
    local a = boot(game)
    eq(a.profileKey(),"First - Existing Realm","realm key unchanged")
    game.GetRealmName = function() return "" end
    eq(a.profileKey(),"First Last - PvE","full regional name")
    flags[2]=true
    eq(a.profileKey(),"First Last - RP","roleplaying")
    flags[3]=true
    eq(a.profileKey(),"First Last - RP-PvP","both")
    flags[2]=false
    eq(a.profileKey(),"First Last - PvP","pvp")
    flags[1]=true
    eq(a.profileKey(),"First Last - Hardcore","hardcore")
    game.UnitNameUnmodified=function() return "First", "Other" end
    eq(a.profileKey(),"First Other - Hardcore","distinct surname")
    game.UnitNameUnmodified=function() return "First", "" end
    eq(a.profileKey(),nil,"missing surname")
    -- covers: Regional profile identity
    game.issecretvalue=function(v) return v=="Secret" end
    game.UnitNameUnmodified=function() return "Secret", "Secret" end
    eq(a.profileKey(),nil,"hidden name")
    game.UnitNameUnmodified=function() return "First", "Secret" end
    eq(a.profileKey(),nil,"hidden surname")
    game.UnitNameUnmodified=function() return "Secret", "Last" end
    eq(a.profileKey(),nil,"hidden first name")
    game.issecretvalue=nil
    game.UnitNameUnmodified=function() return "First", "Last" end
    game.C_GameRules.IsGameRuleActive=boom
    eq(a.profileKey(),nil,"unknown ruleset")
    game.RegionalUniqueNamesEnabled=function() return false end
    eq(a.profileKey(),nil,"no realm or regional name")
end

do
    local db = {RequireSchema=function() return true end,
        Peek=function(_,kind,id) if kind=="npcs" and id==123 then return {subName="Armorsmith"} end end,
        PeekLocale=function() return {subName="Armurier"} end}
    local g = {}
    local a = boot(g)
    eq(a.vendorTitle(123),nil,"no DB, no role")
    g.NorgannonDB=db
    eq(a.vendorTitle(123),"Armurier","localized role first")
    db.PeekLocale=boom
    eq(a.vendorTitle(123),"Armorsmith","base role survives locale failure")
    db.PeekLocale=function() return {subName="  "} end
    eq(a.vendorTitle(456),nil,"no guessed role")
    db.RequireSchema=function() return false end
    eq(a.vendorTitle(123),nil,"unsupported schema")
    local args
    g.PlaySound=function(...) args={...};return true end
    g.PlaySoundFile=g.PlaySound
    a.playSound(1,false,"Dialog")
    eq(args[2],"Dialog","built-in channel")
    a.playSound("pack",true,"Music")
    eq(args[2],"Music","pack channel")
    a.playSound(1,false,"invalid")
    eq(#args,1,"unselected route stays implicit")
end

-- isAddOnLoaded: new API, old API, missing, throwing.
local A, errs = boot({ C_AddOns = { IsAddOnLoaded = function(n) return n == "TomTom" end } })
eq(A.isAddOnLoaded("TomTom"), true, "C_AddOns.IsAddOnLoaded")
eq(A.isAddOnLoaded("Other"), false, "not loaded")
A = boot({ IsAddOnLoaded = function(n) return n == "TomTom" end })
eq(A.isAddOnLoaded("TomTom"), true, "falls back to the global IsAddOnLoaded")
A, errs = boot({})
eq(A.isAddOnLoaded("TomTom"), false, "missing: false")
eq(#errs, 1, "missing reported")
A, errs = boot({ C_AddOns = { IsAddOnLoaded = boom } })
eq(A.isAddOnLoaded("TomTom"), false, "throwing: false")
eq(errs[1], "IsAddOnLoaded: kaboom", "failure text kept")

-- Reported once per kind, not per call.
A, errs = boot({ C_AddOns = { IsAddOnLoaded = boom } })
for _ = 1, 5 do A.isAddOnLoaded("x") end
eq(#errs, 1, "five failures, one report")
A, errs = boot({ C_AddOns = { IsAddOnLoaded = boom }, InCombatLockdown = boom })
A.isAddOnLoaded("x"); A.inCombat()
eq(#errs, 2, "each kind reported once")

-- inCombat.
eq(boot({ InCombatLockdown = function() return true end }).inCombat(), true, "in combat")
eq(boot({ InCombatLockdown = function() return false end }).inCombat(), false, "not in combat")
eq(boot({ InCombatLockdown = function() return 1 end }).inCombat(), true, "numeric true")
eq(boot({ InCombatLockdown = boom }).inCombat(), false, "throwing: not in combat")
eq(boot({}).inCombat(), false, "missing: not in combat")

-- freeSlots: sums bags 0..NUM_BAG_SLOTS, falls back to the old global, unknown when unreadable.
local bags = { [0] = 3, [1] = 4, [2] = 0, [3] = 5, [4] = 1 }
eq(boot({ C_Container = { GetContainerNumFreeSlots = function(b) return bags[b], 0 end } }).freeSlots(), 13, "all five bags, default NUM_BAG_SLOTS")
eq(boot({ NUM_BAG_SLOTS = 2, C_Container = { GetContainerNumFreeSlots = function(b) return bags[b], 0 end } }).freeSlots(), 7, "respects NUM_BAG_SLOTS")
eq(boot({ GetContainerNumFreeSlots = function(b) return bags[b], 0 end }).freeSlots(), 13, "old global fallback")
A, errs = boot({})
eq(A.freeSlots(), nil, "no bag API: unknown, not zero")
eq(#errs, 1, "missing bag API reported once")
eq(boot({ C_Container = { GetContainerNumFreeSlots = boom } }).freeSlots(), nil, "bag API throws: unknown")
eq(boot({ C_Container = { GetContainerNumFreeSlots = function(b) if b == 1 then error("x") end return 2, 0 end } }).freeSlots(), 8, "one unreadable bag: the others count")

-- lowestDurability.
local dur = { [1] = { 90, 100 }, [5] = { 30, 100 }, [8] = { 80, 100 } }
eq(boot({ GetInventoryItemDurability = function(s) if dur[s] then return dur[s][1], dur[s][2] end end }).lowestDurability(), 30, "lowest over readable slots")
eq(boot({ GetInventoryItemDurability = function(s) if s == 5 then error("x") end if dur[s] then return dur[s][1], dur[s][2] end end }).lowestDurability(), 80, "an unreadable slot is ignored")
eq(boot({ GetInventoryItemDurability = boom }).lowestDurability(), nil, "all slots throw: unknown")
eq(boot({}).lowestDurability(), nil, "missing: unknown")

-- itemClass.
local info = function(id) return id, "t", "s", "", 0, 2, 3 end
local a1, a2 = boot({ GetItemInfoInstant = info }).itemClass(100)
eq(a1 .. "/" .. a2, "2/3", "class and subclass from the 7 returns")
a1, a2 = boot({ C_Item = { GetItemInfoInstant = info } }).itemClass(100)
eq(a1, 2, "C_Item.GetItemInfoInstant preferred")
a1, a2 = boot({}).itemClass(100)
eq(a1, nil, "missing: nil")
a1 = boot({ GetItemInfoInstant = boom }).itemClass(100)
eq(a1, nil, "throwing: nil")

-- ammoStatus.
local function ammoGame(over)
    local g = {
        GetInventoryItemID = function(_, slot) return ({ [18] = 100, [0] = 200 })[slot] end,
        GetItemInfoInstant = function(id) local c = ({ [100] = { 2, 2 }, [200] = { 6, 2 } })[id]; return id, "", "", "", 0, c[1], c[2] end,
        GetItemCount = function() return 150 end,
    }
    for k, v in pairs(over or {}) do g[k] = v end
    return g
end
eq(boot(ammoGame()).hasAmmoWeapon(),true,"equipped bow")
local carried=ammoGame({GetInventoryItemID=function() end,C_Container={
    GetContainerNumSlots=function(bag) return bag==4 and 2 or 0 end,
    GetContainerItemID=function(_,slot) return slot==2 and 100 or 200 end}})
eq(boot(carried).hasAmmoWeapon(),true,"bow in last bag slot")
carried.C_Container.GetContainerItemID=function() return 200 end
eq(boot(carried).hasAmmoWeapon(),false,"ammo alone does not qualify")
local kind, count = boot(ammoGame()).ammoStatus()
eq(kind .. ":" .. count, "arrow:150", "bow with arrows")
kind, count = boot(ammoGame({ GetInventoryItemID = function(_, slot) return ({ [18] = 100 })[slot] end })).ammoStatus()
eq(kind .. ":" .. count, "arrow:0", "bow and nothing in the ammo slot: 0")
eq(boot(ammoGame({ GetInventoryItemID = function() return nil end })).ammoStatus(), nil, "no ranged weapon")
eq(boot(ammoGame({ GetItemInfoInstant = false })).ammoStatus(), nil, "item info missing: not monitored")
eq(boot(ammoGame({ GetItemCount = boom })).ammoStatus(), nil, "count unreadable: unknown, not 0")
eq(boot(ammoGame({ GetItemCount = false })).ammoStatus(), nil, "count missing: unknown, not 0")
eq(boot(ammoGame({ GetInventoryItemID = boom })).ammoStatus(), nil, "slot lookup throws: nothing")
eq(boot(ammoGame({ GetItemInfoInstant = function(id) if id == 200 then error("x") end return id, "", "", "", 0, 2, 2 end })).ammoStatus(), nil, "ammo item unreadable: unknown")

-- mapPosition / toWorld / playerWorldPos.
local function mapGame(over)
    local g = {
        CreateVector2D = function(x, y) return { x = x, y = y } end,
        C_Map = {
            GetBestMapForUnit = function() return 1429 end,
            GetPlayerMapPosition = function() return { x = 0.4, y = 0.6 } end,
            GetWorldPosFromMapPos = function(_, v) return 0, { x = v.x * 100, y = v.y * 100 } end,
            GetMapInfo = function() return { name = "Elwynn Forest" } end,
        },
    }
    for k, v in pairs(over or {}) do g[k] = v end
    return g
end
local m, x, y = boot(mapGame()).mapPosition()
eq(m .. "/" .. x .. "/" .. y, "1429/0.4/0.6", "map position")
local c, wx, wy = boot(mapGame()).toWorld(1429, 0.4, 0.6)
eq(c .. "/" .. wx .. "/" .. wy, "0/40/60", "world position")
local pm
c, wx, _, pm = boot(mapGame()).playerWorldPos()
eq(c .. "/" .. wx .. "/" .. pm, "0/40/1429", "player world position and map id")
local function withMap(field, fn) local g = mapGame(); g.C_Map[field] = fn; return boot(g) end
eq(withMap("GetBestMapForUnit", function() end).mapPosition(), nil, "no map for the unit")
eq(withMap("GetPlayerMapPosition", function() end).mapPosition(), nil, "no position (instance)")
eq(withMap("GetPlayerMapPosition", function() return { x = 0, y = 0 } end).mapPosition(), nil, "(0,0) is no position")
eq(withMap("GetPlayerMapPosition", boom).mapPosition(), nil, "position throws")
eq(withMap("GetBestMapForUnit", boom).playerWorldPos(), nil, "unit map throws: no world position")
eq(boot(mapGame({ C_Map = false })).mapPosition(), nil, "C_Map missing")
local aV, eV = boot(mapGame({ CreateVector2D = false }))
eq(aV.toWorld(1, 0.5, 0.5), nil, "CreateVector2D missing")
eq(#eV, 1, "one clear report, not a second one from the conversion call")
eq(boot(mapGame({ CreateVector2D = boom })).toWorld(1, 0.5, 0.5), nil, "CreateVector2D throws")
eq(withMap("GetWorldPosFromMapPos", boom).toWorld(1, 0.5, 0.5), nil, "world conversion throws")
eq(withMap("GetWorldPosFromMapPos", function() return nil end).toWorld(1, 0.5, 0.5), nil, "world conversion returns nothing")
eq(boot(mapGame()).mapName(1429), "Elwynn Forest", "map name")
eq(withMap("GetMapInfo", boom).mapName(1), nil, "map name throws")
eq(boot({}).mapName(1), nil, "map name: no C_Map")

-- factionId.
eq(boot({ UnitFactionGroup = function() return "Alliance" end }).factionId("player"), 1, "Alliance")
eq(boot({ UnitFactionGroup = function() return "Horde" end }).factionId("player"), 2, "Horde")
eq(boot({ UnitFactionGroup = function() return nil end }).factionId("npc"), 0, "neutral")
eq(boot({ UnitFactionGroup = boom }).factionId("npc"), 0, "throws: neutral")
eq(boot({}).factionId("player"), 0, "missing: neutral")

-- merchant.
local function merchantGame(over)
    local g = {
        UnitGUID = function() return "Creature-0-4372-0-55-1234-0000A1B2C3" end,
        UnitName = function() return "Fresh Vendor" end,
        UnitFactionGroup = function() return "Horde" end,
        CanMerchantRepair = function() return true end,
        GetMerchantNumItems = function() return 3 end,
        GetMerchantItemLink = function(i) return "|cff|Hitem:" .. ({ 300, 200, 201 })[i] .. ":0|h[x]|h|r" end,
        GetItemInfoInstant = function(id) local c = ({ [300] = { 0, 0 }, [200] = { 6, 2 }, [201] = { 6, 3 }, [400] = { 4, 2 }, [401] = { 4, 3 } })[id]; return id, "", "", "", 0, c[1], c[2] end,
    }
    for k, v in pairs(over or {}) do g[k] = v end
    return g
end
local mer = boot(merchantGame()).merchant()
eq(mer.id, 1234, "npc id from the GUID")
eq(mer.name, "Fresh Vendor", "name")
eq(mer.faction, 2, "faction")
eq(mer.repair, true, "repair")
eq(mer.ammo, 3, "sells arrows and bullets")
eq(mer.supplies, 19, "supply mask: item 300 is food and Bread, item 200 is drink")
eq(boot(merchantGame({ GetMerchantNumItems = boom })).merchant().supplies, 0, "stock unreadable: sells no supplies")
eq(boot(merchantGame({ GetMerchantNumItems = function() return 1 end,
    GetMerchantItemLink = function() return "item:4242:0" end,
    GetItemInfoInstant = function(id) return id, "", "", "", 0, 0, 0 end })).merchant().supplies, 0, "not a supply item")
-- auctioneer.
local ah = boot(merchantGame()).auctioneer()
eq(ah.id, 1234, "auctioneer id from the GUID")
eq(ah.name, "Fresh Vendor", "auctioneer name")
eq(ah.faction, 2, "auctioneer faction")
eq(boot(merchantGame({ UnitGUID = function() return "Player-0-0-0-0-0-0" end })).auctioneer(), nil, "not a creature")
eq(boot(merchantGame({ UnitGUID = boom })).auctioneer(), nil, "GUID throws")
eq(boot({}).auctioneer(), nil, "functions missing")
eq(boot(merchantGame({ UnitFactionGroup = function() return nil end })).auctioneer().faction, 0, "neutral auctioneer")

eq(boot(merchantGame({ GetMerchantNumItems = function() return 2 end,
    GetMerchantItemLink = function(i) return "item:" .. ({ 400, 401 })[i] .. ":0" end })).merchant().ammo, 0, "other item classes with an ammo subclass number are not ammo")
eq(boot(merchantGame({ UnitGUID = function() return nil end })).merchant(), nil, "no GUID")
eq(boot(merchantGame({ UnitGUID = function() return "Player-0-0-0-0-0-0" end })).merchant(), nil, "not a creature")
eq(boot(merchantGame({ UnitGUID = function() return 42 end })).merchant(), nil, "GUID of the wrong type")
eq(boot(merchantGame({ UnitName = function() return nil end })).merchant(), nil, "no name")
eq(boot(merchantGame({ UnitGUID = boom })).merchant(), nil, "GUID throws")
eq(boot(merchantGame({ GetMerchantNumItems = boom })).merchant().ammo, 0, "stock unreadable: sells no ammo")
eq(boot(merchantGame({ CanMerchantRepair = boom })).merchant().repair, false, "repair check throws: false")
eq(boot(merchantGame({ GetMerchantItemLink = function(i) if i == 2 then error("x") end return "item:300:0" end })).merchant().ammo, 0, "one unreadable item skipped")
eq(boot({}).merchant(), nil, "nothing available")
eq(mer.partial, false, "every item read: not partial")
eq(boot(merchantGame({ GetItemInfoInstant = function(id) if id == 200 then return nil end return id, "", "", "", 0, 0, 0 end })).merchant().partial, true,
    "an item whose kind cannot be read: partly read")

-- Reagents sold: the mask covers the class reagents offered, whatever their item class.
eq(mer.reagents, 0, "no reagents offered")
local rg = boot(merchantGame({
    GetMerchantNumItems = function() return 4 end,
    GetMerchantItemLink = function(i) return "item:" .. ({ 17020, 17032, 300, 17020 })[i] .. ":0" end,
    GetItemInfoInstant = function(id) return id, "", "", "", 0, 0, 0 end,
})).merchant()
eq(rg.reagents, 1 + 4, "arcane powder (bit 0) and portals (bit 2), a duplicate counted once")
eq(rg.ammo, 0, "reagents are not ammo")
eq(boot(merchantGame({ GetMerchantNumItems = boom })).merchant().reagents, 0, "stock unreadable: no reagents")
eq(boot(merchantGame({ GetMerchantNumItems = function() return 2 end,
    GetMerchantItemLink = function(i) if i == 1 then error("x") end return "item:17031:0" end,
    GetItemInfoInstant = function(id) return id, "", "", "", 0, 0, 0 end })).merchant().reagents, 2, "one unreadable item skipped")

-- Class, spells, counts and names.
eq(boot({ UnitClass = function() return "Mage", "MAGE", 8 end }).classToken(), "MAGE", "class token")
eq(boot({ UnitClass = function() return "Mage", nil end }).classToken(), nil, "no token")
eq(boot({ UnitClass = boom }).classToken(), nil, "class throws")
eq(boot({}).classToken(), nil, "class missing")
eq(boot({ IsPlayerSpell = function(id) return id == 10059 end }).knowsSpell(10059), true, "IsPlayerSpell true")
eq(boot({ IsPlayerSpell = function(id) return id == 10059 end }).knowsSpell(1), false, "IsPlayerSpell false")
eq(boot({ IsSpellKnown = function(id) return id == 7 end }).knowsSpell(7), true, "falls back to IsSpellKnown")
eq(boot({ IsPlayerSpell = boom }).knowsSpell(7), nil, "spell check throws: unknown, not false")
eq(boot({}).knowsSpell(7), nil, "no spell API: unknown")
eq(boot({ C_Item = { GetItemCount = function(id) return id == 17020 and 12 or 0 end } }).itemCount(17020), 12, "item count")
eq(boot({ GetItemCount = boom }).itemCount(17020), nil, "count throws: unknown")
eq(boot({}).itemCount(17020), nil, "no count API: unknown")
eq(boot({ GetItemInfo = function() return "Arcane Powder" end }).itemName(17020), "Arcane Powder", "item name")
eq(boot({ GetItemInfo = function() return nil end }).itemName(17020), nil, "name not cached")
eq(boot({}).itemName(17020), nil, "no item API")
eq(boot({ GetItemInfoInstant = function() return 17020, "Reagent", "", "", 134417, 5, 0 end }).itemIcon(17020), 134417, "item icon")
eq(boot({ C_Item = { GetItemInfoInstant = function() return 1, "", "", "", "path" end } }).itemIcon(1), "path", "item icon from C_Item")
eq(boot({ GetItemInfoInstant = function() return nil end }).itemIcon(17020), nil, "icon unknown")
eq(boot({}).itemIcon(17020), nil, "no item API: no icon")

-- now.
eq(boot({ GetTime = function() return 123.5 end }).now(), 123.5, "game time")
eq(boot({}).now(), 0, "no clock: 0")
eq(boot({ GetTime = boom }).now(), 0, "clock throws: 0")

-- after / popups.
local scheduled
eq(boot({ C_Timer = { After = function(s, fn) scheduled = { s, fn } end } }).after(5, print), true, "timer scheduled")
eq(scheduled[1], 5, "delay passed")
eq(boot({}).after(5, print), false, "no timer API")
do
    local At, errs = boot({ C_Timer = { After = boom } })
    eq(At.after(5, print), false, "timer throws: not scheduled, no error")
    eq(At.after(5, print), false, "and again on the next try")
    eq(#errs, 1, "the failure is logged once")
end
eq(boot({UnitGUID=function(unit) return unit end}).merchantGUID(),"npc","merchant identity")
eq(boot({UnitGUID=boom}).merchantGUID(),nil,"unknown merchant")
-- navApi / clientInfo.
eq(boot({IsAddOnLoaded=function() return false end,WaypointUIAPI="stale"}).navApi(print).WaypointUIAPI,nil,"ignore unloaded WaypointUI")
local api = boot({ TomTom = "tt", WaypointUIAPI = "wui", C_Map = "cm", C_SuperTrack = "cs", UiMapPoint = "up" }).navApi(print)
eq(api.TomTom .. api.WaypointUIAPI .. api.C_Map .. api.C_SuperTrack .. api.UiMapPoint, "ttwuicmcsup", "other addons' globals passed through")
eq(api.print, print, "print passed through")
eq(type(api.isAddOnLoaded), "function", "isAddOnLoaded")
eq(boot({}).navApi(print).TomTom, nil, "absent addons are nil")
local ci = boot({ GetBuildInfo = function() return "1.60.1", "70790", "Nov 4 2026", 16001 end, GetLocale = function() return "enUS" end,
                  GetAddOnMetadata = function(_, k) return k == "Version" and "0.1.0" or nil end }).clientInfo()
eq(ci.addon .. "|" .. ci.gameVersion .. "|" .. ci.build .. "|" .. ci.interface .. "|" .. ci.locale, "0.1.0|1.60.1|70790|16001|enUS", "client info")
ci = boot({}).clientInfo()
eq(ci.addon, nil, "missing client info: nils, no error")

-- skills: Forever gives tables, Era gives values; headers and sub-lines are left out.
local function names(list) local t = {} for k, v in ipairs(list or {}) do t[k] = v.name .. ":" .. v.rank .. "/" .. v.max end return list and table.concat(t, ",") or "nil" end
local forever = {
    { name = "Professions", isHeader = true, rank = 0, maxRank = 0, parentSkillLineID = 0 },
    { name = "Mining", isHeader = false, rank = 290, maxRank = 300, parentSkillLineID = 0 },
    { name = "Mining Sub", isHeader = false, rank = 5, maxRank = 10, parentSkillLineID = 164 },
    { name = "Swords", isHeader = false, rank = 40, maxRank = 75, parentSkillLineID = 0 },
}
eq(names(boot({ C_SkillInfo = { GetNumSkillLines = function() return #forever end, GetSkillLineInfo = function(i) return forever[i] end } }).skills()),
    "Mining:290/300,Swords:40/75", "Forever: tables, no headers, no sub-lines")
local era = { { "Professions", true }, { "Mining", false, true, 225, 0, 0, 300 }, { "Swords", false, true, 40, 0, 0, 75 } }
eq(names(boot({ GetNumSkillLines = function() return #era end, GetSkillLineInfo = function(i) return unpack(era[i]) end }).skills()),
    "Mining:225/300,Swords:40/75", "Era: values, no headers")
eq(names(boot({ C_SkillInfo = {}, GetNumSkillLines = function() return #era end, GetSkillLineInfo = function(i) return unpack(era[i]) end }).skills()),
    "Mining:225/300,Swords:40/75", "an empty C_SkillInfo falls back to the globals")
A, errs = boot({})
eq(A.skills(), nil, "no skill API: unknown")
eq(#errs, 1, "missing skill API reported once")
eq(boot({ GetNumSkillLines = boom }).skills(), nil, "count throws: unknown")
eq(names(boot({ GetNumSkillLines = function() return 2 end, GetSkillLineInfo = boom }).skills()), "", "lines throw: nothing readable, not an error")
eq(names(boot({ GetNumSkillLines = function() return 3 end, GetSkillLineInfo = function(i) if i == 1 then error("x") end return unpack(era[i]) end }).skills()),
    "Mining:225/300,Swords:40/75", "one unreadable line skipped")
eq(names(boot({ GetNumSkillLines = function() return 1 end, GetSkillLineInfo = function() return "Odd", false, true, "x", 0, 0, 300 end }).skills()), "", "non-numeric rank skipped")
eq(names(boot({ C_SkillInfo = { GetNumSkillLines = function() return 1 end, GetSkillLineInfo = function() return "string" end } }).skills()), "", "non-table result skipped")

-- craftProfession: the profession whose window is open.
local function frame(shownNow) return { IsShown = function() return shownNow end } end
eq(boot({ ProfessionsFrame = frame(true), C_TradeSkillUI = { GetBaseProfessionInfo = function() return { professionName = "Tailoring" } end } }).craftProfession(), "Tailoring", "Forever window")
eq(boot({ TradeSkillFrame = frame(true), GetTradeSkillLine = function() return "Mining", 1, 300 end }).craftProfession(), "Mining", "Era tradeskill window")
eq(boot({ CraftFrame = frame(true), GetCraftDisplaySkillLine = function() return "Enchanting", 1, 300 end }).craftProfession(), "Enchanting", "Era craft window")
eq(boot({ CraftFrame = frame(false), GetCraftDisplaySkillLine = function() return "Enchanting" end }).craftProfession(), nil, "craft window closed")
eq(boot({ TradeSkillFrame = frame(false), GetTradeSkillLine = function() return "Mining" end }).craftProfession(), nil, "window closed")
eq(boot({ ProfessionsFrame = frame(false), C_TradeSkillUI = { GetBaseProfessionInfo = function() return { professionName = "Tailoring" } end } }).craftProfession(), nil, "Forever window closed")
eq(boot({ TradeSkillFrame = frame(true), GetTradeSkillLine = function() return "" end }).craftProfession(), nil, "empty name")
eq(boot({ TradeSkillFrame = frame(true), GetTradeSkillLine = boom }).craftProfession(), nil, "name throws")
eq(boot({ TradeSkillFrame = { IsShown = boom }, GetTradeSkillLine = function() return "Mining" end }).craftProfession(), nil, "IsShown throws")
eq(boot({ ProfessionsFrame = frame(true), C_TradeSkillUI = { GetBaseProfessionInfo = function() return {} end } }).craftProfession(), nil, "Forever window without a name")
eq(boot({}).craftProfession(), nil, "nothing available")

-- trainer: only profession trainers, with the professions they teach.
local function trainerGame(over)
    local g = {
        IsTradeskillTrainer = function() return true end,
        UnitGUID = function() return "Creature-0-4372-0-55-5513-0000A1B2C3" end,
        UnitName = function() return "Gelman Stonehand" end,
        UnitFactionGroup = function() return "Alliance" end,
        GetNumTrainerServices = function() return 4 end,
        GetTrainerServiceSkillLine = function(i) return ({ "Mining", "Mining", "Engineering", false })[i] end,
    }
    for k, v in pairs(over or {}) do g[k] = v end
    return g
end
local tr = boot(trainerGame()).trainer()
eq(tr.id, 5513, "trainer npc id")
eq(tr.name, "Gelman Stonehand", "trainer name")
eq(tr.faction, 1, "trainer faction")
eq(table.concat(tr.trades, ","), "Mining,Engineering", "each profession once, in order")
eq(boot(trainerGame({ IsTradeskillTrainer = function() return false end })).trainer(), nil, "class trainer")
eq(boot(trainerGame({ IsTradeskillTrainer = boom })).trainer(), nil, "trainer check throws")
eq(boot(trainerGame({ GetNumTrainerServices = function() return 0 end })).trainer(), nil, "services not loaded yet")
eq(boot(trainerGame({ GetTrainerServiceSkillLine = function() return nil end })).trainer(), nil, "no profession lines")
eq(boot(trainerGame({ GetTrainerServiceSkillLine = function() return "" end })).trainer(), nil, "empty profession names")
eq(boot(trainerGame({ GetNumTrainerServices = boom })).trainer(), nil, "service count throws")
eq(table.concat(boot(trainerGame({ GetTrainerServiceSkillLine = function(i) if i == 1 then error("x") end return "Mining" end })).trainer().trades, ","), "Mining", "one unreadable service skipped")
eq(boot(trainerGame({ UnitGUID = function() return "Player-0-0-0-0-0-0" end })).trainer(), nil, "not a creature")
eq(boot({}).trainer(), nil, "nothing available")
-- Why nothing is learned, for the debug log.
eq(select(2, boot(trainerGame({ IsTradeskillTrainer = function() return false end })).trainer()), "not a profession trainer", "class trainer: why")
eq(select(2, boot(trainerGame({ IsTradeskillTrainer = function() return nil end })).trainer()), "not a profession trainer", "an older client's nil: a class trainer too")
eq(select(2, boot(trainerGame({ IsTradeskillTrainer = boom })).trainer()), "the game cannot tell whether it is a profession trainer", "check throws: unknown, its own why")
eq(select(2, boot(trainerGame({ IsTradeskillTrainer = false })).trainer()), "the game cannot tell whether it is a profession trainer", "check missing: unknown, its own why")
eq(select(2, boot(trainerGame({ UnitGUID = function() return "Player-0-0-0-0-0-0" end })).trainer()), "the trainer cannot be identified", "not a creature: why")
eq(select(2, boot(trainerGame({ GetNumTrainerServices = function() return 0 end })).trainer()), "no profession services listed yet", "no services yet: why")

-- Ammo buying on both API shapes: Classic Era (global functions, positional returns) and the newer
-- client (C_Container / C_MerchantFrame tables).
local ARROW, OTHER = 2515, 3030 -- item ids; class 6, subclass 2
local merchantLines = { { "Rough Arrow", 100, 200, -1, false, ARROW }, { "Gold Thing", 5, 1, -1, true, 9 } }
local function ammoGame(modern)
    local g = {
        NUM_BAG_SLOTS = 4,
        GetMerchantNumItems = function() return #merchantLines end,
        GetMerchantItemLink = function(i) return "|cff|Hitem:" .. merchantLines[i][6] .. "::|h[x]|h|r" end,
        GetItemInfoInstant = function(id) return id, "", "", "", "", id == 9 and 2 or 6, 2 end,
        BuyMerchantItem = function() end,
    }
    local bag1 = { { ARROW, 50 }, nil, { OTHER, 10 } } -- slot 2 empty
    local function numSlots(b) return b == 1 and 3 or 0 end
    local function free(b) if b == 1 then return 1, 1 end return 0, 0 end -- bag 1 is a quiver
    local function info(b, slot) local x = b == 1 and bag1[slot]; return x end
    local function itemInfo() return "n", "l", 1, 1, 5, "", "", 200 end -- min level 5, stack 200
    if modern then
        g.C_Container = { GetContainerNumSlots = numSlots, GetContainerNumFreeSlots = free,
            GetContainerItemInfo = function(b, slot) local x = info(b, slot); return x and { itemID = x[1], stackCount = x[2] } end }
        g.C_Item = { GetItemInfo = itemInfo }
        g.C_MerchantFrame = { GetItemInfo = function(i)
            local m = merchantLines[i]
            return { name = m[1], price = m[2], stackCount = m[3], numAvailable = m[4], hasExtendedCost = m[5] }
        end }
    else
        g.GetContainerNumSlots, g.GetContainerNumFreeSlots, g.GetItemInfo = numSlots, free, itemInfo
        g.GetContainerItemInfo = function(b, slot) local x = info(b, slot); if x then return "tex", x[2] end end
        g.GetContainerItemID = function(b, slot) local x = info(b, slot); return x and x[1] end
        g.GetMerchantItemInfo = function(i)
            local m = merchantLines[i]
            return m[1], "tex", m[2], m[3], m[4], true, m[5]
        end
    end
    return g
end
for _, modern in ipairs({ false, true }) do
    local label = modern and "newer client: " or "Classic Era: "
    local A = boot(ammoGame(modern))
    local offers = A.merchantAmmo()
    eq(#offers, 1, label .. "gold-only ammo listed, extended-cost line skipped")
    local o = offers[1]
    eq(o.id .. "/" .. o.price .. "/" .. o.batch .. "/" .. o.minLevel .. "/" .. o.kind .. "/" .. o.index, ARROW .. "/100/200/5/arrow/1", label .. "offer fields")
    -- slots: 50 of the arrow (150 room), one empty (200), one other ammo (0)
    eq(A.ammoSpace(ARROW, "arrow"), 350, label .. "room in the quiver")
    eq(A.ammoSpace(ARROW, "bullet"), 0, label .. "bags readable but no pouch: no room")
end
eq(boot({}).merchantAmmo(), nil, "no merchant API: unknown")
-- Classic Era clients that return the longer list (isPurchasable before isUsable): extended cost is the 8th value.
do
    local g = ammoGame(false)
    g.GetMerchantItemInfo = function(i)
        local m = merchantLines[i]
        return m[1], "tex", m[2], m[3], m[4], true, true, m[5], 0, 0
    end
    local offers = boot(g).merchantAmmo()
    eq(#offers .. "/" .. offers[1].id, "1/" .. ARROW, "longer list: usable gold item kept, extended-cost line skipped")
    g.GetMerchantItemInfo = function(i)
        local m = merchantLines[i]
        return m[1], "tex", m[2], m[3], m[4], true, true, true, 0, 0
    end
    eq(#boot(g).merchantAmmo(), 0, "longer list: an arrow paid with more than gold is left out")
end
-- A required level not loaded yet: the offer has no level and the item counts as not loaded.
do
    local g = ammoGame(false)
    g.GetItemInfo = function() return nil end
    local A = boot(g)
    A.resetItemData()
    local offers = A.merchantAmmo()
    eq(tostring(offers[1].minLevel) .. "/" .. tostring(A.missingItems() and A.missingItems()[ARROW]), "nil/true", "level not loaded: missing item")
end

-- Reagent buying on both API shapes: the merchant's class reagents (never display-only items or
-- items paid with more than gold), the general bag slots and the stack size.
local reagentLines = { { "Arcane Powder", 100, 1, -1, false, 17020 }, { "Soul Shard", 1, 1, -1, false, 6265 },
    { "Rune of Portals", 5, 1, -1, true, 17032 }, { "Rough Arrow", 100, 200, -1, false, ARROW }, { "Rune of Teleportation", 1000, 1, 5, false, 17031 } }
local function reagentGame(modern, over)
    local g = ammoGame(modern)
    g.GetMerchantNumItems = function() return #reagentLines end
    g.GetMerchantItemLink = function(i) return "|cff|Hitem:" .. reagentLines[i][6] .. "::|h[x]|h|r" end
    g.GetMerchantItemMaxStack = function() return 20 end
    local function info(i)
        local m = reagentLines[i]
        return m[1], m[2], m[3], m[4], m[5]
    end
    if modern then
        g.C_MerchantFrame = { GetItemInfo = function(i)
            local n, p, b, s, x = info(i)
            return { name = n, price = p, stackCount = b, numAvailable = s, hasExtendedCost = x }
        end }
    else
        g.GetMerchantItemInfo = function(i) local n, p, b, s, x = info(i); return n, "tex", p, b, s, true, x end
    end
    -- Backpack (bag 0): general, slots { AP x5, empty }; bag 1 a quiver (left out); bag 2 general, { empty }.
    local bags = { [0] = { { 17020, 5 }, false }, [2] = { false } }
    local function numSlots(b) if b == 1 then return 3 end return bags[b] and #bags[b] or 0 end
    local function free(b) if b == 1 then return 1, 1 end return 1, 0 end
    local function slot(b, s) local x = bags[b] and bags[b][s]; return x or nil end
    if modern then
        g.C_Container = { GetContainerNumSlots = numSlots, GetContainerNumFreeSlots = free,
            GetContainerItemInfo = function(b, s) local x = slot(b, s); return x and { itemID = x[1], stackCount = x[2] } end }
    else
        g.GetContainerNumSlots, g.GetContainerNumFreeSlots = numSlots, free
        g.GetContainerItemInfo = function(b, s) local x = slot(b, s); if x then return "tex", x[2] end end
        g.GetContainerItemID = function(b, s) local x = slot(b, s); return x and x[1] end
    end
    for k, v in pairs(over or {}) do g[k] = v end
    return g
end
for _, modern in ipairs({ false, true }) do
    local label = modern and "newer client: " or "Classic Era: "
    local A = boot(reagentGame(modern))
    local offers = A.merchantReagents()
    local ids = {}
    for _, o in ipairs(offers) do ids[#ids + 1] = o.id end
    eq(table.concat(ids, ","), "17020,17031", label .. "class reagents only: no display-only item, no extended cost, no ammo")
    local o = offers[2]
    eq(o.index .. "/" .. o.name .. "/" .. o.price .. "/" .. o.batch .. "/" .. o.stock .. "/" .. o.maxBuy, "5/Rune of Teleportation/1000/1/5/20", label .. "offer fields")
    local s = A.bagSlots()
    eq(#s, 3, label .. "backpack and the general bag, not the quiver")
    eq(s[1][1] .. "x" .. s[1][2] .. "," .. tostring(s[2]) .. "," .. tostring(s[3]), "17020x5,false,false", label .. "slot contents")
    eq(A.stackSize(17020), 200, label .. "stack size from item info")
end
eq(boot({}).merchantReagents(), nil, "no merchant API: unknown")
eq(boot(reagentGame(false, { GetMerchantItemMaxStack = false })).merchantReagents()[1].maxBuy, nil, "no max-stack function: maxBuy unknown")
eq(boot(reagentGame(false, { GetMerchantItemMaxStack = boom })).merchantReagents()[1].maxBuy, nil, "max stack throws: unknown")
eq(boot({}).bagSlots(), nil, "no bag API: unknown")
eq(boot(reagentGame(false, { GetContainerNumFreeSlots = function(b) if b == 0 then error("x") end return 1, 0 end })).bagSlots(), nil, "backpack unreadable: unknown")
eq(#boot(reagentGame(false, { GetContainerNumFreeSlots = function(b) if b == 2 then error("x") end return 1, b == 1 and 1 or 0 end })).bagSlots(), 2, "a bag of unknown kind is left out")
eq(boot(reagentGame(false, { GetContainerItemInfo = boom, GetContainerItemID = boom })).bagSlots(), nil, "a slot unreadable: unknown")
-- petDiet: the family id (second value of UnitCreatureFamily) maps to diets; no text is read.
-- Both APIs must prove a gold-only offer before either purchase path sees it.
for _, modern in ipairs({ false, true }) do
    for _, row in ipairs({ { nil, 1, false }, { 100, nil, false }, { 100, 0, false }, { 100, 1.5, false },
            { -1, 1, false }, { "1", 1, false }, { 100, 1 }, { 100, 1, true } }) do
        local g = reagentGame(modern)
        if modern then
            g.C_MerchantFrame.GetItemInfo = function()
                return { price = row[1], stackCount = row[2], hasExtendedCost = row[3] }
            end
        else
            g.GetMerchantItemInfo = function() return "item", "tex", row[1], row[2], -1, true, row[3] end
        end
        local a = boot(g)
        eq(#a.merchantAmmo(), 0, "unsafe ammo offer")
        eq(#a.merchantReagents(), 0, "unsafe reagent offer")
    end
end

local function dietNames(d) local n = {} for k in pairs(d or {}) do n[#n + 1] = k end table.sort(n) return table.concat(n, ",") end
eq(dietNames(boot({ UnitCreatureFamily = function() return "Cat", 2 end }).petDiet()), "Fish,Meat", "Cat: Meat and Fish")
eq(dietNames(boot({ UnitCreatureFamily = function() return "Bär", 4 end }).petDiet()), "Bread,Cheese,Fish,Fruit,Fungus,Meat", "a localized name changes nothing")
eq(boot({ UnitCreatureFamily = function() end }).petDiet(), nil, "no pet: nothing returned")
eq(boot({ UnitCreatureFamily = function() return "Cat" end }).petDiet(), nil, "no id: no diet")
eq(boot({ UnitCreatureFamily = function() return "Dragonkin", 99999 end }).petDiet(), nil, "unknown family: no diet")
eq(boot({ UnitCreatureFamily = function() return "Moth", 10 end }).petDiet(), nil, "family that eats nothing: no diet")
eq(boot({ UnitCreatureFamily = boom }).petDiet(), nil, "throws: no diet")
eq(boot({}).petDiet(), nil, "missing: no diet")
-- playSound: one guarded call; a bad id, a missing call and a throwing call are all quiet.
do
    local played = {}
    local a = boot({ PlaySound = function(id) played[#played + 1] = id end })
    a.playSound(3081)
    a.playSound(nil)
    a.playSound("3081")
    eq(table.concat(played, ","), "3081", "only a number is played")
    local b, be = boot({})
    b.playSound(3081)
    b.playSound(3081)
    eq(#be, 1, "a missing PlaySound is reported once")
    local c, ce = boot({ PlaySound = boom })
    c.playSound(3081)
    eq(#ce, 1, "a throwing PlaySound is reported and skipped")
end
-- playSound with a file: PlaySoundFile for a path or file id; nothing else.
do
    local files = {}
    local a, ae = boot({ PlaySoundFile = function(f) files[#files + 1] = tostring(f) end, PlaySound = function() files[#files + 1] = "kit" end })
    a.playSound("Sound\\horn.ogg", true)
    a.playSound(12345, true)
    a.playSound(nil, true)
    a.playSound({}, true)
    eq(table.concat(files, ","), "Sound\\horn.ogg,12345", "a file plays with PlaySoundFile, never PlaySound")
    local b, be = boot({})
    b.playSound("x.ogg", true)
    eq(#be, 1, "a missing PlaySoundFile is reported and skipped")
end
-- LibSharedMedia: read only when another addon provides it.
do
    local hash = { ["Bell"] = "b.ogg", ["air horn"] = "h.ogg", None = "none.ogg", [7] = "odd" }
    local lsm = { HashTable = function(self, kind) return kind == "sound" and hash or nil end,
        Fetch = function(self, kind, name, quiet) return kind == "sound" and quiet == true and hash[name] or nil end }
    local stub = function(major, silent) if major == "LibSharedMedia-3.0" and silent then return lsm end end
    local a = boot({ LibStub = stub })
    eq(table.concat(a.mediaSounds(), ","), "air horn,Bell", "sorted ignoring case, None and odd keys left out")
    eq(a.mediaSound("Bell") .. "/" .. tostring((a.mediaSound("Gone"))), "b.ogg/nil", "a shared file by name; nil when not shared")
    local none = boot({ LibStub = function() return nil end })
    eq(tostring((none.mediaSounds())) .. "/" .. tostring((none.mediaSound("bell"))), "nil/nil", "library missing")
    local nostub = boot({ LibStub = false })
    eq(tostring((nostub.mediaSounds())), "nil", "LibStub missing")
    local bad = boot({ LibStub = function() return { HashTable = function() error("x") end, Fetch = function() error("x") end } end })
    eq(tostring((bad.mediaSounds())) .. "/" .. tostring((bad.mediaSound("bell"))), "nil/nil", "a throwing library gives nothing")
end
local pd, pe = boot({})
pd.petDiet()
eq(#pe, 1, "a missing call is reported once")

local sc = boot(reagentGame(false)).supplyCounts()
eq(sc[17020], 5, "supply counts: the 17020 stack in the backpack")
eq(sc[99999], nil, "only supply ids are counted")
eq(boot({}).supplyCounts(), nil, "no bag API: unknown, never zero")
-- covers: Supplies in the reagent bag
do
    local function game(over)
        local g = { NUM_BAG_SLOTS = 4, NUM_REAGENTBAG_SLOTS = 1,
            GetContainerNumSlots = function(b) return b == 0 and 2 or b == 5 and 3 or 0 end,
            GetContainerNumFreeSlots = function(b) return b == 0 and 1 or b == 5 and 2 or 0, 0 end,
            GetContainerItemInfo = function(b, s) if s == 1 and (b == 0 or b == 5) then return "tex", b == 5 and 7 or 5 end end,
            GetContainerItemID = function(b, s) if s == 1 and (b == 0 or b == 5) then return 17020 end end }
        for k, v in pairs(over or {}) do g[k] = v end
        return boot(reagentGame(false, g))
    end
    eq(game().supplyCounts()[17020], 12, "the reagent bag counts as carried")
    eq(#game().bagSlots(), 2, "the reagent bag is never room for a purchase")
    eq(game().freeSlots(), 1, "nor free bag space")
    eq(game({ NUM_REAGENTBAG_SLOTS = 0 }).supplyCounts()[17020], 5, "a client without the bag reads only the others")
    eq(game({ GetContainerNumSlots = function(b) if b == 5 then error("x") end return b == 0 and 2 or 0 end }).supplyCounts(), nil,
        "reagent bag unreadable: unknown, never low")
end
-- covers: No auction house for Self-Found characters
eq(boot({ C_PlayerInfo = { IsSelfFoundActive = function() return true end } }).selfFound(), true, "Self-Found")
eq(boot({ C_PlayerInfo = { IsSelfFoundActive = function() return false end } }).selfFound(), false, "not Self-Found")
eq(boot({ C_PlayerInfo = { IsSelfFoundActive = boom } }).selfFound(), nil, "check throws: unknown")
eq(boot({ C_PlayerInfo = {} }).selfFound(), nil, "no function: unknown")
eq(boot({}).selfFound(), nil, "no API: unknown")
eq(boot(reagentGame(false, { GetContainerItemInfo = boom, GetContainerItemID = boom })).supplyCounts(), nil, "a slot unreadable: unknown")
eq(boot({}).stackSize(17020), nil, "no item info: stack unknown")
eq(boot({ GetItemInfo = function() return "n" end }).stackSize(17020), nil, "item info without a stack: unknown")
local calls = {}
local Ab = boot({ BuyMerchantItem = function(...) calls[#calls + 1] = select("#", ...) .. ":" .. table.concat({ ... }, ",") end })
eq(tostring((Ab.buyMerchantItem(3))) .. "/" .. tostring((Ab.buyMerchantItem(4, 17))), "true/true", "a call the game took returns true")
eq(table.concat(calls, " "), "1:3 2:4,17", "one batch, or a quantity of single items")
eq(boot({}).buyMerchantItem(1), nil, "no BuyMerchantItem: nil, not false")
eq(boot({ BuyMerchantItem = boom }).buyMerchantItem(1, 5), nil, "buying throws: no error")
eq(boot(ammoGame(false)).level(), nil, "no UnitLevel: unknown")

-- screenMessage: silent text in a frame of our own, about five seconds, replaced by a newer message.
local function noticeGame()
    local made = { frames = 0 }
    local function frame()
        local f = { shown = false, strata = nil }
        function f:SetSize() end
        function f:SetWidth() end
        function f:SetHeight() end
        function f:SetTextColor() end
        function f:GetStringHeight() return 24 end
        function f:SetPoint() end
        function f:SetFrameStrata(s) self.strata = s end
        function f:EnableMouse(on) self.mouse = on end
        function f:CreateFontString() self.fontString = frame(); return self.fontString end
        function f:SetText(t) self.shownText = t end
        function f:SetScript(ev, fn) self.scripts = self.scripts or {}; self.scripts[ev] = fn end
        function f:Show() self.shown = true end
        function f:Hide() self.shown = false end
        return f
    end
    made.game = { UIParent = {GetWidth=function() return 980 end}, CreateFrame = function() made.frames = made.frames + 1; made.frame = frame(); return made.frame end }
    return made
end
local function tick(f, seconds) if f.shown then f.scripts.OnUpdate(f, seconds) end end

local m = noticeGame()
local aS, eS = boot(m.game)
aS.screenMessage("Go to Old|Name")
eq(m.frame.fontString.shownText, "Go to Old||Name", "text drawn with the pipe doubled")
eq(m.frame.shown, true, "visible")
eq(m.frame.mouse, false, "never takes the mouse")
tick(m.frame, 4.9)
eq(m.frame.shown, true, "still visible just under five seconds")
tick(m.frame, 0.2)
eq(m.frame.shown, false, "gone after about five seconds")
aS.screenMessage("again")
eq(m.frame.shown, true, "a later message shows again")
eq(m.frames, 1, "one frame, reused")
tick(m.frame, 3)
aS.screenMessage("newer")
eq(m.frame.fontString.shownText, "newer", "a newer message replaces the text")
tick(m.frame, 3)
eq(m.frame.shown, true, "the newer message has its own full time")
tick(m.frame, 2.1)
eq(m.frame.shown, false, "and then goes")
eq(#eS, 0, "no error reported")

local aU, eU = boot({ UIErrorsFrame = { AddMessage = function() error("not this frame") end }, UIParent = m.game.UIParent, CreateFrame = m.game.CreateFrame })
aU.screenMessage("x")
eq(#eU, 0, "the game's error frame is never used")

local aN, eN = boot({})
eq(aN.screenMessage("x"), nil, "no CreateFrame: nothing, no error raised")
eq(#eN, 1, "the missing frame is reported once")
aN.screenMessage("y")
eq(#eN, 1, "and not again")
local aT, eT = boot({ UIParent = {}, CreateFrame = boom })
eq(aT.screenMessage("x"), nil, "throwing CreateFrame: nothing, no error raised")
eq(#eT, 1, "the failure is reported")

-- instanceType: none, party, raid or pvp; unknown is nil, never "none".
local function inst(inside, kind) return boot({ IsInInstance = function() return inside, kind end }).instanceType() end
eq(inst(false, "none"), "none", "open world")
eq(inst(true, "party"), "party", "dungeon")
eq(inst(true, "raid"), "raid", "raid")
eq(inst(true, "pvp"), "pvp", "battleground")
eq(inst(true, "arena"), "pvp", "an arena counts as pvp")
eq(inst(true, "scenario"), "party", "another kind of instance counts as a dungeon")
eq(inst(false, nil), "none", "not inside and no kind given: open world")
eq(inst(nil, nil), nil, "the game says nothing: unknown")
local aI, eI = boot({})
eq(aI.instanceType(), nil, "missing IsInInstance: unknown")
eq(#eI, 1, "missing reported once")
eq(boot({ IsInInstance = boom }).instanceType(), nil, "throwing: unknown")

-- bindLocation: the name, or nil.
eq(boot({ GetBindLocation = function() return "Goldshire" end }).bindLocation(), "Goldshire", "bind name")
eq(boot({ GetBindLocation = function() return "" end }).bindLocation(), nil, "empty name: unknown")
eq(boot({ GetBindLocation = function() return nil end }).bindLocation(), nil, "no name: unknown")
eq(boot({ GetBindLocation = boom }).bindLocation(), nil, "throwing: unknown")
eq(boot({}).bindLocation(), nil, "missing: unknown")

-- shiftDown.
eq(boot({ IsShiftKeyDown = function() return true end }).shiftDown(), true, "shift held")
eq(boot({ IsShiftKeyDown = function() return 1 end }).shiftDown(), true, "numeric true")
eq(boot({ IsShiftKeyDown = function() return false end }).shiftDown(), false, "shift not held")
eq(boot({ IsShiftKeyDown = boom }).shiftDown(), nil, "throwing: unknown")
eq(boot({}).shiftDown(), nil, "missing: unknown")

-- Colour picker: newer clients take one table, older ones are set up field by field. Missing or
-- throwing: nothing opens, nil, one report.
local function picker(newStyle, throws)
    local f = { shown = false, rgb = { 0, 0, 0 } }
    function f:GetColorRGB() return self.rgb[1], self.rgb[2], self.rgb[3] end
    if newStyle then
        function f:SetupColorPickerAndShow(info)
            if throws then error("kaboom", 0) end
            self.info, self.shown = info, true
            self.rgb = { info.r, info.g, info.b }
        end
    else
        function f:SetColorRGB(r, g, b) if throws then error("kaboom", 0) end self.rgb = { r, g, b } end
        function f:Show() self.shown = true end
    end
    return f
end
eq(boot({ ColorPickerFrame = picker(true) }).hasColorPicker(), true, "colour picker present")
eq(boot({}).hasColorPicker(), nil, "no colour picker: nil")
eq(boot({ CreateSettingsButtonInitializer = function() end }).hasSettingsButton(), true, "settings button maker present")
eq(boot({}).hasSettingsButton(), nil, "no settings button maker: nil")
eq(boot({ ColorPickerFrame = { SetupColorPickerAndShow = function() end, GetPreviousValues = function() end } }).hasSwatchPicker(), true, "picker takes the settings swatch's calls")
eq(boot({ ColorPickerFrame = { SetupColorPickerAndShow = function() end } }).hasSwatchPicker(), nil, "no GetPreviousValues: nil")
eq(boot({ ColorPickerFrame = { GetPreviousValues = function() end } }).hasSwatchPicker(), nil, "no SetupColorPickerAndShow: nil")
eq(boot({}).hasSwatchPicker(), nil, "no picker: nil")
for _, newStyle in ipairs({ true, false }) do
    local frame = picker(newStyle)
    local Ap = boot({ ColorPickerFrame = frame })
    local got = {}
    eq(Ap.pickColor(0.2, 0.4, 0.6, function(r, g, b) got[#got + 1] = r .. "," .. g .. "," .. b end), true, "picker opened: " .. tostring(newStyle))
    eq(frame.shown, true, "and shown")
    eq(table.concat(frame.rgb, ","), "0.2,0.4,0.6", "at the colour given")
    local swatch = newStyle and frame.info.swatchFunc or frame.func
    local cancel = newStyle and frame.info.cancelFunc or frame.cancelFunc
    local hasOpacity; if newStyle then hasOpacity = frame.info.hasOpacity else hasOpacity = frame.hasOpacity end
    eq(hasOpacity, false, "no opacity in the picker: that is its own setting")
    frame.rgb = { 1, 0, 0.5 }; swatch()
    eq(got[1], "1,0,0.5", "a colour tried is passed on")
    cancel()
    eq(got[2], "0.2,0.4,0.6", "cancel goes back to the starting colour")
    frame.GetColorRGB = boom; swatch()
    eq(#got, 2, "a picker that cannot say its colour changes nothing")
end
local Am, errm = boot({})
eq(Am.pickColor(0, 0, 0, function() end), nil, "no picker: nil")
eq(errm[1], "ColorPickerFrame: missing", "and reported")
for _, newStyle in ipairs({ true, false }) do
    local At, errt = boot({ ColorPickerFrame = picker(newStyle, true) })
    eq(At.pickColor(0, 0, 0, function() end), nil, "throwing picker: nil")
    eq(errt[1], "ColorPickerFrame: kaboom", "and reported")
end

-- externalVendors: the optional NorgannonDB addon, read for the maps asked for.
local function fakeNG(over)
    local npcs = {
        [10] = { name = "Arrow Seller", flags = 4 + 16384, reaction = "A", spawns = { [616] = { { 70.85, 50.79 } } }, sells = { [2512] = 1 } },
        [11] = { name = "Bullet Horde", flags = 4, reaction = "H", spawns = { [616] = { { 10, 20 } } }, sells = { [2516] = 1 } },
        [12] = { name = "Reagents", flags = 4, reaction = "AH", spawns = { [616] = { { 30, 40 } }, [620] = { { 30, 40 } } }, sells = { [17020] = 1, [200] = 1 } },
        [13] = { name = "Hostile", flags = 4, spawns = { [616] = { { 5, 5 } } }, sells = {} },
        [14] = { name = "Elsewhere", flags = 4, reaction = "AH", spawns = { [1429] = { { 50, 50 } } }, sells = {} },
        [15] = { name = "Subzone Only", flags = 4, reaction = "AH", spawns = { [9999] = { { 50, 50 } } }, sells = {} },
        [16] = { flags = 4, spawns = { [616] = { { 1, 1 } } } },
        [17] = { name = "Instance", flags = 4, reaction = "AH", spawns = { [616] = { { -1, -1 } } }, sells = {} },
        [19] = { name = "Origin", flags = 4, reaction = "AH", spawns = { [616] = { { 0, 0 } } }, sells = {} },
        [18] = { name = "Not In Vendor List", flags = 0, reaction = "AH", spawns = { [616] = { { 2, 2 } } } },
    }
    local ng = {
        schema = { major = 1, minor = 5 },
        zones = { [616] = { uiMapId = 2482 }, [1429] = { uiMapId = 1429 }, [9999] = { parent = 616 }, [620] = { uiMapId = 2482 }, [621] = { uiMapId = 2482 } },
        index = { zones = { [616] = { npcs = { 10, 11, 12, 13, 16, 17, 18, 19 } }, [1429] = { npcs = { 14 } }, [9999] = { npcs = { 15 } }, [620] = { npcs = { 12 } }, [621] = { npcs = { 10, 12 } } } },
        categories = { vendor = { npcs = { [10] = "A", [11] = "H", [12] = "AH", [13] = true, [14] = "AH", [15] = "AH", [16] = true, [17] = "AH", [19] = true } } },
        RequireSchema = function(self, major, minor) return major == 1 and minor <= self.schema.minor end,
        Peek = function(_, kind, id) return kind == "npcs" and npcs[id] or nil end,
    }
    for k, v in pairs(over or {}) do ng[k] = v end
    return ng
end
local function extGame(ng)
    return { NorgannonDB = ng, GetItemInfoInstant = function(id)
        if id == 2512 then return id, "", "", "", 0, 6, 2 end
        if id == 2516 then return id, "", "", "", 0, 6, 3 end
        return id, "", "", "", 0, 0, 0
    end }
end
local five = { [2482] = true, [2548] = true }
local xl, xskipped, xschema = boot(extGame(fakeNG())).externalVendors(five)
local xby = {}
for _, v in ipairs(xl) do xby[v[1]] = v end
eq(xschema, "1.5", "schema reported")
eq(#xl, 4, "four vendors on the maps asked for (10, 11, 12, 13)")
eq(xskipped, 3, "no name (16), no position (17) and (0, 0) (19) skipped; unlisted (18) and other map and sub-zone not counted")
eq(xby[10][3], 2482, "zone area becomes its UiMap")
eq(math.abs(xby[10][4] - 0.7085) < 1e-9 and math.abs(xby[10][5] - 0.5079) < 1e-9, true, "percent becomes 0 to 1")
eq(xby[10][6], 1, "reaction A is Alliance")
eq(xby[11][6], 2, "reaction H is Horde")
eq(xby[12][6], 0, "reaction AH is both")
eq(xby[13][6], 0, "hostile to both: both")
eq(xby[10][7], true, "repair flag")
eq(xby[11][7], false, "no repair flag")
eq(xby[10][8], 1, "arrows")
eq(xby[11][8], 2, "bullets")
eq(xby[12][8], 0, "no ammo")
eq(xby[12][9] > 0, true, "reagent stock gives a reagent mask")
eq(xby[12][10] > 0, true, "supply stock gives a supply mask")
eq(xby[10][9], 0, "no reagents")
eq(xby[14], nil, "a vendor on another map is not read")
eq(xby[15], nil, "a sub-zone vendor is not read")
eq(xby[18], nil, "not in the vendor list: not read")
-- Trainers: those in NorgannonDB's trainer list whose title gives a tier, with the professions of
-- the recipes they teach, named in the player's language; any map.
do
    local tnpcs = {
        [30] = { name = "Smith", subName = "Expert Blacksmith", reaction = "A", spawns = { [1429] = { { 40, 60 } } } },
        [31] = { name = "Master", subName = "Master Blacksmith", reaction = "AH", spawns = { [616] = { { 10, 20 } } } },
        [32] = { name = "Gnome", subName = "Master Gnome Engineer", reaction = "A", spawns = { [1429] = { { 5, 5 } } } },
        [33] = { name = "Nowhere", subName = "Artisan Tailor", reaction = "H", spawns = { [9999] = { { 5, 5 } } } },
        [34] = { name = "Not Listed", subName = "Expert Tailor", reaction = "H", spawns = { [1429] = { { 5, 5 } } } },
    }
    local ng = fakeNG({
        categories = { vendor = { npcs = {} }, trainer = { npcs = { [30] = "A", [31] = "AH", [32] = "A", [33] = "H" } } },
        recipes = { [1] = { skill = 164, trainers = { [30] = 10, [31] = 10 } }, [2] = { skill = 202, trainers = { [32] = 10 } },
                    [3] = { skill = 197, trainers = { [33] = 10, [34] = 10 } } },
        Peek = function(_, kind, id) return kind == "npcs" and tnpcs[id] or nil end,
        L = function(_, kind, id, field)
            if kind == "professions" then return ({ [164] = "Schmiedekunst", [202] = "Ingenieurskunst", [197] = "Schneiderei" })[id] end
            if kind == "npcs" then return id == 30 and "Schmied" or nil end
        end,
    })
    local tl = boot(extGame(ng)).externalTrainers()
    local tby = {}
    for _, t in ipairs(tl) do tby[t[1]] = t end
    eq(tby[30] and tby[30][7]["Schmiedekunst"], 2, "Expert Blacksmith teaches up to Journeyman, under the localized profession name")
    eq(tby[30][2] .. ":" .. tby[30][3] .. ":" .. tby[30][4] .. ":" .. tby[30][6], "Schmied:1429:0.4:1", "localized name, map, position, faction")
    eq(tby[31] and tby[31][7]["Schmiedekunst"], 4, "Master Blacksmith teaches Artisan")
    eq(tby[31][6], 0, "both factions")
    eq(tby[32], nil, "a specialization master has no tier: left out")
    eq(tby[33], nil, "no usable map position: left out")
    eq(tby[34], nil, "not in the trainer list: left out")
    eq(boot(extGame(fakeNG())).externalTrainers(), nil, "no trainer data: nil")
    eq(boot({}).externalTrainers(), nil, "addon missing: nil")
end

-- Unavailable or unreadable: nil, never an error.
eq(boot({}).externalVendors(five), nil, "addon missing: nil")
A, errs = boot({})
A.externalVendors(five)
eq(#errs, 0, "addon missing is not an error")
eq(boot(extGame(fakeNG({ schema = { major = 1, minor = 3 } }))).externalVendors(five), nil, "schema too old: nil")
eq(boot(extGame(fakeNG({ RequireSchema = function() return false, "no" end }))).externalVendors(five), nil, "RequireSchema false: nil")
A, errs = boot(extGame(fakeNG({ RequireSchema = boom })))
eq(A.externalVendors(five), nil, "RequireSchema throws: nil")
eq(#errs, 1, "and reported once")
A, errs = boot(extGame(fakeNG({ Peek = boom })))
local bl, bs = A.externalVendors(five)
eq(#bl, 0, "Peek throws: no vendors")
eq(bs, 7, "every candidate counted as skipped")
for label, over in pairs({ zones = { zones = false }, vendorCategory = { categories = {} }, index = { index = {} }, noRequire = { RequireSchema = false } }) do
    A, errs = boot(extGame(fakeNG(over)))
    local nl, why = A.externalVendors(five)
    eq(nl, nil, label .. ": nil")
    eq(why, "unsupported", label .. ": installed but unsupported")
    eq(#errs, 0, label .. ": no error logged")
end
eq(select(2, boot(extGame(fakeNG({ schema = { major = 1, minor = 3 } }))).externalVendors(five)), "unsupported", "old schema: unsupported")
eq(select(2, boot({}).externalVendors(five)), nil, "missing: no reason")
local none = boot(extGame(fakeNG())).externalVendors({})
eq(#none, 0, "no maps asked for: no vendors")

-- Secret values: type() says "string" or "number", and any use raises an error, as in a dungeon.
do
    local real = type
    local function hidden(kind)
        local function used() error("attempt to use a secret " .. kind .. " value", 2) end
        return setmetatable({}, { kind = kind, __index = used, __lt = used, __le = used, __concat = used, __add = used, __tostring = used })
    end
    local function kindOf(v) local m = real(v) == "table" and getmetatable(v); return real(m) == "table" and rawget(m, "kind") or nil end
    local function game(over)
        local g = { type = function(v) return kindOf(v) or real(v) end, issecretvalue = function(v) return kindOf(v) ~= nil end,
            UnitGUID = function() return "Creature-0-4372-0-55-1234-0000A1B2C3" end, UnitName = function() return "Fresh Vendor" end,
            UnitReaction = function() return 5 end, UnitFactionGroup = function() return "Horde" end }
        for k, v in pairs(over or {}) do g[k] = v end
        return boot(g)
    end
    local text, number = hidden("string"), hidden("number")
    local function gives(v) return function() return v end end
    eq((game().npc("nameplate5")), 1234, "readable: as before")
    eq(game({ UnitGUID = gives(text) }).npc("nameplate5"), nil, "secret GUID")
    eq(game({ UnitName = gives(text) }).npc("nameplate5"), nil, "secret name")
    eq(game({ UnitGUID = gives(text) }).merchantGUID(), nil, "secret merchant GUID")
    eq(game({ UnitReaction = gives(number) }).canTrade("target"), nil, "secret reaction: unknown, not hostile")
    eq(game().factionId("npc"), 2, "readable faction")
    eq(game({ UnitFactionGroup = gives(text) }).factionId("npc"), nil, "secret faction: unknown, not neutral")
    eq(game({ UnitFactionGroup = gives(text) }).auctioneer(), nil, "an auctioneer of unknown faction is not learned")
    eq(game({ UnitFactionGroup = gives(text) }).merchant(), nil, "nor a merchant")
    local pet, _, petNs = game({ UnitCreatureFamily = function() return text, number end })
    petNs.Supplies.FamilyDiets = function() error("a secret family was looked up") end
    eq(pet.petDiet(), nil, "secret pet family: never looked up")
    local class = game({ UnitClass = function() return text, "MAGE" end })
    eq(class.classToken(), "MAGE", "a readable value after a secret one stays in its place")
end

H.done()
