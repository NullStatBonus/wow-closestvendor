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
local kinds={toggle="check",range="range",select="choice",input="text"}
local function settingsForm(lib,parent,node,window)
    local items,keys,index,names={},{},{},{}
    local form,help
    for key,opt in pairs(node.args) do
        if opt.name~=" " then keys[#keys+1]=key end
    end
    table.sort(keys,function(a,b) return node.args[a].order<node.args[b].order end)
    for _,key in ipairs(keys) do
        local opt=node.args[key]
        local title=type(opt.name)=="function" and opt.name() or opt.name
        if type(opt.name)=="function" then names[key]=title end
        local item
        if opt.type=="description" then
            if opt.fontSize=="small" then
                help=title
            else
                item={create=function(f)
                    local status=assert(lib.NewStatus(f))
                    status.Refresh=function(w) return status.Render(w,"info",node.name,title) end
                    return status
                end}
            end
        elseif opt.type=="header" then
            item={heading=title}
        elseif opt.type=="execute" or opt.type=="group" then
            local target=key
            item={actions={{title=title,run=opt.func or function() window.Select(target) end}}}
        else
            item={kind=assert(kinds[opt.type]),title=title,get=opt.get,
                set=function(v) opt.set(nil,v) end,help=help,
                min=opt.min,max=opt.max,step=opt.step,exact=opt.type=="range"}
            help=nil
            if opt.disabled then
                item.disabled=function()
                    if opt.disabled() then return opt.desc end
                end
            end
            if opt.type=="select" then
                item.choices={}
                for id,name in pairs(opt.values) do
                    item.choices[#item.choices+1]={id=id,title=name}
                end
                table.sort(item.choices,function(a,b) return a.title<b.title end)
            end
        end
        if item then
            items[#items+1]=item
            index[key]=#items
        end
    end
    if index.findSupplies then
        items[#items+1]={actions={{title=L["Find"],run=function()
            form.rows[index.findSupplies].Commit()
        end}}}
    end
    form=assert(lib.NewForm(parent,items))
    form.index,form.names=index,names
    return form
end

function S.Page(lib,o,id,node)
    o.widgets=o.widgets or {}
    local widget, version
    return function(parent,width,window)
        -- Item names can become available after the reagent page first opens.
        if widget and id=="reagents" then
            for key,title in pairs(widget.names) do
                if node.args[key].name()~=title then
                    widget.frame:Hide()
                    widget=nil
                    break
                end
            end
        end
        if not widget then
            if id=="sound" then widget=assert(lib.NewSoundPicker(parent,audio(o)))
            elseif id=="about" then
                version=ns.Presentation.Font(parent,"GameFontNormalLarge")
                version:SetPoint("TOPLEFT")
                local libraries=CreateFrame("Frame",nil,parent)
                widget=assert(lib.NewAbout(libraries,width,ns.LibThatThatPins,{
                    title=L["Closest Vendor"],version=o.Version(),libraries=L["Libraries"],embedded=L["Embedded"],
                    active=L["Active"],missing=L["Missing"],older=L["Older"],newer=L["Newer"],matching=L["Matching"]}))
                widget.container=libraries
                widget.toggle:HookScript("OnClick",function() window.Refresh() end)
            elseif id=="appearance" then
                local items={}
                for _,target in ipairs({"notifications","status-window","sound"}) do
                    local node=o.tree.args.appearance.args[o.PATHS[target][2]]
                    items[#items+1]={actions={{title=node.name,run=function() window.Select(target) end}}}
                end
                widget=assert(lib.NewForm(parent,items))
            elseif id=="notifications" or id=="status-window" then
                widget=surface(lib,o,parent,id=="status-window")
            else widget=settingsForm(lib,parent,node,window) end
            if widget.frame then widget.frame:SetPoint("TOPLEFT") end
            if id~="notifications" then o.widgets[id]=widget end
        end
        if id=="about" then
            version:SetWidth(width)
            version:SetText(L["Closest Vendor · Version %s"]:format(tostring(o.Version() or "?")))
            local offset=version:GetStringHeight()+10
            widget.container:SetPoint("TOPLEFT",0,-offset)
            for _,v in ipairs({widget.title,widget.toggle,widget.detail}) do v:SetWidth(width) end
            widget.Refresh()
            widget.container:SetSize(width,widget.height)
            return offset+widget.height
        end
        local h=widget.Refresh(width)
        return assert(h)
    end
end

local picker, selection, choices, rows, heading, revision, menu
function S.Close()
    if picker then picker.Close() end
    if menu then menu.Close() end
end

function S.Menu(title,items)
    if not items[1] then return end
    if items[1].npc then return S.Vendors(title,items) end
    local lib=ns.LTTProvider(14,"NewActionMenu")
    if not lib then return end
    menu=menu or lib.NewActionMenu(UIParent)
    local entries={}
    for i,item in ipairs(items) do entries[i]={id=tostring(i),title=item.text,icon=item.icon} end
    return menu.Open(UIParent,entries,function(id) items[tonumber(id)].func() end)
end

function S.Vendors(title,items)
    local lib,minor=ns.LTTProvider(14,"NewWindow","NewTracker","NewStatus")
    if not lib then return end
    if picker then picker.Close() end
    choices,rows,heading,selection={},{},title,nil
    for i,item in ipairs(items) do
        local id=tostring(item.npc or item.id or i)
        choices[id]=item
        rows[i]={id=id,title=item.text,detail=item.checked and L["Recommended"] or nil}
    end
    if picker and minor==revision then
        picker.list.selected=nil
        picker.list.query=""
        picker.list.search:SetText("")
        picker.list.scroll:SetVerticalScroll(0)
        picker.Open()
        return picker
    end
    revision=minor
    local view
    view=assert(lib.NewWindow({
        width=620,height=460,title=L["Other vendors"],status=function() return heading end,
        closed=function() choices,rows,selection=nil,{},nil end,
        actions={{title=L["Set waypoint"],primary=true,disabled=function()
            if not selection then return L["Select a vendor first."] end
        end,run=function()
            if not selection then return end
            local entry=choices[selection]
            view.Close()
            entry.func()
        end},{title=L["Cancel"],run=function() view.Close() end}},
        render=function(body,w,win)
            if not win.list then
                win.list=assert(lib.NewTracker(body,{rowHeight=36,items=function() return rows end,
                    select=function(id) selection=id;win.Refresh() end}))
                -- Leave typing to the search box if an older provider binds keys at creation.
                if win.list.frame:GetScript("OnKeyDown") then win.list.frame:EnableKeyboard(false) end
                win.list.frame:SetPoint("TOPLEFT")
                win.list.search:HookScript("OnTextChanged",function()
                    if not win.list.current then selection=nil;win.list.selected=nil end
                    if win.frame:IsShown() then win.Refresh() end
                end)
                win.info=assert(lib.NewStatus(body))
                win.info.frame:SetPoint("TOPLEFT",win.list.frame,"BOTTOMLEFT",0,-6)
            end
            local h=math.max(120,math.min(320,32+#rows*46))
            assert(win.list.Refresh(w,h))
            return h+6+win.info.Render(w,"info",L["Destination"],selection and choices[selection].text or L["Select a vendor to compare destinations."])
        end,
    }))
    picker=view
    view.Open()
    return view
end
