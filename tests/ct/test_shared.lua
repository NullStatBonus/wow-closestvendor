local ct = ...

-- covers: Character settings window
-- covers: Shared controls
-- covers: Notification sound channel
ct.test("shared settings use the bundled provider without edits", function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local ns = ctx.ns
    local lib, minor = ns.LTTProvider(14, "NewSettingsWindow", "NewSoundPicker", "NewTracker", "NewCopyWindow")
    ctx.ok(lib, tostring(minor))
    ctx.ok(minor>=20,"the bundled provider, or a newer one from another addon")
    local cfg, o = ClosestVendorCharDB.cfg, ns.Options
    -- As with an older LibThatThat: no standard tabs, so the own controls serve. test_notices_look.lua has the tabs.
    o.notices, o.themes, ns.Notices.themes = nil, nil, nil
    if o.launcher then o.launcher.Release() end
    o.window, o.widgets, o.launcher = nil, nil, nil
    for _,id in ipairs({"home","restock","ammo","supplies","reagents","navigation","appearance","sound","notifications","status-window","advanced","about"}) do
        local ok,why = o.Open(o.APP,id)
        ctx.ok(ok, id .. " " .. tostring(why or o.failure))
        local parent=o.PATHS[id] and o.PATHS[id][1]
        ctx.eq(o.window.id,parent or id,id)
        if parent then ctx.eq(o.tabs[parent],id,"direct link to tab") end
        ctx.eq(o.window.pane,nil,id .. " must not create an AceConfigDialog pane")
        ctx.ok(not o.window.error,id .. " " .. tostring(o.failure))
        ctx.ok(o.window.form or o.widgets[id] or o.window.tabs or id=="about",id .. " uses an LTT renderer")
    end
    ctx.ok(o.Open(o.APP,"home"))
    ctx.modifier("alt",true)
    for _,id in ipairs({"restock","navigation","appearance","advanced","profiles","about","home"}) do
        ctx.key(o.window.frame,"DOWN")
        ctx.eq(o.window.id,id,"next page in settings")
    end
    ctx.modifier("alt",false)
    ctx.eq(cfg.soundChannel,nil,"opening settings leaves the route implicit")
    local audio = o.widgets.sound
    ctx.ok(audio.play,"shared sound picker")
    audio.channel.options.set("Dialog")
    ctx.eq(cfg.soundChannel,"Dialog","channel selection")
    audio.sound.options.set("none")
    ctx.eq(cfg.remindSound,"none","saved Silent")
    o.window.Close()
    ctx.ok(o.Open(o.APP,"notifications"))
    local tabs=o.window.tabs
    ctx.click(tabs.buttons[2])
    ctx.eq(o.tabs.appearance,"status-window")
    ctx.click(tabs.buttons[3])
    ctx.eq(o.tabs.appearance,"sound")
    ctx.click(tabs.buttons[1])
    ctx.eq(o.tabs.appearance,"notifications")
    local form=o.widgets.notifications
    ctx.eq(form.audio,nil,"visual settings do not own audio")
    local rows=form.rows
    local sample=rows[4]
    ctx.click(sample.control)
    ctx.click(sample.menu.buttons[2])
    local sounds,warning=0
    ns.Adapter.playSound=function() sounds=sounds+1 end
    ns.Adapter.sampleWarning=function(text) warning=text end
    ctx.click(rows[2].buttons[2])
    ctx.eq(cfg.notificationStyle,"warning","warning style")
    ctx.ok(not rows[6].frame:IsShown(),"no toast look or place on Warning")
    ctx.click(rows[5].buttons[1])
    ctx.eq(warning,ns.L["Your equipment needs repair."],"current sample uses warning")
    ctx.click(rows[2].buttons[1])
    ctx.ok(rows[6].frame:IsShown() and rows[5].frame:IsShown(),"toast look, place and sample")
    if ctx.capture then ctx.capture("Inline notification preview") end
    ctx.eq(cfg.soundChannel,"Dialog","visual preview preserves channel")
    o.window.Close()
    ctx.ok(o.Open(o.APP,"sound"))
    ctx.eq(o.widgets.sound.sound.options.get(),"none","silent after reopen")
    ctx.eq(o.widgets.sound.play:IsEnabled(),false,"Silent disables Play")
    o.window.Close()
    ctx.slash("/cvn test remind")
    ctx.eq(sounds,0,"preview and reminder stay silent")
end)

