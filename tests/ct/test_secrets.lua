local ct = ...
-- In a dungeon the game hides who a unit is. type() of a secret value still says "string" and any use of
-- it raises an error. The simulated client keeps units readable there, so the test hides them itself.
local STATE = { state = { bags = { [0] = { size = 21, slots = { { id = 117, count = 20 } } } } } }
local EVENTS = { { "NAME_PLATE_UNIT_ADDED", "nameplate5" }, { "PLAYER_TARGET_CHANGED" }, { "UPDATE_MOUSEOVER_UNIT" } }

-- Hides the units that the adapter reads. Returns set(guid, name), a vendor id, its GUID and a secret value.
local function hide(ctx)
    local A = ctx.ns.Adapter
    local vendor
    for _, row in ipairs(ctx.ns.ShippedVendors) do if row[6] == 0 then vendor = row[1] break end end -- trades with both factions
    local plain = ("Creature-0-4372-0-55-%d-0000A1B2C3"):format(vendor)
    local hidden = secretwrap(plain)
    ctx.ok(issecretvalue(hidden), "the client knows the value as secret")
    local guid, name
    -- Only the adapter sees these: the simulated client itself needs the real type().
    local env = setmetatable({
        type = function(v) if rawequal(v, hidden) then return "string" end return type(v) end,
        UnitGUID = function() return guid end, UnitName = function() return name end,
        UnitReaction = function() return 2 end,
    }, { __index = _G })
    setfenv(A.npc, env); setfenv(A.canTrade, env); setfenv(A.merchantGUID, env)
    return function(...) guid, name = ... end, vendor, plain, hidden
end

for _, event in ipairs(EVENTS) do
    -- covers: Hidden unit values
    ct.test(event[1] .. " with a hidden unit raises no error and teaches nothing", STATE, function(ctx)
        local set, vendor, plain, hidden = hide(ctx)
        local standing = ClosestVendorCharDB.standing
        for _, case in ipairs({ { hidden, hidden }, { hidden, "Vendor" }, { plain, hidden } }) do
            set(unpack(case))
            ctx.fire(unpack(event))
            ctx.eq(next(standing), nil, "nothing learned")
        end
        set(plain, "Vendor")
        ctx.fire(unpack(event))
        ctx.eq(standing[vendor], false, "a readable vendor still works")
    end)
end

-- covers: Hidden unit values
ct.test("a merchant with a hidden identity is not learned", STATE, function(ctx)
    local set, vendor, plain, hidden = hide(ctx)
    local A = ctx.ns.Adapter
    set(hidden, hidden)
    ctx.eq(A.merchantGUID(), nil, "unknown merchant")
    ctx.eq(A.merchant(), nil, "no merchant to learn")
    ctx.eq(A.auctioneer(), nil, "no auctioneer to learn")
    ctx.fire("MERCHANT_SHOW")
    ctx.fire("MERCHANT_CLOSED")
    ctx.eq(ClosestVendorCharDB.standing[vendor], nil, "nothing learned")
    set(plain, "Vendor")
    ctx.eq((A.npc()), vendor, "readable again")
end)
