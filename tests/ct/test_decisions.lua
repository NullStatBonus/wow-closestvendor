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
