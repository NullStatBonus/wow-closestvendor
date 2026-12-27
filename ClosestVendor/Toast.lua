-- The fallback notice, only for a LibThatThat provider without shared notices (Notices.lua).
local _, ns = ...
local L = ns.L
local T = {}
ns.Toast = T
function T.New(env)
    local pos = env.pos
    local self = {}
    local f = CreateFrame("Frame", env.name, UIParent)
    self.frame = f
    f:SetSize(280, 40); f:SetClampedToScreen(true); f:EnableMouse(false)
    f:SetFrameStrata("HIGH"); f:Hide()
    local lib = assert(ns.LTTProvider(17,"NewToastStack"))
    local stack = assert(lib.NewToastStack(f,280,1))
    self.stack = stack
    function self.Show(message, seconds)
        stack.Render({{text=L["Closest Vendor"],subtitle=message:gsub("|","||"),icon=ns.Notices.ICON}},1,1,1)
        f:SetHeight(stack.height)
        f:ClearAllPoints(); f:SetPoint(pos.point or "TOP", UIParent,pos.relPoint or pos.point or "TOP",pos.x or 0,pos.y or -200)
        self.left = seconds or 5; f:Show()
    end
    function self.Hide() f:Hide() end
    f:SetScript("OnUpdate",function(_,elapsed)
        self.left=(self.left or 0)-elapsed; if self.left<=0 then f:Hide() end
    end)
    return self
end
