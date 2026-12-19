-- Owned compact surface, contract v1; real and sample messages have separate instances.
local _, ns = ...
local L = ns.L
local T = {}
ns.Toast = T
function T.New(env)
    local cfg, pos = env.cfg, env.pos
    local self = {}
    local escapeMode
    local f = CreateFrame("Frame", env.name, UIParent)
    self.frame = f
    f:SetSize(280, 40); f:SetClampedToScreen(true); f:SetMovable(true); f:EnableMouse(false)
    f:SetFrameStrata("HIGH"); f:Hide()
    local lib = ns.LTTProvider and ns.LTTProvider(14,"NewToastStack")
    local stack = lib and lib.NewToastStack(f,280,1)
    self.stack = stack
    local bg, icon, title, text
    if not stack then
        bg = f:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints()
        icon = f:CreateTexture(nil, "ARTWORK"); icon:SetSize(28,28); icon:SetPoint("TOPLEFT",8,-8)
        icon:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
        title = ns.Presentation.Font(f, "GameFontNormal")
        title:SetPoint("TOPLEFT",44,-8); title:SetWidth(228); title:SetJustifyH("LEFT")
        title:SetText(L["Closest Vendor"]); title:SetTextColor(.867,.867,.867)
        text = ns.Presentation.Font(f, "GameFontHighlightSmall")
        text:SetPoint("TOPLEFT",44,-24); text:SetWidth(228); text:SetJustifyH("LEFT")
        text:SetTextColor(.667,.667,.667)
    end
    local controls = CreateFrame("Frame", nil, f)
    controls:SetSize(240,28); controls:SetPoint("TOP",f,"BOTTOM",0,-4); controls:Hide()
    local function apply()
        f:SetScale((cfg.toastScale or 100)/100)
        local alpha = (cfg.toastAlpha or 100)/100
        if stack then
            if self.item then
                local ink=(cfg.toastTextAlpha or 100)/100
                stack.Render({self.item},alpha,ink,ink)
                f:SetHeight(stack.height)
            end
        else
            if alpha == 0 then bg:Hide() else bg:SetColorTexture(0,0,0,alpha); bg:Show() end
            for _, object in ipairs({title,text,icon}) do object:SetAlpha((cfg.toastTextAlpha or 100)/100) end
        end
        if self.Move and self.Move.active then
            return
        end
        f:ClearAllPoints(); f:SetPoint(pos.point or "TOP", UIParent,pos.relPoint or pos.point or "TOP",pos.x or 0,pos.y or -200)
    end
    self.Apply = apply
    function self.Show(message, seconds)
        self.item={text=L["Closest Vendor"],subtitle=message:gsub("|","||"),icon="Interface/Icons/INV_Misc_Map_01"}
        apply()
        if not stack then
            text:SetText(self.item.subtitle)
            f:SetHeight(math.max(40, 32 + (text:GetStringHeight() or 16) + 8))
        end
        self.left = seconds or 5; f:Show()
    end
    function self.Hide() if not (self.Move and self.Move.active) then f:Hide() end end
    function self.Reset()
        if self.Move then self.Move.Cancel() end
        for k in pairs(pos) do pos[k] = nil end; apply()
    end
    self.Move = ns.Move.New({
        locked = function() return false end,
        stop = function() f:StopMovingOrSizing() end,
        apply = apply,
        save = function() local p,_,r,x,y = f:GetPoint(1); if p then pos.point,pos.relPoint,pos.x,pos.y=p,r,x,y end end,
        placeholder = function() f:SetFrameStrata("TOOLTIP"); self.Show(L["Move toast — Done saves; Cancel restores."],10); f:EnableMouse(true); controls:Show(); if escapeMode then escapeMode(true) end end,
        finish = function() f:SetFrameStrata("HIGH"); if escapeMode then escapeMode(false) end; controls:Hide(); f:EnableMouse(false); f:Hide() end,
    })
    for i,spec in ipairs({{L["Done"],self.Move.Done},{L["Cancel"],self.Move.Cancel}}) do
        local b=ns.Presentation.Button(CreateFrame,controls,spec[1],spec[2])
        b:SetPoint("LEFT",(i-1)*120,0)
    end
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function() if self.Move.active then f:StartMoving() end end)
    f:SetScript("OnDragStop",function() f:StopMovingOrSizing() end)
    f:SetScript("OnUpdate",function(_,elapsed)
        if self.Move.active then return end
        self.left=(self.left or 0)-elapsed; if self.left<=0 then f:Hide() end
    end)
    if env.escape then escapeMode = env.escape(f,self.Move.Cancel) end
    apply(); return self
end
