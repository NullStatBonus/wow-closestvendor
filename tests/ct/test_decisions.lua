local ct=...
local function setup(ctx)
    local d=ctx.ns.Decisions
    if d.Current() then d.Current().Close() end
    return d
end

-- covers: Owned questions
ct.test("decision routes never transfer a click or an old approval",function(ctx)
    local d=setup(ctx)
    local primary,alt,declines=0,0,0
    local reason,choices=ctx.ns.Controller.Destinations("sell",{10,"Smith"},"Ironforge",nil,nil,
        {mapFirst=true,other={11,"Baker"},dist=320,otherDist=210},"Dun Morogh")
    local route={mapFirst=true,destinations=choices,accept=function()primary=primary+1 end,
        alt=function()alt=alt+1 end,decline=function()declines=declines+1 end}
    ctx.ok(d.Open("map",reason,route))
    local first=d.Current()
    ctx.eq(#first.buttons,1,"Cancel is the only footer action")
    ctx.eq(first.destinations.buttons[1].title:GetText(),"This map")
    ctx.ok(first.destinations.buttons[1].help:GetText():find("Smith",1,true))
    local stale=first.destinations.buttons[1]:GetScript("OnClick")
    local ok,why=d.Open("log","Clear?",{accept=route.accept})
    ctx.eq(ok,nil,"busy")
    ctx.eq(why,"busy","conflict")
    ctx.click(first.destinations.buttons[2])
    ctx.same({primary,alt,declines},{0,1,0})
    ctx.ok(d.Open("map","New pair",route))
    stale(first.destinations.buttons[1])
    ctx.key(d.Current().frame,"ESCAPE")
    ctx.same({primary,alt,declines},{0,1,1})
    route.mapFirst=false
    reason,route.destinations=ctx.ns.Controller.Destinations("repair",{11,"Baker"},"Dun Morogh",nil,nil,
        {mapFirst=false,other={10,"Smith"},dist=210,otherDist=320},"Ironforge")
    ctx.ok(d.Open("map",reason,route))
    first.frame:SetWidth(340)
    first.Refresh()
    ctx.ok(first.body:GetHeight()<=first.scroll:GetHeight(),"both cards fit at 340")
    ctx.eq(first.destinations.buttons[1].title:GetText(),"Closest")
    ctx.ok(first.destinations.buttons[1].help:GetText():find("210 yd",1,true))
    ctx.click(first.destinations.buttons[1])
    ctx.same({primary,alt,declines},{1,1,1},"first card chooses once")
    ctx.ok(d.Open("item","Navigate?",{accept=route.accept}))
    ctx.click(d.Current().confirm)
    ctx.eq(primary,2,"accepted once")
end)

-- covers: Owned questions
ct.test("decision quote expires on change and cannot replay",function(ctx)
    local d=setup(ctx)
    local price,calls=500,0
    local ticket={vendor="Smith",lines={{offer={id=2515,batch=200,name="Arrows"},purchases=1,cost=500}},
        check=function()return price==500 end,accept=function()calls=calls+1 end}
    ctx.ok(d.Open("merchant","200 arrows for 5s",ticket))
    local view=d.Current()
    local stale=view.buttons[2]:GetScript("OnClick")
    price=501
    ctx.click(view.buttons[2])
    ctx.ok(not view.buttons[2]:IsEnabled(),"changed quote immediately disables Buy")
    price=500
    view.Refresh()
    ctx.ok(not view.buttons[2]:IsEnabled(),"expired until fresh request")
    d.Close("merchant")
    ctx.ok(d.Open("merchant","New quote",ticket))
    stale(view.buttons[2])
    ctx.eq(calls,0,"stale callback")
    ctx.click(view.buttons[2])
    ctx.eq(calls,1,"one request")
    ctx.ok(not d.Current())
    local provider=ctx.ns.LTTProvider
    ctx.ns.LTTProvider=function()return {NewConfirmation=function()error("fault")end},18 end
    ctx.ok(not d.Open("failed","Missing dialog",{accept=ticket.accept}))
    ctx.eq(calls,1,"failed creation")
    ctx.ns.LTTProvider=provider
    ctx.ok(d.Open("failed","Manual retry",{accept=ticket.accept}))
    ctx.click(d.Current().cancel)
    ctx.eq(calls,1,"cancel retry")
end)

local STATE={player={faction="Alliance"},location={mapID=1453,x=0.5,y=0.5},
    bags={[0]={size=21,slots={{id=117,count=7}}}}}
local function quiet(ctx)
    setup(ctx)
    ctx.slash("/cvn debug on")
    for _,key in ipairs({"supplies","reagents","trade","dur"}) do ctx.slash("/cvn "..key.." off") end
end
local function count(text)
    local n=0
    for _,entry in ipairs(ClosestVendorCharDB.log.entries) do
        if entry.msg:find(text,1,true) then n=n+1 end
    end
    return n
end

-- covers: Owned questions
ct.test("a warning waits for another question and is asked after it closes",{
    scenario="core",savedVariables={ClosestVendorDB={},ClosestVendorCharDB={}},state=STATE,
},function(ctx)
    quiet(ctx)
    ctx.slash("/cvn ammo off")
    local d=ctx.ns.Decisions
    ctx.ok(d.Open("CLOSESTVENDOR_CONFIRM_AMMO","Buy?",{accept=function() end}))
    ctx.slash("/cvn bags 200")
    ctx.advance(12)
    ctx.ok(d.Shown("CLOSESTVENDOR_CONFIRM_AMMO"),"the open question stays")
    ctx.eq((ctx.entry("active")),nil,"nothing is marked as asked")
    ctx.eq(count("question shown: sell"),0,"no false question line")
    ctx.eq(count("trigger held while another question is open: sell"),1,"the hold is logged once")
    d.Close("CLOSESTVENDOR_CONFIRM_AMMO")
    ctx.advance(6)
    ctx.eq((ctx.entry("active")),"sell","asked once the other question closed")
    ctx.ok(d.Current(),"the question is on screen")
    ctx.click(d.Current().cancel)
end)

-- covers: Ammo availability
ct.test("an upgraded character on a personal profile keeps ammo warnings",{
    scenario="core",savedVariables={ClosestVendorDB={},ClosestVendorCharDB={cfg={bagThreshold=2}}},
    -- A Worn Shortbow (weapon class 2, bow 2) and no arrows: the count is 0.
    state={player=STATE.player,location=STATE.location,bags=STATE.bags,equipment={[18]={id=2504}}},
},function(ctx)
    ctx.eq(ctx.ns.Options.profiles.kind(),"character","personal profile")
    ctx.eq((ctx.ns.Adapter.ammoStatus()),"arrow","a bow is equipped")
    ctx.advance(2)
    ctx.eq((ctx.entry("active")),"ammo","low arrows ask after login")
    setup(ctx)
end)

-- covers: Warnings wait for an open question
ct.test("hiding the interface withdraws a warning and asks it again",{
    scenario="core",savedVariables={ClosestVendorDB={},ClosestVendorCharDB={}},state=STATE,
},function(ctx)
    quiet(ctx)
    ctx.slash("/cvn ammo off")
    local d=ctx.ns.Decisions
    ctx.slash("/cvn bags 200")
    ctx.advance(2)
    ctx.ok(d.Current(),"asked")
    UIParent:Hide()
    ctx.advance(12)
    ctx.eq(d.Current(),nil,"closed with the interface")
    ctx.eq(count("question declined"),0,"hiding is not No")
    ctx.eq(count("question withdrawn: the interface was hidden"),1,"withdrawn once")
    ctx.eq(count("trigger held while the interface is hidden: sell"),1,"held once")
    ctx.eq((ctx.entry("active")),nil,"nothing is marked as asked")
    UIParent:Show()
    ctx.advance(6)
    ctx.ok(d.Current(),"asked again")
    ctx.click(d.Current().cancel)
    ctx.eq(count("question declined: sell"),1,"Cancel is still No")
end)

-- covers: Item choice menu
ct.test("the item menu opens at the pointer with its title",{
    mocks={GetCursorPosition={returns={400,500}}},
},function(ctx)
    setup(ctx)
    local picked
    local made
    local provider=ctx.ns.LTTProvider
    ctx.ns.LTTProvider=function(...)
        local lib,minor=provider(...)
        return setmetatable({NewActionMenu=function(p) made=lib.NewActionMenu(p);return made end},{__index=lib}),minor
    end
    ctx.ok(ctx.ns.Shared.Menu("Which item?",{{text="Melon Juice",func=function() picked=1 end},{text="Moonberry Juice",func=function() picked=2 end}}))
    ctx.ns.LTTProvider=provider
    ctx.eq(made.buttons[1].heading:GetText(),"Which item?","title")
    local point,anchor,rel=made.frame:GetPoint(1)
    ctx.ok(anchor~=UIParent,"not the screen corner")
    local _,_,_,x,y=anchor:GetPoint(1)
    local scale=UIParent:GetEffectiveScale()
    ctx.eq(math.floor(x*scale+.5),400,"pointer x")
    ctx.eq(math.floor(y*scale+.5),500,"pointer y")
    ctx.click(made.buttons[2])
    ctx.eq(picked,2,"choice runs")
end)
