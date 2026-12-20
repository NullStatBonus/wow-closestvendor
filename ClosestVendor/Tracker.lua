-- The status window: a small movable frame with a title, a cog and one line per row. It only draws,
-- moves and forwards clicks; what the rows are is decided in Status.lua. Built from bare frames, no
-- templates, like Report.lua. The caller wraps New and every call in pcall: a client whose frames
-- differ loses the window, nothing else.
--   env.cfg             live settings: hudLocked, hudScale (percent, 50-200), hudAlpha (background,
--                       percent, 0-100), hudColor (background, "rrggbb", black unless the player chose
--                       another) and hudTextAlpha (text and icons, percent, 20-100)
-- OLED-safe: the background is pure black by default and is not drawn at all at 0, whatever its
-- colour; there is no border and no
-- other fill, a low row is red with a warning symbol and a visible Low label, and text and icons dim with hudTextAlpha.
--   env.pos             saved position table (DB.hud): { point, relPoint, x, y }; empty means the default
--   env.go(row)         a routable row was clicked
--   env.openSettings()  the cog was clicked
--   env.shiftDown()     true while Shift is held
--   env.choiceTitle(row)  tooltip title when a routable row has other sellers to pick from, else nil;
--                       env.choose(row, anchor) opens the menu. Without them there are no chevrons.
-- Tracker.New(env) returns { Show(rows), Demo(rows), Apply(), Reset(), frame }. env.moveEnded, when
-- given, is called after Move ends (Done or Cancel) and the real rows are drawn again.
local _, ns = ...

local L = ns.L

local T = {}
ns.Tracker = T

local NAME = "ClosestVendorTracker"
local PAD, TITLE_H, ROW_H, MIN_W, COG, CHEV = 8, 16, 18, 130, 16, 14
local ROW_TOP = PAD + TITLE_H + 4
local DEFAULT = { point = "LEFT", x = 60, y = 60 }

