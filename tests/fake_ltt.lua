-- Host-side observations for test_core. tests/ct exercises the packaged controllers.
return function(ns,g,env)
    local function frame(kind,parent) return env.CreateFrame(kind,nil,parent) end
    local lib={}
    env.UIParent.GetWidth=function() return 1280 end
    env.UIParent.GetHeight=function() return 900 end
    function lib.NewStatus(parent)
        local text=parent:CreateFontString()
        return {frame=frame("Frame",parent), Render=function(_,_,_,value) text:SetText(value);return 24 end}
    end
    function lib.NewPanel(parent)
        return frame("Frame",parent),{fill=parent:CreateTexture()}
    end
    function lib.ApplySurface() end
    function lib.NewControl(parent,spec)
        local f=frame("Button",parent)
        f:SetScript("OnClick",spec.run)
        return {frame=f,SetOpacity=function(_,ink) f:SetAlpha(ink) end}
    end
    function lib.NewForm(parent,items)
        local f=frame("Frame",parent)
        if items[1].heading then return {frame=f,Refresh=function() return 24 end} end
        for _,spec in ipairs(items[1].actions) do
            local b=frame("Button",f)
            b:SetText(spec.title)
            b:SetScript("OnClick",spec.run)
        end
        return {frame=f,Refresh=function() end}
    end
    function lib.NewToastStack(parent)
        local text=parent:CreateFontString()
        return {height=48,Render=function(items) text:SetText(items[1].subtitle) end}
    end
    function lib.NewTracker(parent,spec)
        local rows={}
        local function refresh()
            for _,b in ipairs(rows) do b:Hide() end
            local items=spec.items()
            for i,item in ipairs(items) do
                local b=rows[i]
                if not b then
                    b=frame("Button",parent)
                    b.text=b:CreateFontString()
                    b.more=frame("Button",b)
                    rows[i]=b
                end
                b.row=item
                b.text:SetText(item.title)
                b:Show()
                if item.secondary then b.more:Show() else b.more:Hide() end
                b:SetScript("OnClick",function() spec.select(item.id) end)
                b.more:SetScript("OnClick",function() spec.secondary(item.id) end)
            end
            return true,20*#items
        end
        local function anchor(id)
            for _,b in ipairs(rows) do if b.row.id==id then return b.more end end
        end
        return {frame=frame("Frame",parent),Refresh=refresh,Anchor=anchor}
    end
    function lib.NewCopyWindow(_,opts)
        assert(opts.native)
        local f=env.CreateFrame("Frame","ClosestVendorReport")
        f.box=frame("EditBox",f)
        table.insert(env.UISpecialFrames,f.name)
        return {Show=function(_,_,text)
            f.box:SetText(text)
            f.box:SetFocus()
            f.box:HighlightText()
            f:Show()
            return true
        end}
    end
    local old=ns.LTTProvider
    ns.LTTProvider=function(minor,method)
        if lib[method] then return lib,17 end
        if method=="NewWindow" and g.menu then return lib,17 end
        if old then return old(minor,method) end
    end
    ns.Decisions={
        Current=function() return g.popup end,
        Shown=function(which) return g.popup and g.popup.which==which or false end,
        Close=function(which) pcall(env.CloseQuestion,which) end,
        Open=function(which,text,data)
            if not pcall(env.ShowQuestion,which,text,data) then return nil,"failed" end
            return ns.Decisions.Shown(which)
        end,
    }
    ns.Shared=ns.Shared or {Close=function() end}
    function ns.Shared.Menu(title,items)
        if not g.menu then return false end
        return g.menu(title,items)
    end
end
