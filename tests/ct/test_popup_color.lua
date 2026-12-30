local ct=...
-- Record the fill of each frame: the first texture it paints, with its first and its latest color.
-- Edges and other textures of the frame do not count. A solid texture has no color getter.
local function painted(run)
    local seen,create={},CreateFrame
    CreateFrame=function(...)
        local f=create(...)
        local texture=f.CreateTexture
        f.CreateTexture=function(self,...)
            local t=texture(self,...)
            local set=t.SetColorTexture
            t.SetColorTexture=function(region,r,g,b,a)
                local fill=seen[self]
                if not fill then fill={texture=region,first={r,g,b}};seen[self]=fill end
                if fill.texture==region then fill.now={r,g,b} end
                return set(region,r,g,b,a)
            end
            return t
        end
        return f
    end
    local ok,why=pcall(run,seen)
    CreateFrame=create
    assert(ok,why)
end

-- covers: Owned questions
ct.test("questions and the vendor picker stay black for a player from an older version",{
    savedVariables={ClosestVendorDB={},ClosestVendorCharDB={cfg={bagThreshold=2}}}},function(ctx)
    local d=ctx.ns.Decisions
    if d.Current() then d.Current().Close() end
    local lines={{purchases=1,cost=500,offer={id=2515,name="Arrows",batch=200}}}
    painted(function(seen)
        -- Look while the player can see the window, after its first paint and after a refresh.
        local function black(view,name)
            ctx.ok(view.frame:IsVisible(),name.." is on screen")
            local fill=seen[view.frame]
            ctx.ok(fill,name.." paints a fill")
            ctx.same(fill.first,{0,0,0},name.." first paint")
            view.Refresh()
            ctx.advance(.1)
            ctx.ok(view.frame:IsVisible(),name.." is still on screen")
            ctx.same(fill.now,{0,0,0},name.." after a refresh")
        end
        ctx.ok(d.Open("item","Navigate?",{accept=function() end}))
        black(d.Current(),"confirmation")
        d.Current().Close()
        ctx.ok(d.Open("merchant","200 arrows for 5s",{vendor="Smith",lines=lines,accept=function() end}))
        black(d.Current(),"purchase")
        d.Current().Close()
        black(ctx.ns.Shared.Vendors("Other vendors",{{npc=1,text="Merchant"}}),"vendors")
        ctx.ns.Shared.Close()
    end)
end)
