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
    local route={mapFirst=true,accept=function()primary=primary+1 end,
        alt=function()alt=alt+1 end,decline=function()declines=declines+1 end}
    ctx.ok(d.Open("map","This map — Smith. Closest — Baker.",route))
    local first=d.Current()
    local stale=first.buttons[2]:GetScript("OnClick")
    local ok,why=d.Open("log","Clear?",{accept=route.accept})
    ctx.eq(ok,nil,"busy")
    ctx.eq(why,"busy","conflict")
    ctx.click(first.buttons[3])
    ctx.same({primary,alt,declines},{0,1,0})
    ctx.ok(d.Open("map","New pair",route))
    stale(first.buttons[2])
    ctx.key(d.Current().frame,"ESCAPE")
    ctx.same({primary,alt,declines},{0,1,1})
    ctx.ok(d.Open("item","Navigate?",{accept=route.accept}))
    ctx.click(d.Current().confirm)
    ctx.eq(primary,1,"accepted once")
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
