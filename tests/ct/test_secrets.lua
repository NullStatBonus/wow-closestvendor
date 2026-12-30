local ct = ...
-- In a dungeon WoW Forever hides who a unit is: UnitGUID and UnitName answer with secret values, and the
-- simulated client fails any addon code that compares or reads one. Classic Era keeps the unit readable.
local STATE = { state = { bags = { [0] = { size = 21, slots = { { id = 117, count = 20 } } } } } }
local FOREVER = ct.client == "forever"
local CAVE = { name = "Cave", type = "party" }

-- A shipped vendor that trades with both factions, and its GUID.
local function shipped(ctx)
    for _, row in ipairs(ctx.ns.ShippedVendors) do
        if row[6] == 0 then return row[1], ("Creature-0-4372-0-55-%d-0000A1B2C3"):format(row[1]) end
    end
end

-- Setting each unit fires its event: the target, the mouseover or a nameplate that appears.
for _, unit in ipairs({ "nameplate1", "target", "mouseover" }) do
    -- covers: Hidden unit values
    ct.test("a hidden " .. unit .. " in a dungeon raises no error and teaches nothing", STATE, function(ctx)
        local vendor, guid = shipped(ctx)
        local standing = ClosestVendorCharDB.standing
        local function meet(instance)
            local seen = { name = "Vendor", guid = guid, hostile = true }
            ctx.character({ instance = instance, nameplates = false, target = false, mouseover = false })
            ctx.character(unit == "nameplate1" and { nameplates = { seen } } or { [unit] = seen })
        end
        meet(CAVE)
        ctx.eq(issecretvalue(UnitGUID(unit)), FOREVER, "only Forever hides the unit")
        if FOREVER then ctx.eq(standing[vendor], nil, "a hidden unit teaches nothing") end
        meet(false)
        ctx.eq(issecretvalue(UnitGUID(unit)), false, "readable outside")
        ctx.eq(standing[vendor], false, "a readable vendor still works")
    end)
end

-- covers: Hidden unit values
ct.test("a merchant with a hidden identity is not learned", STATE, function(ctx)
    local A = ctx.ns.Adapter
    local vendor, guid = shipped(ctx)
    -- No fixture has the unit of an open merchant window, so the test answers for it.
    local wrap, unitGUID, unitName = secretwrap, UnitGUID, UnitName
    UnitGUID = function(unit) if unit == "npc" then return wrap(guid) end return unitGUID(unit) end
    UnitName = function(unit) if unit == "npc" then return wrap("Vendor") end return unitName(unit) end
    ctx.ok(issecretvalue(UnitGUID("npc")), "the client knows the value as secret")
    ctx.eq(A.merchantGUID(), nil, "unknown merchant")
    ctx.eq(A.merchant(), nil, "no merchant to learn")
    ctx.eq(A.auctioneer(), nil, "no auctioneer to learn")
    ctx.fire("MERCHANT_SHOW")
    ctx.fire("MERCHANT_CLOSED")
    ctx.eq(ClosestVendorCharDB.standing[vendor], nil, "nothing learned")
    wrap = function(value) return value end
    ctx.eq((A.npc()), vendor, "readable again")
end)
