package.path = "tests/?.lua;" .. package.path
local H = require("harness")
local eq = H.eq

local ns = {}
H.locale(ns)
loadfile("ClosestVendor/Nav.lua")("ClosestVendor", ns)
local N = ns.Nav


local V = { 54, "Corina Steele", 1429, 0.415, 0.659, 1, true }

-- Fake environment builder. Each piece is optional; calls are logged.
local function env(opts)
    local log = {}
    local api = { print = function(t) log[#log + 1] = "print:" .. t end,
                  mapName = function() return "Elwynn Forest" end,
                  isAddOnLoaded = function(name) return opts.loaded and opts.loaded[name] or false end }
    if opts.tomtom then
        api.TomTom = { AddWaypoint = function(_, map, x, y, o)
                          log[#log + 1] = ("tt:add %d %.3f %.3f %s %s"):format(map, x, y, o.title, tostring(o.crazy))
                          return opts.tomtomUid == nil and {} or opts.tomtomUid
                      end,
                      RemoveWaypoint = function(_, uid)
                          if opts.removeThrows then error("no such waypoint") end
                          log[#log + 1] = "tt:remove"
                      end }
    end
    if opts.wui then
        local nav = { NewUserNavigation = function(o)
                          log[#log + 1] = ("wui:new %d %.1f %.1f %s"):format(o.mapID, o.x, o.y, o.name)
                          if opts.wuiThrows then error("boom") end
                          return opts.wuiResult
                      end,
                      ClearUserNavigation = function(a, b) log[#log + 1] = "wui:clear" end }
        if opts.wui ~= "nogetter" then nav.GetUserNavigation = function() return opts.wuiCurrent end end
        if opts.wui == "missing" then nav.ClearUserNavigation = nil end
        api.WaypointUIAPI = { Navigation = nav }
    end
    if opts.native then
        local current
        api.C_Map = { CanSetUserWaypointOnMap = function() return opts.canSet ~= false end,
                      SetUserWaypoint = function(p) current = p; log[#log + 1] = ("native:set %d %.3f"):format(p.uiMapID, p.position.x) end,
                      GetUserWaypoint = function() return opts.replaced or current end,
                      ClearUserWaypoint = function() log[#log + 1] = "native:clear" end }
        api.C_SuperTrack = { SetSuperTrackedUserWaypoint = function(b) log[#log + 1] = "super:" .. tostring(b) end }
        api.UiMapPoint = { CreateFromCoordinates = function(m, x, y) return { uiMapID = m, position = { x = x, y = y } } end }
    end
    return api, log
end

-- Selection order.
eq(N.Select(env({ tomtom = true, loaded = { TomTom = true }, wui = true, native = true })), "tomtom", "tomtom first")
eq(N.Select(env({ tomtom = true, loaded = {}, wui = true, native = true })), "waypointui", "fake TomTom global ignored")
eq(N.Select(env({ wui = true, native = true })), "waypointui", "waypointui before native")
eq(N.Select(env({ wui = "missing", native = true })), "native", "waypointui missing method -> native")
eq(N.Select(env({})), "chat", "era without anything -> chat")

-- A preferred adapter goes first; a missing or failing one falls back to the usual order.
local all = { tomtom = true, loaded = { TomTom = true }, wui = true, native = true }
eq(N.Select(env(all), "auto"), "tomtom", "auto: usual order")
eq(N.Select(env(all), nil), "tomtom", "no preference: usual order")
eq(N.Select(env(all), "native"), "native", "native preferred over TomTom")
eq(N.Select(env(all), "waypointui"), "waypointui", "waypointui preferred")
eq(N.Select(env({ wui = true }), "native"), "waypointui", "preferred but missing: usual order")
eq(N.Select(env({}), "tomtom"), "chat", "nothing available: chat")
eq(N.Select(env(all), "chat"), "tomtom", "chat is never a preference")
eq(N.Select(env(all), "bogus"), "tomtom", "an unknown preference is ignored")
do
    local a, lg = env(all)
    eq(N.Set(a, V, "native").kind, "native", "Set uses the preferred adapter")
    eq(lg[1], "native:set 1429 0.415", "and only that one was used")
    local a2 = env({ tomtom = true, loaded = { TomTom = true }, native = true, canSet = false })
    eq(N.Set(a2, V, "native").kind, "tomtom", "a preferred adapter that refuses falls through")
end
eq(N.FindProvider("Game Waypoint"), "native", "label matches, case ignored")
eq(N.FindProvider("tomtom"), "tomtom", "key matches")
eq(N.FindProvider("x"), nil, "unknown")

-- TomTom: 0-1 coords, title, crazy arrow; remove with returned uid.
local api, log = env({ tomtom = true, loaded = { TomTom = true } })
local h = N.Set(api, V)
eq(log[1], "tt:add 1429 0.415 0.659 Corina Steele true", "tomtom add args")
eq(N.Clear(api, h), true, "the clear ran: true")
eq(log[2], "tt:remove", "tomtom remove")
api, log = env({ tomtom = true, loaded = { TomTom = true }, removeThrows = true })
eq(N.Clear(api, N.Set(api, V)), false, "TomTom raised while removing: false, no error escapes")

-- TomTom returns no uid -> falls through (to chat here).
api, log = env({ tomtom = true, loaded = { TomTom = true }, tomtomUid = false })
eq(N.Set(api, V).kind, "chat", "tomtom failure falls through")

-- WaypointUI: 0-100 coords.
api, log = env({ wui = true })
h = N.Set(api, V)
eq(log[1], "wui:new 1429 41.5 65.9 Corina Steele", "waypointui scale 0-100")
eq(h.kind, "waypointui", "waypointui handle")

-- WaypointUI clear only when the current destination is ours.
api, log = env({ wui = true, wuiCurrent = { flags = "ClosestVendor" } })
h = N.Set(api, V); N.Clear(api, h)
eq(log[#log], "wui:clear", "clears own destination")
api, log = env({ wui = true, wuiCurrent = { flags = "SomeoneElse" } })
h = N.Set(api, V); N.Clear(api, h)
eq(log[#log], "wui:new 1429 41.5 65.9 Corina Steele", "leaves foreign destination")
api, log = env({ wui = "nogetter" })
h = N.Set(api, V)
eq(N.Clear(api, h), nil, "cannot verify ownership: nil (unknown), not true")
eq(#log, 1, "cannot verify ownership -> no clear")
api, log = env({ wui = true, wuiCurrent = { flags = "ClosestVendor" } })
eq(N.Clear(api, N.Set(api, V)), true, "own destination cleared: true")

-- WaypointUI reports failure (false) -> next adapter.
api, log = env({ wui = true, wuiResult = false, native = true })
eq(N.Set(api, V).kind, "native", "waypointui returned false falls to native")
api, log = env({ wui = true, wuiResult = nil })
eq(N.Set(api, V).kind, "waypointui", "nil result counts as success")

-- WaypointUI throws -> next adapter (native), no error escapes.
api, log = env({ wui = true, wuiThrows = true, native = true })
eq(N.Set(api, V).kind, "native", "error in waypointui falls to native")

-- Native: set + supertrack; clear only if still ours.
api, log = env({ native = true })
h = N.Set(api, V)
eq(log[1], "native:set 1429 0.415", "native set")
eq(log[2], "super:true", "supertracked")
N.Clear(api, h)
eq(log[3], "native:clear", "native clear")
eq(log[4], "super:false", "supertrack off")
api, log = env({ native = true, replaced = { uiMapID = 1429, position = { x = 0.9, y = 0.9 } } })
h = N.Set(api, V); N.Clear(api, h)
eq(#log, 2, "user's replacement waypoint is left alone")
api, log = env({ native = true, replaced = { uiMapID = 1429, position = { x = 0.4155, y = 0.659 } } })
h = N.Set(api, V); N.Clear(api, h)
eq(#log, 2, "a player waypoint 0.0005 away is not removed")
api, log = env({ native = true, replaced = { uiMapID = 1453, position = { x = 0.415, y = 0.659 } } })
h = N.Set(api, V)
eq(N.Clear(api, h), true, "another map: ours is gone already")
eq(#log, 2, "a player waypoint at the same spot on another map is left alone")

-- covers: Waypoint kept when tracking is refused
api, log = env({ native = true })
api.C_SuperTrack.SetSuperTrackedUserWaypoint = function() error("restricted") end
h = N.Set(api, V)
eq(h.kind, "native", "the placed waypoint is kept")
eq(h.untracked, true, "the handle says that it is not tracked")
eq(table.concat(log, ","), "native:set 1429 0.415", "no chat fallback beside the map pin")
local set, refused = N.SetGame(api, { map = 1429, x = 0.5, y = 0.5, tracked = true })
eq(set, true, "a point set back without tracking counts as set")
eq(refused, true, "and says that tracking was refused")
api, log = env({ native = true })
api.C_SuperTrack.IsSuperTrackingUserWaypoint = function() return false end
eq(N.Set(api, V).untracked, true, "a silent refusal is noticed")
api.C_SuperTrack.IsSuperTrackingUserWaypoint = function() return true end
eq(N.Set(api, V).untracked, nil, "tracked: the game agrees")
api.C_SuperTrack.IsSuperTrackingUserWaypoint = function() error("unreadable") end
eq(N.Set(api, V).untracked, nil, "unreadable: not called a refusal")
api, log = env({ native = true })
h = N.Set(api, V)
eq(h.untracked, nil, "tracked as usual")
api.C_SuperTrack.SetSuperTrackedUserWaypoint = function() error("restricted") end
eq(N.Clear(api, h), true, "cleared although tracking cannot change")
eq(log[#log], "native:clear", "our pin is removed")

-- covers: Native route ownership during cleanup
for _, getter in ipairs({ false, function() error("unreadable") end,
        function() return { uiMapID = 1429, position = {} } end,
        function() return { uiMapID = 1429, position = 1 } end }) do
    api, log = env({ native = true })
    h = N.Set(api, V)
    api.C_Map.GetUserWaypoint = getter or nil
    eq(N.Clear(api, h) == true, false, "cannot confirm ownership")
    eq(#log, 2, "no clear or tracking change")
    local _, unknown = N.ReadGame(api)
    eq(unknown, true, "unknown game waypoint")
end
api, log = env({ native = true })
api.C_Map.SetUserWaypoint = function() return false end
eq(N.Set(api, V).kind, "chat", "rejected placement falls back")
eq(#log, 1, "only chat, no tracking")

-- Native refuses the map -> chat.
api, log = env({ native = true, canSet = false })
eq(N.Set(api, V).kind, "chat", "cannot set on map -> chat")
eq(log[#log]:sub(1, 6), "print:", "chat printed")
eq(log[#log], "print:Closest vendor: Corina Steele in Elwynn Forest (41.5, 65.9)", "chat text")

-- Clear with nothing is a no-op and never errors.
eq(N.Clear(api, nil), nil, "no handle: nil")
eq(N.Clear(api, { kind = "unknown" }), nil, "a handle of no known method: nil")

H.done()

-- The game's own waypoint slot: read it, and set it back (tracked only when it was).
do
    local slot, tracked, refuse = { uiMapID = 1429, position = { x = 0.2, y = 0.3 } }, true, false
    local api = {
        C_Map = { GetUserWaypoint = function() return slot end,
                  SetUserWaypoint = function(p) if refuse then return false end slot = p return true end,
                  CanSetUserWaypointOnMap = function(m) return m ~= 999 end },
        C_SuperTrack = { IsSuperTrackingUserWaypoint = function() return tracked end,
                         SetSuperTrackedUserWaypoint = function(on) tracked = on end },
        UiMapPoint = { CreateFromCoordinates = function(m, x, y) return { uiMapID = m, position = { x = x, y = y } } end },
    }
    local p = N.ReadGame(api)
    eq(p.map .. ":" .. p.x .. ":" .. p.y .. ":" .. tostring(p.tracked), "1429:0.2:0.3:true", "reads the slot and tracking")
    slot, tracked = nil, false
    eq(N.ReadGame(api), nil, "empty slot: nil")
    eq(N.SetGame(api, p), true, "set back")
    eq(slot.uiMapID .. ":" .. slot.position.x .. ":" .. tostring(tracked), "1429:0.2:true", "same point, tracked again")
    eq(N.SetGame(api, { map = 1429, x = 0.5, y = 0.5, tracked = false }), true, "an untracked point")
    eq(tracked, false, "tracking turned off for an untracked point")
    refuse = true
    eq(N.SetGame(api, { map = 1429, x = 0.6, y = 0.6, tracked = true }), false, "the game refused the point: not set")
    eq(tracked, false, "a refused point is not tracked")
    refuse = false
    eq(N.SetGame(api, { map = 999, x = 0.5, y = 0.5 }), false, "a map that takes no waypoint")
    api.C_Map.GetUserWaypoint = function() error("boom") end
    local v, bad = N.ReadGame(api)
    eq(v == nil and bad, true, "an error reads as unreadable")
    api.C_Map.GetUserWaypoint = function() return slot end
    slot = nil
    v, bad = N.ReadGame(api)
    eq(v == nil and bad == nil, true, "an empty slot is not unreadable")
    v, bad = N.ReadGame({})
    eq(v == nil and bad, true, "no map API: unreadable")
    eq(N.SetGame({}, p), false, "no map API: not set")
end
