-- CheckThat.Commands: the slash prefixes a plan's Run buttons may send, declared at login (make test-ct).
local ct = ...

local function logged(text)
    local n = 0
    for _, e in ipairs(ClosestVendorCharDB.log.entries) do
        if e.msg == text or e.msg:sub(-#text-7) == "[Core] " .. text or e.msg:sub(-#text-6) == "[Log] " .. text then n = n + 1 end
    end
    return n
end

ct.test("login declares /cvn and /closestvendor to CheckThat", function(ctx)
    ctx.eq(ctx.ns.CheckThat.commands, true, "CheckThat accepted the commands")
    ctx.eq(ctx.ns.CheckThat.Status(), "working", "integration")
end)

-- covers: Works without CheckThat
ct.test("without CheckThat nothing is declared", { checkThat = "missing" }, function(ctx)
    ctx.eq(ctx.ns.CheckThat.commands, nil, "no call")
    ctx.eq(ctx.ns.CheckThat.Status(), "not detected", "integration")
    ctx.slash("/cvn get bags.threshold")
    local said = ctx.said()
    ctx.ok(said[#said] and said[#said]:find("2", 1, true), "/cvn still answers")
end)

-- covers: Works without CheckThat
ct.test("a CheckThat that loads late gets the commands at login", { checkThat = "late" }, function(ctx)
    ctx.eq(ctx.ns.CheckThat.commands, true, "declared at login")
    ctx.eq(ctx.ns.CheckThat.Status(), "working", "integration")
end)

-- covers: Works without CheckThat
ct.test("a CheckThat without Commands is skipped", { checkThat = { api = 3 } }, function(ctx)
    ctx.slash("/cvn debug on")
    ctx.reload()
    ctx.eq(ctx.ns.CheckThat.commands, nil, "no call")
    ctx.eq(ctx.ns.CheckThat.Status(), "working", "integration")
    ctx.eq(logged("checkthat: commands refused"), 0, "nothing logged")
end)

ct.test("a refused declaration is logged once", function(ctx)
    ctx.slash("/cvn debug on")
    local CT = ctx.ns.CheckThat
    CT.commands = nil
    CheckThat.Commands = function() return false end
    ctx.eq(CT.RegisterCommands(), false, "refused")
    ctx.eq(CT.RegisterCommands(), false, "not retried")
    ctx.eq(logged("checkthat: commands refused"), 1, "logged once")
end)

-- covers: Failure turns the integration off
ct.test("a raising Commands turns the integration off", function(ctx)
    local CT = ctx.ns.CheckThat
    CT.commands = nil
    CheckThat.Commands = function() error("boom") end
    ctx.eq(CT.RegisterCommands(), false, "no declaration")
    ctx.ok(CT.Status():find("^failed: Commands: "), "integration off")
end)
