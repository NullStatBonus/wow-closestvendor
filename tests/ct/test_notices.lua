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

-- Is this text on screen under the frame?
local function shows(f, text)
    if not f:IsVisible() then return false end
    for _, r in ipairs({ f:GetRegions() }) do
        if r:IsObjectType("FontString") and r:IsVisible() and r:GetText() == text then return true end
    end
    for _, child in ipairs({ f:GetChildren() }) do if shows(child, text) then return true end end
    return false
end

-- covers: Simple notification settings
ct.test("Appearance shows Theme, Notices, then its own tabs", BAGS, function(ctx)
    local o = ctx.ns.Options
    ctx.slash("/cvn settings theme")
    ctx.eq(o.window.id, "appearance", "Appearance opens")
    ctx.eq(o.tabs.appearance, "theme", "on Theme")
    local titles = {}
    for i, b in ipairs(o.window.tabs.buttons) do titles[i] = b.title:GetText() end
    ctx.eq(table.concat(titles, " "), "Theme Notices Status window Sound", "standard order")
    for i, id in ipairs({ "theme", "notifications", "status-window", "sound" }) do
        ctx.click(o.window.tabs.buttons[i])
        ctx.eq(o.tabs.appearance, id, "opens " .. id)
    end
    ctx.slash("/cvn settings notifications")
    local f = o.window.frame
    ctx.ok(shows(f, "Show sample") and shows(f, "All addons and recent notices"), "own rows and shared settings")
    ctx.ok(not shows(f, "Show a sample"), "one sample button")
    ctx.slash("/cvn set appearance.notification-style warning")
    ctx.advance(.1)
    ctx.ok(shows(f, "Show sample") and not shows(f, "All addons and recent notices"), "Warning hides the shared settings")
end)

local function near(a, b) return type(a) == "number" and math.abs(a - b) < .001 end
local OLD = { savedVariables = { ClosestVendorDB = {}, ClosestVendorCharDB = {
    cfg = { notificationStyle = "toast", toastScale = 150, toastAlpha = 40, toastTextAlpha = 60 }, toast = {} } } }

-- covers: Old toast look
ct.test("a changed toast look comes back in its own group, only for this addon", OLD, function(ctx)
    local function look(what)
        local l = ctx.ns.Options.notices.Look()
        ctx.ok(near(l.scale, 1.5) and near(l.opacity, .4) and near(l.textOpacity, .6) and near(l.iconOpacity, .6), what)
        local c = ClosestVendorCharDB.cfg
        ctx.eq(c.toastScale .. " " .. c.toastAlpha .. " " .. c.toastTextAlpha, "150 40 60", what .. ": old values kept")
    end
    ctx.ok(near(ctx.ns.Options.notices.Look().scale, 1), "the shared look at first")
    ctx.ok(ownGroup(true))
    look("in its own group")
    ctx.ok(not near(ctx.ns.Options.notices.Look(true).scale, 1.5), "other addons keep their look")
    ctx.reload()
    look("after a reload")
    local p = ctx.ns.Options.profiles
    local first = p.key()
    ctx.ok(p.apply("create", "Raid", first))
    ctx.ok(near(ctx.ns.Options.notices.Look().scale, 1), "a new profile starts plain")
    ctx.ok(p.apply("switch", first, "Raid"))
    look("after a profile switch")
    ctx.slash("/cvn testsettings on")
    ctx.ok(near(ctx.ns.Options.notices.Look().scale, 1), "test settings start plain")
    ctx.slash("/cvn testsettings off")
    look("after test settings")
    ctx.ok(ctx.ns.Options.notices.SetLook({ scale = false, opacity = false, textOpacity = false }, false), "reset")
    ctx.reload()
    ctx.ok(near(ctx.ns.Options.notices.Look(false).scale, 1), "a reset stays")
end)

