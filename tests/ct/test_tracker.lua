local ct=...
local function exercise(ctx)
    local n=ctx.ns
    if n.Decisions.Current() then n.Decisions.Current().Close() end
    local cfg,pos=ClosestVendorCharDB.cfg,ClosestVendorCharDB.hud or {}
    local result={}
    local t=n.Tracker.New({cfg=cfg,pos=pos,shiftDown=IsShiftKeyDown,
        choiceTitle=function() return "Other vendors" end,
        go=function(row) result.destination=row.key end,choose=function(row,anchor)
            result.alt=row.key
            result.anchor=anchor
            result.picker=n.Shared.Vendors("Other vendors",{
                {npc=302,text="Merchant",func=function()result.destination=302 end},
                {npc=301,text="Other seller",func=function()result.destination=301 end}})
        end,openSettings=function()assert(n.Options.Open(n.Options.APP,"appearance"))end})
    local rows={{key="bags",text="Bags",routable=true},{key="ammo",text="Ammunition",routable=true}}
    t.Show(rows)
    return t,cfg,pos,result,rows
end
ct.test("fitted rows leave wheel to game, overflow scrolls and returns to fit",function(ctx)
    local t,_,_,_,rows=exercise(ctx)
    local scroll=t.list.scroll
    ctx.ok(not scroll:IsMouseWheelEnabled(),"fit must release the wheel")
    local many={}
    for i=1,96 do many[i]={key="key"..i,text="Some longer title "..i} end
    t.Show(many)
    ctx.ok(scroll:IsMouseWheelEnabled())
    -- The game updates a scroll range in the frame after its content.
    ctx.advance(.1)
    ctx.ok(scroll:GetVerticalScrollRange()>0)
    ctx.eq(scroll:GetVerticalScroll(),0,"the list starts at the top")
    for _=1,10 do ctx.scroll(scroll,-1) end
    ctx.ok(scroll:GetVerticalScroll()>scroll:GetHeight()/4,"the wheel moves the list: "..scroll:GetVerticalScroll())
    t.Show(rows)
    ctx.advance(.1)
    ctx.eq(scroll:GetVerticalScroll(),0,"a list that fits is back at the top")
    local first=t.list.Anchor("bags")
    ctx.ok(first:IsVisible(),"first row shown")
    ctx.ok(first:GetTop()<=scroll:GetTop()+1 and first:GetBottom()>=scroll:GetBottom()-1,"first row in view")
    ctx.ok(not scroll:IsMouseWheelEnabled())
    ctx.ok(not scroll.ScrollBar:IsShown())
end)
-- covers: Status window
ct.test("HUD recycles warning text and Shift-drag never sets a waypoint",function(ctx)
    local t,cfg,pos,result,rows=exercise(ctx)
    cfg.hudLocked=false
    local row=t.list.Anchor("bags")
    rows[1].low=true
    t.Show(rows)
    ctx.eq(row.title:GetText(),"|cffff4040! Low: Bags|r","warning has color and text")
    rows[1].low=false
    t.Show(rows)
    ctx.eq(row.title:GetText(),"Bags","recycled row clears warning")
    local function drag(shift,x)
        ctx.modifier("shift",shift)
        row:GetScript("OnMouseDown")(row,"LeftButton")
        row:GetScript("OnDragStart")(row,"LeftButton")
        t.frame:ClearAllPoints()
        t.frame:SetPoint("CENTER",UIParent,"CENTER",x,8)
        ctx.modifier("shift",false)
        row:GetScript("OnDragStop")(row,"LeftButton")
    end
    drag(true,17)
    ctx.eq(pos.x,17)
    row:Click()
    ctx.eq(result.destination,nil,"release after Shift-drag is inert")
    row:GetScript("OnMouseDown")(row,"LeftButton")
    ctx.click(row)
    ctx.eq(result.destination,"bags","fresh click routes")
    drag(false,24)
    ctx.eq(pos.x,17)
    cfg.hudLocked=true
    drag(true,28)
    ctx.eq(pos.x,17)
    cfg.hudLocked=false
    ctx.combat(true)
    drag(true,30)
    ctx.eq(pos.x,17)
    ctx.combat(false)
end)

