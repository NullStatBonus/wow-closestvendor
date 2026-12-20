local ct = ...

-- covers: Character settings window
-- covers: Shared controls
-- covers: Notification sound channel
ct.test("shared settings use the bundled provider without edits", function(ctx)
    local ns = ctx.ns
    local lib, minor = ns.LTTProvider(14, "NewSettingsWindow", "NewSoundPicker", "NewTracker", "NewCopyWindow")
    ctx.ok(lib, tostring(minor))
    ctx.eq(minor,15,"active bundled provider")
    local cfg, o = ClosestVendorCharDB.cfg, ns.Options
    for _,id in ipairs({"home","restock","ammo","supplies","reagents","navigation","appearance","sound","notifications","status-window","advanced","about"}) do
        local ok,why = o.Open(o.APP,id)
        ctx.ok(ok, id .. " " .. tostring(why or o.failure))
        ctx.eq(o.window.id,id,id)
        ctx.eq(o.window.pane,nil,id .. " must not create an AceConfigDialog pane")
        ctx.ok(o.widgets and o.widgets[id],id .. " uses an LTT renderer")
    end
    ctx.eq(cfg.soundChannel,nil,"opening settings leaves the route implicit")
    local audio = o.widgets.sound
    ctx.ok(audio.play,"shared sound picker")
    audio.sound.options.set("none")
    ctx.eq(cfg.remindSound,"none","selection")
    audio.channel.options.set("Dialog")
    ctx.eq(cfg.soundChannel,"Dialog","channel selection")
    ctx.eq(o.widgets.notifications.audio.channel.options.get(),"Dialog","same channel")
    o.window.Close()
end)

