-- Glue between the game and the pure modules. Game state is read only through ns.Adapter;
-- this file owns events, saved settings, the question dialog and the slash command.
local ADDON, ns = ...
local A = ns.Adapter
local L = ns.L

local DEFAULTS = { bagThreshold = 2, durThreshold = 20, ammoThreshold = 200, tradeThreshold = 10,
    bagEnabled = true, durEnabled = true, ammoEnabled = true, tradeEnabled = true, suppliesEnabled = true, reagentsEnabled = true,
    ammoBuyEnabled = true, ammoBuyPrompt = false, arrowGrade = "equipped", bulletGrade = "equipped",
    vendorMode = "ask", vendorPrefer = "map", autoNotice = true, reagentThreshold = 5,
    -- Reagent buying: off until the player turns it on, asks first, stocks up to 20 of each.
    reagentBuyEnabled = false, reagentBuyPrompt = true, reagentBuyTarget = 20,
    -- Status window: scale, background opacity (0 draws no background), text opacity and icon opacity
    -- are percentages; the background colour is "rrggbb". Black, the default, follows the theme.
    -- Row group modes are in cfg.hudRow (see init).
    hudLocked = false, hudScale = 100, hudAlpha = 100, hudTextAlpha = 100, hudIconAlpha = 100, hudColor = "000000", theme = "classic",
    instanceAnchor = "hearth", ahEnabled = false,
    -- Supplies: each switch is on, each threshold 5 (see Supplies.lua). suppliesEnabled is their master switch (the ammo switch does not affect them); each also has its own.
    foodEnabled = true, waterEnabled = true, petFoodEnabled = true, healthstoneRemind = true,
    foodThreshold = 5, waterThreshold = 5, petFoodThreshold = 5, remindSound = "whisper", navProvider = "auto" }
local POLL_SECONDS = 5
local WINDOW_DELAY = 0.25 -- one redraw of the status window this long after the first change

local POPUP = "CLOSESTVENDOR_CONFIRM"
local POPUP_AMMO, POPUP_REAGENTS = "CLOSESTVENDOR_CONFIRM_AMMO", "CLOSESTVENDOR_CONFIRM_REAGENTS"
local POPUP_MAP, POPUP_DIST = "CLOSESTVENDOR_CONFIRM_MAP", "CLOSESTVENDOR_CONFIRM_DISTANCE"
local decisions = ns.Decisions

local function closeQuestions()
    decisions.Close(POPUP); decisions.Close(POPUP_MAP); decisions.Close(POPUP_DIST)
end
local function routeOpen()
    return decisions.Shown(POPUP) or decisions.Shown(POPUP_MAP) or decisions.Shown(POPUP_DIST)
end

local DB, CHAR, controller, timerArmed, panel, log, runMerchantParts
local colorNote = "not registered" -- what Options said about the background colour control
local buckets, trainerBuckets, auctionBuckets = {}, {}, {}
local tracker, toast, sampleToast, notices, noticesWhy, windowDirty, skillCache, playerClass
local sampleToken, sampleKind = 0, nil

-- Print to chat. "|" starts an escape code in chat, so it is doubled in the text.
local function say(text)
    local lib = ns.LTTProvider and ns.LTTProvider(14, "FormatChatLine")
    local line = lib and lib.FormatChatLine(L["Closest Vendor"], text)
    print(line or ("[Closest Vendor] " .. text:gsub("|", "||")))
end

-- A merchant visit reads item data the game may not have loaded yet. A part (ammo, reagents) that
-- stopped for that, and asked and bought nothing, is run again when the game says the data arrived
-- (GET_ITEM_INFO_RECEIVED for one of the missing items), a few times at most; closing the merchant
-- window drops them.
local merchantActed, retryParts, retryItems, retries = false, {}, {}, 0
local waitParts = {} -- purchases that would ask while the other purchase question is open; they run after its answer
local MAX_RETRIES = 3
local pickGen = 0 -- bumped when test settings switch: a colour pick or a purchase answer begun before then does nothing

local function ask(which,text,data)
    local shown,why=decisions.Open(which,text,data)
    if not shown then
        if data.cancel then data.cancel() end
        say(why=="busy" and L["Finish the current question first. Try again to review this request."]
            or L["The question is unavailable. Nothing changed. Try again."])
    end
    return shown
end

-- Shortly after an answer, so the bags and money already show what it bought.
local function nextPurchase()
    if #waitParts == 0 then return end
    local function run()
        local names = waitParts
        waitParts = {}
        if #names > 0 then runMerchantParts(names) end
    end
    if not A.after(0.5, run) then run() end
end

local function askPurchase(which,area,text,accept,lines,current)
    local gen,merchant=pickGen,A.merchantGUID()
    local _,name=A.npc()
    local function check()
        if not merchant or merchant~=A.merchantGUID() or gen~=pickGen or A.inCombat() or not current() then return false end
        for _,line in ipairs(lines) do
            local o=line.offer
            if A.merchantItemId(o.index,o)~=o.id then return false end
        end
        return true
    end
    if not merchant then say(L["This merchant cannot be identified here. Nothing was bought."]) end
    local shown=merchant and ask(which,text,{lines=lines,vendor=name or L["Merchant"],check=check,
        accept=function() if check() then accept() end; nextPurchase() end,
        decline=function() if log then log.Add(area.."declined") end; nextPurchase() end})
    if log then log.Add(area .. (shown and "asked" or "FAILED: the question did not show")) end
end

-- What ns.Ammo needs when a merchant opens: all game reads and the purchase go through the Adapter.
-- A carried weapon unlocks the settings. Only an equipped weapon determines live ammo.
local AMMO_ENV = {
    kind = function() return (A.ammoStatus()) end,
    equippedID = A.equippedAmmoID,
    level = A.level,
    offers = A.merchantAmmo,
    money = A.money,
    space = A.ammoSpace,
    buy = function(...) merchantActed = true; return A.buyMerchantItem(...) end,
    say = say,
    log = function(text) if log then log.Add(text) end end,
    confirm = function(...) merchantActed = true; askPurchase(POPUP_AMMO, "ammo buy: ", ...) end,
    sells = A.merchantItemId,
}

-- Failures of guarded game calls go to the debug log (once per kind of failure).
A.onError = function(name, err)
    if log then log.Add("game call failed: " .. name .. ": " .. err) end
end

