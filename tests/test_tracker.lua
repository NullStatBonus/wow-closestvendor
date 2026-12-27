-- Test the host contract without depending on private row layout. See tests/ct/test_tracker.lua for input.
package.path="tests/?.lua;"..package.path
local H=require("harness")
local eq=H.eq
local ns=H.locale({})
local frames={}
local function frame(_,name)
    local f={name=name,scale=1,scripts={}}
    function f:SetScript(k,fn) self.scripts[k]=fn end
    function f:SetScale(v) self.scale=v end
    function f:GetScale() return self.scale end
    function f:SetAlpha(v) self.alpha=v end
    function f:SetSize(w,h) self.w,self.h=w,h end
    function f:GetWidth() return self.w or 32 end
    function f:GetHeight() return self.h or 24 end
    function f:Show() self.shown=true end
    function f:Hide() self.shown=false end
    function f:IsShown() return self.shown end
    function f:SetPoint(p,_,r,x,y) self.point={p,r,x,y} end
    function f:GetPoint() return self.point[1],nil,unpack(self.point,2) end
    function f:CreateTexture() return frame() end
    function f:CreateFontString() return frame() end
    function f:SetColorTexture(r,g,b) self.color={r,g,b} end
    frames[#frames+1]=f
    return setmetatable(f,{__index=function(_,k) if k:match("^%u") then return function() end end end})
end
local env=setmetatable({UIParent={},CreateFrame=frame,InCombatLockdown=function() return false end},{__index=_G})
for _,name in ipairs({"Status","Move","Notices","Tracker"}) do
    local run=assert(loadfile("ClosestVendor/"..name..".lua"))
    setfenv(run,env)
    run("ClosestVendor",ns)
end
local cfg={hudAlpha=0,hudTextAlpha=65,hudScale=150,hudColor="ff0000"}
local pos={point="CENTER",x=12,y=-34}
local options={cfg=cfg,pos=pos,shiftDown=function() return false end,escape=function() end}
eq(pcall(ns.Tracker.New,options),false,"missing provider unavailable")
require("fake_ltt")(ns,{},env)
local lib=ns.LTTProvider(17,"NewPanel")
local surface,alpha
lib.ApplySurface=function(s,bg) surface,alpha=s,bg end
local t=ns.Tracker.New(options)
eq(t.frame.name,"ClosestVendorTracker","named anchor")
eq(t.Shown(),false,"hidden at startup")
eq(t.frame.scale,1.5,"saved scale")
eq(t.frame.point[3],12,"saved position")
eq(alpha,0,"no background")
eq(t.title.alpha,.65,"title ink")
eq(t.gear.frame.alpha,.65,"gear ink")
eq(t.list.frame.alpha,.65,"row ink")
eq(surface.fill.color[1],1,"saved red")
t.Apply({0,1,0})
eq(surface.fill.color[2],1,"preview")
t.Apply()
eq(surface.fill.color[2],0,"cancel preview")
t.Show({{key="bags",text="Bag space"}})
eq(t.Shown(),true,"has rows")
t.Demo({{text="Example"}})
t.Show({})
eq(t.Demoing(),true,"demo supersedes an empty update")
t.Demo(nil)
eq(t.Shown(),false,"latest list restored")
cfg.hudScale,cfg.hudAlpha,cfg.hudTextAlpha=500,190,-1
t.Apply()
eq(t.frame.scale,2,"maximum scale")
eq(alpha,1,"maximum background")
eq(t.list.frame.alpha,.2,"minimum text")
t.Reset()
eq(next(pos),nil,"reset clears saved point")
eq(t.frame.point[1],"LEFT","default position")
H.done()