-- covers: Public key registry
ct.test("the old toast keys read and write the look that shows, in percent", OLD, function(ctx)
    ctx.ok(ownGroup(true))
    local function get(key)
        ctx.slash("/cvn get appearance.toast." .. key)
        local said = ctx.said()
        return said[#said]
    end
    ctx.ok(get("scale"):find("150", 1, true) and get("background-opacity"):find("40", 1, true) and get("text-opacity"):find("60", 1, true), "same values")
    ctx.slash("/cvn set appearance.toast.scale 120")
    ctx.ok(near(ctx.ns.Options.notices.Look().scale, 1.2), "written")
    ctx.ok(get("scale"):find("120", 1, true), "read back")
    ctx.eq(ClosestVendorCharDB.cfg.toastScale, 150, "the old saved value stays")
    ctx.slash("/cvn set appearance.toast.text-opacity 50")
    local l = ctx.ns.Options.notices.Look()
    ctx.ok(near(l.textOpacity, .5) and near(l.iconOpacity, .5), "text and icons together, as before")
    for _, bad in ipairs({ 24, 251 }) do
        ctx.slash("/cvn set appearance.toast.scale " .. bad)
        ctx.ok(near(ctx.ns.Options.notices.Look().scale, 1.2), "refused: " .. bad)
    end
    for _, good in ipairs({ 25, 250 }) do
        ctx.slash("/cvn set appearance.toast.scale " .. good)
        ctx.ok(near(ctx.ns.Options.notices.Look().scale, good / 100), "accepted: " .. good)
        ctx.ok(get("scale"):find(tostring(good), 1, true), "read back: " .. good)
    end
end)

-- covers: Public key registry
ct.test("in the shared stack a toast key says that it changes all addons", function(ctx)
    ctx.slash("/cvn set appearance.toast.scale 120")
    local said = ctx.said()
    ctx.ok(said[#said - 1]:find("appearance.toast.scale = 120", 1, true), "set prints the value")
    ctx.ok(said[#said]:find("All compatible addons use this value for their notices.", 1, true), "set says so")
    ctx.ok(near(ctx.ns.Options.notices.Look(true).scale, 1.2), "and does so")
    local before = #ctx.said()
    ctx.slash("/cvn get appearance.toast.scale")
    said = ctx.said()
    ctx.eq(#said, before + 1, "get prints one line")
    ctx.ok(said[#said]:find("appearance.toast.scale = 120", 1, true), "get prints the value")
    ctx.ok(ctx.ns.Options.notices.SetLook({ scale = false }, true))
end)

-- covers: Old toast look
ct.test("one changed value brings the whole old look and place", { savedVariables = { ClosestVendorDB = {}, ClosestVendorCharDB = {
    cfg = { notificationStyle = "toast", toastScale = 120 }, toast = {} } } }, function(ctx)
    ctx.ok(ownGroup(true))
    local l = ctx.ns.Options.notices.Look()
    ctx.ok(near(l.scale, 1.2) and near(l.opacity, 1) and near(l.textOpacity, 1) and near(l.iconOpacity, 1), "not the background of all notices")
    ctx.eq(l.rows, 3, "a separate group starts at three")
    local own = ClosestVendorDB.notices.scopes[ctx.ns.Options.profiles.key()].own
    ctx.eq(own.point, "TOP"); ctx.ok(near(own.x, 0) and near(own.y, -200 * 1.2), "the old default place, in screen units: " .. own.y)
end)

-- covers: Old toast look
ct.test("copy, reset and delete of a profile take its notice settings along", OLD, function(ctx)
    local own, p = ctx.ns.Options.notices, ctx.ns.Options.profiles
    local first = p.key()
    ctx.ok(ownGroup(true))
    ctx.ok(own.SetLook({ scale = 1.7 }, false)) -- a choice made after the move
    ctx.ok(p.apply("create", "Raid", first))
    ctx.ok(near(own.Look().scale, 1), "a new profile is plain")
    ctx.ok(p.apply("copy", first, "Raid"))
    ctx.ok(near(own.Look().scale, 1.7) and near(own.Look().opacity, .4), "a copy has the look of its source")
    ctx.ok(own.SetLook({ scale = .7 }, false))
    ctx.ok(p.apply("switch", first, "Raid"))
    ctx.ok(near(own.Look().scale, 1.7), "the source is unchanged")
    ctx.ok(p.apply("switch", "Raid", first))
    ctx.ok(near(own.Look().scale, .7), "the copy keeps its own")
    ctx.ok(p.apply("reset", "Raid", "Raid"))
    ctx.ok(near(own.Look().scale, 1), "a reset is plain")
    ctx.reload()
    own, p = ctx.ns.Options.notices, ctx.ns.Options.profiles
    ctx.ok(near(own.Look().scale, 1), "and stays plain")
    ctx.ok(p.apply("switch", first, "Raid"))
    ctx.ok(ClosestVendorDB.notices.scopes.Raid, "settings of the profile")
    ctx.ok(p.apply("delete", "Raid", first))
    ctx.eq(ClosestVendorDB.notices.scopes.Raid, nil, "removed with it")
end)

-- covers: Shared notices
ct.test("a look for this addon or for all addons changes only its target", OLD, function(ctx)
    local other = assert(lib().RegisterNotices("Other", { title = "Other", saved = {} }))
    local own = ctx.ns.Options.notices
    ctx.ok(ownGroup(true))
    ctx.ok(own.SetLook({ scale = 1.7 }, false))
    ctx.ok(near(other.Look().scale, 1), "the other addon is unchanged")
    ctx.ok(own.SetLook({ scale = .8 }, true))
    ctx.ok(near(other.Look().scale, .8), "all addons changed")
    ctx.ok(near(own.Look().scale, 1.7), "this addon keeps its own group")
    other.Release()
end)

-- covers: Window theme
ct.test("windows start with Classic, and a chosen theme follows the profile", function(ctx)
    local function themes() return ctx.ns.Notices.themes end
    ctx.eq(themes().Selected(), "classic", "a new player")
    ctx.eq(themes().choices[1].title, "Classic", "the same name as in other addons")
    ctx.eq(themes().Joined(), false, "the shared theme is off")
    ctx.ok(themes().Select("frostguard"))
    ctx.ok(themes().SetLook({ opacity = .7, scale = 1.1 }))
    ctx.reload()
    ctx.eq(themes().Selected(), "frostguard", "kept over a reload")
    ctx.ok(near(themes().Look().opacity, .7) and near(themes().Look().scale, 1.1), "with its look")
    local p = ctx.ns.Options.profiles
    ctx.ok(p.apply("create", "Raid", "Default"))
    ctx.eq(themes().Selected(), "classic", "a new profile starts with Classic")
    ctx.eq(themes().Look().opacity, nil, "and plain")
    ctx.ok(p.apply("switch", "Default", "Raid"))
    ctx.eq(themes().Selected(), "frostguard", "back with the profile")
    ctx.ok(near(themes().Look().opacity, .7), "and its look")
    ctx.ok(themes().SetLook({ opacity = false, scale = false }))
    ctx.reload()
    ctx.eq(themes().Look().opacity, nil, "a reset stays")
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

-- covers: Window theme
ct.test("the status window takes theme colors but keeps its own size, opacity and color", BAGS, function(ctx)
    ctx.slash("/cvn preview hud")
    local f = ClosestVendorTracker
    local panel = f:GetChildren()
    local fill
    hooksecurefunc((panel:GetRegions()), "SetColorTexture", function(_, r, g, b) fill = { r, g, b } end)
    local themes, cfg = ctx.ns.Notices.themes, ClosestVendorCharDB.cfg
    ctx.ok(themes.Select("black"))
    ctx.advance(1)
    ctx.same(fill, { 0, 0, 0 }, "black theme")
    local title
    local function find(frame)
        for _, r in ipairs({ frame:GetRegions() }) do
            if r:IsObjectType("FontString") and r:GetText() == "Closest Vendor" then title = r end
        end
        for _, child in ipairs({ frame:GetChildren() }) do find(child) end
    end
    local function shade() local r, g, b = title:GetTextColor(); return ("%.2f %.2f %.2f"):format(r, g, b) end
    find(panel)
    local plain = shade()
    ctx.ok(themes.Select("frostguard"))
    ctx.advance(1)
    ctx.ok(shade() ~= plain, "the title takes the theme color")
    local _, want = ctx.ns.Notices.PanelStyle()
    ctx.same(fill, { want[1], want[2], want[3] }, "theme color")
    ctx.ok(want[3] > 0, "not black")
    local function ink(frame, out)
        for _, r in ipairs({ frame:GetRegions() }) do
            if r:IsObjectType("FontString") and (r:GetText() or "") ~= "" then out[#out + 1] = ("%.2f"):format(select(4, r:GetTextColor()) or 1) end
        end
        for _, child in ipairs({ frame:GetChildren() }) do ink(child, out) end
        return table.concat(out, " ")
    end
    local text = ink(panel, {})
    ctx.ok(text ~= "", "has text")
    local scale, alpha = f:GetScale(), (panel:GetRegions()):GetAlpha()
    ctx.ok(themes.SetLook({ opacity = .2, textOpacity = .3, scale = 1.6 }))
    ctx.advance(1)
    ctx.ok(near(f:GetScale(), scale) and near((panel:GetRegions()):GetAlpha(), alpha), "own size and opacity")
    ctx.eq(ink(panel, {}), text, "own text opacity")
    ctx.ok(near(panel:GetEffectiveScale(), f:GetEffectiveScale()), "the panel is not scaled either")
    cfg.hudColor = "800000"
    ctx.ok(themes.Select("wildgrove"))
    ctx.advance(1)
    ctx.ok(near(fill[1], 128 / 255) and fill[2] == 0, "a color the player set wins")
end)

-- covers: Window theme
ct.test("a stored profile from an older version comes up black with its toast look", function(ctx)
    local p = ctx.ns.Options.profiles
    local first = p.key()
    ctx.ok(p.apply("create", "Old", first))
    ctx.ok(p.apply("switch", first, "Old"))
    local cfg = ClosestVendorDB.settingsProfiles.saved.Old.cfg
    cfg.theme, cfg.look, cfg.toastScale = nil, nil, 140
    ClosestVendorDB.notices.scopes.Old = nil
    ctx.ok(p.apply("switch", "Old", first))
    ctx.eq(ctx.ns.Notices.themes.Selected(), "black")
    ctx.ok(ownGroup(true))
    ctx.ok(near(ctx.ns.Options.notices.Look().scale, 1.4), "its toast size")
end)

-- covers: Appearance tabs
ct.test("without the standard tabs the old toast controls and values serve", OLD, function(ctx)
    local o, P = ctx.ns.Options, ctx.ns.Presentation
    o.notices, o.themes, P.notices = nil, nil, nil
    if o.launcher then o.launcher.Release() end
    o.window, o.widgets, o.launcher = nil, nil, nil
    ctx.slash("/cvn settings theme")
    ctx.eq(o.tabs.appearance, "notifications", "no Theme tab to open")
    ctx.eq(P.KEYS["appearance.toast.scale"].get(ClosestVendorCharDB.cfg), 150, "old value")
    ctx.slash("/cvn set appearance.toast.scale 130")
    ctx.eq(ClosestVendorCharDB.cfg.toastScale, 130, "old setting still writes")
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
