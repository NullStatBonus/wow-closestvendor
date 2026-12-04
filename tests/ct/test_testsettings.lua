-- Test settings across a reload and with CheckThat's run hook, in the whole addon on each client (make test-ct).
local ct = ...

local function bags() return ClosestVendorCharDB.cfg.bagThreshold end

local function logged(text)
    local n = 0
    for _, e in ipairs(ClosestVendorCharDB.log.entries) do
        if e.msg == text then n = n + 1 end
    end
    return n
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

-- covers: Test settings follow the CheckThat run
ct.test("a run turns test settings on once and restores them at its end", function(ctx)
    ctx.slash("/cvn debug on")
    ctx.reload() -- the registration line is written at login, with the log on
    ctx.eq(logged("checkthat: run hook registered"), 1, "registration logged")
    ctx.slash("/cvn bags 7")
    ctx.run("start")
    ctx.eq(bags(), 2, "defaults during the run")
    ctx.slash("/cvn bags 5")
    ctx.reload() -- CheckThat sends the start again
    ctx.eq(bags(), 5, "the repeated start resets nothing")
    ctx.eq(logged("test settings: run started"), 1, "one start")
    ctx.eq(logged("test settings: run already seen"), 1, "the repeat is seen")
    ctx.run("end", { reason = "ended" })
    ctx.eq(bags(), 7, "own settings back")
    ctx.eq(logged("test settings: run ended: ended"), 1, "end logged")
end)

-- covers: Test settings follow the CheckThat run
ct.test("a login with no run open restores what a run left on", { savedVariables = {
    ClosestVendorCharDB = { cfg = { bagThreshold = 2 }, testRun = "r1", realSettings = { cfg = { bagThreshold = 7 }, hud = {}, toast = {} } },
} }, function(ctx)
    ctx.eq(bags(), 7, "own settings back")
    ctx.eq(ClosestVendorCharDB.realSettings, nil, "nothing left aside")
end)

local function left(run)
    return { ClosestVendorCharDB = { cfg = { bagThreshold = 2 }, testRun = run, realSettings = { cfg = { bagThreshold = 7 }, hud = {}, toast = {} } } }
end

-- covers: Test settings follow the CheckThat run
ct.test("a login without CheckThat restores what a run left on", { checkThat = "missing", savedVariables = left("r1") }, function(ctx)
    ctx.eq(bags(), 7, "own settings back")
    ctx.eq(ClosestVendorCharDB.realSettings, nil, "nothing left aside")
end)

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
