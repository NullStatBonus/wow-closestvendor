-- Learning a vendor from its merchant window, with the game's recorded answers on each client (make test-ct).
local ct = ...

local itemInfo = ct.client == "forever" and "C_MerchantFrame.GetItemInfo" or "GetMerchantItemInfo"

-- The recorded answers for the window's first three lines. A new table each time: ct fills it in.
local function recorded(api)
    local t = {}
    for i = 1, 3 do t[i] = { recording = ("gear:%s(%d)"):format(api, i) } end
    return t
end

local function at(x) return { returns = { { x = x, y = 0.5 } } } end

-- Hand-written: the recordings hold three of the window's lines, and no NPC, position or item class.
local function window()
    return {
        GetMerchantNumItems = { returns = { 3 } },
        GetMerchantItemLink = recorded("GetMerchantItemLink"),
        [itemInfo] = recorded(itemInfo),
        UnitGUID = { returns = { "Creature-0-4372-0-55-999001-0000A1B2C3" } },
        UnitName = { returns = { "Test Smith" } },
        UnitFactionGroup = { returns = { "Alliance", "Alliance" } },
        CanMerchantRepair = { returns = { true } },
        ["C_Map.GetBestMapForUnit"] = { returns = { 1453 } },
        ["C_Map.GetPlayerMapPosition"] = at(0.5),
        ["C_Item.GetItemInfoInstant"] = { returns = { 2131, "Weapon", "One-Handed Swords", "INVTYPE_WEAPON", 135274, 2, 7 } },
    }
end

local function count()
    local n = 0
    for _ in pairs(ClosestVendorDB.learned) do n = n + 1 end
    return n
end

ct.test("a merchant window is learned once and kept across a reload", { mocks = window() }, function(ctx)
    ctx.fire("MERCHANT_SHOW")
    ctx.fire("MERCHANT_CLOSED")
    ctx.fire("MERCHANT_SHOW")
    ctx.fire("MERCHANT_CLOSED")
    ctx.eq(count(), 1, "vendors learned")
    ctx.reload()
    ctx.same(ClosestVendorDB.learned[999001], { 999001, "Test Smith", 1453, 0.5, 0.5, 1, true, 0, 0, 0 }, "saved vendor")
    ctx.eq(ctx.entry("learned", "vendors", 999001), true, "known after the reload")
end)

-- covers: Small moves keep the saved position
ct.test("a step to the side keeps the saved place, a real move updates it", { mocks = window() }, function(ctx)
    ctx.fire("MERCHANT_SHOW")
    ctx.mock("C_Map.GetPlayerMapPosition", at(0.504))
    ctx.fire("MERCHANT_SHOW")
    ctx.eq(ClosestVendorDB.learned[999001][4], 0.5, "after a small move")
    ctx.mock("C_Map.GetPlayerMapPosition", at(0.6))
    ctx.fire("MERCHANT_SHOW")
    ctx.eq(ClosestVendorDB.learned[999001][4], 0.6, "after a real move")
end)

ct.test("the merchant's stock is read with this client's calls", { mocks = window() }, function(ctx)
    -- Class 6, subclass 2 is an arrow: the recorded swords answer as arrows, so each line is priced.
    ctx.mock("C_Item.GetItemInfoInstant", { returns = { 2131, "Projectile", "Arrow", "INVTYPE_AMMO", 135274, 6, 2 } })
    ctx.fire("MERCHANT_SHOW")
    ctx.eq(ClosestVendorDB.learned[999001][8], 1, "sells arrows")
    local offers = ctx.ns.Adapter.merchantAmmo()
    ctx.eq(#offers, 3, "offers")
    ctx.eq(offers[1].name, ct.client == "forever" and "Shortsword" or "Mace", "recorded name")
    ctx.eq(offers[1].price, ct.client == "forever" and 54 or 1739, "recorded price")
end)

-- Hand-written: no recording has a link the game has not loaded yet.
ct.test("a list that loads late is read again", { mocks = window() }, function(ctx)
    ctx.mock("GetMerchantItemLink", { returns = {} })
    ctx.fire("MERCHANT_SHOW")
    ctx.eq(ClosestVendorDB.learned[999001][8], 0, "no stock known yet")
    ctx.mock("GetMerchantItemLink", recorded("GetMerchantItemLink"))
    ctx.mock("C_Item.GetItemInfoInstant", { returns = { 2131, "Projectile", "Arrow", "INVTYPE_AMMO", 135274, 6, 2 } })
    ctx.fire("GET_ITEM_INFO_RECEIVED", 2131, true)
    ctx.eq(ClosestVendorDB.learned[999001][8], 1, "stock read when the data arrived")
end)

ct.test("a list that loads after the merchant closed waits for the next visit", { mocks = window() }, function(ctx)
    ctx.mock("GetMerchantItemLink", { returns = {} })
    ctx.fire("MERCHANT_SHOW")
    ctx.eq(ClosestVendorDB.learned[999001][8], 0, "no stock known yet")
    ctx.fire("MERCHANT_CLOSED")
    -- The mocks can answer again, so a read that comes too late would store the stock.
    ctx.mock("GetMerchantItemLink", recorded("GetMerchantItemLink"))
    ctx.mock("C_Item.GetItemInfoInstant", { returns = { 2131, "Projectile", "Arrow", "INVTYPE_AMMO", 135274, 6, 2 } })
    local reads = ctx.mockCalls("GetMerchantNumItems")
    ctx.fire("GET_ITEM_INFO_RECEIVED", 2131, true)
    ctx.eq(ctx.mockCalls("GetMerchantNumItems"), reads, "a closed merchant is not read")
    ctx.eq(ClosestVendorDB.learned[999001][8], 0, "stock still unknown")
    ctx.fire("MERCHANT_SHOW")
    ctx.eq(ClosestVendorDB.learned[999001][8], 1, "the next visit learns the stock")
end)
