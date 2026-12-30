-- Shared notices in the whole addon: what reaches LibThatThat's stack, once each, on both clients.
local ct = ...
local BAGS = { state = { bags = { [0] = { size = 21, slots = { { id = 117, count = 20 } } } } } }

local function lib() return LibStub("LibThatThat-1.0") end

-- Every notice event from now on, and every sound the game is asked to play.
local function watch()
    local seen = { events = {}, sounds = {} }
    lib().ObserveNotices("closest vendor test", function(event, r)
        if r.source == "ClosestVendor" then seen.events[#seen.events + 1] = { event = event, r = r } end
    end)
    hooksecurefunc("PlaySound", function(id, channel) seen.sounds[#seen.sounds + 1] = tostring(id) .. " " .. tostring(channel) end)
    function seen.of(event)
        local list = {}
        for _, e in ipairs(seen.events) do if e.event == event then list[#list + 1] = e.r end end
        return list
    end
    return seen
end

-- Click the live Bag space row of the status window: a real route.
local function route(ctx)
    ctx.slash("/cvn hud row bags always")
    ctx.advance(1)
    local function find(f)
        if f:IsObjectType("Button") and f.title and f:IsVisible() and tostring(f.title:GetText()):find("Bag space", 1, true) then return f end
        for _, child in ipairs({ f:GetChildren() }) do
            local b = find(child)
            if b then return b end
        end
    end
    local row = find(ClosestVendorTracker)
    ctx.ok(row, "a Bag space row")
    ctx.click(row)
    ctx.advance(.5)
end

local function entry(scope)
    local n = ClosestVendorDB.notices
    return n and n.scopes and n.scopes[scope or "Default"] or {}
end

-- covers: Shared notices
ct.test("a route shows one shared notice with its sound, in and out of combat", BAGS, function(ctx)
    local seen = watch()
    route(ctx)
    local shown = seen.of("shown")
    ctx.eq(#shown, 1, "one notice")
    local r = shown[1]
    ctx.eq(r.type, "route_sell", "stable type")
    ctx.eq(r.category, "supplies", "category")
    ctx.eq(r.urgency, "normal", "urgency")
    ctx.eq(r.temporary, nil, "a real notice")
    ctx.ok(r.detail:find("Sell items and free bag space.", 1, true), "says why: " .. r.detail)
    ctx.eq(#seen.sounds, 1, "one sound")
    ctx.ok(seen.sounds[1]:find(" SFX", 1, true), "on the chosen channel")
    ctx.eq(ClosestVendorToast, nil, "no toast of its own")
    ctx.combat(true)
    route(ctx)
    ctx.eq(#seen.of("shown"), 2, "shown in combat too")
    ctx.eq(#seen.sounds, 2, "with its sound")
    ctx.combat(false)
end)

-- covers: Shared notices
ct.test("a muted notice stays silent and shows nothing else", BAGS, function(ctx)
    local seen = watch()
    local settings = assert(lib().NoticeSettings("closest vendor test", { saved = {} }))
    ctx.ok(settings.SetAddon("ClosestVendor", { muted = true }), "muted by the player")
    local warned = 0
    ctx.ns.Adapter.screenMessage = function() warned = warned + 1 end
    route(ctx)
    ctx.eq(#seen.of("muted"), 1, "the notice was sent")
    ctx.eq(#seen.of("shown"), 0, "nothing shown")
    ctx.eq(#seen.sounds, 0, "nothing played")
    ctx.eq(warned, 0, "no Warning instead")
    ctx.eq(ClosestVendorToast, nil, "no toast instead")
    settings.Release()
end)

-- covers: Shared notices
ct.test("samples and tests are temporary, and the newest replaces the last", BAGS, function(ctx)
    local seen = watch()
    ctx.slash("/cvn preview notice")
    ctx.advance(.5)
    ctx.slash("/cvn test remind")
    ctx.advance(.5)
    ctx.ns.Options.Sample("Repair", "Your equipment needs repair.")
    ctx.advance(.5)
    local shown = seen.of("shown")
    ctx.eq(#shown, 3, "three samples")
    for _, class in ipairs({ "MAGE", "WARLOCK" }) do
        ctx.ns.Adapter.classToken = function() return class end
        ctx.slash("/cvn test remind")
        ctx.advance(.5)
    end
    ctx.ns.Adapter.classToken = function() return "WARRIOR" end
    shown = seen.of("shown")
    ctx.eq(shown[4].type .. " " .. shown[5].type, "reminder_food reminder_healthstone", "each class tests its own")
    for _, r in ipairs(shown) do ctx.eq(r.temporary, true, r.type .. " is temporary") end
    ctx.eq(#seen.of("cancelled"), 4, "each one replaced the last")
    ctx.eq(#seen.sounds, 4, "the settings sample is silent")
    route(ctx)
    ctx.eq(#seen.of("cancelled"), 5, "a real route replaces a sample")
end)

local function moved(profile)
    return { savedVariables = { ClosestVendorDB = {}, ClosestVendorCharDB = {
        cfg = { notificationStyle = "toast", toastScale = 150 }, toast = { point = "TOP", relPoint = "TOP", x = 120, y = -300 } } } }
end

-- The check box "Show in its own group" of the Notices tab.
local function ownGroup(on)
    local settings = assert(lib().NoticeSettings("closest vendor test", { saved = {} }))
    local ok = settings.SetAddon("ClosestVendor", { detached = on })
    settings.Release()
    return ok
end

-- covers: Old toast place
ct.test("a moved toast joins the shared stack, and its old place waits for its own group", moved(), function(ctx)
    local key = ctx.ns.Options.profiles.key()
    local e = entry(key)
    ctx.eq(e.migrated, true, "moved over")
    ctx.ok(not e.detached, "in the shared stack")
    ctx.ok(ownGroup(true), "the player wants an own group")
    ctx.eq(e.own.point, "TOP", "measured from the top")
    ctx.ok(math.abs(e.own.x - 180) < 1 and math.abs(e.own.y + 450) < 1, "the same spot on screen: " .. e.own.x .. " " .. e.own.y)
    ctx.reload()
    ctx.eq(entry(key).detached, true, "a second login does not undo it")
end)

-- covers: Old toast place
ct.test("a toast that never moved joins the shared stack", function(ctx)
    ctx.eq(entry().migrated, true, "done")
    ctx.ok(not entry().detached, "shared stack")
end)

-- covers: Old toast place
ct.test("each profile brings its own place, and test settings bring none", moved(), function(ctx)
    local p = ctx.ns.Options.profiles
    local first = p.key()
    ctx.ok(p.apply("create", "Raid", first), "new profile")
    ctx.eq(entry("Raid").migrated, true, "joined")
    ctx.ok(not entry("Raid").detached, "a fresh profile uses the shared stack")
    ctx.eq(entry("Raid").own, nil, "and has no old place")
    ctx.ok(entry(first).own, "the first keeps its old place")
    ctx.slash("/cvn testsettings on")
    ctx.eq(p.key(), nil, "no profile under test settings")
    ctx.eq(entry("Closest Vendor test").migrated, nil, "nothing moved for test settings")
    ctx.reload()
    ctx.slash("/cvn testsettings off")
    ctx.eq(p.key and ctx.ns.Options.profiles.key(), "Raid", "back on the profile")
end)

-- covers: Shared notices
ct.test("another addon's notices share the stack in either order", BAGS, function(ctx)
    local other = assert(lib().RegisterNotices("Other", { title = "Other", saved = {} }))
    local titles = {}
    lib().ObserveNotices("closest vendor order", function(event, r) if event == "shown" then titles[#titles + 1] = r.source end end)
    other.Send({ type = "a", title = "Before" })
    ctx.advance(.2)
    route(ctx)
    other.Send({ type = "b", title = "After" })
    ctx.advance(.2)
    ctx.eq(table.concat(titles, " "), "Other ClosestVendor Other", "all three shown")
    other.Release()
end)

-- covers: Newest request wins
ct.test("reminders of one check show together with one sound", BAGS, function(ctx)
    local seen = watch()
    local A = ctx.ns.Adapter
    A.classToken = function() return "MAGE" end
    A.supplyCounts = function() return {} end
    A.knowsSpell = function() return true end
    ctx.fire("BAG_UPDATE_DELAYED")
    ctx.advance(1)
    local types = {}
    for _, r in ipairs(seen.of("shown")) do types[#types + 1] = r.type end
    table.sort(types)
    ctx.eq(table.concat(types, " "), "reminder_food reminder_water", "both show")
    ctx.eq(#seen.of("cancelled"), 0, "neither replaced the other")
    ctx.eq(#seen.sounds, 1, "one sound")
end)

-- covers: Shared notices
ct.test("a sound pack cue with a numeric file shows its notice and plays once", BAGS, function(ctx)
    local seen, files = watch(), {}
    hooksecurefunc("PlaySoundFile", function(file, channel) files[#files + 1] = tostring(file) .. " " .. tostring(channel) end)
    ctx.ns.Supplies.media = { list = function() return { "Pack" } end, fetch = function() return 567482 end }
    ClosestVendorCharDB.cfg.remindSound = "lsm:Pack"
    route(ctx)
    ctx.eq(#seen.of("shown"), 1, "shown")
    ctx.eq(table.concat(files, ","), "567482 SFX", "one cue on the chosen channel")
end)