function T.New(env)
    local cfg, pos = env.cfg, env.pos
    local self = {}
    local moving = false
    local buttons = {}
    local textAlpha = 1 -- set by Apply; a line made later starts with it
    local transaction
    local moveControls, escapeMode
    local real, demo = {}, nil -- the rows last given to Show, and the demo rows drawn in their place

    local f = CreateFrame("Frame", NAME, UIParent)
    self.frame = f
    f:SetSize(MIN_W, ROW_TOP + PAD)
    f:SetClampedToScreen(true) -- never off screen
    f:SetMovable(true)
    f:EnableMouse(true)
    f:Hide()
    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()

    -- A locked window never moves. The title moves it by itself; anywhere else needs Shift.
    local function startMove(needShift)
        if cfg.hudLocked then return end
        if needShift and env.shiftDown() ~= true then return end
        moving = true
        f:StartMoving()
    end
    local function stopMove()
        if not moving then return end
        moving = false
        f:StopMovingOrSizing()
        local point, _, relPoint, x, y = f:GetPoint(1)
        if point and not (transaction and transaction.active) then pos.point, pos.relPoint, pos.x, pos.y = point, relPoint, x, y end
    end
    local function draggable(frame, needShift)
        frame:EnableMouse(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", function() startMove(needShift) end)
        frame:SetScript("OnDragStop", stopMove)
    end
    draggable(f, true)

    local title = CreateFrame("Frame", nil, f)
    title:SetPoint("TOPLEFT", PAD, -PAD)
    title:SetPoint("TOPRIGHT", -(PAD + COG + 2), -PAD)
    title:SetHeight(TITLE_H)
    title.text = ns.Presentation.Font(title, "GameFontNormal")
    title.text:SetPoint("LEFT")
    title.text:SetText(L["Closest Vendor"])
    title.text:SetTextColor(0.867, 0.867, 0.867)
    draggable(title, false)
    self.title = title

    local cog = CreateFrame("Button", nil, f)
    cog:SetSize(COG, COG)
    cog:SetPoint("TOPRIGHT", -PAD, -PAD)
    local icon = cog:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    icon:SetTexture("Interface\\Buttons\\UI-OptionsButton")
    if not icon:GetTexture() then -- no such texture on this client: a plain mark instead
        cog.text = ns.Presentation.Font(cog, "GameFontNormal")
        cog.text:SetPoint("CENTER")
        cog.text:SetText("*")
    end
    cog:SetScript("OnClick", function() env.openSettings() end)
    self.cog = cog

    local lib = ns.LTTProvider and ns.LTTProvider(14,"NewTracker","SetButtonStyle")
    local current, items = {}, {}
    if lib then
        local function activate(id, secondary)
            local i=tonumber(id)
            local row=current[i]
            if not row or demo or moving or (transaction and transaction.active) or not row.routable then return end
            if not cfg.hudLocked and env.shiftDown() then return end
            if secondary then env.choose(row,self.list.rows[i].secondary)
            else env.go(row) end
        end
        self.list = lib.NewTracker(f,{search=false,rowHeight=ROW_H,items=function() return items end,
            select=function(id) activate(id,false) end,secondary=function(id) activate(id,true) end})
        if self.list then
            lib.SetButtonStyle(self.list.frame, "outline")
            -- LTT 14 binds OnKeyDown before focus. Only deliberate Focus may take keys.
            if self.list.frame:GetScript("OnKeyDown") then self.list.frame:EnableKeyboard(false) end
            self.list.frame:SetPoint("TOPLEFT",PAD,-ROW_TOP)
            -- The HUD expands to fit. Blizzard can reshow the bar after a range update.
            local scroll = self.list.scroll
            scroll:EnableMouseWheel(false)
            if scroll.ScrollBar then
                scroll.ScrollBar:Hide()
                scroll.ScrollBar:HookScript("OnShow", function(bar) bar:Hide() end)
            end
        end
    end

    local function button(i)
        local b = CreateFrame("Button", nil, f)
        b.text = ns.Presentation.Font(b, "GameFontHighlightSmall")
        b.text:SetPoint("LEFT", 12, 0)
        b.text:SetJustifyH("LEFT")
        b.cue = ns.Presentation.Font(b, "GameFontHighlightSmall")
        b.cue:SetPoint("LEFT"); b.cue:SetText("!"); b.cue:SetTextColor(1, 0.25, 0.25)
        b:SetAlpha(textAlpha)
        draggable(b, true)
        b:SetScript("OnClick", function()
            -- Shift on an unlocked window is the move gesture, and the end of a drag is not a click.
            if moving or (not cfg.hudLocked and env.shiftDown() == true) then return end
            if transaction and transaction.active then return end
            -- A demo or preview row stands for a real row kind: the click ends the demo and routes it.
            if b.row and b.row.routable then env.go(b.row) end -- a display-only row does nothing
        end)
        -- The chevron: opens the seller list. Not draggable; it dims with the row (its child).
        local more = CreateFrame("Button", nil, b)
        more:SetSize(CHEV, ROW_H)
        more:SetPoint("RIGHT", b, "RIGHT", 0, 0)
        more:EnableMouse(true)
        local arrow = more:CreateTexture(nil, "ARTWORK")
        arrow:SetAllPoints()
        arrow:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
        if not arrow:GetTexture() then -- no such texture on this client: a plain mark instead
            more.text = ns.Presentation.Font(more, "GameFontNormal")
            more.text:SetPoint("CENTER")
            more.text:SetText(">")
        end
        more:SetScript("OnEnter", function()
            if GameTooltip and more.title then
                GameTooltip:SetOwner(more, "ANCHOR_RIGHT")
                GameTooltip:SetText(more.title)
                GameTooltip:Show()
            end
        end)
        more:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
        more:SetScript("OnClick", function()
            if moving or (transaction and transaction.active) then return end
            if not cfg.hudLocked and env.shiftDown() == true then return end
            if b.row and env.choose then env.choose(b.row, more) end
        end)
        more:Hide()
        b.more = more
        buttons[i] = b
        return b
    end

    -- Scale, background and text opacity and position from the settings and the saved position.
    function self.Apply(preview)
        local scale = tonumber(cfg.hudScale) or 100
        f:SetScale(math.max(50, math.min(200, scale)) / 100)
        -- The player's colour, pure black unless one was chosen (or the saved one is not a colour).
        -- At 0 it is not drawn at all, whatever the colour: only text and icons are left on screen.
        local back = math.max(0, math.min(100, tonumber(cfg.hudAlpha) or 80)) / 100
        if back > 0 then
            local r, g, b = ns.Status.Color(cfg.hudColor)
            if type(preview) == "table" then r,g,b=unpack(preview) end
            if not r then r, g, b = 0, 0, 0 end
            bg:SetColorTexture(r, g, b, back)
            bg:Show()
        else
            bg:Hide()
        end
        -- Text and icons: the title, the cog and every line. The background is not a child of these.
        textAlpha = math.max(20, math.min(100, tonumber(cfg.hudTextAlpha) or 100)) / 100
        title:SetAlpha(textAlpha)
        cog:SetAlpha(textAlpha)
        if self.list then self.list.frame:SetAlpha(textAlpha) end
        for _, b in ipairs(buttons) do b:SetAlpha(textAlpha) end
        if transaction and transaction.active then
            if cfg.hudLocked then transaction.Cancel() end
            return
        end
        local point = pos.point or DEFAULT.point
        f:ClearAllPoints()
        f:SetPoint(point, UIParent, pos.relPoint or point, pos.x or DEFAULT.x, pos.y or DEFAULT.y)
    end

    -- Back to the default position.
    function self.Reset()
        if transaction then transaction.Cancel() end
        pos.point, pos.relPoint, pos.x, pos.y = nil, nil, nil, nil
        self.Apply()
    end

    local function draw(rows)
        if #rows == 0 then f:Hide() return end
        if self.list then
            current, items = rows, {}
            for i,row in ipairs(rows) do
                local tip = not demo and row.routable and env.choiceTitle and env.choiceTitle(row)
                items[i] = {id=tostring(i), title=row.low and L["Low: %s"]:format(row.text) or row.text,
                    secondary=tip and {title="›",tip=tip} or nil}
            end
            local list=self.list
            list.selected=nil
            local h=#items*ROW_H
            -- LTT reserves 28 px for a scrollbar. Fit all rows and size the HUD to the visible column.
            local width=MIN_W+28
            assert(list.Refresh(width,h))
            local extent=list.scroll:GetScrollChild():GetHeight()
            if extent>h then h=extent;assert(list.Refresh(width,h)) end
            for _,b in ipairs(list.rows) do draggable(b,true) end
            f:SetSize(list.scroll:GetWidth()+2*PAD,ROW_TOP+PAD+h)
            f:Show()
            return
        end
        local width, height = MIN_W, ROW_TOP + PAD
        for i, row in ipairs(rows) do
            local b = buttons[i] or button(i)
            b.row = row
            b.text:SetText(row.low and L["Low: %s"]:format(row.text) or row.text)
            if row.low then b.text:SetTextColor(1, 0.25, 0.25) else b.text:SetTextColor(0.867, 0.867, 0.867) end
            if row.low then b.cue:Show() else b.cue:Hide() end
            local title = (not demo) and row.routable and env.choiceTitle and env.choiceTitle(row) or nil
            b.more.title = title
            if title then b.more:Show() else b.more:Hide() end
            local textWidth = math.min(520, b.text:GetStringWidth() or MIN_W)
            b.text:SetWidth(textWidth)
            local rowHeight = math.max(ROW_H, (b.text:GetStringHeight() or ROW_H) + 4)
            b:ClearAllPoints()
            b:SetPoint("TOPLEFT", PAD, -(height - PAD))
            b:SetPoint("TOPRIGHT", -PAD, -(height - PAD))
            b:SetHeight(rowHeight)
            b:Show()
            width = math.max(width, textWidth + 12 + (title and CHEV or 0) + 2 * PAD)
            height = height + rowHeight
        end
        for i = #rows + 1, #buttons do buttons[i].row = nil; buttons[i].more.title = nil; buttons[i]:Hide() end
        f:SetSize(width, height)
        f:Show()
    end

    -- Draw these rows (see Status.Visible); with none the window is hidden. During a demo they are
    -- kept for when it ends.
    function self.Show(rows)
        real = rows
        if not demo then draw(rows) end
    end

    -- Draw made-up rows in place of the real ones (/cvn demo); nil ends that and draws the real rows.
    function self.Demo(rows)
        demo = rows
        title.text:SetText(rows and L["Preview — Closest Vendor"] or L["Closest Vendor"])
        draw(demo or real)
    end

    -- The row buttons in use, for tests.
    function self.Buttons() return self.list and self.list.rows or buttons end

    -- Whether the frame is on screen now, as the game says (nil when it cannot tell), and whether
    -- made-up rows (a demo, a preview or Move) are drawn in place of the real ones.
    function self.Shown()
        local ok, v = pcall(f.IsShown, f)
        if not ok then return nil end
        return v and true or false
    end
    function self.Demoing() return demo ~= nil end
    -- End an ordinary drag in progress (title or Shift-drag), so its stop does not write a position later.
    function self.StopDrag() if moving then moving = false; f:StopMovingOrSizing() end end

    if ns.Move then
        transaction = ns.Move.New({
            locked = function() return cfg.hudLocked end,
            stop = function() if moving then moving = false; f:StopMovingOrSizing() end end,
            apply = self.Apply,
            save = function()
                local point, _, relPoint, x, y = f:GetPoint(1)
                if point then pos.point, pos.relPoint, pos.x, pos.y = point, relPoint, x, y end
            end,
            placeholder = function()
                f:SetFrameStrata("TOOLTIP")
                self.Demo({ { text = L["Move status window — Done saves; Cancel restores."], low = false } })
                if escapeMode then escapeMode(true) end
                if moveControls then moveControls:Show() end
            end,
            finish = function() f:SetFrameStrata("MEDIUM"); if escapeMode then escapeMode(false) end; if moveControls then moveControls:Hide() end; self.Demo(nil)
                if env.moveEnded then env.moveEnded() end -- the real rows are back: the owner logs them again
            end,
        })
        self.Move = transaction
        moveControls = CreateFrame("Frame", nil, f)
        moveControls:SetSize(240, 28); moveControls:SetPoint("TOP", f, "BOTTOM", 0, -4); moveControls:Hide()
        for i, spec in ipairs({ { L["Done"], transaction.Done }, { L["Cancel"], transaction.Cancel } }) do
            local b = ns.Presentation.Button(CreateFrame, moveControls, spec[1], spec[2])
            b:SetPoint("LEFT", (i-1)*120, 0)
        end
        if env.escape then escapeMode = env.escape(f, transaction.Cancel) end
    end
    self.Apply()
    return self
end