local function field(o,page,key)
    local node=o.tree
    for _,part in ipairs(o.PATHS[page] or {page}) do node=node.args[part] end
    local order=node.args[key].order
    local i=1
    for k,opt in pairs(node.args) do if not (k=="intro" and not o.PATHS[page]) and opt.name~=" " and opt.order<order then i=i+1 end end
    return o.window.form.rows[i]
end

-- covers: Settings landmarks
-- covers: Settings scope and immediate parity
ct.test("shared forms route restock and commit existing settings",function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local o,cfg=ctx.ns.Options,ClosestVendorCharDB.cfg
    ctx.ns.Adapter.hasAmmoWeapon=function() return true end
    for i,id in ipairs({"ammo","reagents","supplies"}) do
        ctx.ok(o.Open(o.APP,"restock"))
        ctx.click(o.window.tabs.buttons[i])
        ctx.eq(o.window.id,"restock","tab stays in Restock")
        ctx.eq(o.tabs.restock,id,"Restock tab")
    end
    ctx.ok(o.Open(o.APP,"ammo"))
    local buy=field(o,"ammo","ammoBuyEnabled").control
    local before=cfg.ammoBuyEnabled
    ctx.click(buy)
    ctx.advance(.1)
    ctx.eq(cfg.ammoBuyEnabled,not before,"toggle writes the character setting")
    ctx.eq(field(o,"ammo","arrowGrade").control:IsEnabled(),not before,"dependent choice refreshes")
    ctx.click(buy)
    ctx.ok(o.Open(o.APP,"home"))
    local bags=field(o,"home","bags.threshold")
    ctx.type(bags.inputs.value,"17")
    ctx.ok(bags.Commit())
    ctx.eq(cfg.bagThreshold,17,"exact threshold")
    ctx.type(bags.inputs.value,"201")
    ctx.ok(not bags.Commit())
    ctx.eq(cfg.bagThreshold,17,"invalid value rejected")
    local command
    o.Run=function(value) command=value end
    local find=field(o,"home","findSupplies")
    ctx.type(find.inputs.value,"Water")
    ctx.ok(find.Commit())
    ctx.eq(command,"find Water","one-time search")
    ctx.eq(find.inputs.value:GetText(),"","search clears")
    ctx.type(find.inputs.value,"Bread")
    local rows=o.window.form.rows
    ctx.click(rows[#rows].buttons[1])
    ctx.eq(command,"find Bread","Find button submits once")
    ctx.ok(o.Open(o.APP,"advanced"))
    ctx.click(field(o,"advanced","log").buttons[1])
    ctx.eq(command,"log","debug report action")
    o.window.Close()
end)

-- covers: Settings scope and immediate parity
ct.test("shared reagent labels follow the item cache",
    {mocks={UnitClass={returns={"Mage","MAGE",8}}}},function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local o=ctx.ns.Options
    o.itemName=function() end
    ctx.ok(o.Open(o.APP,"reagents"))
    local form=o.window.form
    local row=field(o,"reagents","item17020")
    ctx.ok(row.control,"mage reagent")
    local cfg=ClosestVendorCharDB.cfg
    cfg.reagentsEnabled=false
    cfg.reagentBuyEnabled=true
    o.Refresh()
    ctx.ok(row.control:IsEnabled(),"also editable for buying alone")
    local prompt=cfg.reagentBuyPrompt
    ctx.click(row.control)
    ctx.ok(cfg.reagentOff[17020],"excluded from shared shopping list")
    ctx.eq(cfg.reagentBuyPrompt,prompt,"preserves purchase approval")
    for _,item in ipairs(ctx.ns.Reagents.Watched("MAGE",function() return true end,cfg.reagentOff)) do
        ctx.ok(item.id~=17020,"excluded from merchant list")
    end
    local reads=0
    o.itemName=function(id) if id==17020 then reads=reads+1;return "Localized powder" end end
    o.Refresh()
    ctx.ok(reads>0,"localized label read from item cache")
    ctx.eq(o.window.form,form,"reused bound form")
    o.window.Close()
end)

-- covers: Compare destinations
ct.test("shared older provider cannot create a keyboard blocker",function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local ns=ctx.ns
    local provider=ns.LTTProvider
    ns.LTTProvider=function(minimum,...)
        if minimum>=17 then return nil,"older" end
        return provider(minimum,...),16
    end
    ctx.ok(not pcall(ns.Tracker.New,{cfg={},pos={}}),"unsupported HUD unavailable")
    ctx.eq(ns.Shared.Vendors("Other vendors",{{npc=1,text="Merchant"}}),nil,"no unsupported picker")
    ctx.eq(ns.Report.Show("diagnostic"),false,"no old report")
    ns.LTTProvider=provider
    ctx.ok(ns.Report.Show("diagnostic"),"can retry")
end)

-- covers: Compare destinations
ct.test("shared choices require confirmation",function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local chosen
    local view = ctx.ns.Shared.Vendors("Other vendors", {
        {id=1,name="Merchant",detail="Ironforge · 320 yd",checked=true,func=function() chosen=1 end},
        {id=2,text="Merchant",func=function() chosen=2 end},
    })
    ctx.eq(view.list.frame:GetScript("OnKeyDown"),nil,"idle picker has no key handler")
    ctx.eq(view.list.frame:IsKeyboardEnabled(),false,"idle picker leaves typing alone")
    ctx.eq(view.list.search,nil,"no search for at most four vendors")
    ctx.eq(view.list.current.id,"1","recommended vendor preselected")
    ctx.ok(view.body:GetHeight()<=view.scroll:GetHeight(),"vendor list fits")
    local stale=view.buttons[1]:GetScript("OnClick")
    ctx.eq(view.list.current.detail,"Ironforge · 320 yd")
    ctx.eq(view.list.current.trailing,"Recommended")
    local two=view.frame:GetHeight()
    ctx.ok(two<230,"two vendors fit a compact window")
    ctx.click(view.list.rows[2])
    ctx.eq(view.list.filtered[1].trailing,"Recommended","recommendation stays with first vendor")
    ctx.eq(view.list.current.id,"2","active highlight moves")
    ctx.eq(chosen,nil,"selection is silent")
    ctx.click(view.buttons[1])
    ctx.eq(chosen,2,"pins only on explicit action")
    local reopened=ctx.ns.Shared.Vendors("New search",{
        {text="Other",func=function() chosen=3 end},
    })
    ctx.eq(reopened,view,"reuse one window")
    ctx.ok(reopened.frame:GetHeight()<two,"one row shrinks window")
    ctx.eq(reopened.surface.text:GetText(),"New search","uses query title on reuse")
    ctx.eq(reopened.list.current,nil,"no stale choice")
    ctx.ok(not reopened.buttons[1]:IsEnabled(),"a missing default needs explicit selection")
    ctx.click(reopened.buttons[2])
    ctx.eq(chosen,2,"cancel keeps the prior choice")
    local third=ctx.ns.Shared.Vendors("Different order",{
        {npc=302,text="Merchant",func=function() chosen=302 end},
        {npc=301,text="Merchant",func=function() chosen=301 end}})
    ctx.click(third.list.rows[1])
    stale(third.buttons[1])
    ctx.eq(chosen,2,"stale waypoint click ignored after reuse")
    ctx.click(third.buttons[1])
    ctx.eq(chosen,302,"identity belongs to NPC, not index")
end)

-- covers: Notification sound channel
ct.test("sound picker changes scope on a profile swap with the same cue",function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local o=ctx.ns.Options
    ctx.ok(o.Open(nil,"sound"))
    local picker=o.widgets.sound
    local scope=picker.sound.options.scope
    local owner=scope()
    local cue=picker.sound.options.get()
    ctx.ns.Adapter.playSound=function() return false end
    ctx.click(picker.play)
    local function failed()
        for _,r in ipairs({picker.frame:GetRegions()}) do
            if r:GetObjectType()=="FontString" and r:IsVisible() and r:GetText()==ctx.ns.L["Playback failed."] then return true end
        end
    end
    ctx.ok(failed(),"failure visible in current profile")
    local api=o.profiles
    ctx.ok(api.apply("create","Quiet",api.read().active))
    ctx.ok(o.Open(nil,"sound"))
    ctx.eq(picker.sound.options.get(),cue,"unchanged cue")
    ctx.ok(owner~=scope(),"fresh scope despite stable settings table")
    ctx.ok(not failed(),"previous profile failure cleared")
    o.window.Close()
end)

-- covers: Shared support copy
ct.test("shared logging keeps time and bounds",function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local store={enabled=true,entries={{t=5,msg="legacy"}}}
    local log=ctx.ns.Log.New(store,function() return 0 end,2)
    log.Add("test entry")
    ctx.ok(store.entries[2].msg:find("%[Closest Vendor%] %[INFO%] %[Core%] test entry$"),"shared format")
    ctx.eq(store.entries[2].t,0,"numeric clock")
    log.SetEnabled(false);log.Add("off")
    ctx.eq(store.entries[1].msg,"legacy","keeps previous entries")
end)

-- covers: Shared controls
ct.test("shared tracker distinguishes preview and alternatives",function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local ns=ctx.ns
    local clicks={}
    local tracker=ns.Tracker.New({cfg={hudLocked=false},pos={},shiftDown=function() return false end,
        choiceTitle=function() return "Other vendors" end,
        choose=function(row) clicks[#clicks+1]="choose "..row.key end,
        go=function(row) clicks[#clicks+1]="go "..row.key end})
    local function show(key)
        tracker.Show({{key=key,text=key,routable=true}})
    end
    show("repair")
    local arrow=tracker.list.rows[1].secondary
    ctx.eq(arrow,tracker.list.Anchor("repair","secondary"),"stable secondary anchor")
    ctx.eq(arrow.edges[1]:IsShown(),false,"borderless secondary")
    ctx.eq(arrow.title:GetText(),"","drawn icon rather than a font glyph")
    local scroll=tracker.list.scroll
    local bar=scroll.ScrollBar
    ctx.ok(bar,"template scrollbar")
    bar:Hide()
    bar:Show() -- Blizzard can show it again after a delayed range update.
    ctx.eq(bar:IsShown(),false,"no scrollbar beside the fully expanded HUD")
    ctx.eq(scroll:IsMouseWheelEnabled(),false,"HUD does not intercept the mouse wheel")
    ctx.eq(tracker.list.frame:GetParent():GetParent(),tracker.frame,"tracker owns list")
    ctx.eq(tracker.frame:GetScript("OnKeyDown"),nil,"HUD root has no key handler")
    ctx.eq(tracker.list.frame:GetScript("OnKeyDown"),nil,"idle HUD list has no key handler")
    ctx.eq(tracker.list.frame:IsKeyboardEnabled(),false,"idle list cannot block typing")
    ctx.click(tracker.list.rows[1].secondary)
    show("bag")
    ctx.click(tracker.list.rows[1])
    ctx.same(clicks,{"choose repair","go bag"},"only the arrow opens alternatives")
    local row=tracker.list.rows[1]
    local _,_,_,_,top=tracker.list.frame:GetPoint(1)
    ctx.ok(-top>=tracker.gear.frame:GetHeight()+12,"clear of the title action")
    ctx.ok(row:GetHeight()>=18,"room between entries")
    ctx.eq(tracker.frame:GetHeight(),-top+tracker.list.frame:GetHeight()+8,"bottom padding preserved")
    local _,_,_,x=row.secondary:GetPoint(1)
    ctx.eq(x+row.secondary:GetWidth(),tracker.frame:GetWidth()-16,"arrow reaches the right padding")
    tracker.Demo({{key="fake",text="preview",routable=true}})
    ctx.click(tracker.list.rows[1])
    ctx.eq(#clicks,2,"preview is inert")
    tracker.Demo(nil)
    ctx.combat(true)
    tracker.Show({})
    show("bag")
    ctx.eq(tracker.list.frame:IsKeyboardEnabled(),false,"combat hide and show preserve keyboard state")
    ctx.click(tracker.list.rows[1])
    ctx.eq(clicks[3],"go bag","combat click still routes")
    ctx.combat(false)
    ctx.ok(tracker.list.Focus(1),"deliberate keyboard focus")
    ctx.ok(tracker.list.frame:GetScript("OnKeyDown"),"deliberate focus takes keys")
    ctx.key(tracker.list.frame,"ESCAPE")
    ctx.eq(tracker.list.frame:GetScript("OnKeyDown"),nil,"Escape detaches handler")
    ctx.eq(tracker.list.frame:IsKeyboardEnabled(),false,"Escape releases deliberate focus")
    show("repair")
    ctx.eq(tracker.list.frame:IsKeyboardEnabled(),false,"refresh stays passive")
    ctx.ok(tracker.list.Focus(1),"focus before refresh")
    show("bag")
    ctx.eq(tracker.list.frame:GetScript("OnKeyDown"),nil,"refresh releases focus")
    ctx.ok(tracker.Move.Begin(),"move HUD")
    tracker.Move.Cancel()
    ctx.eq(tracker.list.frame:IsKeyboardEnabled(),false,"move cancel leaves typing available")
    local edit=CreateFrame("EditBox",nil,UIParent)
    ctx.type(edit,"test")
    ctx.eq(edit:GetText(),"test","unrelated edit box accepts typing with HUD visible")
    edit:ClearFocus()
    edit:Hide()
    local toast=ns.Toast.New({cfg={},pos={}})
    toast.Show("test")
    ctx.ok(toast.stack,"shared toast")
    ctx.ok(toast.Move.Begin(),"start")
    toast.Move.Cancel()
    ctx.eq(toast.Move.active,false,"cancel")
end)

-- covers: Notification sound channel
ct.test("explicit Play submits one request and silent choices submit none",
    {mocks={PlaySound={returns={true,1}}}},function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local o=ctx.ns.Options
    ctx.slash("/cvn debug on")
    ctx.ok(o.Open(nil,"sound"),"open")
    local picker=o.widgets.sound
    -- Count what reaches the game. One log line can hide a second call.
    local function plays() return ctx.mockCalls("PlaySound") end
    local function accepted()
        local count=0
        for _,line in ipairs(ClosestVendorCharDB.log.entries) do
            if line.msg:find("sound preview: channel=Master accepted=true",1,true) then count=count+1 end
        end
        return count
    end
    picker.channel.options.set("Master")
    local before=plays()
    picker.sound.options.set("ping")
    ctx.eq(plays()-before,0,"selection is silent")
    ctx.click(picker.play)
    ctx.eq(plays()-before,1,"one explicit request")
    ctx.eq(accepted(),1,"one accepted line in the log")
    picker.sound.options.set("none")
    ctx.eq(plays()-before,1,"none stays silent")
    ctx.eq(picker.play:IsEnabled(),false,"none disables Play")
    o.window.Close()
end)

-- covers: Shared support copy
ct.test("shared support copy opens without AceGUI",function(ctx)
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local report=ctx.ns.Report
    ctx.ok(report.Show("one · Ω"),"first")
    ctx.eq(ClosestVendorReport,nil,"first shared window: "..tostring(report.reason))
    local editor = GetCurrentKeyBoardFocus()
    ctx.ok(editor and editor:GetHeight()>200,"short report fills the body")
    ctx.ok(report.Show("two · Ω"),"replacement")
    editor = GetCurrentKeyBoardFocus()
    ctx.eq(editor:GetText(),"two · Ω","fresh content")
    ctx.ok(editor:GetHeight()>200,"reused report fills the body")
    report.Close()
    ctx.ok(not editor:HasFocus(),"closing releases the keyboard")
    ctx.eq(ClosestVendorReport,nil,"no fallback frame: "..tostring(report.reason))
end)

-- covers: Ammo availability
ct.test("Window review Ammo needs only a compatible weapon",function(ctx)
    local o,a=ctx.ns.Options,ctx.ns.Adapter
    if ctx.ns.Decisions.Current() then ctx.ns.Decisions.Current().Close() end
    local cfg=ClosestVendorCharDB.cfg
    local saved=cfg.ammoEnabled
    for _,case in ipairs({{"default",false},{"named",true},{"character",false},{"character",true},{"default",true}}) do
        o.profiles.kind=function() return case[1] end
        a.hasAmmoWeapon=function() return case[2] end
        ctx.fire("BAG_UPDATE_DELAYED")
        local allowed=case[2]
        ctx.ok(o.Open(o.APP,"home"))
        ctx.eq(field(o,"home","ammoEnabled").control:IsEnabled(),allowed)
        ctx.ok(o.Open(o.APP,"ammo"))
        local buy=field(o,"ammo","ammoBuyEnabled").control
        ctx.eq(buy:IsEnabled(),allowed)
        if ctx.capture then ctx.capture(case[1]..tostring(case[2])) end
        ctx.ok(o.Open(o.APP,"status-window"))
        ctx.eq(cfg.ammoEnabled,saved)
    end
end)

-- covers: Settings landmarks
ct.test("shared About shows CLI separately and returns to the summary",function(ctx)
    local o=ctx.ns.Options
    ctx.ok(o.Open(o.APP,"about"))
    local tabs=o.window.tabs
    ctx.eq(#tabs.buttons,2)
    ctx.eq(tabs.buttons[2].title:GetText(),"CLI")
    ctx.click(tabs.buttons[2])
    ctx.ok(tabs.buttons[2]:IsVisible())
    ctx.click(tabs.buttons[1])
    ctx.ok(tabs.buttons[1]:IsVisible())
end)
