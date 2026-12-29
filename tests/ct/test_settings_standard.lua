local ct = ...
-- The rules every addon with LibThatThat settings follows (its docs/SETTINGS-STANDARD.md).
local BAGS = { state = { bags = { [0] = { size = 21, slots = { { id = 117, count = 20 } } } } } }

-- Visible texts under a frame, top to bottom.
local function texts(frame)
    local found = {}
    local function read(f)
        if not f:IsVisible() then return end
        for _, r in ipairs({ f:GetRegions() }) do
            if r:IsObjectType("FontString") and r:IsVisible() and (r:GetText() or "") ~= "" then
                found[#found + 1] = { r:GetText(), r:GetTop() or 0 }
            end
        end
        for _, child in ipairs({ f:GetChildren() }) do read(child) end
    end
    read(frame)
    table.sort(found, function(a, b) return a[2] > b[2] end)
    local at, out = {}, {}
    for i, t in ipairs(found) do at[t[1]] = at[t[1]] or i; out[i] = t[1] end
    return at, table.concat(out, " | ")
end

-- covers: Settings landmarks
ct.test("every page has one short line and its sidebar heading", BAGS, function(ctx)
    local o = ctx.ns.Options
    for _, id in ipairs({ "home", "restock", "navigation", "appearance", "advanced" }) do
        local help = o.tree.args[id].args.intro.name
        ctx.ok(#help <= 100, id .. ": " .. #help .. " characters")
        ctx.ok(help:match("^[^.]+%.$"), id .. ": one sentence: " .. help)
    end
    ctx.slash("/cvn settings home")
    local at = texts(o.window.frame)
    ctx.ok(at.Setup and at.Display and at.Addon, "sidebar headings")
    ctx.ok(at["Show notices on screen"] and at.Notices, "the notices section")
    ctx.ok(at["%"] and at["Warn below this durability"], "the unit stands beside the number")
    ctx.ok(math.abs(o.window.frame:GetWidth() - 940) < 1 and math.abs(o.window.frame:GetHeight() - 620) < 1, "standard size")
end)

-- covers: Settings landmarks
ct.test("a reason shows only while its row is off", BAGS, function(ctx)
    local o = ctx.ns.Options
    ctx.slash("/cvn settings home")
    ctx.eq(texts(o.window.frame)["Turn on this warning first."], nil, "all warnings are on")
    ClosestVendorCharDB.cfg.durEnabled = false
    o.Refresh()
    ctx.ok(texts(o.window.frame)["Turn on this warning first."], "the durability limit says why")
end)

-- covers: Status window look settings
ct.test("the status window tab has the standard rows, and Default look keeps the rest", BAGS, function(ctx)
    local o, cfg = ctx.ns.Options, ClosestVendorCharDB.cfg
    ctx.slash("/cvn settings status-window")
    local at, all = texts(o.window.frame)
    local last = 0
    for _, name in ipairs({ "Show sample", "Size", "Background color", "Background opacity", "Text opacity", "Icon opacity", "Lock position", "Move" }) do
        ctx.ok(at[name] and at[name] > last, name .. " in order: " .. all)
        last = at[name]
    end
    ctx.ok(at["Reset position"] and at["Default look"], "buttons")
    for _, name in ipairs({ "Scale", "Text and icon opacity", "Preview", "Size and position" }) do ctx.eq(at[name], nil, name) end
    cfg.hudScale, cfg.hudAlpha, cfg.hudTextAlpha, cfg.hudIconAlpha, cfg.hudColor = 150, 40, 60, 30, "102030"
    cfg.hudLocked, cfg.hudRow.bags = true, "always"
    o.DefaultLook()
    ctx.eq(table.concat({ cfg.hudScale, cfg.hudAlpha, cfg.hudTextAlpha, cfg.hudIconAlpha, cfg.hudColor }, " "), "100 100 100 100 000000", "the look of a new player")
    ctx.ok(cfg.hudLocked and cfg.hudRow.bags == "always", "lock and rows stay")
end)

-- covers: Starting look
ct.test("an update keeps the old look, and a new profile and a reset start with Classic", {
    savedVariables = { ClosestVendorDB = {}, ClosestVendorCharDB = { cfg = { bagThreshold = 4, hudTextAlpha = 65 } } } }, function(ctx)
    local cfg, p = ClosestVendorCharDB.cfg, ctx.ns.Options.profiles
    local function look() return table.concat({ ctx.ns.Notices.themes.Selected(), cfg.hudAlpha, cfg.hudTextAlpha, cfg.hudIconAlpha }, " ") end
    ctx.eq(look(), "black 80 65 65", "after the update")
    ctx.reload()
    cfg, p = ClosestVendorCharDB.cfg, ctx.ns.Options.profiles
    ctx.eq(look(), "black 80 65 65", "after a reload")
    local first = p.key()
    ctx.ok(p.apply("create", "Raid", first))
    ctx.eq(look(), "classic 100 100 100", "a new profile")
    ctx.ok(p.apply("switch", first, "Raid"))
    ctx.eq(look(), "black 80 65 65", "back")
    ctx.ok(p.apply("reset", first, first))
    ctx.eq(look(), "classic 100 100 100", "a reset")
    ctx.reload()
    cfg = ClosestVendorCharDB.cfg
    ctx.eq(look(), "classic 100 100 100", "a reset stays")
end)

-- covers: Status window look settings
ct.test("the old text key moves text and icons, the new key only icons", BAGS, function(ctx)
    local cfg = ClosestVendorCharDB.cfg
    ctx.slash("/cvn set appearance.hud.text-opacity 50")
    ctx.eq(cfg.hudTextAlpha .. " " .. cfg.hudIconAlpha, "50 50", "both, as before")
    ctx.slash("/cvn set appearance.hud.icon-opacity 80")
    ctx.eq(cfg.hudTextAlpha .. " " .. cfg.hudIconAlpha, "50 80", "icons")
    ctx.slash("/cvn hud textopacity 60")
    ctx.eq(cfg.hudTextAlpha .. " " .. cfg.hudIconAlpha, "60 60", "the short command too")
end)

-- covers: Appearance tabs
ct.test("the one Show sample button shows the chosen example, also for Warning", BAGS, function(ctx)
    local o, shown = ctx.ns.Options, nil
    ctx.slash("/cvn settings notifications")
    local function buttons()
        local found = {}
        local function read(f)
            if not f:IsVisible() then return end
            if f:IsObjectType("Button") then
                for _, r in ipairs({ f:GetRegions() }) do
                    if r:IsObjectType("FontString") and r:GetText() == "Show sample" then found[#found + 1] = f end
                end
            end
            for _, child in ipairs({ f:GetChildren() }) do read(child) end
        end
        read(o.window.frame)
        return found
    end
    o.Sample = function(title, text) shown = title .. ": " .. text end
    for _, style in ipairs({ "toast", "warning" }) do
        ctx.slash("/cvn set appearance.notification-style " .. style)
        o.Refresh()
        shown = nil
        local found = buttons()
        ctx.eq(#found, 1, style .. ": one button")
        ctx.click(found[1])
        ctx.eq(shown, "Bag space: Only one free bag slot remains.", style .. ": our own example")
    end
end)

-- covers: Settings landmarks
ct.test("no page draws a row wider than 600", BAGS, function(ctx)
    local o = ctx.ns.Options
    -- The right edge of the widest visible part, from the left edge of the page.
    local function reach(f, left)
        if not f:IsVisible() then return 0 end
        local most = 0
        for _, r in ipairs({ f:GetRegions() }) do
            if r:IsVisible() and r:GetRight() then most = math.max(most, r:GetRight() - left) end
        end
        for _, child in ipairs({ f:GetChildren() }) do most = math.max(most, reach(child, left)) end
        return most
    end
    local function check(name, frame)
        local width = reach(frame, frame:GetLeft())
        ctx.ok(width > 300 and width <= 601, name .. ": " .. width)
    end
    for _, id in ipairs({ "status-window", "sound" }) do
        ctx.slash("/cvn settings " .. id)
        local widget = id == "sound" and o.widgets.sound or o.widgets[id]
        check(id, widget.frame)
        ctx.ok(math.abs(widget.frame:GetWidth() - 600) < 1, id .. " is 600: " .. widget.frame:GetWidth())
    end
    -- About writes straight on the tab body, so measure its texts below the tabs.
    ctx.slash("/cvn settings about")
    local window = o.window.frame
    for tab, name in ipairs({ "About", "CLI" }) do
        ctx.click(o.window.tabs.buttons[tab])
        ctx.advance(.1)
        local left, right, count = math.huge, 0, 0
        local function texts(f)
            if not f:IsVisible() then return end
            for _, r in ipairs({ f:GetRegions() }) do
                if r:IsObjectType("FontString") and r:IsVisible() and (r:GetText() or "") ~= ""
                    and window:GetTop() - r:GetTop() > 155 and r:GetLeft() - window:GetLeft() > 200 then
                    left, right, count = math.min(left, r:GetLeft()), math.max(right, r:GetRight()), count + 1
                end
            end
            for _, child in ipairs({ f:GetChildren() }) do texts(child) end
        end
        texts(window)
        ctx.ok(count > 5, name .. ": texts found")
        ctx.ok(math.abs(right - left - 600) < 2, name .. " is 600: " .. (right - left))
    end
end)

-- covers: Settings landmarks
ct.test("a text below a heading has at most two sentences", BAGS, function(ctx)
    local function walk(args, path)
        for key, opt in pairs(args) do
            local text = opt.type == "description" and opt.name
            if type(text) == "function" then text = text() end
            if text and key ~= "intro" then
                local _, ends = (text .. " "):gsub("[.!?] ", "")
                ctx.ok(ends <= 2, path .. key .. ": " .. ends .. " sentences: " .. text)
            end
            if opt.args then walk(opt.args, path .. key .. ".") end
        end
    end
    walk(ctx.ns.Options.tree.args, "")
end)
