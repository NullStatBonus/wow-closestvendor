-- One owner per opening. An external close revokes the ticket without declining a route.
local _,ns=...
local L=ns.L
local D,views={},{}
ns.Decisions=D
local pending

function D.Current()
    return pending and pending.view
end

function D.Shown(key)
    return pending~=nil and pending.key==key
end

function D.Close(key)
    if not D.Shown(key) then return end
    local old=pending
    pending=nil
    pcall(old.view.Close)
    if old.data.cancel then old.data.cancel() end
end

local function answer(ticket,action)
    if pending~=ticket then return end
    local data=ticket.data
    if action and data.check then
        local ok,valid=pcall(data.check)
        if not ok or not valid or ticket.expired then
            ticket.expired=true
            ticket.view.Refresh()
            return
        end
    end
    pending=nil
    ticket.view.Close()
    local fn
    if action then fn=data[action] else fn=data.cancel or data.decline end
    if fn then fn() end
end

local function review(lib,kind,mapFirst)
    local merchant=kind=="purchase"
    local status,cues=nil,{}
    local function finish(action)
        return function() if pending then answer(pending,action) end end
    end
    local actions={{title=L["Cancel"],run=finish()}}
    if merchant then
        actions[2]={title=L["Buy"],primary=true,run=finish("accept"),
            disabled=function() return not pending or pending.expired end}
    else
        actions[2]={title=mapFirst and L["This map"] or L["Closest"],primary=true,run=finish("accept")}
        actions[3]={title=mapFirst and L["Closest"] or L["This map"],run=finish("alt")}
    end
    return assert(lib.NewWindow({decision=true,width=490,height=320,actions=actions,
        title=merchant and L["Review purchase"] or L["Choose a destination"],
        closed=function(view)
            if pending and pending.view==view then answer(pending) end
        end,
        render=function(body,width)
            local request=pending
            local data=request.data
            if not status then
                status=assert(lib.NewStatus(body))
                status.frame:SetPoint("TOPLEFT")
            end
            local y=status.Render(width,request.expired and "warning" or "info",
                data.vendor or L["Replace the current waypoint?"],
                request.expired and L["This offer expired. Close the merchant window and check the new offer."] or request.text)
            for i,line in ipairs(data.lines or {}) do
                local offer=line.offer
                local cue=cues[i] or assert(lib.NewItemCue(body,{}))
                cues[i]=cue
                cue.frame:ClearAllPoints()
                cue.frame:SetPoint("TOPLEFT",0,-y-6)
                cue.frame:Show()
                y=y+6+assert(cue.Bind({id=tostring(offer.id),title=offer.name,
                    icon=ns.Adapter.itemIcon(offer.id) or 134400,
                    badge=L["%d × %d for %s"]:format(line.purchases,offer.batch,ns.Ammo.Coins(line.cost))},width))
            end
            for i=#(data.lines or {})+1,#cues do cues[i].frame:Hide() end
            return y
        end}))
end

local function show(ticket)
    local data,key=ticket.data,ticket.key
    local kind=data.lines and "purchase" or data.alt and "route" or "single"
    local lib,minor=ns.LTTProvider(17,"NewConfirmation","NewStatus","NewWindow","NewItemCue")
    if not lib then return nil,minor end
    local cache=views[key]
    if not cache or cache.minor~=minor then
        local view=kind=="single" and assert(lib.NewConfirmation(UIParent)) or review(lib,kind,data.mapFirst)
        cache={minor=minor,view=view}
        views[key]=cache
    end
    local view=cache.view
    ticket.view=view
    if kind~="single" then return view.Open() end
    return view.Open({title=data.title or L["Closest Vendor"],summary=ticket.text,
        label=data.label or L["Waypoint"],reason=data.reason or L["The current waypoint will be replaced."],
        confirmTitle=data.caption or L["Navigate"],cancelTitle=L["Cancel"],
        confirm=function() answer(ticket,"accept") end,cancel=function() answer(ticket) end})
end

function D.Open(key,text,data)
    if pending then return nil,"busy" end
    local ticket={key=key,text=text,data=data}
    if data.check then
        local ok,valid=pcall(data.check)
        if not ok or not valid then return nil,"expired" end
    end
    pending=ticket
    local ok,shown,why=pcall(show,ticket)
    if not ok or not shown then
        if pending==ticket then
            pending=nil
            if ticket.view then pcall(ticket.view.Close) end
        end
        return nil,ok and why or "failed"
    end
    return true
end