-- covers: Cog button
ct.test("new gear and title retain drag, lock, Done, Cancel, combat at all three review scales",function(ctx)
    local t,cfg,pos=exercise(ctx)
    local function labels()
        local text={}
        local function read(frame)
            for _,r in ipairs({frame:GetRegions()}) do
                if r:GetObjectType()=="FontString" and r:IsVisible() then text[#text+1]=r:GetText() end
                if r:GetObjectType()=="Texture" then ctx.ok(not r:IsVisible(),"no HUD section rule") end
            end
        end
        for _,child in ipairs({t.title:GetChildren()}) do read(child) end
        read(t.title)
        return text
    end
    cfg.hudAlpha,cfg.hudTextAlpha,cfg.hudIconAlpha=80,65,40
    for _,scale in ipairs({25,100,250}) do
        cfg.hudScale=scale
        cfg.hudLocked=true
        t.Apply()
        local f=t.frame
        local gear=t.gear.frame
        ctx.same(labels(),{"Closest Vendor"},"live title")
        ctx.eq(t.list.frame:GetWidth(),196,"stable row width")
        ctx.ok(t.title:GetWidth()+gear:GetWidth()+4<=196,"title clears cog")
        t.Demo({{text="Example"}})
        ctx.same(labels(),{"Closest Vendor","Preview"},"preview indicator")
        t.Demo(nil)
        ctx.same(labels(),{"Closest Vendor"},"no stale preview")
        for _,r in ipairs({gear:GetRegions()}) do ctx.ok(not r:IsShown() or r:GetAlpha()==0,"cog has no box") end
        ctx.eq(gear.glyph.name,"settings","the shared gear")
        ctx.ok(gear.glyph.frame:IsVisible() and math.abs(gear:GetEffectiveAlpha()-.4)<.005,"cog follows icon opacity")
        ctx.eq(gear:GetScale(),1,"the same size as in every addon")
        ctx.eq(gear:GetWidth(),24);ctx.eq(gear:GetHeight(),24)
        ctx.ok(math.abs(f:GetRight()-gear:GetRight()-4)<.5 and math.abs(f:GetTop()-gear:GetTop()-4)<.5,"4 from the corner")
        ctx.ok(math.abs(t.list.frame:GetAlpha()-.65)<.005,"rows follow text opacity")
        ctx.hover(gear)
        ctx.ok(GameTooltip:IsOwned(gear),"settings tooltip")
        ctx.eq(ctx.tooltipLines()[1].left,"Settings")
        gear:GetScript("OnLeave")(gear)
        ctx.click(gear)
        ctx.eq(ctx.ns.Options.window.id,"appearance")
        ctx.ns.Options.window.Close()
        local function drag(handle,shift,x)
            ctx.modifier("shift",shift)
            handle:GetScript("OnDragStart")(handle,"LeftButton")
            f:ClearAllPoints()
            f:SetPoint("CENTER",UIParent,"CENTER",x,8)
            handle:GetScript("OnDragStop")(handle,"LeftButton")
            ctx.modifier("shift",false)
        end
        local original=pos.x
        drag(t.title,true,1)
        ctx.eq(pos.x,original)
        ctx.ok(not t.Move.Begin())
        cfg.hudLocked=false
        t.Apply()
        drag(t.title,false,24)
        ctx.eq(pos.x,24)
        drag(f,false,36)
        ctx.eq(pos.x,24)
        drag(f,true,37)
        ctx.eq(pos.x,37)
        assert(t.Move.Begin())
        drag(t.title,false,41)
        ctx.eq(pos.x,37)
        t.Move.Cancel()
        ctx.eq(pos.x,37)
        ctx.eq(select(4,f:GetPoint(1)),37)
        assert(t.Move.Begin())
        drag(t.title,false,47)
        t.Move.Done()
        ctx.eq(pos.x,47)
        assert(t.Move.Begin())
        drag(t.title,false,50)
        ctx.combat(true)
        ctx.ok(not t.Move.active)
        ctx.eq(pos.x,47)
        ctx.combat(false)
    end
end)
ct.test("linked secondary anchor, compact choice, reopen, chat and inert preview",function(ctx)
    local t,cfg,_,result,rows=exercise(ctx)
    cfg.hudLocked=false
    ctx.click(assert(t.list.Anchor("ammo","secondary")))
    local picker=result.picker
    ctx.eq(result.alt,"ammo")
    ctx.eq(result.anchor,t.list.Anchor("ammo","secondary"))
    ctx.click(assert(picker.list.Anchor("302")))
    ctx.eq(picker.list.search,nil,"no search or automatic focus")
    ctx.ok(picker.buttons[1]:IsEnabled())
    picker.Close()
    ctx.ok(not picker.list.frame:IsKeyboardEnabled())
    local edit=CreateFrame("EditBox",nil,UIParent)
    ctx.type(edit,"message")
    ctx.eq(edit:GetText(),"message")
    edit:ClearFocus()
    t.Show({rows[2],rows[1]})
    ctx.click(assert(t.list.Anchor("bags","secondary")))
    ctx.eq(result.alt,"bags")
    ctx.eq(result.picker,picker)
    ctx.eq(picker.list.current,nil)
    ctx.click(assert(picker.list.Anchor("301")))
    ctx.ok(not result.destination)
    ctx.click(picker.buttons[1])
    ctx.eq(result.destination,301)
    t.Demo(rows)
    ctx.click(assert(t.list.Anchor("bags")))
    ctx.eq(result.destination,301)
    t.Demo(nil)
    ctx.click(assert(t.list.Anchor("bags")))
    ctx.eq(result.destination,"bags")
end)
ct.test("real preview command leaves the live path idle",function(ctx)
    local _,minor=LibStub:GetLibrary("LibThatThat-1.0")
    ctx.ok(minor>=20,"the bundled provider, or a newer one from another addon")
    ctx.slash("/cvn preview hud")
    ctx.slash("/cvn preview hud")
    ctx.ok(not GetCurrentKeyBoardFocus())
end)
-- The tracker puts a shared panel inside its own frame, so the library leaves the stacking to it.
ct.test("the status window stays in one piece beside other addons",function(ctx)
    ctx.slash("/cvn hud row bags always")
    ctx.advance(2)
    local f=ClosestVendorTracker
    ctx.ok(f:IsShown(),"status window shown")
    ctx.ok(f:GetEffectivelyFlattensRenderLayers(),"another addon's art can show through")
    ctx.ok(f:IsToplevel(),"a click does not bring it forward")
    for _,child in ipairs({f:GetChildren()}) do
        ctx.ok(child:GetEffectivelyFlattensRenderLayers(),"every part belongs to the piece")
    end
end)

-- covers: Cog button
ct.test("an older provider keeps its own gear button",function(ctx)
    local lib=LibStub("LibThatThat-1.0")
    local controls=lib.NewTitleControls
    lib.NewTitleControls=nil
    local ok,t=pcall(exercise,ctx)
    ctx.eq(ctx.ns.Notices.CloseStyle(lib),nil,"no style that it does not know")
    lib.NewTitleControls=controls
    ctx.ok(ok,t)
    ctx.click(t.gear.buttons[1])
    ctx.eq(ctx.ns.Options.window.id,"appearance")
    ctx.eq(ctx.ns.Notices.CloseStyle(lib),"glyph")
end)
