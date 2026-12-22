-- Test settings across a reload and with CheckThat's run hook, in the whole addon on each client (make test-ct).
local ct = ...

local function bags() return ClosestVendorCharDB.cfg.bagThreshold end

local function logged(text)
    local n = 0
    for _, e in ipairs(ClosestVendorCharDB.log.entries) do
        if e.msg == text or e.msg:sub(-#text-7) == "[Core] " .. text or e.msg:sub(-#text-6) == "[Log] " .. text then n = n + 1 end
    end
    return n
end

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

-- covers: Test settings mode
-- covers: Test settings last until turned off
ct.test("test settings hold across a reload, then give the player's own back", function(ctx)
    ctx.slash("/cvn bags 7")
    ctx.slash("/cvn testsettings on")
    ctx.eq(bags(), 2, "defaults while on")
    ctx.reload()
    ctx.eq(bags(), 2, "defaults after a reload")
    ctx.eq(ClosestVendorCharDB.realSettings.cfg.bagThreshold, 7, "own settings put aside")
    ctx.slash("/cvn testsettings off")
    ctx.eq(bags(), 7, "own settings back")
    ctx.eq(ClosestVendorCharDB.realSettings, nil, "nothing left aside")
end)

-- covers: Plans run under test settings
ct.test("merchant setup logs confirmation and keeps best grades after reload", function(ctx)
    ctx.run("start")
    ctx.slash("/cvn debug on")
    ctx.slash("/cvn buy ask")
    ctx.eq(logged("setting changed: ammoBuyPrompt false -> true"), 1, "merchant card evidence")
    ctx.slash("/cvn arrows best")
    ctx.slash("/cvn bullets best")
    ctx.reload()
    local cfg = ClosestVendorCharDB.cfg
    ctx.eq(cfg.ammoBuyPrompt, true, "confirmation still required")
    ctx.eq(cfg.arrowGrade, "best", "arrows")
    ctx.eq(cfg.bulletGrade, "best", "bullets")
end)

-- covers: Deterministic release checks
ct.test("core setup isolates the bag warning across reload", function(ctx)
    local before = mine()
    ctx.run("start")
    ctx.slash("/cvn debug on")
    ctx.eq(logged("debug log turned on"), 1, "setup begins")
    for _, command in ipairs({ "buy", "ammo", "supplies", "reagents", "trade", "dur" }) do
        ctx.slash("/cvn " .. command .. " off")
        local key = command == "buy" and "ammoBuy" or command
        ctx.eq(logged("setting changed: " .. key .. "Enabled true -> false"), 1, command .. " card evidence")
    end
    ctx.reload()
    ctx.advance(6)
    ctx.eq(ctx.entry("active"), nil, "no competing warning on empty bags")
    local cfg = ClosestVendorCharDB.cfg
    for _, key in ipairs({ "ammoBuy", "ammo", "supplies", "reagents", "trade", "dur" }) do
        ctx.eq(cfg[key .. "Enabled"], false, key .. " disabled during test")
    end
    ctx.eq(cfg.bagEnabled, true, "bag warning remains enabled")
    ctx.run("end", { reason = "ended" })
    ctx.same(mine(), before, "original preferences restored")
end)

-- covers: Test settings follow the CheckThat run
ct.test("a run turns test settings on once and restores them at its end", function(ctx)
    ctx.slash("/cvn debug on")
    ctx.reload() -- the registration line is written at login, with the log on
    ctx.eq(logged("checkthat: run hook registered"), 1, "registration logged")
    ctx.slash("/cvn bags 7")
    ctx.run("start")
    ctx.eq(bags(), 2, "defaults during the run")
    ctx.slash("/cvn bags 5")
    ctx.slash("/cvn buy off")
    ctx.reload() -- CheckThat sends the start again
    ctx.eq(ClosestVendorCharDB.cfg.ammoBuyEnabled, false, "core merchant visits cannot auto-buy")
    ctx.eq(bags(), 5, "the repeated start resets nothing")
    ctx.eq(logged("test settings: run started"), 1, "one start")
    ctx.eq(logged("test settings: run already seen"), 1, "the repeat is seen")
    ctx.run("end", { reason = "ended" })
    ctx.eq(bags(), 7, "own settings back")
    ctx.eq(ClosestVendorCharDB.cfg.ammoBuyEnabled, true, "original ammo preference restored")
    ctx.eq(logged("test settings: run ended: ended"), 1, "end logged")
end)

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

-- covers: Test settings follow the CheckThat run
ct.test("a CheckThat without the run hook changes no settings", { checkThat = { api = 2 } }, function(ctx)
    ctx.slash("/cvn debug on")
    ctx.reload()
    ctx.eq(logged("checkthat: run hook not available"), 1, "the missing hook is logged")
    ctx.slash("/cvn bags 7")
    ctx.run("start")
    ctx.eq(bags(), 7, "own settings during the run")
    ctx.eq(ClosestVendorCharDB.realSettings, nil, "nothing put aside")
end)
