local ct = ...
-- The rules every addon with LibThatThat commands follows (its docs/COMMANDS-STANDARD.md).
local BAGS = { state = { bags = { [0] = { size = 21, slots = { { id = 117, count = 20 } } } } } }

-- What one command prints, without the addon name.
local function reply(ctx, command)
    local before = #ctx.said()
    ctx.slash(command)
    local out = {}
    for i = before + 1, #ctx.said() do
        out[#out + 1] = ctx.said()[i]:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("^%[?Closest ?Vendor%]?:? *", "")
    end
    return out
end

local function press(frame, title)
    if frame.IsVisible and not frame:IsVisible() then return end
    if frame.GetObjectType and frame:GetObjectType() == "Button" then
        local texts = { frame.GetText and frame:GetText() }
        for _, r in ipairs({ frame:GetRegions() }) do
            if r:IsObjectType("FontString") then texts[#texts + 1] = r:GetText() end
        end
        for _, text in pairs(texts) do if text == title then frame:Click() return true end end
    end
    for _, child in ipairs({ frame:GetChildren() }) do if press(child, title) then return true end end
end

-- covers: Common command discovery
ct.test("help is the list of the CLI tab, in the shared order", BAGS, function(ctx)
    local lib = LibStub("LibThatThat-1.0")
    local make, shown = lib.NewCommandList, {}
    lib.NewCommandList = function(parent, rows, ...)
        for _, row in ipairs(rows) do shown[#shown + 1] = row[1] .. "  " .. row[2] end
        return make(parent, rows, ...)
    end
    ctx.slash("/cvn settings about")
    local tabs = ctx.ns.Options.window.tabs
    tabs.buttons[2]:Click()
    ctx.advance(.3)
    lib.NewCommandList = make
    local help = reply(ctx, "/cvn help")
    ctx.eq(table.concat(help, "\n"), table.concat(shown, "\n"))
    ctx.ok(#help == 22, "rows: " .. #help)
    for _, line in ipairs(help) do
        local text = line:match("^/cvn.-  (.+)$")
        ctx.ok(text and #text <= 60 and text:match("^[^.]+%.$"), "one short sentence: " .. line)
    end
end)

-- covers: Common command discovery
ct.test("an unknown command, page or setting gives one line that helps", BAGS, function(ctx)
    ctx.eq(table.concat(reply(ctx, "/cvn nosuchcommand"), "/"), "Unknown command. Type /cvn help.")
    ctx.eq(table.concat(reply(ctx, "/cvn get nosuchsetting"), "/"), "Unknown setting. Type /cvn get.")
    ctx.eq(table.concat(reply(ctx, "/cvn set nosuchsetting 1"), "/"), "Unknown setting. Type /cvn get.")
    ctx.ok(reply(ctx, "/cvn settings nosuchpage")[1]:find("^Unknown page%. Pages: home, "))
end)

-- covers: Report clearing answer
ct.test("clearing asks first and answers only when the recording is gone", BAGS, function(ctx)
    local log = ClosestVendorCharDB.log
    ctx.eq(reply(ctx, "/cvn debug on")[1], "Debug recording is on. Type /cvn log to see the report.")
    ctx.slash("/cvn status")
    ctx.ok(#log.entries > 0, "something is recorded")
    local said = reply(ctx, "/cvn log clear")
    ctx.eq(#said, 0)
    local view = ctx.ns.Decisions.Current()
    ctx.ok(view and view.frame:IsVisible(), "the question is open")
    local before, kept = #ctx.said(), #log.entries
    ctx.ok(press(view.frame, "Cancel"), "Cancel")
    ctx.eq(#ctx.said(), before)
    ctx.ok(#log.entries >= kept, "Cancel keeps the recording")
    ctx.slash("/cvn log clear")
    before = #ctx.said()
    ctx.ok(press(ctx.ns.Decisions.Current().frame, "Clear recording"), "Clear recording")
    ctx.eq(#ctx.said(), before + 1)
    ctx.ok(ctx.said()[before + 1]:find("Recording cleared.", 1, true), ctx.said()[before + 1])
    ctx.eq(#ClosestVendorCharDB.log.entries, 0)
    ctx.eq(reply(ctx, "/cvn debug off")[1], "Debug recording is off.")
end)

-- covers: Report clearing answer
ct.test("chat does not say cleared when the recording stays", BAGS, function(ctx)
    ctx.slash("/cvn debug on")
    ctx.slash("/cvn status")
    ctx.slash("/cvn log clear")
    local log = ClosestVendorCharDB.log
    local other = {}
    for i, entry in ipairs(log.entries) do other[i] = entry end
    log.entries = other -- replaced while the question was open: the answer is for a list that is gone
    local before = #ctx.said()
    ctx.ok(press(ctx.ns.Decisions.Current().frame, "Clear recording"))
    ctx.ok(#log.entries > 0, "the recording stays")
    ctx.eq(#ctx.said(), before + 1)
    ctx.ok(ctx.said()[before + 1]:find("The recording was not cleared. Try again.", 1, true), ctx.said()[before + 1])
end)