-- The optional NorgannonDB addon, read for vendors on the maps that are only in WoW Forever (Mount
-- Hyjal, Riverglades, Shen'dralas, Zephras Isle and the Darkspear Islands), and for profession
-- trainers whose title tells which tier they teach, on every map. Read after login, and again if
-- NorgannonDB finishes loading later; never on bag, merchant or movement events.
local EXTERNAL_MAPS = { [2482] = true, [2548] = true, [2652] = true, [2521] = true, [2665] = true, [2524] = true }
local external = { list = {}, skipped = 0, trainers = {}, trainerIds = {}, byId = {} }
local started = false

local function readExternal()
    local list, skipped, schema = A.externalVendors(EXTERNAL_MAPS)
    external = { list = list or {}, skipped = list and skipped or 0, schema = schema, unsupported = skipped == "unsupported",
                 trainers = list and A.externalTrainers() or {}, trainerIds = {}, byId = {} }
    for _, e in ipairs(external.trainers) do external.trainerIds[e[1]] = true end
    for _, e in ipairs(external.list) do external.byId[e[1]] = e end
end

-- What NorgannonDB gave, for the report and the CheckThat external entry.
local function externalText()
    if external.schema then
        return ("found, schema %s, %d vendors added, %d skipped, %d trainers with a tier"):format(external.schema, #external.list, external.skipped, #external.trainers)
    end
    return external.unsupported and "installed, but its data is not a supported schema" or "not found"
end

-- Trainer tiers are known (NorgannonDB gave trainers with titles), so Artisan is routed too.
local function trainerTiers() return #external.trainers > 0 end

-- Shipped, NorgannonDB and learned vendors, converted to world coordinates once and bucketed by continent.
local vendorIds = {} -- every npc id in the search pool, before the trade filter
local function rebuildBuckets()
    for k in pairs(buckets) do buckets[k] = nil end
    local known = {}
    for _, v in ipairs(ns.ShippedVendors or {}) do known[v[1]] = true end
    for _, v in ipairs(external.list) do known[v[1]] = true end
    local pool = ns.Discovery.Pool(ns.ShippedVendors or {}, external.list, DB.learned)
    vendorIds = {}
    for _, r in ipairs(pool) do vendorIds[r[1]] = true end
    local list = ns.Discovery.Tradable(pool, known, CHAR.standing)
    for _, r in ipairs(list) do
        local continent, wx, wy = A.toWorld(r[3], r[4], r[5])
        if continent then
            local b = buckets[continent]
            if not b then b = {}; buckets[continent] = b end
            b[#b + 1] = { r[1], r[2], r[3], r[4], r[5], r[6], r[7], r[8] or 0, wx, wy, r[9] or 0, r[10] or 0 }
        end
    end
end

-- Learned profession trainers, converted to world coordinates and bucketed by continent.
-- Learned trainers (where the player stood, each profession's tier not known) and NorgannonDB's
-- (with the tier its title gives). For a trainer in both, the learned position and professions are
-- kept and NorgannonDB's tiers fill them in.
local function rebuildTrainers()
    for k in pairs(trainerBuckets) do trainerBuckets[k] = nil end
    local all = {}
    for id, t in pairs(DB.trainers) do all[id] = t end
    for _, e in ipairs(external.trainers) do
        local t = all[e[1]]
        if t then
            local trades = {}
            for name, v in pairs(t[7]) do trades[name] = v end
            for name, tier in pairs(e[7]) do trades[name] = tier end
            all[e[1]] = { t[1], t[2], t[3], t[4], t[5], t[6], trades }
        else
            all[e[1]] = e
        end
    end
    for _, t in pairs(all) do
        local continent, wx, wy = A.toWorld(t[3], t[4], t[5])
        if continent and CHAR.standing[t[1]] ~= false then -- not one seen refusing this character
            local b = trainerBuckets[continent]
            if not b then b = {}; trainerBuckets[continent] = b end
            b[#b + 1] = { t[1], t[2], t[3], t[4], t[5], t[6], t[7], wx, wy }
        end
    end
end

-- Shipped + learned auctioneers, in the vendor record shape (no repair, no ammo), bucketed by continent.
local auctionIds = {}
local function rebuildAuctioneers()
    for k in pairs(auctionBuckets) do auctionBuckets[k] = nil end
    auctionIds = {}
    for _, r in ipairs(ns.Discovery.Merge(ns.ShippedAuctioneers or {}, DB.auctioneers)) do
        auctionIds[r[1]] = true
        local continent, wx, wy = A.toWorld(r[3], r[4], r[5])
        if continent and CHAR.standing[r[1]] ~= false then -- not one seen refusing this character
            local b = auctionBuckets[continent]
            if not b then b = {}; auctionBuckets[continent] = b end
            b[#b + 1] = { r[1], r[2], r[3], r[4], r[5], r[6], nil, 0, wx, wy }
        end
    end
end

-- Notes where the player is: logs a change of instance, and while in the open world with a position
-- keeps it as CHAR.lastOutside { continent, map, x, y } (world x,y). Never updated inside an instance.
local lastInstance = "none"
local function trackPlace()
    local inst = A.instanceType() or "none" -- unknown is treated as the open world
    if inst ~= lastInstance then
        log.Add("instance: " .. lastInstance .. " -> " .. inst)
        lastInstance = inst
    end
    if inst ~= "none" then return end
    local continent, x, y, map = A.playerWorldPos()
    if not continent then return end
    local o = CHAR.lastOutside
    if not o then o = {}; CHAR.lastOutside = o end
    o.continent, o.map, o.x, o.y = continent, map, x, y
end

-- The hearthstone point, CHAR.hearth { name, continent, map, x, y }: the game gives only the name of
-- the bind location, so when that name changes the player's position is taken as the point. The
-- first name seen is kept without a position: that hearthstone was bound somewhere else, earlier.
-- Where the player stood when an innkeeper asked to bind the hearthstone (CONFIRM_BINDER): the
-- position of the new point once the bind name changes. A bind the addon did not see keeps the name
-- with no position, never the place the player happens to be when it notices.
local pendingBind
local function noteBinder(area)
    local continent, x, y, map = A.playerWorldPos()
    pendingBind = continent and { area = area, continent = continent, map = map, x = x, y = y } or nil
end
-- An innkeeper question at the inn already saved (same name) gives that inn's position, so a point
-- saved by name only gets one. Not every client fires HEARTHSTONE_BOUND, so a zone change counts too;
-- a question closed without binding there still names the inn the player is bound to.
local function learnHearth()
    local name = A.bindLocation()
    if not name then return end
    local h = CHAR.hearth
    local p = pendingBind
    -- The innkeeper names the place it binds to; a question declined there says nothing about this bind.
    -- A question that named another place is forgotten, so it cannot place a later bind.
    if p and type(p.area) == "string" and p.area ~= name then p, pendingBind = nil, nil end
    if h and h.name == name then
        -- Same name: only a question that named this inn says where it is.
        if not (p and p.area == name) then return end
        pendingBind = nil
        CHAR.hearth = { name = name, continent = p.continent, map = p.map, x = p.x, y = p.y }
        log.Add("hearthstone point learned: " .. name)
        return
    end
    pendingBind = nil
    if h and p then
        CHAR.hearth = { name = name, continent = p.continent, map = p.map, x = p.x, y = p.y }
        log.Add("hearthstone point learned: " .. name)
    else
        CHAR.hearth = { name = name }
        if h then log.Add("hearthstone point changed to " .. name .. "; its position is unknown until you bind at an innkeeper") end
    end
end

-- A saved place for the controller: "hearth" or "last", nil while its position is not known.
local function anchor(which)
    local p
    if which == "hearth" then p = CHAR.hearth else p = CHAR.lastOutside end
    if p and p.continent then return p end
end

local evaluate
local function evaluateNow()
    if not controller then return end
    trackPlace()
    controller.Evaluate()
    -- Re-check later only while a request is waiting for a map position or until a question can be asked.
    if (controller.pending or controller.waiting) and not timerArmed then
        if A.after(POLL_SECONDS, function() timerArmed = false; evaluate() end) then timerArmed = true end
    end
end
evaluate = evaluateNow

-- Remember the merchant that just opened (position is the player's, within interaction range).
-- A vendor this character can see (target, mouseover, nameplate): remember whether it will trade
-- with this character, and search again when that changed.
local STANDING_QUIET = 30
local lastKnown -- { id, at }: the last "already known" standing line
local function learnStanding(unit)
    local id = A.npc(unit)
    -- Vendors, trainers and auctioneers: a goblin auction house or a neutral trainer refuses a
    -- character Unfriendly with its faction, like a vendor does.
    local trainer, auctioneer = DB.trainers[id] ~= nil or external.trainerIds[id] == true, auctionIds[id]
    if not id or not (vendorIds[id] or trainer or auctioneer) then return end
    local can = A.canTrade(unit)
    if can == nil then return end
    if CHAR.standing[id] == can then
        -- Targeting one already known to refuse says so again, so a check can see it after a reload: once,
        -- and again only after another npc's line or STANDING_QUIET seconds, so retargeting does not flood.
        if can == false and unit == "target" then
            local now = A.now()
            if not (lastKnown and lastKnown.id == id and now - lastKnown.at < STANDING_QUIET) then
                lastKnown = { id = id, at = now }
                log.Add(("standing: npc %d will not trade (Unfriendly or Hostile), already known"):format(id))
            end
        end
        return
    end
    lastKnown = nil
    CHAR.standing[id] = can
    log.Add(("standing: npc %d %s"):format(id, can and "will trade" or "will not trade (Unfriendly or Hostile)"))
    if vendorIds[id] then rebuildBuckets() end
    if trainer then rebuildTrainers() end
    if auctioneer then rebuildAuctioneers() end
end
-- A merchant list read before the game loaded every item is read again when item data arrives;
-- until then it never replaces what is already known about that vendor.
local relearnMerchant = false
-- What a window opening taught, once per window: show is true when the window opened (always logged),
-- false for a later read of the same window (TRAINER_UPDATE, item data arriving), logged only when it
-- stored something and the line differs from the last one.
local lastLearned
local function learnedLine(line, show, stored)
    if show or (stored and line ~= lastLearned) then log.Add(line) end
    lastLearned = line
end
local function learnMerchant(show)
    local m = A.merchant()
    if not m then return end
    local changed = CHAR.standing[m.id] ~= true
    CHAR.standing[m.id] = true -- its window opened: it trades with this character
    relearnMerchant = m.partial
    if m.partial and vendorIds[m.id] then
        learnedLine("merchant list not fully loaded: kept what is known about " .. tostring(m.name), show, false)
        if changed then rebuildBuckets() end
        return
    end
    local map, x, y = A.mapPosition()
    if not map then
        learnedLine("vendor not learned: " .. tostring(m.name) .. " (npc " .. m.id .. "): no map position here", show, false)
        return
    end
    local known, pooled = DB.learned[m.id] ~= nil, vendorIds[m.id] == true
    local stored = ns.Discovery.Record(DB.learned, { m.id, m.name, map, x, y, m.faction, m.repair, m.ammo, m.reagents, m.supplies })
    -- For a NorgannonDB vendor: whether this position replaces NorgannonDB's (Discovery.Pool).
    local e, note = external.byId[m.id], ""
    local v = DB.learned[m.id]
    if e and v then note = ns.Discovery.Moved(v, e) and "; replaces the NorgannonDB position" or "; the NorgannonDB position is kept" end
    -- A vendor neither shipped, nor from NorgannonDB, nor learned before is new to the search.
    if not pooled then note = "; it was not in the search pool" .. note end
    learnedLine(("vendor learned: %s (npc %d), %s%s"):format(tostring(m.name), m.id,
        not known and "new" or (stored and "updated" or "unchanged"), note), show, stored)
    if stored or changed then rebuildBuckets() end
end

-- Remember the profession trainer whose window just opened, and the professions it teaches.
-- Returns the set of those professions, or nil if this is not a profession trainer, and true as a
-- second value for the first readable read of this window (the one that writes the learned line).
-- show is true when the window opened (TRAINER_SHOW), false for TRAINER_UPDATE. The first read that
-- can name the trainer writes its line (once per window); a later one only when it stored something.
local trainerPending -- this trainer window has not written its learned line yet
local function learnTrainer(show)
    if show then trainerPending = true end
    local t, why = A.trainer()
    if not t then
        if show then log.Add("trainer window: nothing learned: " .. tostring(why)) end
        return
    end
    -- The first readable read of the window writes its line, also when the services arrive late
    -- (TRAINER_UPDATE after "no profession services listed yet").
    show, trainerPending = trainerPending, false
    local set = {}
    for _, name in ipairs(t.trades) do CHAR.professions[name] = true; set[name] = true end
    local changed = CHAR.standing[t.id] ~= true
    CHAR.standing[t.id] = true -- its window opened: it trains this character
    local map, x, y = A.mapPosition()
    local known = DB.trainers[t.id] ~= nil
    local stored = map and ns.Discovery.RecordTrainer(DB.trainers, { t.id, t.name, map, x, y, t.faction }, t.trades)
    if map then
        learnedLine(("trainer learned: %s (npc %d), %s, teaches %s"):format(tostring(t.name), t.id,
            not known and "new" or (stored and "updated" or "unchanged"), table.concat(t.trades, ", ")), show, stored)
    else
        learnedLine(("trainer not learned: %s (npc %d): no map position here"):format(tostring(t.name), t.id), show, false)
    end
    if stored or changed then rebuildTrainers() end
    return set, show
end

-- Remember the auctioneer whose window just opened (position is the player's).
local function learnAuctioneer()
    local a = A.auctioneer()
    if not a then return end
    local changed = CHAR.standing[a.id] ~= true
    CHAR.standing[a.id] = true -- its window opened: it trades with this character
    local map, x, y = A.mapPosition()
    local known = DB.auctioneers[a.id] ~= nil
    local stored = map and ns.Discovery.RecordAuctioneer(DB.auctioneers, { a.id, a.name, map, x, y, a.faction })
    if map then
        learnedLine(("auctioneer learned: %s (npc %d), %s"):format(tostring(a.name), a.id,
            not known and "new" or (stored and "updated" or "unchanged")), true, stored)
    else
        learnedLine(("auctioneer not learned: %s (npc %d): no map position here"):format(tostring(a.name), a.id), true, false)
    end
    if stored or changed then rebuildAuctioneers() end
end

-- Fill a settings table: defaults for what is missing, window numbers and colours put right, row modes
-- cleaned up, the notification style chosen. existingUser is false for a set that starts from nothing
-- (a new character, test settings), so it gets the style a new character gets. fresh marks the empty
-- settings of a character that never used the addon, on an account that did.
local function normalize(cfg, existingUser, fresh)
    -- A profile from before 1.18 keeps the look it had: write the old defaults before the new ones fill in.
    if existingUser and not fresh then
        if cfg.theme == nil then cfg.theme = "black" end
        if not tonumber(cfg.hudAlpha) then cfg.hudAlpha = 80 end
    end
    if cfg.hudIconAlpha == nil then cfg.hudIconAlpha = cfg.hudTextAlpha end -- one setting for both until 1.18
    -- Reagents once shared the ammo switch; a character saved before they had their own keeps that choice.
    if cfg.reagentsEnabled == nil and cfg.ammoEnabled ~= nil then cfg.reagentsEnabled = cfg.ammoEnabled end
    for k, v in pairs(DEFAULTS) do if cfg[k] == nil then cfg[k] = v end end
    cfg.reagentOff = cfg.reagentOff or {} -- item ids the player switched off; all others are on
    -- A saved window number outside its range, or a colour that is not one, is put right.
    for _, key in ipairs({ "hudScale", "hudAlpha", "hudTextAlpha", "hudIconAlpha", "reagentBuyTarget" }) do
        local v, limits = tonumber(cfg[key]), ns.Commands.LIMITS[key]
        cfg[key] = v and math.max(limits[1], math.min(limits[2], v)) or DEFAULTS[key]
    end
    if not ns.Status.Color(cfg.hudColor) then cfg.hudColor = DEFAULTS.hudColor end
    -- Status window group key -> mode, only for groups the player changed. Anything else in it (a key
    -- that is not a group, a mode that is not one) is dropped: it would mean the default anyway.
    if type(cfg.hudRow) ~= "table" then cfg.hudRow = {} end
    for key, mode in pairs(cfg.hudRow) do
        if ns.Status.Group(key) ~= key or not ns.Status.MODES[mode] then cfg.hudRow[key] = nil end
    end
    if ns.Presentation then ns.Presentation.Migrate(cfg, existingUser) end
    if type(cfg.look) ~= "table" then cfg.look = {} end -- LibThatThat's window look for this profile
    cfg.toastLocked = nil -- retired from the settings
end

local firstCharacter, beforeSwap, afterSwap
local function init()
    local existingUser = type(ClosestVendorDB) == "table" or type(ClosestVendorCharDB) == "table"
    ClosestVendorDB = ClosestVendorDB or {}
    DB = ClosestVendorDB -- shared by the account: the vendors, trainers and auctioneers learned
    -- Seed live settings before login, when the character and realm become available.
    -- The first shared Default also inherits the legacy account settings.
    firstCharacter = ClosestVendorCharDB == nil
    ClosestVendorCharDB = ClosestVendorCharDB or {}
    CHAR = ClosestVendorCharDB
    if firstCharacter then
        local function copy(v)
            if type(v) ~= "table" then return v end
            local t = {}
            for k, x in pairs(v) do t[k] = copy(x) end
            return t
        end
        if type(DB.cfg) == "table" then CHAR.cfg = copy(DB.cfg) end
        if type(DB.hud) == "table" then CHAR.hud = copy(DB.hud) end
    end
    CHAR.cfg = CHAR.cfg or {}
    normalize(CHAR.cfg, existingUser, firstCharacter and next(CHAR.cfg) == nil)
    CHAR.toast = type(CHAR.toast) == "table" and CHAR.toast or {}
    CHAR.hud = CHAR.hud or {} -- where the status window was dragged to; empty means its default place
    DB.learned = DB.learned or {}
    DB.auctioneers = DB.auctioneers or {}
    DB.trainers = DB.trainers or {}
    CHAR.professions = CHAR.professions or {}
    CHAR.standing = CHAR.standing or {} -- [npcId] = true (trades) / false (Unfriendly or Hostile), as seen by this character
    CHAR.log = CHAR.log or {}
    -- Account-level copies from before settings and places moved per character; nothing reads them
    -- (cfg and hud stay as the seed for a new character). toastLocked was retired from the settings.
    DB.hearth, DB.lastOutside, DB.professions, DB.log = nil, nil, nil, nil
    log = ns.Log.New(CHAR.log, A.now)
end

-- The class reagents being watched, with their counts: { { item, count, name } }, or nil when the
-- class is unknown. A reagent is watched when the player knows a spell that uses it and has not
-- switched it off; one whose count cannot be read is left out, and the second value is then true
-- (the CheckThat reagents entry answers nothing, never "none").
local function reagentList()
    local class = A.classToken()
    if not class then return end
    local out, unread = {}, false
    for _, item in ipairs(ns.Reagents.Watched(class, A.knowsSpell, CHAR.cfg.reagentOff)) do
        local count = A.itemCount(item.id)
        if count then out[#out + 1] = { item = item, count = count, name = A.itemName(item.id) or item.name } else unread = true end
    end
    return out, unread
end

-- What the controller needs for food, water, pet food and the reminders: the class, the bag totals
-- (nil when the bags cannot be read), the spell test and the active pet's diets (hunters only, nil
-- without a pet), or nil when the class is unknown.
local function supplyState()
    local class = A.classToken()
    if not class then return end
    local diets = class == "HUNTER" and A.petDiet() or nil
    return { class = class, totals = ns.Supplies.Totals(A.supplyCounts(), diets), knows = A.knowsSpell, diets = diets }
end

-- One report line: each supply switch with its threshold.
local function playCue(key)
    local id, file = ns.Supplies.SoundId(key)
    if id and not A.soundMuted(CHAR.cfg.soundChannel) then return A.playSound(id, file, CHAR.cfg.soundChannel) end
end

local function supplyLine()
    local c = CHAR.cfg
    return ("supplies: %s; food %s (%d), water %s (%d), pet food %s (%d), healthstone reminder %s, notification sound %s"):format(
        c.suppliesEnabled and "on" or "off", c.foodEnabled and "on" or "off", c.foodThreshold, c.waterEnabled and "on" or "off", c.waterThreshold,
        c.petFoodEnabled and "on" or "off", c.petFoodThreshold, c.healthstoneRemind and "on" or "off",
        tostring(c.remindSound)) .. ", channel " .. tostring(c.soundChannel or "SFX")
end

-- What ns.Reagents.OnMerchant needs when a merchant opens: the reagents the warning watches, with
-- the same counts, and the game reads and the purchase through the Adapter. Money is what is left
-- after an ammo purchase made a moment before (the game updates it only when the server answers).
local ammoSpent = 0
local REAGENT_ENV = {
    watched = function() return reagentList() end,
    offers = A.merchantReagents,
    slots = A.bagSlots,
    stack = A.stackSize,
    money = function()
        local m = A.money()
        return m and math.max(0, m - ammoSpent) or nil
    end,
    buy = function(...) merchantActed = true; return A.buyMerchantItem(...) end,
    say = say,
    log = function(text) if log then log.Add(text) end end,
    confirm = function(...) merchantActed = true; askPurchase(POPUP_REAGENTS, "reagent buy: ", ...) end,
    sells = A.merchantItemId,
}

-- Status window ---------------------------------------------------------------------------------

-- What Status.Snapshot reads. Skills are kept until SKILL_LINES_CHANGED says they changed.
local STATUS_SRC = {
    freeSlots = A.freeSlots, lowestDurability = A.lowestDurability, ammo = A.ammoStatus,
    knows = A.knowsSpell, itemCount = A.itemCount, itemName = A.itemName,
    supplies = supplyState,
    trainerTiers = function() return trainerTiers() end,
    level = A.level,
    skills = function()
        if not skillCache then skillCache = A.skills() end
        return skillCache
    end,
}

-- What the status window shows, for the debug log and the CheckThat window entry: "hidden" or
-- "shown: <row keys>" (Status.Signature), set after each redraw of the real rows. A line is written
-- only when that text changes (shown or hidden, the row set, a low flag), never for a count.
local windowState, windowLogged
local windowGroups -- group -> its row keys ("none" when it shows none), kept with windowState; nil while unknown

-- Called after tracker.Show drew the real rows: the window is checked, not assumed. Made-up rows (a
-- demo, a preview or Move) are drawn instead of the real ones, so nothing is logged then.
local function noteWindow(rows)
    if tracker.Demoing() then return end
    local shown, sig = tracker.Shown(), ns.Status.Signature(rows)
    local line
    if shown == nil then
        -- The game did not say whether the frame is on screen: unknown, never "hidden".
        windowState, line = nil, "status window: visibility unknown, rows: " .. (#rows > 0 and sig or "none")
    elseif #rows > 0 and shown then
        windowState, line = "shown: " .. sig, "status window: shown, rows: " .. sig
    elseif #rows == 0 and not shown then
        windowState, line = "hidden", "status window: hidden"
    elseif shown then
        windowState, line = nil, "status window: FAILED: still shown with no rows"
    else
        windowState, line = nil, "status window: FAILED: not shown, rows: " .. sig
    end
    windowGroups = nil
    if windowState then
        local by = {}
        for _, g in ipairs(ns.Status.GROUPS) do by[g] = {} end
        for _, row in ipairs(rows) do
            local g = ns.Status.Group(row.key)
            if by[g] then by[g][#by[g] + 1] = row end
        end
        windowGroups = {}
        for g, list in pairs(by) do windowGroups[g] = #list > 0 and ns.Status.Signature(list) or "none" end
    end
    if line ~= windowLogged then
        windowLogged = line
        log.Add(line)
    end
end

-- Redraw the status window now. Nothing is read from the game for a row set to "never".
local function refreshWindow()
    if not tracker then return end
    playerClass = playerClass or A.classToken()
    local cfg = CHAR.cfg
    STATUS_SRC.known = CHAR.professions
    local rows = ns.Status.Visible(ns.Status.Rows(ns.Status.Snapshot(STATUS_SRC, cfg, playerClass), cfg, playerClass), cfg)
    local ok, err = pcall(tracker.Show, rows)
    if not ok then
        log.Add("status window failed and is switched off: " .. tostring(err))
        tracker, windowState, windowGroups = nil, nil, nil
        return
    end
    -- The window works: a fault while noting its state only loses that note, never the window.
    ok, err = pcall(noteWindow, rows)
    if not ok then
        windowState, windowGroups = nil, nil
        local line = "status window: FAILED: not logged: " .. tostring(err)
        if line ~= windowLogged then windowLogged = line; pcall(log.Add, line) end
    end
end

-- The newest thing the player asked for replaces whatever is on screen. clearNotices hides every
-- notification, live or sample, Toast or Warning. endShows also stops a running demo (its previous
-- waypoint comes back) or preview, cancels Move and brings back the real status window rows.
local function clearNotices()
    if notices then notices.Cancel() end
    if toast then pcall(toast.Hide) end
    if sampleToast then pcall(sampleToast.Hide) end
    if A.hideNotice then A.hideNotice() end
    if A.hideSamples then A.hideSamples() end
end
-- One notice card, shared with other addons, or the own toast without shared notices. True when the
-- shared notice took the sound with it (a muted one stays silent).
local function showCard(text, note, withSound, seconds)
    if not notices then
        local own = note.type == "sample" and sampleToast or toast
        if own then pcall(own.Show, text, seconds) end
        return
    end
    local sound
    if withSound then
        local id, file = ns.Supplies.SoundId(CHAR.cfg.remindSound)
        if id then sound = { [file and "file" or "id"] = id, channel = A.soundChannel(CHAR.cfg.soundChannel) } end
    end
    return notices.Show(note, sound, seconds)
end
local function endShows()
    sampleToken = sampleToken + 1 -- a running preview's timer now does nothing
    if controller and controller.StopDemo then controller.StopDemo() end
    if tracker and tracker.Move then tracker.Move.Cancel() end
    if toast then toast.Move.Cancel() end
    clearNotices()
    if sampleKind then
        sampleKind = nil
        if tracker then pcall(tracker.Demo, nil) end
        refreshWindow()
    end
end

-- Something the window shows may have changed: one redraw shortly, however many events arrive.
local function touchWindow()
    if not tracker or windowDirty then return end
    if A.after(WINDOW_DELAY, function() windowDirty = false; refreshWindow() end) then
        windowDirty = true
    else
        refreshWindow() -- no timers on this client
    end
end

-- Worn-gear events come in bursts (a durability tick every few seconds, many inventory changes at
-- once): one check shortly after, however many arrive. The window redraw batches the same way.
local EVAL_DELAY = 0.2
local burst, burstQueued = 0, false
local function flushBurst()
    burstQueued = false
    if log then log.Add(("gear events: %d folded into one check"):format(burst)) end
    burst = 0
    evaluate()
    touchWindow()
end
local function evaluateSoon()
    burst = burst + 1
    if burstQueued then return end
    if A.after(EVAL_DELAY, function() if burstQueued then flushBurst() end end) then burstQueued = true else flushBurst() end
end

-- A window setting changed (scale, opacity, text opacity, colour, lock, a row mode): apply it and redraw at once.
local function applyWindow()
    if toast then pcall(toast.Apply); pcall(sampleToast.Apply) end
    if not tracker then return end
    pcall(tracker.Apply)
    refreshWindow()
end

-- Open the settings page (the main one); false when it cannot be opened.
local function openSettings(page)
    if not panel then return false end
    local ok, result = pcall(ns.Options.Open, panel, page)
    return ok and result ~= false
end

local function choiceMenu(title,items,anchor)
    if items[1] and items[1].npc then
        local roles = 0
        for _, item in ipairs(items) do
            local role=A.vendorTitle(item.npc)
            if role then
                roles=roles+1
                local name = item.name or item.text
                item.name=L["%s — %s"]:format(name,role)
                item.text=item.name..item.text:sub(#name+1)
            end
        end
        log.Add(("vendor roles: %d of %d"):format(roles,#items))
    end
    if ns.Shared then
        local ok, shown=pcall(ns.Shared.Menu,title,items)
        if ok and shown then return true end
        if not ok then log.Add("FAILED: shared menu " .. tostring(shown)) end
    end
    return false
end

local function buildWindow()
    local ok, t = pcall(ns.Tracker.New, {
        cfg = CHAR.cfg,
        pos = CHAR.hud,
        shiftDown = A.shiftDown,
        escape = A.escape,
        moveEnded = function() touchWindow() end, -- Move drew made-up rows: log the real ones again
        go = function(row)
            log.Add("row click: " .. row.key .. " (" .. row.text .. ")")
            endShows() -- a click replaces any demo, preview or notification on screen
            if controller and not controller.Go(row.kind, row.id) then log.Add("row click: nothing pinned") end
            touchWindow()
        end,
        -- The row's arrow: shown with this tooltip title when there is another seller to choose.
        choiceTitle = function(row)
            if not (controller and ns.Shared and ns.LTTProvider(17,"NewWindow","NewTracker")) then return nil end
            return controller.ChoiceTitle(row.kind, row.id)
        end,
        choose = function(row, anchor)
            local c = controller and controller.Choices(row.kind, row.id)
            if not c then return end
            local items = {}
            for i, e in ipairs(c.entries) do
                items[i] = { npc = e.v[1], name = e.v[2], text = e.label, detail = e.detail, checked = e.default, func = function()
                    log.Add("choice: " .. row.key .. " -> " .. tostring(e.v[2]))
                    endShows()
                    if not controller.Pick(row.kind, row.id, e) then log.Add("choice: nothing pinned") end
                    touchWindow()
                end }
            end
            if choiceMenu(c.title, items, anchor) then
                log.Add(("choice menu shown: %s, %d entries"):format(row.key, #items))
            else
                log.Add("choice: no menu control")
                say(L["Other vendors is unavailable. Try again to compare sellers."])
            end
        end,
        openSettings = function()
            if not openSettings() then say(L["The settings page is not available here: %s. Use /cvn help."]:format(ns.Options.failure or colorNote)) end
        end,
    })
    if ok then tracker = t else log.Add("status window not available: " .. tostring(t)) end
end

-- One report line: the status window settings; only group modes that are not the default are listed.
local function windowLine()
    local c, rows = CHAR.cfg, {}
    for _, group in ipairs(ns.Status.GROUPS) do
        local mode = ns.Status.Mode(c, group)
        if mode ~= ns.Status.DEFAULT_MODE then rows[#rows + 1] = group .. "=" .. mode end
    end
    return ("status window: %s, scale %s%%, opacity %s%%, color #%s, text opacity %s%%, icon opacity %s%%, %s, rows: %s"):format(c.hudLocked and "locked" or "unlocked",
        tostring(c.hudScale), tostring(c.hudAlpha), tostring(c.hudColor), tostring(c.hudTextAlpha), tostring(c.hudIconAlpha), tracker and "built" or "not built", #rows > 0 and table.concat(rows, ", ") or "all default")
end

local function selfFoundText()
    local on = A.selfFound()
    if on == nil then return "unknown" end
    return on and "yes" or "no"
end

-- One report line: the reagent threshold, what is being watched now and what the player switched off.
local function reagentLine()
    local watching, off = {}, {}
    for _, r in ipairs(reagentList() or {}) do watching[#watching + 1] = r.item.name .. ":" .. r.count end
    for id, v in pairs(CHAR.cfg.reagentOff) do
        local item = v and ns.Reagents.ById(id)
        if item then off[#off + 1] = item.name end
    end
    table.sort(off)
    return ("reagents: %s, class %s, threshold %d, watching: %s, switched off: %s, Reagent Economy perk: %s"):format(CHAR.cfg.reagentsEnabled and "on" or "off",
        tostring(A.classToken()), CHAR.cfg.reagentThreshold, #watching > 0 and table.concat(watching, ", ") or "none", #off > 0 and table.concat(off, ", ") or "none",
        ns.Reagents.Free(A.knowsSpell) and "yes" or "not seen")
end

-- Settings changes in the debug log: "setting changed: <key> <old> -> <new>", one line per key, after
-- the change is stored. Keys are the saved names (cfg); a row group is hudRow.<group> with its mode,
-- a reagent switched off is reagentOff.<item id>. A slash command is noted at once; the settings page
-- and the colour picker change values while a slider or the wheel moves, so they are noted once,
-- a second after the last change (each change restarts the wait). The first call only takes the
-- starting values.
local cfgSeen, settingsWait, settingsPending = nil, 0, false
local function flatSettings()
    local t, c = {}, CHAR.cfg
    for k, v in pairs(c) do
        if type(v) ~= "table" then t[k] = tostring(v) end
    end
    for _, group in ipairs(ns.Status.GROUPS) do t["hudRow." .. group] = ns.Status.Mode(c, group) end
    for id, v in pairs(type(c.reagentOff) == "table" and c.reagentOff or {}) do
        if v then t["reagentOff." .. tostring(id)] = "true" end
    end
    return t
end
local function noteSettings()
    settingsPending = false
    local now = flatSettings()
    if cfgSeen and log then
        local keys = {}
        for k, v in pairs(now) do if cfgSeen[k] ~= v then keys[#keys + 1] = k end end
        for k in pairs(cfgSeen) do if now[k] == nil then keys[#keys + 1] = k end end
        table.sort(keys)
        for _, k in ipairs(keys) do
            log.Add(("setting changed: %s %s -> %s"):format(k, cfgSeen[k] or "none", now[k] or "none"))
        end
    end
    cfgSeen = now
end
local function noteSettingsSoon()
    settingsWait, settingsPending = settingsWait + 1, true
    local mine = settingsWait
    if not A.after(1, function() if mine == settingsWait then noteSettings() end end) then noteSettings() end
end

-- The waypoint method Nav.Select picks now, kept for the CheckThat nav entry (an entry call never
-- reaches the game). Read again at login, at each world entry, after a slash command (/cvn nav) and
-- when another addon loads (TomTom or WaypointUI late), and by the report.
local navNow
local function refreshNav()
    navNow = ns.Nav.Select(A.navApi(say), CHAR.cfg.navProvider)
    return navNow
end

-- The report: facts about this client and addon, then the debug log.
local function reportText()
    local info = A.clientInfo()
    local learned, continents, auctioneers = 0, {}, 0
    for _ in pairs(DB.auctioneers) do auctioneers = auctioneers + 1 end
    local trainers, professions = 0, {}
    for _ in pairs(DB.learned) do learned = learned + 1 end
    for _ in pairs(DB.trainers) do trainers = trainers + 1 end
    for name in pairs(CHAR.professions) do professions[#professions + 1] = name end
    table.sort(professions)
    for id, b in pairs(buckets) do continents[#continents + 1] = id .. ":" .. #b end
    table.sort(continents)
    local c = CHAR.cfg
    local header = {
        "addon version: " .. tostring(info.addon),
        "game: " .. tostring(info.gameVersion) .. " build " .. tostring(info.build) .. ", interface " .. tostring(info.interface),
        "locale: " .. tostring(info.locale),
        "profile scope: " .. (ns.Options.profiles and ns.Options.profiles.kind() or "unavailable"),
        "test settings: " .. (CHAR.realSettings and "on" or "off"),
        "navigation: " .. tostring(refreshNav()) .. " (preference " .. tostring(c.navProvider) .. ")",
        ("vendors: %d shipped, %d learned, per continent: %s"):format(#(ns.ShippedVendors or {}), learned, table.concat(continents, " ")),
        (function()
            local yes, no = 0, 0
            for _, v in pairs(CHAR.standing or {}) do if v then yes = yes + 1 else no = no + 1 end end
            return ("standing (this character): %d vendors trade, %d will not (Unfriendly or Hostile)"):format(yes, no)
        end)(),
        "NorgannonDB: " .. externalText(),
        ("settings: bags %s/%d, durability %s/%d, ammo %s/%d, professions %s/%d"):format(c.bagEnabled and "on" or "off", c.bagThreshold,
            c.durEnabled and "on" or "off", c.durThreshold, c.ammoEnabled and "on" or "off", c.ammoThreshold,
            c.tradeEnabled and "on" or "off", c.tradeThreshold),
        ("ammo buying: %s, %s, arrows %s, bullets %s"):format(c.ammoBuyEnabled and "on" or "off",
            c.ammoBuyPrompt and "asks first" or "buys at once", tostring(c.arrowGrade), tostring(c.bulletGrade)),
        reagentLine(),
        supplyLine(),
        ("reagent buying: %s, %s, up to %s of each"):format(c.reagentBuyEnabled and "on" or "off",
            c.reagentBuyPrompt and "asks first" or "buys at once", tostring(c.reagentBuyTarget)),
        ("target choice: %s, prefers %s, on-screen notice %s"):format(tostring(c.vendorMode), tostring(c.vendorPrefer), c.autoNotice and "on" or "off"),
        ("trainers: %d learned, professions seen: %s"):format(trainers, table.concat(professions, ", ")),
        windowLine(),
        ("color picker: %s, settings button: %s, %s"):format(A.hasColorPicker() and "available" or "missing",
            A.hasSettingsButton() and "available" or "missing", colorNote),
        ("instance anchor: %s, auction house routing: %s, auctioneers: %d shipped, %d learned, Self-Found: %s"):format(tostring(c.instanceAnchor),
            c.ahEnabled and "on" or "off", #(ns.ShippedAuctioneers or {}), auctioneers, selfFoundText()),
    }
    header[#header + 1] = "presentation style " .. tostring(c.notificationStyle) .. "; sample " .. tostring(sampleKind or "off")
    local card, kinds = {}, ns.Presentation.KEYS
    for _, part in ipairs({ "background-opacity", "text-opacity", "scale" }) do card[#card + 1] = part .. " " .. tostring(kinds["appearance.toast." .. part].get(c)) .. "%" end
    header[#header + 1] = "notices: " .. (notices and "shared" or "own toast, shared notices unavailable: " .. tostring(noticesWhy)) .. "; " .. table.concat(card, ", ")
    header[#header + 1] = "theme: " .. (ns.Notices.themes and ns.Notices.themes.Selected() .. (ns.Notices.themes.Joined() and " (all addons)" or " (own)") or "unavailable")
    header[#header + 1] = "CheckThat: " .. (ns.CheckThat and ns.CheckThat.Status() or "not detected")
    header[#header + 1] = "Move: hud " .. tostring(tracker and tracker.Move and tracker.Move.active or false)
    local lib = ns.LTTProvider and ns.LTTProvider(14, "VersionReport")
    if lib then header[#header+1] = lib.VersionReport(ns.LibThatThatPins) end
    return ns.Log.Report(header, log.Entries(), log.Enabled(), log.shared and log.shared.Lines())
end

local pendingReport
local function showReport()
    pendingReport = pendingReport or reportText()
    local ok, shown = pcall(ns.Report.Show, pendingReport)
    if ok and shown then pendingReport=nil
    else say(L["The report window is unavailable. Use /cvn log to retry the same report."]) end
end

-- Where a vendor or trainer of a question came from, for the debug log: "learned" when this account
-- learned it, "NorgannonDB" when only that addon gave it, otherwise "shipped".
local function sourceOf(kind, id)
    if kind == "trainer" then
        if DB.trainers[id] ~= nil then return "learned" end
        return external.trainerIds[id] and "NorgannonDB" or "shipped"
    end
    if DB.learned[id] ~= nil then return "learned" end
    return external.byId[id] and "NorgannonDB" or "shipped"
end

-- The CheckThat run handlers (set after swapTestSettings below): a run start turns test settings on once,
-- a run end turns them off, and a login with no run open restores what a run left on.
local runStarted, runEnded, runGone
-- Shared notices follow the profile. An old toast place moves over the first time a profile is used.
-- op and key name the profile change, if any: a copied, new or reset profile takes its notice settings along.
local function joinNotices(op, key)
    if not notices then return end
    local profiles = ns.Options.profiles
    local ok, err = pcall(function()
        local scope = profiles and profiles.key()
        if op == "copy" then notices.Copy(key) elseif op == "create" or op == "reset" then notices.Forget(scope) end
        notices.Join(scope, CHAR.toast, CHAR.cfg)
    end)
    if not ok then log.Add("FAILED: shared notices: " .. tostring(err)) end
end

local function setupNotices()
    local themed, themes, reason = pcall(ns.Notices.Themes, { saved = DB, cfg = function() return CHAR.cfg end, changed = noteSettingsSoon,
        applied = function() if tracker then pcall(tracker.Apply) end end })
    if not themed or not themes then log.Add("themes unavailable: " .. tostring(themed and reason or themes)) end
    ns.Notices.themes = themed and themes or nil
    ns.Options.themes = ns.Notices.themes
    local joined, source, why = pcall(ns.Notices.New, { saved = DB, log = function(msg) log.Add(msg) end })
    if joined and source then
        notices = source
        joinNotices()
    else
        noticesWhy = joined and why or source
        log.Add("shared notices unavailable: " .. tostring(noticesWhy))
        toast = A.createToast({ cfg = CHAR.cfg, pos = CHAR.toast, name = "ClosestVendorToast", escape = A.escape })
        sampleToast = A.createToast({ cfg = CHAR.cfg, pos = CHAR.toast, name = "ClosestVendorSampleToast" })
    end
    ns.Options.notices, ns.Presentation.notices = notices, notices
    ns.Options.Sample = function(title, text)
        clearNotices()
        if CHAR.cfg.notificationStyle == "warning" then A.sampleWarning(text, 5)
        else showCard(text, { type = "sample", title = title, detail = text, temporary = true }) end
    end
    -- kind is "hud", or "toast" for the own toast of an older provider.
    ns.Options.Move = function(kind)
        sampleToken = sampleToken + 1; sampleKind = nil
        clearNotices()
        if tracker then pcall(tracker.Demo, nil) end
        if tracker and tracker.Move then tracker.Move.Cancel() end
        if toast then toast.Move.Cancel() end
        local target = kind == "toast" and toast or tracker
        if not (target and target.Move and target.Move.Begin()) then say(kind == "hud" and L["Unlock the position before moving; the surface must be available."] or L["The toast surface is not available on this client."]) end
    end
    ns.Options.Reset = function(kind)
        local target = kind == "toast" and toast or tracker
        if target and target.Move then target.Move.Cancel() end
        if target then pcall(target.Reset) end
    end
    -- The look of a new player, for the status window. Its place, lock and row choices stay.
    ns.Options.DefaultLook = function()
        for _, key in ipairs({ "hudScale", "hudAlpha", "hudTextAlpha", "hudIconAlpha", "hudColor" }) do CHAR.cfg[key] = DEFAULTS[key] end
        ns.Options.changed()
        ns.Options.Refresh()
    end
end

local function start()
    if ns.Profiles then
        ns.Options.profiles,ns.Options.profileReason=ns.Profiles.New(DB,CHAR,A.profileKey(),firstCharacter,normalize,beforeSwap,afterSwap,
            function(key) if notices then notices.Forget(key) end end)
    end
    log.Add("---- login ----")
    if CHAR.realSettings then
        log.Add("test settings: on at login")
        say(L["Test settings are on: your own settings are put aside. Type /cvn testsettings off to bring them back."])
    end
    readExternal()
    log.Add("NorgannonDB: " .. externalText())
    started = true
    rebuildBuckets()
    rebuildTrainers()
    rebuildAuctioneers()
    local nav = { Set = function(v) return ns.Nav.Set(A.navApi(say), v, CHAR.cfg.navProvider) end,
                  Clear = function(h) return ns.Nav.Clear(A.navApi(say), h) end,
                  ReadGame = function() return ns.Nav.ReadGame(A.navApi(say)) end,
                  SetGame = function(p) return ns.Nav.SetGame(A.navApi(say), p) end }
    controller = ns.Controller.New({
        cfg = CHAR.cfg,
        log = function(msg) log.Add(msg) end,
        freeSlots = A.freeSlots,
        lowestDurability = A.lowestDurability,
        inCombat = A.inCombat,
        dead = A.isDead,
        playerPos = A.playerWorldPos,
        playerFaction = A.factionId("player") or 0,
        buckets = buckets,
        sourceOf = sourceOf,
        nav = nav,
        ammo = A.ammoStatus,
        reagents = reagentList,
        supplies = supplyState,
        confirm = function(kind, v, accept, count, trade, two, decline, withdraw)
            closeQuestions() -- one question is open at a time, whichever kind it is
            if not two then
                return ask(POPUP, ns.Controller.PromptText(kind, v, A.mapName(v[3]), count, trade), { accept = accept, decline = decline, withdraw = withdraw }) or false
            end
            local text, cards = ns.Controller.Destinations(kind, v, A.mapName(v[3]), count, trade, two, A.mapName(two.other[3]))
            return ask(two.mapFirst and POPUP_MAP or POPUP_DIST, text, { accept = accept, alt = two.acceptOther, mapFirst = two.mapFirst, destinations = cards, decline = decline, withdraw = withdraw }) or false
        end,
        cancelConfirm = closeQuestions,
        questionOpen = routeOpen,
        busy = function()
            if A.uiHidden() then return "hidden" end
            if decisions.Current() and not routeOpen() then return "question" end
        end,
        skills = STATUS_SRC.skills,
        level = A.level,
        now = A.now,
        known = CHAR.professions,
        trainerBuckets = trainerBuckets,
        trainerTiers = trainerTiers,
        auctionBuckets = auctionBuckets,
        selfFound = A.selfFound,
        say = say,
        notify = function(text, note, quiet)
            -- The newest request replaces any other notification, live or sample. A later reminder of
            -- the same batch joins the first one in the shared stack.
            if not quiet or CHAR.cfg.notificationStyle ~= "toast" or not notices then clearNotices() end
            if CHAR.cfg.notificationStyle ~= "toast" then A.screenMessage(text) return end
            return showCard(text, note, not quiet)
        end,
        playSound = playCue,
        zoneName = A.mapName,
        itemName = A.itemName,
        itemIcon = A.itemIcon,
        menu = choiceMenu,
        instanceType = A.instanceType,
        anchor = anchor,
        after = A.after,
        evaluate = evaluate, -- the controller's own re-checks also arm the position retry
    })
    -- The settings page is optional: if the client's settings API differs, only the page is lost.
    local asked, answers, why = pcall(ns.Notices.Answer, controller.Keep)
    log.Add(asked and answers and "messages: keep-item answered" or "messages unavailable: " .. tostring(asked and why or answers))
    local ok, category = pcall(ns.Options.Register, CHAR.cfg, DEFAULTS, function() refreshNav(); evaluate(); applyWindow(); noteSettingsSoon() end, A.classToken(),
        A.hasColorPicker() and function(r, g, b, onPick)
            local gen = pickGen
            return A.pickColor(r, g, b, function(...) if gen == pickGen then onPick(...) end end)
        end or nil,
        function(text) colorNote = text; log.Add(text) end)
    if not ok then colorNote = "settings page failed: " .. tostring(category) end
    panel = ok and category or nil
    -- So is the status window: a client whose frames differ only loses the window.
    setupNotices() -- first: the status window takes the theme when it is built
    buildWindow()
    ns.Options.Run = function(cmd) SlashCmdList["CLOSESTVENDOR"](cmd) end
    ns.Options.DebugEnabled = log.Enabled
    ns.Options.Version = function() return A.clientInfo().addon end
    if panel then
        local ready,why=pcall(ns.Options.Launchers)
        if not ready then log.Add("Settings launchers unavailable: "..tostring(why)) end
    end
    ns.Options.itemName = A.itemName -- reagent labels in the player's language
    ns.Supplies.media = { list = A.mediaSounds, fetch = A.mediaSound } -- sound-pack sounds, when shared
    touchWindow()
    -- Last, and guarded: a fault in the test-runner integration never stops the addon from starting.
    refreshNav()
    noteSettings() -- the starting values: later changes are logged against them
    local CT = ns.CheckThat
    if CT then
        local ok, err = pcall(CT.Start, { cfg = function() return CHAR.cfg end, version = A.addonVersion,
            log = function(msg) log.Add(msg) end,
            active = function() if controller then return controller.Active() end end,
            learned = function(kind)
                if kind == "vendors" then return DB.learned elseif kind == "trainers" then return DB.trainers
                elseif kind == "auctioneers" then return DB.auctioneers end
            end,
            standing = function(id) return CHAR.standing[id] end,
            nav = function() return navNow end,
            external = externalText,
            window = function(group)
                if not tracker then return end
                if group ~= nil then
                    if tracker.Demoing() or not windowGroups then return end
                    return windowGroups[group]
                end
                if tracker.Demoing() then return "demo" end
                return windowState
            end,
            reagents = function(id) if controller then return controller.Reagents(id) end end,
            runStarted = function(id) return runStarted(id) end,
            runEnded = function(reason) return runEnded(reason) end,
            runGone = function() return runGone() end })
        if not ok then pcall(CT.Fail, "Start: " .. tostring(err)) end
    end
end

-- /cvn testsettings on|off. Everything that holds the old settings ends first: demo, preview, Move, a
-- colour pick, the route question and the purchase questions. The tables CHAR.cfg, CHAR.hud and CHAR.toast
-- are refilled in place (Commands.SwapSettings), so nothing that holds them needs rebuilding. The
-- switch is not a setting change: the baseline for the setting log is taken again without logging.
beforeSwap = function()
    endShows()
    if tracker and tracker.StopDrag then tracker.StopDrag() end -- an ordinary drag would write into the other set
    retryParts, retryItems, relearnMerchant, waitParts = {}, {}, false, {} -- a purchase retry would buy under the other set
    log.CancelClear()
    pendingReport=nil
    ns.Report.Close()
    if ns.Shared then ns.Shared.Close() end
    pickGen = pickGen + 1
    settingsWait, settingsPending = settingsWait + 1, false
    if controller then controller.OnSettingsSwap() end
    closeQuestions()
    decisions.Close(POPUP_AMMO); decisions.Close(POPUP_REAGENTS)
    decisions.Close("CLOSESTVENDOR_CLEAR_LOG"); decisions.Close("CLOSESTVENDOR_SAMPLE")
end
afterSwap = function(op, key)
    joinNotices(op, key)
    if ns.Notices.themes then ns.Notices.themes.Refresh() end
    if ns.Options.Refresh then ns.Options.Refresh() end
    refreshNav()
    evaluate()
    applyWindow()
    cfgSeen = flatSettings()
end
local function swapTestSettings(on)
    if not on and not CHAR.realSettings then
        log.Add("test settings: not on")
        say(L["Test settings are not on."])
        return
    end
    beforeSwap()
    if ns.Options.window then ns.Options.window.Close() end
    local fresh = {}
    normalize(fresh, false)
    local result = ns.Commands.SwapSettings(CHAR, on, fresh)
    if result == "off" then normalize(CHAR.cfg, true) end -- a default added since the stash is filled
    if result == "off" then
        log.Add("test settings: off (own settings restored)")
        say(L["Test settings off: your own settings are back."])
    elseif result == "reset" then
        log.Add("test settings: reset to defaults")
        say(L["Test settings reset to defaults. Your own settings are still put aside."])
    else
        log.Add("test settings: on (own settings put aside)")
        say(L["Test settings on: your own settings are put aside and the defaults are used. Type /cvn testsettings off to bring them back."])
    end
    afterSwap()
end

-- The run owns test settings while it is open (spec checkthat-integration). CHAR.testRun is the id of the
-- run whose start turned them on: a start for the same run (CheckThat repeats it after a /reload) does
-- nothing, so a plan's last step that turned them off stays final. Test settings typed by hand have no run.
function runStarted(id)
    if id == nil then log.Add("test settings: run start without an id") return end
    id = tostring(id):sub(1, 40)
    if CHAR.testRun == id then log.Add("test settings: run already seen") return end
    local other = CHAR.testRun ~= nil -- another run turned them on and ended while the addon was not loaded
    CHAR.testRun = id
    if CHAR.realSettings and not other then log.Add("test settings: already on (run started)") return end
    log.Add(other and "test settings: another run started" or "test settings: run started")
    swapTestSettings(true) -- on while on resets the test set to the defaults and keeps the own settings aside
end

function runEnded(reason)
    CHAR.testRun = nil
    log.Add("test settings: run ended: " .. tostring(reason or "unknown"):sub(1, 20))
    if CHAR.realSettings then swapTestSettings(false) end
end

function runGone()
    if not CHAR.testRun then return end
    CHAR.testRun = nil
    log.Add("test settings: no run open at login")
    if CHAR.realSettings then swapTestSettings(false) end
end

SLASH_CLOSESTVENDOR1 = "/cvn"
SLASH_CLOSESTVENDOR2 = "/closestvendor"
SlashCmdList["CLOSESTVENDOR"] = function(msg)
    if not DB then return end
    -- A settings page change still waiting for its timer is written first, so it is not attributed
    -- to this command; its timer then does nothing.
    if settingsPending then settingsWait = settingsWait + 1; noteSettings() end
    local lines, action = ns.Commands.Run(CHAR.cfg, msg, A.classToken(), A.itemName)
    noteSettings()
    for _, line in ipairs(lines) do say(line) end
    if action and action[1] == "read" then return end
    if action and action[1] == "testsettings" then swapTestSettings(action[2]) return end
    if action and action[1] == "open" then
        if openSettings(action[2]) then return end
        say(L["The settings page is not available here: %s. Use /cvn help."]:format(ns.Options.failure or colorNote))
        return
    end
    if action and action[1] == "debug" then
        if log.shared and log.shared.HandleCommand(action[2] and "debug on" or "debug off") then return end
        -- The off line is written before the log stops, so both directions are recorded.
        if not action[2] then log.Add("debug log turned off") end
        log.SetEnabled(action[2])
        if action[2] then log.Add("debug log turned on") end
        return
    end
    if action and action[1] == "log" then
        if action[2]=="clear" and decisions.Shown("CLOSESTVENDOR_CLEAR_LOG") then return end
        local function confirm(accept,cancel)
            log.CancelClear()
            log.cancel=cancel
            local function clear()
                pendingReport=nil
                ns.Report.Close()
                say(accept() and L["Recording cleared."] or L["The recording was not cleared. Try again."])
            end
            ask("CLOSESTVENDOR_CLEAR_LOG", L["The recorded debug entries go away. Learned places and settings stay."],
                {accept=clear,cancel=cancel,title=L["Clear the recording?"],caption=L["Clear recording"],
                    label=L["Debug log"],reason=L["You cannot undo this action."]})
        end
        if log.shared then
            log.shared.HandleCommand(action[2]=="clear" and "log clear" or "log",{show=showReport,confirmClear=confirm})
        elseif action[2]=="clear" then confirm(log.Clear)
        else showReport() end
        return
    end
    if action and action[1] == "sound" then
        playCue(CHAR.cfg.remindSound)
        return
    end
    if action and action[1] == "find" then
        if controller then controller.Find(action[2]) end
        return
    end
    if action and action[1] == "test" then
        local problem = controller and controller.Test(action[2])
        if problem then say(problem) end
        return
    end
    if action and action[1] == "hud" and action[2] == "pick" then
        -- The picker works wherever the game has one, settings page or not.
        local r, g, b = ns.Status.Color(CHAR.cfg.hudColor)
        local gen = pickGen
        local opened = A.hasColorPicker() and A.pickColor(r or 0, g or 0, b or 0, function(nr, ng, nb)
            if gen ~= pickGen then return end -- test settings switched since: the pick is for the other set
            CHAR.cfg.hudColor = ns.Status.Hex(nr, ng, nb)
            applyWindow()
            noteSettingsSoon()
        end)
        if not opened then
            say(L["This game has no color picker; use /cvn hud color #rrggbb, or black or reset."])
        end
        return
    end
    if action and action[1] == "demo" then
        -- A tour of real routes, questions and notifications (Controller.Demo), with made-up status
        -- window rows while it runs. The waypoint the player had before comes back at the end.
        if not controller then return end
        endShows() -- a new demo replaces the old one, any preview and any notification
        local snap, fake = ns.Status.Demo(ns.Status.Roller(A.now()), CHAR.cfg)
        local started = controller.Demo(function()
            sampleKind = nil
            if tracker then pcall(tracker.Demo, nil) end
            refreshWindow()
        end)
        if not started then say(L["The demo needs a working timer API."]) return end
        sampleKind = "demo"
        say(L["Demo: real routes, questions and notifications, one every five seconds. Your previous waypoint comes back at the end."])
        if tracker then pcall(tracker.Demo, ns.Status.Visible(ns.Status.Rows(snap, fake), fake)) end
        return
    end
    if action and action[1] == "preview" then
        local kind = action[2]
        local token = sampleToken + 1
        local function finish()
            if token ~= sampleToken then return end
            sampleKind = nil
            if tracker then pcall(tracker.Demo, nil) end
            if A.hideSamples then A.hideSamples() end
            refreshWindow()
        end
        if not A.after(10, finish) then say(L["Visual previews need a working timer API."]); return end
        endShows() -- a new preview replaces any demo, preview or notification
        sampleToken = token
        sampleKind = kind
        if kind == "hud" then
            local snap, fake = ns.Status.Demo(ns.Status.Roller(A.now()), CHAR.cfg)
            if tracker then pcall(tracker.Demo, ns.Status.Visible(ns.Status.Rows(snap, fake), fake)) end
        end
        if kind == "notice" then
            -- The sample renderer of the chosen style and the notification sound, even while notices are off.
            local text = L["Preview — Supply vendor (Elwynn Forest), 120 yards. Low food. Alternative: Repair vendor (Westfall), 240 yards."]
            if CHAR.cfg.notificationStyle == "warning" then
                if A.sampleWarning then A.sampleWarning(text, 10) end
                playCue(CHAR.cfg.remindSound)
            elseif not showCard(text, { type = "sample", title = L["Preview: Supply vendor"],
                    detail = L["Elwynn Forest · 120 yd. Low food."], temporary = true }, true, 10) then
                playCue(CHAR.cfg.remindSound)
            end
        end
        if kind == "prompt" then
            ask("CLOSESTVENDOR_SAMPLE", L["Preview — Navigate to the sample vendor? These buttons perform no gameplay action."],
                {accept=function() end,label=L["Preview"],reason=L["No waypoint will change."]})
        end
        return
    end
    if action and action[1] == "hud" and action[2] == "reset" then
        if tracker and tracker.Move then tracker.Move.Cancel() end
        for k in pairs(CHAR.hud) do CHAR.hud[k] = nil end
        log.Add("status window position reset")
    end
    if ns.Options.Refresh then ns.Options.Refresh() end
    refreshNav() -- /cvn nav may have changed the waypoint method
    evaluate() -- a changed threshold may apply right away
    applyWindow() -- and so may a window setting or a row mode
end

-- Run the ammo and reagent purchase parts named in order. A part that stopped because an item was not
-- loaded, and asked and bought nothing, is kept to run again.
local MERCHANT_PARTS = {
    ammo = function()
        local _, spent = ns.Ammo.OnMerchant(CHAR.cfg, AMMO_ENV)
        ammoSpent = spent or 0
    end,
    reagents = function() ns.Reagents.OnMerchant(CHAR.cfg, REAGENT_ENV) end,
}
local ASKS = { ammo = { "ammoBuyEnabled", "ammoBuyPrompt" }, reagents = { "reagentBuyEnabled", "reagentBuyPrompt" } }
runMerchantParts = function(names)
    for _, name in ipairs(names) do
        if CHAR.cfg[ASKS[name][1]] and CHAR.cfg[ASKS[name][2]]
                and (decisions.Shown(POPUP_AMMO) or decisions.Shown(POPUP_REAGENTS)) then
            waitParts[#waitParts + 1] = name
            log.Add("purchase question waits: " .. name)
        else
            A.resetItemData()
            merchantActed = false
            MERCHANT_PARTS[name]()
            local missing = A.missingItems()
            if missing and not merchantActed then
                retryParts[#retryParts + 1] = name
                for id in pairs(missing) do retryItems[id] = true end
            end
        end
    end
end

ns.frame = CreateFrame("Frame")
ns.frame:SetScript("OnEvent", function(_, event, arg1)
    -- Fires for every item the game loads, so it is handled before anything is logged.
    if event == "GET_ITEM_INFO_RECEIVED" and relearnMerchant and DB then learnMerchant(false) end
    if event == "GET_ITEM_INFO_RECEIVED" then
        if #retryParts > 0 and retryItems[arg1] and retries < MAX_RETRIES and DB then
            retries = retries + 1
            local names = retryParts
            retryParts, retryItems = {}, {}
            ammoSpent = 0 -- the game has answered the earlier purchase by now; money is what it says
            if log then log.Add("item data arrived: trying the merchant purchase again") end
            runMerchantParts(names)
        end
        return
    end
    if event == "CONFIRM_BINDER" then
        if DB then noteBinder(arg1) end
        return
    end
    if event == "HEARTHSTONE_BOUND" or event == "PLAYER_LOGOUT" then
        -- Logout and reload also apply a bind the client did not announce, before the question is lost.
        if event=="PLAYER_LOGOUT" and ns.Options.profiles then ns.Options.profiles.save() end
        if DB then learnHearth() end
        return
    end
    if event == "MERCHANT_CLOSED" then
        retryParts, retryItems, relearnMerchant, waitParts = {}, {}, false, {}
        -- A purchase question ends with its merchant, unanswered: nothing is bought.
        -- Logged only after the hide, once the question is confirmed gone; still shown is a failure.
        local function close(which, closed, failed)
            local was = decisions.Shown(which)
            decisions.Close(which)
            if log and was then log.Add(decisions.Shown(which) and failed or closed) end
        end
        close(POPUP_AMMO, "purchase question closed with the merchant: ammo",
            "FAILED: purchase question still shown after the merchant closed: ammo")
        close(POPUP_REAGENTS, "purchase question closed with the merchant: reagents",
            "FAILED: purchase question still shown after the merchant closed: reagents")
        return
    end
    if event == "PLAYER_TARGET_CHANGED" or event == "UPDATE_MOUSEOVER_UNIT" or event == "NAME_PLATE_UNIT_ADDED" then
        local unit = event == "PLAYER_TARGET_CHANGED" and "target" or event == "UPDATE_MOUSEOVER_UNIT" and "mouseover" or arg1
        if DB and type(unit) == "string" then learnStanding(unit) end
        return
    end
    -- Only the player's own gear, casts and pet matter; party and raid members fire these too.
    if (event == "UNIT_INVENTORY_CHANGED" or event == "UNIT_SPELLCAST_SUCCEEDED" or event == "UNIT_PET") and arg1 ~= "player" then return end
    if event=="BAG_UPDATE_DELAYED" or event=="PLAYER_EQUIPMENT_CHANGED" or event=="UNIT_INVENTORY_CHANGED" then
        ns.Options.AmmoChanged()
    end
    if event == "UPDATE_INVENTORY_DURABILITY" or event == "UNIT_INVENTORY_CHANGED" then
        evaluateSoon() -- not logged one by one: the burst gets one line
        return
    end
    if log and (event ~= "ADDON_LOADED" or arg1 == ADDON) then
        log.Add("event " .. event .. (arg1 ~= nil and (" " .. tostring(arg1)) or ""))
    end
    if event == "ADDON_LOADED" then
        if arg1 == ADDON then
            init()
        elseif arg1 == "NorgannonDB" and started then
            readExternal()
            log.Add("NorgannonDB: " .. externalText())
            rebuildBuckets()
            rebuildTrainers()
            evaluate()
            touchWindow()
        end
        if started and arg1 ~= ADDON then refreshNav() end -- TomTom or WaypointUI may load late
    elseif event == "PLAYER_LOGIN" then
        start()
    elseif event == "MERCHANT_SHOW" then
        decisions.Close(POPUP_AMMO)
        decisions.Close(POPUP_REAGENTS)
        -- A gear check still waiting runs first, so a repair question it makes is the one the merchant answers.
        if burstQueued then flushBurst() end
        if DB then learnMerchant(true) end
        if controller then controller.OnMerchantShow() end
        if DB then
            retryParts, retryItems, retries, waitParts = {}, {}, 0, {}
            runMerchantParts({ "ammo", "reagents" })
        end
    elseif event == "TRAINER_SHOW" or event == "TRAINER_UPDATE" then
        local trades, first
        if DB then trades, first = learnTrainer(event == "TRAINER_SHOW") end
        -- Probe for trainer tiers (which trainer teaches which rank): with debugging on, log every
        -- service the window lists, with its level and skill requirements and the filter states. Once
        -- per window, when its services first become readable (also on a late TRAINER_UPDATE).
        if trades and first and log and log.Enabled() then
            local services, filters = A.trainerServices()
            log.Add(("trainer services: %d listed; filters available=%s unavailable=%s used=%s"):format(#services,
                tostring(filters.available), tostring(filters.unavailable), tostring(filters.used)))
            for _, s in ipairs(services) do
                log.Add(("  service: %s | %s | %s | %s | level %s | needs %s %s"):format(tostring(s.skill), tostring(s.name),
                    tostring(s.sub), tostring(s.kind), tostring(s.level), tostring(s.reqSkill), tostring(s.reqRank)))
            end
        end
        if trades and controller then controller.OnTrainerShow(trades) end
    elseif event == "AUCTION_HOUSE_SHOW" then
        if DB then learnAuctioneer() end
    elseif event == "SKILL_LINES_CHANGED" then
        skillCache = nil
        if controller then controller.OnSkillChange() end
        touchWindow()
    elseif event == "TRADE_SKILL_SHOW" or event == "UNIT_SPELLCAST_SUCCEEDED" then
        -- A craft is a successful cast while a tradeskill or craft window is open.
        local name = DB and A.craftProfession()
        if name then
            CHAR.professions[name] = true
            if event == "UNIT_SPELLCAST_SUCCEEDED" and controller then controller.OnCraft() end
        end
    else
        if event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
            if DB then learnHearth() end
            if started then refreshNav() end
            if controller then controller.OnPlaceChange() end
        end
        evaluate()
        touchWindow()
    end
end)
for _, e in ipairs({ "ADDON_LOADED", "PLAYER_LOGIN", "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA",
        "BAG_UPDATE_DELAYED", "UPDATE_INVENTORY_DURABILITY", "UNIT_INVENTORY_CHANGED", "PLAYER_EQUIPMENT_CHANGED",
        "PLAYER_REGEN_ENABLED", "MERCHANT_SHOW", "TRAINER_SHOW", "TRAINER_UPDATE", "SKILL_LINES_CHANGED",
        "TRADE_SKILL_SHOW", "UNIT_SPELLCAST_SUCCEEDED", "SPELLS_CHANGED", "PLAYER_LOGOUT" }) do
    ns.frame:RegisterEvent(e)
end
-- Registering an event the client does not have is an error, and this one's name is unverified.
pcall(ns.frame.RegisterEvent, ns.frame, "AUCTION_HOUSE_SHOW")
pcall(ns.frame.RegisterEvent, ns.frame, "GET_ITEM_INFO_RECEIVED")
pcall(ns.frame.RegisterEvent, ns.frame, "MERCHANT_CLOSED")
-- The innkeeper's bind question, and (newer clients) the bind itself: the hearthstone point's position.
pcall(ns.frame.RegisterEvent, ns.frame, "CONFIRM_BINDER")
pcall(ns.frame.RegisterEvent, ns.frame, "HEARTHSTONE_BOUND")
-- Warnings wait while dead or a ghost; coming back to life checks again.
pcall(ns.frame.RegisterEvent, ns.frame, "PLAYER_ALIVE")
pcall(ns.frame.RegisterEvent, ns.frame, "PLAYER_UNGHOST")
-- Seeing an NPC tells whether it will trade with this character (reputation).
for _, e in ipairs({ "PLAYER_TARGET_CHANGED", "UPDATE_MOUSEOVER_UNIT", "NAME_PLATE_UNIT_ADDED" }) do
    pcall(ns.frame.RegisterEvent, ns.frame, e)
end
pcall(ns.frame.RegisterEvent, ns.frame, "UNIT_PET") -- the active pet, so its diet follows pet changes
