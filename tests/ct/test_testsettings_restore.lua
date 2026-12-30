-- The player's own settings come back after test settings, in the whole addon on each client (make test-ct).
-- Kept apart from test_testsettings.lua: ct stops a file that runs longer than 300 seconds on one client.
local ct = ...

local function bags() return ClosestVendorCharDB.cfg.bagThreshold end

local function copy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = copy(x) end
    return t
end

-- The three tables test settings put aside, as they are now.
local function mine()
    local c = ClosestVendorCharDB
    return { cfg = copy(c.cfg), hud = copy(c.hud), toast = copy(c.toast) }
end

-- The player's own settings, not the defaults: a setting, a status window place and a toast place.
local function own(ctx)
    ctx.slash("/cvn bags 7")
    local c = ClosestVendorCharDB
    c.hud.point, c.hud.x, c.hud.y = "TOPLEFT", 120, -80
    c.toast.point, c.toast.relPoint, c.toast.x, c.toast.y = "TOP", "TOP", 0, -200
    return mine()
end

-- A run turned test settings on and ended while the addon was not loaded: the marker and the put-aside copy stay.
local function leftover(ctx)
    local mineBefore = own(ctx)
    ctx.slash("/cvn testsettings on")
    ClosestVendorCharDB.testRun = "r1"
    ClosestVendorCharDB.cfg.bagThreshold = 5 -- a change during that run
    ctx.reload()
    return mineBefore
end

for _, reason in ipairs({ "ended", "replaced", "deleted" }) do
    -- covers: Test settings follow the CheckThat run
    ct.test("the run end gives the player's whole settings back: " .. reason, function(ctx)
        local before = own(ctx)
        ctx.run("start")
        ctx.ok(ClosestVendorCharDB.testRun, "run marker")
        ctx.same(ClosestVendorCharDB.realSettings, before, "the copy put aside")
        ctx.slash("/cvn bags 5") -- a change during the run is dropped
        ClosestVendorCharDB.hud.x = 300
        ctx.reload() -- CheckThat sends the start again: the copy put aside stays the player's
        ctx.same(ClosestVendorCharDB.realSettings, before, "the copy kept across the reload")
        ctx.run("end", { reason = reason })
        ctx.same(mine(), before, "the player's own settings")
        ctx.eq(ClosestVendorCharDB.testRun, nil, "no run marker")
        ctx.eq(ClosestVendorCharDB.realSettings, nil, "nothing left aside")
    end)
end

-- covers: Test settings follow the CheckThat run
ct.test("a login with no run open gives back what a run left on", function(ctx)
    local before = leftover(ctx)
    ctx.same(mine(), before, "the player's own settings")
    ctx.eq(ClosestVendorCharDB.testRun, nil, "no run marker")
    ctx.eq(ClosestVendorCharDB.realSettings, nil, "nothing left aside")
end)

-- covers: Test settings follow the CheckThat run
ct.test("a login without CheckThat gives back what a run left on", { checkThat = "missing" }, function(ctx)
    local before = leftover(ctx)
    ctx.same(mine(), before, "the player's own settings")
    ctx.eq(ClosestVendorCharDB.realSettings, nil, "nothing left aside")
end)

-- covers: Test settings follow the CheckThat run
ct.test("a login with a CheckThat without the run hook gives back what a run left on", { checkThat = { api = 2 } }, function(ctx)
    local before = leftover(ctx)
    ctx.same(mine(), before, "the player's own settings")
    ctx.eq(ClosestVendorCharDB.realSettings, nil, "nothing left aside")
end)

local function left(run)
    return { ClosestVendorCharDB = { cfg = { bagThreshold = 2 }, testRun = run, realSettings = { cfg = { bagThreshold = 7 }, hud = {}, toast = {} } } }
end

-- covers: Test settings follow the CheckThat run
ct.test("a login without CheckThat keeps test settings typed by hand", { checkThat = "missing", savedVariables = left(nil) }, function(ctx)
    ctx.eq(bags(), 2, "still the test set")
    ctx.eq(ClosestVendorCharDB.realSettings.cfg.bagThreshold, 7, "own settings still aside")
end)
