local ct = ...
-- The "keep-item" question that all compatible addons share (LibThatThat docs/MESSAGES.md).
local BAGS = { state = { bags = { [0] = { size = 21, slots = { { id = 117, count = 20 } } } } } }

-- covers: Supplies kept for other addons
ct.test("another addon asks before it sells, and no answer reads the game", BAGS, function(ctx)
    local bus = assert(LibStub("LibThatThat-1.0").RegisterMessages("SomeSeller"))
    local cfg, A = ClosestVendorCharDB.cfg, ctx.ns.Adapter
    local function ask(question)
        local answers, failed = bus.AskAll("keep-item", question)
        return answers.ClosestVendor, failed.ClosestVendor
    end
    ctx.advance(2) -- the first check
    for _, name in ipairs({ "supplyCounts", "itemCount", "ammoStatus", "classToken", "petDiet" }) do
        A[name] = function() error("read the game: " .. name) end
    end
    ctx.same(ask({ itemID = 117 }), { keep = true, reason = "A supply you watch" }, "food")
    cfg.foodEnabled = false
    ctx.same(ask({ itemID = 117 }), { keep = false }, "turned off")
    for _, question in ipairs({ { itemID = 6948 }, { itemID = "117" }, {}, "117" }) do
        local answer, why = ask(question)
        ctx.eq(answer, nil, "no answer")
        ctx.eq(why, "none", "and no failure, which would stop the seller")
    end
end)

-- covers: Supplies kept for other addons
ct.test("without messages in the active library the addon still works", BAGS, function(ctx)
    local lib = LibStub("LibThatThat-1.0")
    local saved = lib.RegisterMessages
    lib.RegisterMessages = nil
    local answers, why = ctx.ns.Notices.Answer(function() return true end)
    lib.RegisterMessages = saved
    ctx.eq(answers, nil)
    ctx.ok(why, "a reason for the log")
end)
