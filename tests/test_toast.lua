package.path = "tests/?.lua;" .. package.path
local H=require("harness");local eq=H.eq
local frames={}
local function frame(kind,name,parent)
    local f={kind=kind,name=name,parent=parent,scripts={},shown=false,textures={},fonts={}}
    function f:SetScript(k,v)self.scripts[k]=v end
    function f:SetSize(w,h)self.w,self.h=w,h end
    function f:SetHeight(h)self.h=h end
    function f:SetFrameStrata(v)self.strata=v end
    function f:SetScale(v)self.scale=v end
    function f:SetAlpha(v)self.alpha=v end
    function f:EnableMouse(v)self.mouse=v end
    function f:SetClampedToScreen(v)self.clamped=v end
    function f:SetMovable(v)self.movable=v end
    function f:Show()self.shown=true end
    function f:Hide()self.shown=false end
    function f:SetPoint(p,a,r,x,y)self.point={p,r,x,y} end
    function f:GetPoint()local p=self.point;return p[1],nil,p[2],p[3],p[4]end
    function f:SetText(v)self.text=v end
    function f:GetStringHeight()return self.text and #self.text>150 and 120 or 16 end
    function f:SetColorTexture(r,g,b,a)self.color={r,g,b,a}end
    function f:CreateTexture()local t=frame("Texture",nil,self);self.textures[#self.textures+1]=t;return t end
    function f:CreateFontString()local t=frame("FontString",nil,self);self.fonts[#self.fonts+1]=t;return t end
    function f:StopMovingOrSizing()end
    setmetatable(f,{__index=function(_,k)if k:match("^%u")then return function()end end end})
    frames[#frames+1]=f;return f
end
local env=setmetatable({CreateFrame=frame,UIParent={}},{__index=_G})
local ns=H.locale({})
local last
ns.LTTProvider=function(_,method)
    if method=="NewToastStack" then return {
        NewToastStack=function()
            local stack={}
            stack.Render=function(items,bg,text,icon)
                local title=items[1].subtitle
                last={bg=bg,text=text,icon=icon,title=title}
                stack.height=40+math.floor(#title/40)*16
            end
            return stack
        end,
        NewForm=function() return {frame=frame(),Refresh=function() end} end,
    } end
end
for _,name in ipairs({"Notices","Toast"})do
    local c=assert(loadfile("ClosestVendor/"..name..".lua"));setfenv(c,env);c("ClosestVendor",ns)
end
local pos={point="CENTER",relPoint="CENTER",x=9,y=8}
local t=ns.Toast.New({pos=pos,name="Toast"})
local f=t.frame
eq(f.w,280,"compact width");eq(f.clamped,true,"clamped");eq(f.mouse,false,"mouse transparency")
t.Show("A short route",5)
eq(f.point[1]..f.point[3],"CENTER9","the saved place still counts")
local short=f.h;t.Show(string.rep("Long target zone reason alternative ",15),5)
eq(f.h>short,true,"long content grows");eq(last.title:find("alternative",1,true)~=nil,true,"all context retained")
f.scripts.OnUpdate(f,4);eq(f.shown,true,"not expired")
t.Show("replacement",5);f.scripts.OnUpdate(f,2);eq(f.shown,true,"replacement restarts time")
f.scripts.OnUpdate(f,3);eq(f.shown,false,"five-second lifetime")
pos.point,pos.relPoint,pos.x,pos.y=nil,nil,nil,nil
t.Show("a|b");eq(f.point[1]..f.point[4],"TOP-200","default place");eq(last.title,"a||b","no escape codes")
t.Hide();eq(f.shown,false,"hidden")
H.done()
