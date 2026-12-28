local _, ns = ...
local L = ns.L
ns.Tracker = {}

function ns.Tracker.New(env)
    local lib = assert(ns.LTTProvider(17, "NewPanel", "NewControl", "NewTracker", "NewForm", "ApplySurface", "NewMove"))
    local cfg, pos = env.cfg, env.pos
    -- Unpainted root owns the saved position and the client's Escape registration.
    local f = CreateFrame("Frame",env.escape and "ClosestVendorTracker",UIParent)
    -- Everything inside hangs off the panel, so it takes the theme of the panel.
    local style = ns.Notices.PanelStyle()
    local panel, surface = lib.NewPanel(f, not style and {0,0,0} or nil, style)
    panel:SetAllPoints()
    local self = {frame=f}
    local moving, escape, controls
    local icons = 1
    local demo
    local header = assert(lib.NewForm(panel,{
        {heading=L["Closest Vendor"],rule=false},
        {description=L["Preview"],visible=function() return demo~=nil end},
    },nil,{headings="rule"}))
    -- The shared gear stands 4 from the corner. A provider without it (another addon's older copy) gets the old button.
    local gear, inset
    if lib.NewTitleControls then
        local button = assert(lib.NewTitleControls(panel, {settings=function() env.openSettings() end, quiet=true})).buttons.settings
        gear, inset = {frame=button, SetOpacity=function(_,ink) button:SetAlpha(ink) end}, 4
    else
        gear, inset = assert(lib.NewControl(panel, {kind="icon", icon="Interface\\Icons\\Trade_Engineering", title=L["Settings"], width=32,
            run=function() env.openSettings() end})), 8
        gear.frame:SetPoint("TOPRIGHT",-8,-8)
    end
    self.title, self.gear = header.frame, gear
    header.frame:SetPoint("TOPLEFT",8,-8)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    -- The panel inside f shares its layer with other addons: draw the whole window in one piece.
    f:SetToplevel(true)
    f:SetFlattensRenderLayers(true)
    f:Hide()

    local function save()
        local point, _, rel, x, y = f:GetPoint()
        if point then pos.point, pos.relPoint, pos.x, pos.y = point, rel, x, y end
    end
    local function locked() return cfg.hudLocked or InCombatLockdown() end
    function self.StopDrag()
        if moving then f:StopMovingOrSizing(); moving = nil end
    end
    local function startDrag(shift)
        if locked() or shift and not env.shiftDown() then return end
        moving = true
        f:StartMoving()
        return true
    end
    local function stopDrag()
        if not moving then return end
        self.StopDrag()
        if not self.Move.active and not locked() then save() end
    end
    local function drag(frame, shift)
        frame:EnableMouse(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart",function() startDrag(shift) end)
        frame:SetScript("OnDragStop",stopDrag)
    end
    drag(f,true)
    drag(header.frame,false)

    local real, current, items = {}, {}, {}
    local function activate(id, secondary)
        local row = current[id]
        if not row or demo or moving or self.Move.active or not row.routable then return end
        if not cfg.hudLocked and env.shiftDown() then return end
        if secondary then env.choose(row,self.list.Anchor(id,"secondary"))
        else env.go(row) end
    end
    self.list = assert(lib.NewTracker(panel,{search=false,fit=true,rowHeight=20,
        onDragStart=function() return startDrag(true) end, onDragStop=stopDrag,
        items=function() return items end, selected=function() return nil end,
        select=function(id) activate(id) end, secondary=function(id) activate(id,true) end}))
    local function draw(rows)
        if not rows[1] then f:Hide();return end
        current, items = {}, {}
        for i,row in ipairs(rows) do
            local tip = not demo and row.routable and env.choiceTitle and env.choiceTitle(row)
            local key = row.key or tostring(i)
            current[key] = row
            items[i] = {id=key, title=row.low and "|cffff4040! "..L["Low: %s"]:format(row.text).."|r" or row.text,
                secondary=tip and {icon="chevron",title=tip} or nil}
        end
        local width, gearHeight = 196, gear.frame:GetHeight()
        local titleHeight = header.Refresh(width-gear.frame:GetWidth()-4)
        header.frame:SetPoint("TOPLEFT",8,-inset-math.max(0,(gearHeight-titleHeight+4)/2))
        local top = math.max(gearHeight,titleHeight)+12
        self.list.frame:SetPoint("TOPLEFT",8,-top)
        local ok,h = self.list.Refresh(width,math.max(20,UIParent:GetHeight()/f:GetScale()-top-24))
        assert(ok,h)
        -- The arrow of a row is an icon. The rows themselves fade with the text.
        for _,row in ipairs(self.list.rows or {}) do
            if row.secondary then row.secondary:SetIgnoreParentAlpha(true); row.secondary:SetAlpha(icons) end
        end
        f:SetSize(width+16,top+h+8)
        f:Show()
    end
    function self.Show(rows)
        real = rows
        if not demo then draw(rows) end
    end
    function self.Demo(rows)
        demo = rows
        draw(demo or real)
    end
    function self.Demoing() return demo ~= nil end
    function self.Shown()
        local ok, shown=pcall(f.IsShown,f)
        if ok then return not not shown end
    end
    function self.Apply()
        local scale = math.max(.25,math.min(2.5,(tonumber(cfg.hudScale) or 100)/100))
        f:SetScale(scale)
        local r,g,b = ns.Status.Color(cfg.hudColor)
        -- Black is the default, so it follows the theme. A color the player set wins.
        local _, fill = ns.Notices.PanelStyle()
        if fill and r==0 and g==0 and b==0 then r,g,b=unpack(fill) end
        surface.fill:SetColorTexture(r or 0,g or 0,b or 0,1)
        local bg = math.max(0,math.min(100,tonumber(cfg.hudAlpha) or 100))/100
        local ink = math.max(0,math.min(100,tonumber(cfg.hudTextAlpha) or 100))/100
        icons = math.max(0,math.min(100,tonumber(cfg.hudIconAlpha) or ink*100))/100
        lib.ApplySurface(surface,bg,ink,ink,bg)
        header.frame:SetAlpha(ink)
        gear.SetOpacity(0,icons,icons,0)
        -- Minor 17 has no tracker ink channel. The HUD never requests row keyboard focus.
        self.list.frame:SetAlpha(ink)
        if locked() then self.StopDrag();self.Move.Cancel() end
        if not self.Move.active then
            f:ClearAllPoints()
            f:SetPoint(pos.point or "LEFT",UIParent,pos.relPoint or pos.point or "LEFT",pos.x or 60,pos.y or 60)
        end
        draw(demo or real)
    end
    function self.Reset()
        self.Move.Cancel()
        pos.point,pos.relPoint,pos.x,pos.y = nil,nil,nil,nil
        self.Apply()
    end
    local function showControls(active)
        controls.frame:SetShown(active)
        f:SetFrameStrata(active and "TOOLTIP" or "MEDIUM")
        if escape then escape(active) end
    end
    self.Move = ns.Move.New({locked=locked,stop=self.StopDrag,save=save,apply=self.Apply,
        placeholder=function()
            self.Demo({{text=L["Move status window — Done saves; Cancel restores."]}})
            showControls(true)
        end,
        finish=function()
            showControls(false)
            self.Demo(nil)
            if env.moveEnded then env.moveEnded() end
        end})
    controls = assert(lib.NewForm(panel,{{actions={{title=L["Done"],run=self.Move.Done},
        {title=L["Cancel"],run=self.Move.Cancel}}}}))
    controls.frame:SetPoint("TOP",f,"BOTTOM",0,-4)
    controls.Refresh(240)
    controls.frame:Hide()
    if env.escape then escape = env.escape(f,self.Move.Cancel) end
    f:RegisterEvent("PLAYER_REGEN_DISABLED")
    f:SetScript("OnEvent",function() self.StopDrag();self.Move.Cancel() end)
    self.Apply()
    return self
end
