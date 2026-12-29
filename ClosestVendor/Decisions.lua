-- One owner per opening. An external close, or hiding the interface, revokes the ticket without declining it.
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
    if action then fn=data[action]
    elseif ns.Adapter.uiHidden() then fn=data.cancel or data.withdraw
    else fn=data.cancel or data.decline end
    if fn then fn() end
end

local function review(lib,kind)
    local merchant=kind=="purchase"
    local status,cues=nil,{}
    local function finish(action)
        return function() if pending then answer(pending,action) end end
    end
    local actions={{title=L["Cancel"],run=finish()}}
    if merchant then
        actions[2]={title=L["Buy"],primary=true,run=finish("accept"),
            disabled=function() return not pending or pending.expired end}
    end
    local cards={}
    return assert(lib.NewWindow(ns.Notices.Styled({decision=true,width=490,height=merchant and 320 or 270,actions=actions,
        title=merchant and L["Review purchase"] or L["Choose a destination"],
        closed=function(view)
            if pending and pending.view==view then answer(pending) end
        end,
        render=function(body,width,view,available)
            local request=pending
            local data=request.data
            if not status then
                status=assert(lib.NewStatus(body))
                status.frame:SetPoint("TOPLEFT")
            end
            local y=status.Render(width,request.expired and "warning" or "info",
                data.vendor or L["Replace the current waypoint?"],
                request.expired and L["This offer expired. Close the merchant window and check the new offer."] or request.text)
            if not merchant then
                cards[1],cards[2]=unpack(data.destinations)
                if not view.destinations then
                    view.destinations=assert(lib.NewChoiceCards(body,cards,
                        function(id) return id=="accept",not pending or pending.expired end,
                        function(id) if pending and pending.view==view then answer(pending,id) end end,
                        false,{action=true}))
                end
                view.destinations.frame:SetPoint("TOPLEFT",0,-y-12)
                local height=y+12+view.destinations.Refresh(width)
                -- At narrow widths both cards stack. Keep the second destination in view.
                if height>available and view.frame:GetHeight()<380 then
                    view.frame:SetHeight(math.min(380,view.frame:GetHeight()+height-available+8))
                    if view.scroll:GetHeight()==available then view.Refresh() end
                end
                return height
            end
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
        end})))
end

local function show(ticket)
    local data,key=ticket.data,ticket.key
    local kind=data.lines and "purchase" or data.alt and "route" or "single"
    local lib,minor=ns.LTTProvider(17,"NewConfirmation","NewStatus","NewWindow","NewItemCue")
    if not lib then return nil,minor end
    if kind=="route" and (not lib.NewChoiceCards or type(data.destinations)~="table" or #data.destinations~=2) then
        return nil,"destinations"
    end
    local cache=views[key]
    if not cache or cache.minor~=minor then
        local view=kind=="single" and assert(lib.NewConfirmation(UIParent,ns.Notices.Styled({}))) or review(lib,kind)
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
