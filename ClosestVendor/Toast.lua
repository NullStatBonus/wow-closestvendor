-- Owned compact surface, contract v1; real and sample messages have separate instances.
local _, ns = ...
local L = ns.L
local T = {}
ns.Toast = T
function T.Item(message)
    return {text=L["Closest Vendor"],subtitle=message:gsub("|","||"),icon="Interface/Icons/INV_Misc_Map_01"}
end
function T.New(env)
    local cfg, pos = env.cfg, env.pos
    local self = {}
    local escapeMode
    local f = CreateFrame("Frame", env.name, UIParent)
    self.frame = f
    f:SetSize(280, 40); f:SetClampedToScreen(true); f:SetMovable(true); f:EnableMouse(false)
    f:SetFrameStrata("HIGH"); f:Hide()
    local lib = assert(ns.LTTProvider(17,"NewToastStack","NewMove","NewForm"))
    local stack = assert(lib.NewToastStack(f,280,1))
    self.stack = stack
    local controls
    local function apply()
        f:SetScale((cfg.toastScale or 100)/100)
        local alpha = (cfg.toastAlpha or 100)/100
        if self.item then
            local ink=(cfg.toastTextAlpha or 100)/100
            stack.Render({self.item},alpha,ink,ink)
            f:SetHeight(stack.height)
        end
        if self.Move and self.Move.active then
            return
        end
        f:ClearAllPoints(); f:SetPoint(pos.point or "TOP", UIParent,pos.relPoint or pos.point or "TOP",pos.x or 0,pos.y or -200)
    end
    self.Apply = apply
    function self.Show(message, seconds)
        self.item=T.Item(message)
        apply()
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
        placeholder = function() f:SetFrameStrata("TOOLTIP"); self.Show(L["Move toast — Done saves; Cancel restores."],10); f:EnableMouse(true); controls.frame:Show(); if escapeMode then escapeMode(true) end end,
        finish = function() f:SetFrameStrata("HIGH"); if escapeMode then escapeMode(false) end; controls.frame:Hide(); f:EnableMouse(false); f:Hide() end,
    })
    controls = assert(lib.NewForm(f,{{actions={{title=L["Done"],run=self.Move.Done},
        {title=L["Cancel"],run=self.Move.Cancel}}}}))
    controls.frame:SetPoint("TOP",f,"BOTTOM",0,-4)
    controls.Refresh(240)
    controls.frame:Hide()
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
