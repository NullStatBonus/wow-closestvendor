-- The whole addon in TOC order, with the libraries it ships, on each client (make test-ct).
local ct = ...

-- Give each scenario its own backpack. A missing bag size used to suppress food checks.
local function bags(free, food)
    local slots = { { id = 117, count = food or 20 } }
    return { state = { bags = { [0] = { size = 1 + free, slots = slots } } } }
end

ct.test("a fresh account loads with its modules, command and defaults", function(ctx)
    for _, name in ipairs({ "Adapter", "Controller", "Search", "Nav", "Profiles", "Options", "Tracker", "CheckThat", "ShippedVendors" }) do
        ctx.ok(ctx.ns[name], "module " .. name)
    end
    local state=ctx.ns.Options.profiles.read()
    ctx.eq(state.active,"Default","fresh character starts shared")
    ctx.same(ClosestVendorDB, { learned = {}, trainers = {}, auctioneers = {}, notices = ClosestVendorDB.notices,
        settingsProfiles={assigned={[state.character]="Default"},saved={Default={
            cfg=ClosestVendorCharDB.cfg,hud={},toast={}}}} }, "account data")
    ctx.eq(ClosestVendorCharDB.cfg.bagThreshold, 2, "bag threshold")
    ctx.eq(ClosestVendorCharDB.realSettings, nil, "test settings are off")
    ctx.slash("/cvn get bags.threshold")
    local said = ctx.said()
    ctx.ok(said[#said] and said[#said]:find("2", 1, true), "/cvn answers")
end)

-- covers: Entries at login
ct.test("login with room in the bags warns about nothing", bags(20), function(ctx)
    ctx.advance(6)
    ctx.eq(ctx.ns.Adapter.freeSlots(), 20, "the bags were read")
    ctx.eq(ctx.entry("integration"), "working", "the entries answer")
    ctx.eq(type(ctx.entry("version")), "number", "the version entry")
    ctx.eq(ctx.entry("active"), nil, "no warning request")
    ctx.eq(ctx.entry("window"), "hidden", "status window")
end)

-- covers: Bag space trigger
ct.test("full bags show in the status window after login", bags(0), function(ctx)
    ctx.advance(6)
    ctx.eq(ctx.entry("window"), "shown: bags low", "status window")
end)

-- covers: Food and water trigger
ct.test("login with low food and room in the bags", bags(20, 1), function(ctx)
    ctx.advance(6)
    ctx.eq(ctx.entry("active"), "food", "food warning")
    ctx.eq(ctx.entry("window"), "shown: supply:food low", "food row only")
end)

-- covers: Blizzard waypoint fallback
-- covers: Chat fallback
ct.test("with no waypoint addon, each client picks its own method", function(ctx)
    ctx.eq(ctx.entry("nav"), ct.client == "forever" and "native" or "chat", "waypoint method")
    ctx.eq(ctx.entry("external"), "not found", "NorgannonDB")
end)

-- covers: Works without CheckThat
-- An ordered list: pairs() would move these tests between reports.
for _, variant in ipairs({
    { name = "missing", mode = "missing" },
    { name = "late", mode = "late" },
    { name = "older", mode = { api = 2 } },
}) do
    local name, mode = variant.name, variant.mode
    local options = bags(20)
    options.checkThat = mode
    ct.test("loads with CheckThat " .. name, options, function(ctx)
        ctx.advance(6)
        ctx.eq(ctx.ns.CheckThat.Status(), name == "missing" and "not detected" or "working", "integration")
        ctx.eq(ClosestVendorCharDB.cfg.bagThreshold, 2, "settings loaded")
        ctx.eq(ClosestVendorCharDB.realSettings, nil, "test settings are off")
    end)
end
