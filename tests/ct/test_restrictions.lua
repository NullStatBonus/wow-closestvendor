local ct = ...
-- What a character may not use or does not need: the auction house (Self-Found), vendor reagents (the
-- Reagent Economy perk), and where WoW Forever keeps raw pet food (the reagent bag).
local FOREVER = ct.client == "forever"
local BRILLIANCE, PERK, MEAT = 23028, 1225503, 769

-- A mage without Arcane Powder who stands beside Auctioneer Chilton in Stormwind.
local function mage(known, mocks)
    return {
        savedVariables = { ClosestVendorDB = {}, ClosestVendorCharDB = { cfg = { ahEnabled = true, vendorMode = "ask" } } },
        mocks = mocks,
        state = {
            player = { class = "MAGE", faction = "Alliance" },
            location = { mapID = 1453, x = 0.532, y = 0.608 },
            bags = { [0] = { size = 21, slots = { { id = 117, count = 20 }, { id = 159, count = 20 } } } },
            known = known,
        },
    }
end

-- The live status window's row that shows text.
local function row(frame, text)
    for _, child in ipairs({ frame:GetChildren() }) do
        if child:IsVisible() then
            if child:GetObjectType() == "Button" and child.title and child.title.GetText
                and (child.title:GetText() or ""):find(text, 1, true) then return child end
            local found = row(child, text)
            if found then return found end
        end
    end
end

local function logged(text)
    for _, e in ipairs(ClosestVendorCharDB.log.entries) do if e.msg:find(text, 1, true) then return true end end
    return false
end

-- covers: No auction house for Self-Found characters
for _, selfFound in ipairs({ false, true }) do
    ct.test("a reagent row click " .. (selfFound and "skips" or "offers") .. " the auctioneer: Self-Found " .. tostring(selfFound),
        mage({ BRILLIANCE }, { ["C_PlayerInfo.IsSelfFoundActive"] = { returns = { selfFound } } }), function(ctx)
        ctx.slash("/cvn debug on")
        ctx.advance(2)
        local q = ctx.ns.Decisions.Current()
        if q then q.Close() end
        ctx.eq(ctx.entry("reagents", 17020), 0, "the reagent is watched")
        local r = row(ClosestVendorTracker, "Arcane Powder")
        ctx.ok(r, "the low reagent has a row")
        ctx.click(r)
        ctx.ok(logged("accepted: "), "a seller was pinned")
        ctx.ok(not logged("via nothing available"), "with a waypoint or a chat location")
        ctx.eq(logged("accepted: Auctioneer"), not selfFound, "an auctioneer only when allowed")
        ctx.eq(logged("accepted: Auctioneer Chilton"), not selfFound, "the auctioneer beside the player")
    end)
end

-- covers: No reagents needed with Reagent Economy
ct.test("Reagent Economy ends reagent warnings", mage({ BRILLIANCE, PERK }), function(ctx)
    ctx.advance(2)
    ctx.eq(ctx.entry("reagents"), "none", "nothing watched")
    ctx.eq(ctx.entry("active"), nil, "no question")
    ctx.ok(not row(ClosestVendorTracker, "Arcane Powder"), "no row")
end)

if FOREVER then
    -- covers: Supplies in the reagent bag
    -- Bread and water: nothing that a wolf eats.
    local PACK = { size = 21, slots = { { id = 4540, count = 20 }, { id = 159, count = 20 } } }
    ct.test("raw meat in the reagent bag feeds the pet", {
        mocks = { UnitCreatureFamily = { returns = { "Wolf", 1 } } },
        state = {
            player = { class = "HUNTER", faction = "Alliance" },
            location = { mapID = 1453, x = 0.5, y = 0.5 },
            bags = { [0] = PACK, [5] = { size = 12, slots = { { id = MEAT, count = 20 } } } },
        },
    }, function(ctx)
        ctx.eq(NUM_REAGENTBAG_SLOTS, 1, "this client has the bag")
        ctx.eq(ctx.ns.Adapter.supplyCounts()[MEAT], 20, "counted")
        ctx.advance(2)
        ctx.eq(ctx.entry("window", "supplies"), "none", "no low pet food row")
        ctx.character({ bags = { [0] = PACK, [5] = { size = 12, slots = {} } } })
        ctx.advance(2)
        ctx.eq(ctx.entry("window", "supplies"), "supply:pet low", "low without it")
    end)
end
