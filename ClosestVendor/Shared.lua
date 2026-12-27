-- LibThatThat owns widgets. The host owns choices, saved values and game effects.
local _, ns = ...
local L, S = ns.L, {}
ns.Shared = S

-- Profile and test switches refill the existing configuration table in place.
local function scopeFor(o)
    return function() return o.profiles and o.profiles.scope() or o.cfg end
end

local function audio(o,reflow)
    local cfg = o.cfg
    local args = o.tree.args.appearance.args.sound.args
    local routes = {}
    for _, key in ipairs(args.soundChannel.sorting) do
        routes[#routes+1] = {id=key, title=args.soundChannel.values[key]}
    end
    local function sounds()
        local list = {}
        for _, pair in ipairs(ns.Supplies.SoundList(cfg.remindSound)) do
            local key = pair[1]
            local missing = key:sub(1,4) == "lsm:" and not ns.Supplies.SoundId(key)
            list[#list+1] = {id=key, title=key=="none" and L["Silent"] or pair[2], silent=key=="none",
                disabledReason=missing and L["Sound unavailable. Load the sound pack or choose another sound."] or nil}
        end
        return list
    end
    return {
        sounds=sounds, channels=routes, reflow=reflow, scope=scopeFor(o),
        strings={sound=L["Sound cue"],channel=L["Sound channel"],play=L["Play"],silent=L["Silent"],
            failed=L["Playback failed."]},
        get=function(key)
            if key=="channel" then return args.soundChannel.get() end
            return args.remindSound.get()
        end,
        set=function(key,v)
            if key=="channel" then args.soundChannel.set(nil,v)
            else args.remindSound.set(nil,v) end
        end,
        muted=function(route)
            if ns.Adapter.soundMuted(route) then return L["The selected channel is muted. Check your sound settings."] end
        end,
        play=function(key,route)
            local id,file = ns.Supplies.SoundId(key)
            if not id then return false end
            local ok=ns.Adapter.playSound(id,file,route)
            if o.note then o.note(("sound preview: channel=%s accepted=%s"):format(route,tostring(ok))) end
            return ok==true
        end,
    }
end

local function appearance(lib,o,parent,key,preview)
    local cfg = o.cfg
    local hud = key=="hud"
    local keys={background="background-opacity",text="text-opacity",scale="scale",locked="locked"}
    local function path(k) return "appearance."..key.."."..keys[k] end
    local function range(k)
        local b=ns.Commands.LIMITS[ns.Presentation.KEYS[path(k)].limits]
        return {min=b[1],max=b[2],step=1,exact=true,disabled=function()
            if not hud and not cfg.autoNotice then return L["Turn on on-screen notices first."] end
        end}
    end
    return assert(lib.NewAppearanceEditor(parent,{
        fields={background=range("background"),text=range("text"),scale=range("scale"),
            icon=false,color=hud and {} or false,locked=hud and {} or false},
        strings={background=L["Background opacity"],text=L["Text and icon opacity"],scale=L["Scale"],
            locked=L["Lock position"],color=L["Background color"]},
        move=false,resetPosition=false,preview=preview,previewTitle=preview and L["Preview"],scope=scopeFor(o),pick=true,
        previewColor=function(rgb,done) if done then o.PreviewColor() else o.PreviewColor(rgb) end end,
        get=function(k)
            if k=="color" then
                local r,g,b=ns.Status.Color(cfg.hudColor)
                return {r or 0,g or 0,b or 0}
            end
            return ns.Presentation.KEYS[path(k)].get(cfg)
        end,
        set=function(k,v)
            if k=="color" then cfg.hudColor=ns.Status.Hex(unpack(v)); o.changed(); return true end
            return ns.Presentation.Set(cfg,path(k),v,o.changed)
        end,
    }))
end

local function surface(lib,o,parent,hud)
    local cfg,key=o.cfg,hud and "hud" or "toast"
    local function visible() return hud or cfg.notificationStyle~="warning" end
    local items,preview={}
    if hud then
        items[#items+1]={description=o.tree.args.appearance.args.hud.args.intro.name}
        items[#items+1]={heading=L["Size and position"]}
        items[#items+1]={description=o.tree.args.appearance.args.hud.args.positionHelp.name}
    else
        items[#items+1]={description=o.tree.args.appearance.args.notices.args.styleHelp.name}
        items[#items+1]={create=function(f)
            return lib.NewChoiceCards(f,{
                {id="toast",title=L["Toast"],description=L["Show a movable notice."]},
                {id="warning",title=L["Warning"],description=L["Show a centered warning."]}},
                function(id) return cfg.notificationStyle==id end,
                function(id) ns.Presentation.Set(cfg,"appearance.notification-style",id,o.changed);o.Refresh() end)
        end}
        local samples={{id="bag",title=L["Bag space"],text=L["Only one free bag slot remains."]},
            {id="repair",title=L["Repair"],text=L["Your equipment needs repair."]},
            {id="ammo",title=L["Ammo"],text=L["Low ammo."]}}
        local sample,stack=samples[1]
        items[#items+1]={kind="choice",compact=true,title=L["Example"],choices=samples,
            get=function() return sample.id end,
            set=function(id)
                for _,entry in ipairs(samples) do if entry.id==id then sample=entry end end
                o.Refresh()
            end}
        items[#items+1]={visible=function() return not visible() end,
            actions={{title=L["Show sample"],run=function() o.Sample(sample.title,sample.text) end}}}
        items[#items+1]={description=o.tree.args.appearance.args.notices.args.warningLook.name,
            visible=function() return not visible() end}
        preview=function(f,width)
            stack=stack or assert(lib.NewToastStack(f,280,1))
            local scale=(cfg.toastScale or 100)/100
            local ink=(cfg.toastTextAlpha or 100)/100
            stack.SetWidth(math.min(width,280*scale))
            assert(stack.Render({ns.Toast.Item(sample.text)},(cfg.toastAlpha or 100)/100,ink,ink,{scale=scale}))
            return stack.height
        end
    end
    items[#items+1]={visible=visible,create=function(f) return appearance(lib,o,f,key,preview) end}
    items[#items+1]={visible=visible,actions={
        {title=L["Move"],run=function() o.Move(key) end,disabled=function()
            if hud and cfg.hudLocked then return L["Unlock the position before moving."] end
        end},
        {title=L["Reset position"],run=function() o.Reset(key) end}}}
    if hud then
        local args=o.tree.args.appearance.args.hud.args
        items[#items+1]={actions={{title=L["Preview"],run=args.preview.func}}}
        items[#items+1]={heading=args.rowsHeading.name}
        items[#items+1]={description=args.rowsHelp.name}
        for _,group in ipairs(ns.Status.GROUPS) do
            local opt=args["row"..group]
            items[#items+1]={kind="choice",compact=true,title=opt.name,get=opt.get,set=function(v) opt.set(nil,v) end,
                disabled=function()
                    if group=="ammo" then return o.AmmoReason() end
                    if opt.disabled then return opt.desc end
                end,
                choices={{id="low",title=opt.values.low},{id="always",title=opt.values.always},{id="never",title=opt.values.never}}}
        end
    end
    return assert(lib.NewForm(parent,items))
end

-- LibThatThat's own Notices tab with this addon's rows around the shared settings.
local function noticeTab(lib,o)
    local cfg,args=o.cfg,o.tree.args.appearance.args.notices.args
    local function warning() return cfg.notificationStyle=="warning" end
    local samples={{id="bag",title=L["Bag space"],text=L["Only one free bag slot remains."]},
        {id="repair",title=L["Repair"],text=L["Your equipment needs repair."]},
        {id="ammo",title=L["Ammo"],text=L["Low ammo."]}}
    local sample=samples[1]
    return assert(o.notices.SettingsTab({id="notifications",strings=L,sample=false,scope=scopeFor(o),
        visible=function() return not warning() end,
        before={
            {description=args.styleHelp.name},
            {create=function(f)
                return lib.NewChoiceCards(f,{
                    {id="toast",title=L["Toast"],description=L["Show a movable notice."]},
                    {id="warning",title=L["Warning"],description=L["Show a centered warning."]}},
                    function(id) return cfg.notificationStyle==id end,
                    function(id) ns.Presentation.Set(cfg,"appearance.notification-style",id,o.changed);o.Refresh() end)
            end},
            {description=args.warningLook.name,visible=warning},
            {kind="choice",compact=true,title=L["Example"],choices=samples,
                get=function() return sample.id end,
                set=function(id)
                    for _,entry in ipairs(samples) do if entry.id==id then sample=entry end end
                    o.Refresh()
                end},
            {actions={{title=L["Show sample"],run=function() o.Sample(sample.title,sample.text) end}}},
        }}))
end

-- Keep one source of settings, validation and localized help. Only LTT draws the pages.
local function registered(lib,o,id,node,path)
    local keys,items={},{}
    for key,opt in pairs(node.args) do
        if opt.name~=" " and not (key=="intro" and #path==1) then keys[#keys+1]=key end
    end
    table.sort(keys,function(a,b) return node.args[a].order<node.args[b].order end)
    for _,key in ipairs(keys) do
        local opt=node.args[key]
        local bind={unpack(path)}
        bind[#bind+1]=key
        local item={bind=bind,reason=opt.desc,compact=opt.type=="select",exact=opt.type=="range"}
        if opt.type=="input" then
            -- A search is a command. Always clear a submitted draft.
            item={kind="text",fieldKey=key,title=opt.name,help=opt.desc,get=opt.get,
                set=function(v) opt.set(nil,v) end}
        elseif opt.type=="range" then
            item.fieldKey=key
        end
        items[#items+1]=item
    end
    if node.args.findSupplies then
        items[#items+1]={actions={{title=L["Find"],run=function()
            local form=o.window.form
            local field=form and form.Field("findSupplies")
            if field and field.Commit() then field.Blur() end
        end}}}
    end
    local page=assert(lib.NewFormPage({id=id,title=node.name,items=items,registry=o.registry,app=o.APP,
        scope=scopeFor(o)}))
    if #path==1 then page.help=node.args.intro.name end
    return page
end

local function cliPage(lib)
    local form
    return function(body,width)
        if not form then
            form=assert(lib.NewForm(body,{
                {heading=L["Commands"]},
                {description=L["Enter commands in chat. Replace text in angle brackets with your own value."]},
                {create=function(parent)
                    return assert(lib.NewCommandList(parent,{
                        {"/cvn",L["Open Settings."]},
                        {"/cvn settings <page>",L["Open a Settings page."]},
                        {"/cvn demo",L["Run a guided tour."]},
                        {"/cvn find <item>",L["Find nearby sellers by item name or link."]},
                        {"/cvn nav <method>",L["Choose auto, tomtom, waypointui or native."]},
                        {"/cvn hud lock",L["Lock the status window. Use /cvn hud unlock to move it."]},
                        {"/cvn status",L["Show current settings."]},
                        {"/cvn get <key>",L["Read a setting."]},
                        {"/cvn set <key> <value>",L["Change a setting."]},
                        {"/cvn debug on",L["Start recording. Use /cvn debug off to stop."]},
                        {"/cvn log",L["Open the debug report."]},
                        {"/cvn log clear",L["Ask to clear recorded events."]},
                    }))
                end},
                {heading=L["Find the right command"]},
                {description=L["Use topic help for more options and examples."]},
                {create=function(parent)
                    return assert(lib.NewCommandList(parent,{
                        {"/cvn help appearance",L["List appearance controls and previews."]},
                        {"/cvn help diagnostics",L["List recording and report commands."]},
                    }))
                end},
            }))
            form.frame:SetPoint("TOPLEFT")
        end
        return form.Refresh(width)
    end
end

function S.Page(lib,o,id,node,path)
    o.widgets=o.widgets or {}
    local page={id=id,title=node.name}
    if id=="about" then
        page.help=L["Check the addon version, library providers and available commands."]
        local about
        page.render=function(body,width)
            if not about then
                about=assert(lib.NewAbout(body,width,ns.LibThatThatPins,{
                    heading=L["Closest Vendor · Version %s"]:format(tostring(o.Version and o.Version() or "?")),
                    purpose=L["Find nearby vendors, trainers and supplies."],
                    gettingStarted=L["Getting started"],
                    guide=L["Choose warnings on Home, set quantities in Restock and choose a waypoint in Navigation."],
                    libraries=L["Libraries"],library=L["Library"],status=L["Status"],
                    libraryHelp=L["Compare the included versions with the ones loaded for this session."],
                    embedded=L["Embedded"],active=L["Active"],missing=L["Missing"],
                    older=L["Older"],newer=L["Newer"],matching=L["Matching"],
                }))
            end
            assert(about.Refresh(width))
            return about.height
        end
        if lib.NewCommandList then
            page=assert(lib.NewTabbedPage({id=id,title=node.name,help=page.help,scope=scopeFor(o),tabs={
                {id="summary",title=L["About"],render=page.render},
                {id="cli",title=L["CLI"],render=cliPage(lib)},
            }}))
        end
    elseif id=="appearance" or id=="restock" then
        local children=id=="appearance" and {"notifications","status-window","sound"} or {"ammo","reagents","supplies"}
        local tabs={}
        for i,child in ipairs(children) do
            local childPath=o.PATHS[child]
            if child=="notifications" and o.notices then tabs[i]=noticeTab(lib,o)
            else tabs[i]=S.Page(lib,o,child,node.args[childPath[2]],childPath) end
        end
        if id=="appearance" and o.themes then
            table.insert(tabs,1,assert(o.themes.SettingsTab({id="theme",strings=L,scope=scopeFor(o)})))
        end
        page=assert(lib.NewTabbedPage({id=id,title=node.name,help=node.args.intro.name,tabs=tabs,scope=scopeFor(o),
            get=function() return o.tabs[id] end,
            set=function(key) o.tabs[id]=key; o.window.Refresh() end}))
    elseif id=="notifications" or id=="status-window" or id=="sound" then
        local widget
        page.render=function(parent,width)
            if not widget then
                if id=="sound" then
                    widget=assert(lib.NewForm(parent,{{description=node.args.soundHelp.name},{create=function(f,reflow)
                        o.widgets.sound=assert(lib.NewSoundPicker(f,audio(o,reflow)))
                        return o.widgets.sound
                    end}},o.Refresh))
                else
                    widget=surface(lib,o,parent,id=="status-window")
                    o.widgets[id]=widget
                end
                widget.frame:SetPoint("TOPLEFT")
            end
            return widget.Refresh(width)
        end
    else
        page=registered(lib,o,id,node,path)
    end
    return page
end

local picker, pickerHost, selection, choices, rows, menu, menuAnchor
function S.Close()
    if picker then picker.Close() end
    if menu then menu.Close() end
end

function S.Menu(title,items)
    if not items[1] then return end
    if items[1].npc then return S.Vendors(title,items) end
    local lib=ns.LTTProvider(17,"NewActionMenu")
    if not lib then return end
    menu=menu or lib.NewActionMenu(UIParent,ns.Notices.Styled({}))
    local entries={}
    for i,item in ipairs(items) do entries[i]={id=tostring(i),title=item.text,icon=item.icon} end
    entries[1].section=title
    -- The menu hangs from its anchor's bottom right, so it opens at the pointer, or mid-screen without one.
    menuAnchor=menuAnchor or CreateFrame("Frame",nil,UIParent)
    menuAnchor:SetSize(1,1)
    menuAnchor:ClearAllPoints()
    local x,y=ns.Adapter.cursor()
    if x then menuAnchor:SetPoint("CENTER",UIParent,"BOTTOMLEFT",x,y) else menuAnchor:SetPoint("CENTER") end
    return menu.Open(menuAnchor,entries,function(id) items[tonumber(id)].func() end)
end

function S.Vendors(title,items)
    local lib=ns.LTTProvider(17,"NewWindow","NewTracker")
    if not lib or not items[1] then return end
    if picker then picker.Close() end
    choices,rows,selection={},{},nil
    for i,item in ipairs(items) do
        local id=tostring(item.npc or item.id or i)
        choices[id]=item
        rows[i]={id=id,title=item.name or item.text,detail=item.detail,separator=true,
            trailing=item.checked and L["Recommended"] or nil}
        if item.checked then selection=id end
    end
    pickerHost=pickerHost or ns.Notices.Styled({
        width=410,minHeight=150,compactActions=true,
        closed=function()
            picker.list.Reset()
            choices,rows,selection=nil,{},nil
        end,
        actions={{title=L["Set waypoint"],primary=true,disabled=function()
            if not selection then return L["Select a vendor first."] end
        end,run=function()
            local entry=selection and choices[selection]
            if entry then picker.Close();entry.func() end
        end},{title=L["Cancel"],run=function() picker.Close() end}},
        render=function(body,w,win)
            if not win.list then
                win.list=assert(lib.NewTracker(body,{rowHeight=42,search=false,fit=true,
                    items=function() return rows end, selected=function() return selection end,
                    select=function(id) selection=id; win.Refresh() end}))
                win.list.frame:SetPoint("TOPLEFT")
            end
            local ok,h=win.list.Refresh(w,320)
            assert(ok,h)
            return h
        end,
    })
    pickerHost.title=title
    picker=picker or assert(lib.NewWindow(pickerHost))
    picker.Open()
    picker.frame:SetHeight(picker.frame:GetHeight()-picker.scroll:GetHeight()+picker.list.frame:GetHeight()+8)
    picker.Refresh()
    return picker
end