-- covers: Settings landmarks
-- covers: Settings scope and immediate parity
ct.test("shared forms route restock and commit existing settings",function(ctx)
    local o,cfg=ctx.ns.Options,ClosestVendorCharDB.cfg
    for i,id in ipairs({"ammo","reagents","supplies"}) do
        ctx.ok(o.Open(o.APP,"restock"))
        ctx.click(o.widgets.restock.rows[i+1].buttons[1])
        ctx.eq(o.window.id,id,"Restock link")
    end
    local function field(page,key)
        local form=o.widgets[page]
        return form.rows[form.index[key]]
    end
    ctx.ok(o.Open(o.APP,"ammo"))
    local buy=field("ammo","ammoBuyEnabled").control
    local before=cfg.ammoBuyEnabled
    ctx.click(buy)
    ctx.eq(cfg.ammoBuyEnabled,not before,"toggle writes the character setting")
    ctx.eq(field("ammo","arrowGrade").control:IsEnabled(),not before,"dependent choice refreshes")
    ctx.click(buy)
    ctx.ok(o.Open(o.APP,"home"))
    local bags=field("home","bags.threshold")
    ctx.type(bags.inputs.value,"17")
    ctx.ok(bags.Commit())
    ctx.eq(cfg.bagThreshold,17,"exact threshold")
    ctx.type(bags.inputs.value,"201")
    ctx.ok(not bags.Commit())
    ctx.eq(cfg.bagThreshold,17,"invalid value rejected")
    local command
    o.Run=function(value) command=value end
    local find=field("home","findSupplies")
    ctx.type(find.inputs.value,"Water")
    ctx.ok(find.Commit())
    ctx.eq(command,"find Water","one-time search")
    ctx.eq(find.inputs.value:GetText(),"","search clears")
    ctx.type(find.inputs.value,"Bread")
    local rows=o.widgets.home.rows
    ctx.click(rows[#rows].buttons[1])
    ctx.eq(command,"find Bread","Find button submits once")
    ctx.ok(o.Open(o.APP,"advanced"))
    ctx.click(field("advanced","log").buttons[1])
    ctx.eq(command,"log","debug report action")
    o.window.Close()
end)

-- covers: Settings scope and immediate parity
ct.test("shared reagent labels follow the item cache",
    {mocks={UnitClass={returns={"Mage","MAGE",8}}}},function(ctx)
    local o=ctx.ns.Options
    o.itemName=function() end
    ctx.ok(o.Open(o.APP,"reagents"))
    local old=o.widgets.reagents
    ctx.ok(old.index.item17020,"mage reagent")
    o.itemName=function(id) if id==17020 then return "Localized powder" end end
    o.Refresh()
    local form=o.widgets.reagents
    ctx.ok(form.names.item17020:find("Localized powder",1,true),"loaded name")
    ctx.eq(old.frame:IsShown(),false,"discard old labels")
    o.Refresh()
    ctx.eq(o.widgets.reagents,form,"reuse unchanged form")
    o.window.Close()
end)

-- Reproduce the Forever capture state. The fake client defaults to keyboard off
-- even after a frame registers OnKeyDown. Leave the shared library untouched.
-- covers: Compare destinations
ct.test("shared older tracker leaves typing available",function(ctx)
    local ns=ctx.ns
    local provider=ns.LTTProvider
    ns.LTTProvider=function(...)
        local lib,minor=provider(...)
        if not lib then return lib,minor end
        return setmetatable({NewTracker=function(...)
            local list=lib.NewTracker(...)
            list.frame:SetScript("OnKeyDown",function() end)
            list.frame:EnableKeyboard(true)
            return list
        end},{__index=lib}),14
    end
    local hud=ns.Tracker.New({cfg={},pos={}})
    hud.Show({{key="bags",text="Bag space"}})
    ctx.eq(hud.list.frame:IsKeyboardEnabled(),false,"legacy HUD")
    local picker=ns.Shared.Vendors("Other vendors",{{npc=1,text="Merchant"}})
    ctx.eq(picker.list.frame:IsKeyboardEnabled(),false,"legacy picker")
    picker.Close()
end)

-- covers: Compare destinations
ct.test("shared choices require confirmation",function(ctx)
    local chosen
    local view = ctx.ns.Shared.Vendors("Other vendors", {
        {id=1,text="Merchant",func=function() chosen=1 end},
        {id=2,text="Merchant",func=function() chosen=2 end},
    })
    ctx.eq(view.list.frame:GetScript("OnKeyDown"),nil,"idle picker has no key handler")
    ctx.eq(view.list.frame:IsKeyboardEnabled(),false,"vendor list leaves typing to search")
    ctx.click(view.list.rows[2])
    ctx.eq(chosen,nil,"selection is silent")
    ctx.click(view.buttons[1])
    ctx.eq(chosen,2,"pins only on explicit action")
    local reopened=ctx.ns.Shared.Vendors("New search",{
        {text="Other",func=function() chosen=3 end},
    })
    ctx.eq(reopened,view,"reuse one window")
    ctx.click(view.list.rows[1])
    ctx.type(view.list.search,"absent")
    ctx.eq(#view.list.filtered,0,"no matching rows")
    ctx.eq(view.buttons[1]:IsEnabled(),false,"filtered selection cleared")
    view.Close()
    ctx.eq(chosen,2,"cancel keeps the prior choice")
    local third=ctx.ns.Shared.Vendors("Different order",{
        {npc=302,text="Merchant",func=function() chosen=302 end},
        {npc=301,text="Merchant",func=function() chosen=301 end}})
    ctx.click(third.list.rows[1])
    ctx.click(third.buttons[1])
    ctx.eq(chosen,302,"identity belongs to NPC, not index")
end)

-- covers: Shared support copy
ct.test("shared logging keeps time and bounds",function(ctx)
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
    ctx.eq(arrow.buttonStyle,"outline","HUD uses the subtle LTT outline")
    ctx.eq(arrow.title:GetText(),"›","slim arrow")
    local scroll=tracker.list.scroll
    local bar=scroll.ScrollBar
    ctx.ok(bar,"template scrollbar")
    bar:Hide()
    bar:Show() -- Blizzard can show it again after a delayed range update.
    ctx.eq(bar:IsShown(),false,"no scrollbar beside the fully expanded HUD")
    ctx.eq(scroll:IsMouseWheelEnabled(),false,"HUD does not intercept the mouse wheel")
    ctx.eq(tracker.list.frame:GetParent(),tracker.frame,"tracker owns list")
    ctx.eq(tracker.frame:GetScript("OnKeyDown"),nil,"HUD root has no key handler")
    ctx.eq(tracker.list.frame:GetScript("OnKeyDown"),nil,"idle HUD list has no key handler")
    ctx.eq(tracker.list.frame:IsKeyboardEnabled(),false,"idle list cannot block typing")
    ctx.click(tracker.list.rows[1].secondary)
    show("bag")
    ctx.click(tracker.list.rows[1])
    ctx.same(clicks,{"choose repair","go bag"},"only the arrow opens alternatives")
    local row=tracker.list.rows[1]
    local _,_,_,_,top=tracker.list.frame:GetPoint(1)
    ctx.eq(top,-28,"four pixels below the title")
    ctx.ok(row:GetHeight()>=18,"room between entries")
    ctx.eq(tracker.frame:GetHeight(),28+tracker.list.frame:GetHeight()+8,"bottom padding preserved")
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
    local o=ctx.ns.Options
    ctx.slash("/cvn debug on")
    ctx.ok(o.Open(nil,"sound"),"open")
    local picker=o.widgets.sound
    local function requests()
        local count=0
        for _,line in ipairs(ClosestVendorCharDB.log.entries) do
            if line.msg:find("sound preview: channel=Master accepted=true",1,true) then count=count+1 end
        end
        return count
    end
    picker.channel.options.set("Master")
    picker.sound.options.set("ping")
    ctx.eq(requests(),0,"selection is silent")
    ctx.click(picker.play)
    ctx.eq(requests(),1,"one explicit request")
    picker.sound.options.set("none")
    ctx.eq(picker.play:IsEnabled(),false,"none disables Play")
    o.window.Close()
end)

-- covers: Shared support copy
ct.test("shared support copy opens with the packaged GUI",function(ctx)
    local report=ctx.ns.Report
    ctx.ok(report.Show("one · Ω"),"first")
    ctx.eq(ClosestVendorReport,nil,"first shared window: "..tostring(report.reason))
    ctx.ok(report.Show("two · Ω"),"replacement")
    ctx.eq(ClosestVendorReport,nil,"no fallback frame: "..tostring(report.reason))
end)
