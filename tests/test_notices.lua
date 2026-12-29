-- The shared notices client: what it hands to LibThatThat and what it does with each answer.
package.path = "tests/?.lua;" .. package.path
local H = require("harness"); local eq = H.eq
local ns = H.locale({})
local calls, answers, options, scope = {}, {}, nil, nil
local lib = {
    RegisterNotices = function(id, o)
        options = o
        if answers.register == false then return nil, "registered" end
        return {
            Send = function(n) calls[#calls + 1] = n; return unpack(answers.send or { true }) end,
            Cancel = function() calls[#calls + 1] = "cancel" end,
            SetScope = function(s) scope = s end,
            Migrate = function(p) calls[#calls + 1] = { migrate = p or "none" }; return unpack(answers.migrate or { true }) end,
            Release = function() calls[#calls + 1] = "release" end,
            CopyScope = function(s) calls[#calls + 1] = "copy " .. s end, ForgetScope = function(s) calls[#calls + 1] = "forget " .. s end,
            Look = function() return { shared = not answers.detached } end, SetLook = function() return true end,
            SettingsTab = not answers.early and function() return {} end or nil,
        }, answers.register
    end,
    CapturePosition = function() if answers.spot == false then return nil, "position" end return { point = "TOP", x = 1, y = 2 } end,
}
local minimum
ns.LTTProvider = function(min) minimum = min; if answers.old then return nil, "older" end return lib end
local frame = setmetatable({}, { __index = function() return function() end end })
local env = setmetatable({ CreateFrame = function() return frame end, UIParent = {} }, { __index = _G })
local chunk = assert(loadfile("ClosestVendor/Notices.lua")); setfenv(chunk, env); chunk("ClosestVendor", ns)
local log = {}
local function new() log, calls = {}, {}; return ns.Notices.New({ saved = answers, log = function(m) log[#log + 1] = m end }) end

answers.old = true
local none, why = new(); eq(none, nil, "an older provider has no shared notices"); eq(why, "older", "and says why")
answers.old = nil; answers.register = false
none, why = new(); eq(tostring(none) .. why, "nilregistered", "a refused registration says why")
answers.register, answers.early = nil, true
none, why = new(); eq(tostring(none) .. why .. calls[1], "nilSettingsTabrelease", "an early minor 21 without the tab is let go")
answers.early = nil; answers.register = "version"
new(); eq(log[1], "shared notices: saved settings are read-only: version", "a newer saved copy still works")
answers.register = nil
local n = new()
eq(options.icon, "Interface/AddOns/ClosestVendor/Media/icon.tga", "registers the addon's own icon")
eq(minimum, 21, "needs minor 21"); eq(options.category, "supplies", "category"); eq(rawequal(options.saved, answers), true, "account table")

-- Places.
n.Join("Default", {}, {}); eq(scope, "Default", "follows the profile"); eq(calls[1].migrate, "none", "never moved: the shared stack")
n.Join("Main", { point = "TOP", x = 3, y = 4 }, { toastScale = 100, toastAlpha = 100 }); eq(calls[2].migrate.x, 1, "a moved toast keeps its place")
eq(calls[2].migrate.locked, nil, "the old toast had no lock"); eq(calls[2].migrate.scale, nil, "an unchanged look is left out")
n.Join("Look", {}, { toastScale = 150, toastAlpha = 0, toastTextAlpha = 60 }); local look = table.remove(calls).migrate
eq(look.scale, 1.5, "scale"); eq(look.opacity, 0, "opacity"); eq(look.textOpacity, .6, "text"); eq(look.iconOpacity, .6, "icons dimmed with the text before"); eq(look.x, 1, "with the old default place")
n.Join("One", {}, { toastScale = 150 }); look = table.remove(calls).migrate
eq(look.opacity, 1, "a changed look moves whole"); eq(look.rows, nil, "the number at once stays with the library"); eq(look.textOpacity, 1, "with its defaults")
n.Copy("A"); eq(table.remove(calls), "copy A", "copy"); n.Forget("B"); eq(table.remove(calls), "forget B", "forget")
eq(n.InStack(), true, "in the stack"); answers.detached = true; eq(n.InStack(), false, "own group"); answers.detached = nil
n.Join(nil, { point = "TOP" }, {}); eq(#calls, 2, "test settings move nothing"); eq(scope ~= "Main", true, "and use their own set")
answers.spot = false; n.Join("Other", { point = "TOP" }, {})
eq(#calls, 2, "an unread place is not marked as moved"); eq(log[#log], "FAILED: old notice place not read: position", "and is logged")
answers.spot = nil; answers.migrate = { false, "migrated" }; local before = #log
n.Join("Main", {}, {}); eq(#log, before, "a second visit is silent")

-- Messages.
calls = {}
local note = { type = "route_repair", title = "A|B", detail = "C|D" }
local sound = { id = 5, channel = "SFX" }
eq(n.Show(note, sound), true, "accepted")
eq(calls[#calls].image, nil, "no picture of its own: LibThatThat shows the registered icon")
eq(calls[1].title .. calls[1].detail, "A||BC||D", "no escape codes"); eq(calls[1].type, "route_repair", "stable type")
eq(calls[1].duration, 5, "five seconds, as before"); eq(calls[1].sound, sound, "sound"); eq(calls[1].temporary, nil, "a real notice")
n.Show({ type = "sample", title = "", detail = "", temporary = true }, nil, 10)
eq(calls[2].temporary, true, "a sample is temporary"); eq(calls[2].duration, 10, "own time")
answers.send = { true, "muted" }
eq(n.Show(note), true, "a muted notice is no failure"); eq(log[#log], "notice: route_repair muted", "logged")
answers.send = { false, "full" }
eq(n.Show(note), nil, "a refusal is a failure"); eq(log[#log], "FAILED: notice not shown: route_repair full", "logged")
H.done()
