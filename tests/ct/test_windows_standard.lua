local ct = ...
-- The rules every addon with LibThatThat windows follows (its docs/WINDOWS-STANDARD.md).
local TYPED = { ["×"] = true, ["<"] = true, [">"] = true, ["x"] = true, ["X"] = true, ["..."] = true }

-- Calls each(button) for every visible button.
local function buttons(frame, each)
    if not frame:IsVisible() then return end
    if frame:IsObjectType("Button") then each(frame) end
    for _, child in ipairs({ frame:GetChildren() }) do buttons(child, each) end
end

local function check(ctx, name, frame)
    local close
    buttons(frame, function(b)
        for _, r in ipairs({ b:GetRegions() }) do
            if r:IsObjectType("FontString") and r:IsVisible() then ctx.ok(not TYPED[r:GetText() or ""], name .. " types " .. tostring(r:GetText())) end
        end
        if b.SetGlyph and b.glyph.name == "close" then close = b end
    end)
    ctx.ok(close, name .. " has the shared close button")
    local bar = close:GetParent()
    ctx.eq(close:GetWidth() .. " " .. close:GetHeight(), "24 24", name)
    ctx.ok(math.abs(bar:GetRight() - close:GetRight() - 4) < .5 and math.abs(bar:GetTop() - close:GetTop() - 4) < .5, name .. ": 4 from the corner")
    close:Click()
    ctx.ok(not frame:IsVisible(), name .. " closes")
end

-- covers: Shared window buttons
ct.test("settings, debug report and vendor list have the shared close button", {
    state = { bags = { [0] = { size = 21, slots = { { id = 117, count = 20 } } } } } }, function(ctx)
    ctx.slash("/cvn settings")
    check(ctx, "settings", ctx.ns.Options.window.frame)
    local before = {}
    for _, f in ipairs({ UIParent:GetChildren() }) do before[f] = f:IsVisible() end
    ctx.slash("/cvn log")
    local report
    for _, f in ipairs({ UIParent:GetChildren() }) do if f:IsVisible() and not before[f] and f:GetHeight() > 100 then report = f end end
    ctx.ok(report, "the report is open")
    check(ctx, "debug report", report)
    local picker = ctx.ns.Shared.Vendors("Other vendors", { { npc = 302, text = "Merchant", func = function() end } })
    check(ctx, "vendor list", picker.frame)
end)
