-- LibThatThat owns widgets. The host owns choices, saved values and game effects.
local _, ns = ...
local L, S = ns.L, {}
ns.Shared = S

local function audio(o)
    local cfg = o.cfg
    local args = o.tree.args.appearance.args.sound.args
    local routes = {}
    for _, key in ipairs(args.soundChannel.sorting) do
        routes[#routes+1] = {id=key, title=args.soundChannel.values[key]}
    end
    local enabled = true
    local function sounds()
        local list = {}
        for _, pair in ipairs(ns.Supplies.SoundList(cfg.remindSound)) do
            local key = pair[1]
            local missing = key:sub(1,4) == "lsm:" and not ns.Supplies.SoundId(key)
            list[#list+1] = {id=key, title=pair[2], silent=key=="none",
                disabledReason=missing and L["Sound unavailable. Load the sound pack or choose another sound."] or nil}
        end
        return list
    end
    return {
        sounds=sounds, channels=routes, scope=function() return cfg end,
        strings={sound=L["Sound cue"],channel=L["Sound channel"],play=L["Play"],silent=L["Silent"],
            sample=L["Example"],enabled=L["Play a sound"],preview=L["Show sample"],
            muted=L["Enable sound to choose a cue."],failed=L["Playback failed."]},
        get=function(key)
            if key=="enabled" then return enabled end
            if key=="channel" then return args.soundChannel.get() end
            return args.remindSound.get()
        end,
        set=function(key,v)
            if key=="enabled" then enabled=v
            elseif key=="channel" then args.soundChannel.set(nil,v)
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
        samples={{id="bag",title=L["Bag space"],text=L["Only one free bag slot remains."]},
            {id="repair",title=L["Repair"],text=L["Your equipment needs repair."]},
            {id="ammo",title=L["Ammo"],text=L["Low ammo."]}},
        preview=function(item) o.Sample(item.text) end,
        appearance=function()
            local ink=(cfg.toastTextAlpha or 100)/100
            return {background=(cfg.toastAlpha or 100)/100,text=ink,icon=ink,scale=(cfg.toastScale or 100)/100}
        end,
    }
end

local function appearance(lib,o,parent,key)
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
        move=false,resetPosition=false,scope=function() return cfg end,pick=true,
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
    local items={}
    if not hud then
        items[#items+1]={create=function(f)
            return lib.NewChoiceCards(f,{
                {id="toast",title=L["Toast"],description=L["Show a movable notice."]},
                {id="warning",title=L["Warning"],description=L["Show a centered warning."]}},
                function(id) return cfg.notificationStyle==id end,
                function(id) ns.Presentation.Set(cfg,"appearance.notification-style",id,o.changed);o.Refresh() end)
        end}
        items[#items+1]={create=function(f)
            local preview=assert(lib.NewNotificationPreview(f,audio(o)))
            o.widgets.notifications=preview
            return preview
        end}
    end
    items[#items+1]={visible=visible,create=function(f) return appearance(lib,o,f,key) end}
    items[#items+1]={visible=visible,actions={
        {title=L["Move"],run=function() o.Move(key) end,disabled=function()
            if hud and cfg.hudLocked then return L["Unlock the position before moving."] end
        end},
        {title=L["Reset position"],run=function() o.Reset(key) end}}}
    if hud then
        local args=o.tree.args.appearance.args.hud.args
        items[#items+1]={actions={{title=L["Preview"],run=args.preview.func}}}
        for _,group in ipairs(ns.Status.GROUPS) do
            local opt=args["row"..group]
            items[#items+1]={kind="choice",title=opt.name,get=opt.get,set=function(v) opt.set(nil,v) end,
                disabled=function() if opt.disabled then return opt.desc end end,
                choices={{id="low",title=opt.values.low},{id="always",title=opt.values.always},{id="never",title=opt.values.never}}}
        end
    end
    return assert(lib.NewForm(parent,items))
end

-- Keep one source of settings, validation and localized help. Only LTT draws the pages.
local function registered(lib,o,id,node,path)
    local keys,items={},{}
    for key,opt in pairs(node.args) do
        if opt.name~=" " then keys[#keys+1]=key end
    end
    table.sort(keys,function(a,b) return node.args[a].order<node.args[b].order end)
    for _,key in ipairs(keys) do
        local opt=node.args[key]
        local bind={unpack(path)}
        bind[#bind+1]=key
        local item={bind=bind,reason=opt.desc,exact=opt.type=="range"}
        if opt.type=="group" then
            local target=key
            item={actions={{title=opt.name,run=function() o.window.Select(target) end}}}
        elseif opt.type=="input" then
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
    return assert(lib.NewFormPage({id=id,title=node.name,items=items,registry=o.registry,app=o.APP,
        scope=function() return o.profiles and o.profiles.scope() or o.cfg end}))
end

function S.Page(lib,o,id,node,path)
    o.widgets=o.widgets or {}
    local page={id=id,title=node.name}
    if id=="about" then
        page.render=assert(lib.NewFeaturePage({{id="home",
            title=L["Closest Vendor · Version %s"]:format(tostring(o.Version and o.Version() or "?")),
            description=L["Finds nearby vendors, trainers and supplies when you need them."]}},
            ns.LibThatThatPins,{libraries=L["Libraries"],embedded=L["Embedded"],active=L["Active"],
            missing=L["Missing"],older=L["Older"],newer=L["Newer"],matching=L["Matching"]}))
    elseif id=="appearance" then
        local items={}
        for _,target in ipairs({"notifications","status-window","sound"}) do
            local child=node.args[o.PATHS[target][2]]
            items[#items+1]={actions={{title=child.name,run=function() o.window.Select(target) end}}}
        end
        page.render=function(parent,width)
            local widget=o.widgets[id]
            if not widget then
                widget=assert(lib.NewForm(parent,items))
                widget.frame:SetPoint("TOPLEFT")
                o.widgets[id]=widget
            end
            return widget.Refresh(width)
        end
    elseif id=="notifications" or id=="status-window" or id=="sound" then
        local widget
        page.render=function(parent,width)
            if not widget then
                if id=="sound" then widget=assert(lib.NewSoundPicker(parent,audio(o)))
                else widget=surface(lib,o,parent,id=="status-window") end
                widget.frame:SetPoint("TOPLEFT")
                if id~="notifications" then o.widgets[id]=widget end
            end
            return widget.Refresh(width)
        end
    else
        page=registered(lib,o,id,node,path)
    end
    page.sub=#path>1
    return page
end

local picker, selection, choices, rows, heading, menu
function S.Close()
    if picker then picker.Close() end
    if menu then menu.Close() end
end

function S.Menu(title,items)
    if not items[1] then return end
    if items[1].npc then return S.Vendors(title,items) end
    local lib=ns.LTTProvider(17,"NewActionMenu")
    if not lib then return end
    menu=menu or lib.NewActionMenu(UIParent)
    local entries={}
    for i,item in ipairs(items) do entries[i]={id=tostring(i),title=item.text,icon=item.icon} end
    return menu.Open(UIParent,entries,function(id) items[tonumber(id)].func() end)
end

function S.Vendors(title,items)
    local lib=ns.LTTProvider(17,"NewWindow","NewTracker","NewStatus")
    if not lib then return end
    if picker then picker.Close() end
    choices,rows,heading,selection={},{},title,nil
    for i,item in ipairs(items) do
        local id=tostring(item.npc or item.id or i)
        choices[id]=item
        rows[i]={id=id,title=item.text,detail=item.checked and L["Recommended"] or nil}
    end
    local function choose(id)
        selection=id
        picker.Refresh()
    end
    local function clear()
        picker.list.Reset()
        choices,rows,selection=nil,{},nil
    end
    picker=picker or assert(lib.NewWindow({
        width=620,height=460,title=L["Other vendors"],status=function() return heading end,
        closed=clear,
        actions={{title=L["Set waypoint"],primary=true,disabled=function()
            if not selection then return L["Select a vendor first."] end
        end,run=function()
            local entry=selection and choices[selection]
            if entry then picker.Close();entry.func() end
        end},{title=L["Cancel"],run=function() picker.Close() end}},
        render=function(body,w,win)
            if not win.list then
                win.list=assert(lib.NewTracker(body,{rowHeight=36,items=function() return rows end,
                    selected=function() return selection end, select=choose,
                    onQuery=function(_,visible) choose(visible) end}))
                win.list.frame:SetPoint("TOPLEFT")
                win.info=assert(lib.NewStatus(body))
                win.info.frame:SetPoint("TOPLEFT",win.list.frame,"BOTTOMLEFT",0,-6)
            end
            local h=math.max(120,math.min(320,32+#rows*46))
            assert(win.list.Refresh(w,h))
            return h+6+win.info.Render(w,"info",L["Destination"],selection and choices[selection].text or L["Select a vendor to compare destinations."])
        end,
    }))
    picker.Open()
    return picker
end
