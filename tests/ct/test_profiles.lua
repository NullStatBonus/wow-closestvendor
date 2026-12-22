local ct=...

local function hasText(frame,text)
    for _,r in ipairs({frame:GetRegions()}) do
        if r:GetObjectType()=="FontString" and r:IsVisible() and r:GetText()==text then return true end
    end
end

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
    ctx.ok(hasText(w.frame,"Profile: Default"),"switch updates header")
    ctx.eq(c.cfg,ref,"same settings object")
    ctx.eq(c.hud.x,nil,"position changed")
    ctx.type(p.input,"Raid")
    ctx.click(p.create.buttons[1])
    ctx.eq(api.read().active,"Raid","named profile created")
    ctx.ok(hasText(w.frame,"Profile: Raid"),"create updates header")
    ctx.eq(calls,2,"one create")
    ctx.click(p.reset.buttons[1])
    w.Close()
    q.confirm:Click()
    ctx.eq(calls,2,"closed")
    ctx.slash("/cvn testsettings on")
    ctx.slash("/cvn settings profiles")
    ctx.eq(api.read(),nil,"locked")
    ctx.ok(hasText(w.frame,"Test settings"),"temporary settings are not a named profile")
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

if ct.client=="forever" then
    -- covers: Regional profile identity
    ct.test("profiles accept a regional surname without a realm",{
        savedVariables={ClosestVendorDB={},ClosestVendorCharDB={cfg={bagThreshold=19}}},
        mocks={
            GetRealmName={returns={""}},
            RegionalUniqueNamesEnabled={returns={true}},
            UnitNameUnmodified={returns={"First","Last"}},
            ["C_GameRules.IsGameRuleActive"]={returns={false}},
        }
    },function(ctx)
        ctx.slash("/cvn settings profiles")
        local o=ctx.ns.Options
        ctx.eq(o.window.id,"profiles","regional player has a Profiles page")
        ctx.eq(o.profiles.read().active,"First Last - PvE","personal profile")
        ctx.ok(hasText(o.window.frame,"Profile: First Last"),"regional profile header")
        ctx.eq(o.window.profiles.rows[1].title:GetText(),"First Last","same readable personal profile")
        ctx.eq(ClosestVendorCharDB.cfg.bagThreshold,19,"upgrade retains live settings")
        ctx.eq(#o.window.profiles.rows,6,"shared controls")
    end)
end

-- covers: Regional profile identity
ct.test("profiles keep a locked route when character identity is missing",{
    mocks={GetRealmName={returns={""}},RegionalUniqueNamesEnabled=ct.client=="forever" and {returns={false}} or nil},
},function(ctx)
    ctx.slash("/cvn settings profiles")
    local w=ctx.ns.Options.window
    ctx.eq(w.id,"profiles","missing identity")
    ctx.ok(hasText(w.frame,"Profile: Unavailable"),"profile status")
    ctx.ok(not w.profiles.groups[1]:IsShown(),"profile writes unavailable")
    ctx.ok(hasText(w.profiles.groups[1]:GetParent(),
        "Could not identify this character. Reload the interface and try again."),"identity guidance")
    ctx.eq(ClosestVendorDB.settingsProfiles,nil,"no inferred assignment")
end)

-- covers: Regional profile identity
ct.test("profiles keep a locked route for a damaged store",{
    savedVariables={ClosestVendorDB={settingsProfiles={saved="damaged",assigned={}}},
        ClosestVendorCharDB={cfg={bagThreshold=19}}},
},function(ctx)
    ctx.slash("/cvn settings profiles")
    local w=ctx.ns.Options.window
    ctx.eq(w.id,"profiles","damaged storage")
    ctx.ok(not w.profiles.groups[1]:IsShown(),"profile writes unavailable")
    ctx.ok(hasText(w.profiles.groups[1]:GetParent(),
        "Could not load the saved profile. Keep your settings and use /cvn log to report the problem."),"storage guidance")
    ctx.eq(ClosestVendorCharDB.cfg.bagThreshold,19,"retain character settings")
    ctx.eq(ClosestVendorDB.settingsProfiles.saved,"damaged","preserve damaged data")
end)
