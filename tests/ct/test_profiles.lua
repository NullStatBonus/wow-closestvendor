local ct=...
-- covers: KeepThat profile management
-- covers: Character settings window
ct.test("profiles use only LTT with one confirmed write",{
    savedVariables={ClosestVendorDB={},ClosestVendorCharDB={cfg={bagThreshold=19},hud={x=42}}},
},function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local o=ctx.ns.Options
    local api=o.profiles
    ctx.ok(api,"profile store")
    -- The launcher captured apply at login. Count real saves at the scope switch.
    local calls,save=0,api.save
    api.save=function(...) calls=calls+1;return save(...) end
    ctx.eq(LibStub("AceConfigDialog-3.0",true),nil,"no Ace dialog")
    ctx.eq(LibStub("AceGUI-3.0",true),nil,"no Ace UI")
    ctx.slash("/cvn settings profiles")
    local w=o.window
    ctx.eq(w.id,"profiles","slash route")
    local p=w.profiles
    ctx.eq(#p.rows,6,"shared rows")
    local q=p.question
    local c=ClosestVendorCharDB
    local ref=c.cfg
    ctx.click(p.switch.buttons[1])
    ctx.click(q.cancel)
    ctx.eq(calls,0,"cancel")
    ctx.click(p.reset.buttons[1])
    ctx.key(q.frame,"ESCAPE")
    ctx.eq(calls,0,"Escape")
    ctx.click(p.reset.buttons[1])
    w.Select("home")
    q.confirm:Click()
    ctx.eq(calls,0,"navigation")
    w.Select("profiles")
    ctx.click(p.switch.buttons[1])
    ctx.click(q.confirm)
    ctx.eq(calls,1,"exactly one operation")
    ctx.eq(api.kind(),"default","scope changed")
    ctx.eq(c.cfg,ref,"same settings object")
    ctx.eq(c.hud.x,nil,"position changed")
    ctx.type(p.input,"Raid")
    ctx.click(p.create.buttons[1])
    ctx.eq(api.read().active,"Raid","named profile created")
    ctx.eq(calls,2,"one create")
    ctx.click(p.reset.buttons[1])
    w.Close()
    q.confirm:Click()
    ctx.eq(calls,2,"closed")
    ctx.slash("/cvn testsettings on")
    ctx.slash("/cvn settings profiles")
    ctx.eq(api.read(),nil,"locked")
    ctx.eq(p.groups[1]:IsShown(),false,"no actions under test settings")
    ctx.slash("/cvn testsettings off")
    ctx.eq(api.read().active,"Raid","restore")
end)

-- covers: KeepThat profile management
ct.test("profiles survive logout and preserve live character data",{
    savedVariables={ClosestVendorDB={},ClosestVendorCharDB={cfg={bagThreshold=13}}}},function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local api=ctx.ns.Options.profiles
    ctx.ok(api.apply("create","Trip",api.read().active))
    ClosestVendorCharDB.cfg.bagThreshold=27
    ctx.fire("PLAYER_LOGOUT")
    ctx.reload()
    local nextApi=ctx.ns.Options.profiles
    ctx.eq(nextApi.read().active,"Trip","active name saved")
    ctx.eq(ClosestVendorCharDB.cfg.bagThreshold,27,"last edit saved")
    ctx.ok(nextApi.apply("switch",nextApi.read().character,"Trip"))
    ctx.eq(ClosestVendorCharDB.cfg.bagThreshold,13,"personal settings retained")
end)

-- covers: KeepThat profile management
ct.test("profiles require minor 17 and leave unrelated typing alone",function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local ns=ctx.ns
    local o=ns.Options
    ctx.ok(o.Open(o.APP,"home"))
    local provider=ns.LTTProvider
    ns.LTTProvider=function(minimum,...)
        if minimum>=16 then return nil,"older" end
        return provider(minimum,...),15
    end
    ctx.eq(o.Open(o.APP,"home"),false,"unsupported reopen")
    ctx.eq(o.Open(o.APP,"profiles"),false,"older provider")
    ctx.eq(o.window.id,"home","Home stays available")
    ns.LTTProvider=provider
    ctx.ok(o.Open(o.APP,"profiles"))
    local p=o.window.profiles
    ctx.type(p.input,"Draft")
    o.window.Select("home")
    ctx.ok(not p.input:HasFocus(),"navigation releases text focus")
    local edit=CreateFrame("EditBox",nil,UIParent)
    edit:SetFocus()
    ctx.type(edit,"test")
    ctx.eq(edit:GetText(),"test","unrelated typing")
    edit:ClearFocus()
    o.window.Close()
end)

-- covers: KeepThat profile management
ct.test("profile menu rejects stale copies and protects assigned profiles",{
    savedVariables={ClosestVendorDB={},ClosestVendorCharDB={cfg={bagThreshold=13}}},
},function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local o=ctx.ns.Options
    local api=o.profiles
    local own=api.read().active
    ctx.ok(api.apply("create","Travel",own))
    ClosestVendorCharDB.cfg.bagThreshold=23
    ctx.ok(api.apply("switch",own,"Travel"))
    ctx.ok(o.Open(o.APP,"profiles"))
    local p=o.window.profiles
    local q=p.question
    local function pick(control)
        ctx.click(control.buttons[1])
        for _,b in ipairs(control.menu.buttons) do
            if b:IsShown() and b.title:GetText():find("Travel",1,true) then
                ctx.click(b)
                ctx.ok(q.frame:IsShown(),"prompt")
                return
            end
        end
        error("profile missing from menu")
    end
    local store=ClosestVendorDB.settingsProfiles
    pick(p.copy)
    local source=store.saved.Travel
    store.saved.Travel=nil
    q.confirm:Click()
    ctx.eq(ClosestVendorCharDB.cfg.bagThreshold,13,"lost source")
    store.saved.Travel=source
    o.Refresh()
    pick(p.copy)
    ctx.click(q.confirm)
    ctx.eq(ClosestVendorCharDB.cfg.bagThreshold,23,"copy")
    ctx.click(p.reset.buttons[1])
    ctx.click(q.confirm)
    ctx.eq(ClosestVendorCharDB.cfg.bagThreshold,2,"reset")
    ctx.eq(source.cfg.bagThreshold,23,"copy source unchanged")
    pick(p.delete)
    store.assigned.other="Travel"
    q.confirm:Click()
    ctx.eq(store.saved.Travel,source,"new assignment protects pending deletion")
    store.assigned.other=nil
    o.Refresh()
    pick(p.delete)
    ctx.click(q.confirm)
    ctx.eq(store.saved.Travel,nil,"delete unused")
    o.window.Close()
end)
