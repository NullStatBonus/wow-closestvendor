local ct=...
-- Record what each window paints. A solid texture has no color getter.
local function painted(run)
    local seen,create={},CreateFrame
    CreateFrame=function(...)
        local f=create(...)
        local texture=f.CreateTexture
        f.CreateTexture=function(self,...)
            local t=texture(self,...)
            local set=t.SetColorTexture
            t.SetColorTexture=function(region,r,g,b,a)
                if not seen[self] then seen[self]={r,g,b} end
                return set(region,r,g,b,a)
            end
            return t
        end
        return f
    end
    local ok,why=pcall(run)
    CreateFrame=create
    assert(ok,why)
    return seen
end

-- covers: Owned questions
ct.test("questions and the vendor picker stay black for a player from an older version",{
    savedVariables={ClosestVendorDB={},ClosestVendorCharDB={cfg={bagThreshold=2}}}},function(ctx)
    local d=ctx.ns.Decisions
    if d.Current() then d.Current().Close() end
    local frames={}
    local lines={{purchases=1,cost=500,offer={id=2515,name="Arrows",batch=200}}}
    local seen=painted(function()
        ctx.ok(d.Open("item","Navigate?",{accept=function() end}))
        frames.confirmation=d.Current().frame
        d.Current().Close()
        ctx.ok(d.Open("merchant","200 arrows for 5s",{vendor="Smith",lines=lines,accept=function() end}))
        frames.purchase=d.Current().frame
        d.Current().Close()
        frames.vendors=ctx.ns.Shared.Vendors("Other vendors",{{npc=1,text="Merchant"}}).frame
        ctx.ns.Shared.Close()
    end)
    for name,frame in pairs(frames) do ctx.same(seen[frame],{0,0,0},name) end
end)
