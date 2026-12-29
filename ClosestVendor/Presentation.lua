-- Local shared presentation contract v1. No sibling addon dependency.
local _, ns = ...
local L = ns.L
local P = { VERSION = 1, SPACE = 4, PAD = 8, CONTENT_PAD = 12, SECTION = 16 }
ns.Presentation = P
P.DEFAULTS = { notificationStyle = "toast", toastAlpha = 100, toastTextAlpha = 100,
    toastScale = 100 }
P.PAGES = { home = true, restock = true, ammo = true, reagents = true, supplies = true, navigation = true,
    appearance = true, theme = true, sound = true, advanced = true, profiles = true, about = true,
    notifications = true, ["status-window"] = true }
P.KINDS = { notice = true, hud = true, prompt = true }
P.KEYS = {
    ["bags.threshold"] = { storage = "bagThreshold", kind = "integer", limits = "bag", default = 2 },
    ["appearance.notification-style"] = { storage = "notificationStyle", kind = "enum", values = { warning = true, toast = true }, default = "toast" },
    ["appearance.hud.background-opacity"] = { storage = "hudAlpha", kind = "integer", limits = "hudAlpha", default = 100 },
    ["appearance.hud.text-opacity"] = { storage = "hudTextAlpha", kind = "integer", limits = "hudTextAlpha", default = 100, icons = "hudIconAlpha" },
    ["appearance.hud.icon-opacity"] = { storage = "hudIconAlpha", kind = "integer", limits = "hudIconAlpha", default = 100 },
    ["appearance.hud.scale"] = { storage = "hudScale", kind = "integer", limits = "hudScale", default = 100 },
    ["appearance.hud.locked"] = { storage = "hudLocked", kind = "boolean", default = false },
    ["appearance.toast.background-opacity"] = { storage = "toastAlpha", kind = "integer", limits = "toastAlpha", default = 100, look = "opacity" },
    ["appearance.toast.text-opacity"] = { storage = "toastTextAlpha", kind = "integer", limits = "toastTextAlpha", default = 100, look = "textOpacity" },
    ["appearance.toast.scale"] = { storage = "toastScale", kind = "integer", limits = "toastScale", default = 100, look = "scale" },
}
for _, entry in pairs(P.KEYS) do
    local e = entry
    e.scope = "profile"
    -- P.notices is set when shared notices are active: they then own the look of a notice, and the
    -- saved toast values stay as they were for an older provider.
    e.get = function(cfg)
        if e.look and P.notices then return math.floor((P.notices.Look()[e.look] or 1) * 100 + 0.5) end
        if cfg[e.storage] == nil then return e.default end
        return cfg[e.storage]
    end
    e.set = function(cfg, value)
        if e.look and P.notices then
            local v = value / 100
            return P.notices.SetLook({ [e.look] = v, iconOpacity = e.look == "textOpacity" and v or nil })
        end
        cfg[e.storage] = value
        if e.icons then cfg[e.icons] = value end -- this key always set text and icons together
        return true
    end
    e.refresh = function(refresh) if refresh then refresh() end end
end
function P.Choices(e)
    if e.kind == "boolean" then return "on/off" end
    if e.values then return "warning/toast" end
    local b = ns.Commands.LIMITS[e.limits]
    return L["whole number %d–%d"]:format(b[1], b[2])
end
function P.Validate(e, value)
    if e.kind == "boolean" then
        if value == true or value == "on" then return true, true end
        if value == false or value == "off" then return true, false end
    elseif e.kind == "enum" then
        if e.values[value] then return true, value end
    else
        local n = tonumber(value)
        local b = ns.Commands.LIMITS[e.limits]
        if n and n % 1 == 0 and n >= b[1] and n <= b[2] then return true, n end
    end
    return false
end
function P.Set(cfg, key, value, refresh)
    local e = P.KEYS[key]
    if not e then return false end
    local ok, v = P.Validate(e, value)
    if not ok then return false end
    if not e.set(cfg, v) then return false end
    e.refresh(refresh)
    return true
end
-- Does this key change the notices of all compatible addons now?
function P.Shared(key)
    return P.KEYS[key].look ~= nil and P.notices ~= nil and P.notices.InStack()
end
function P.Value(cfg, key)
    local v = P.KEYS[key].get(cfg)
    if type(v) == "boolean" then return v and "on" or "off" end
    return tostring(v)
end
function P.Migrate(cfg, existingUser)
    if cfg.notificationStyle ~= "toast" and cfg.notificationStyle ~= "warning" then
        cfg.notificationStyle = existingUser and "warning" or "toast"
    end
    for k, v in pairs(P.DEFAULTS) do if cfg[k] == nil then cfg[k] = v end end
    for key, e in pairs(P.KEYS) do
        if key:match("appearance%.toast%.") then
            local ok, value = P.Validate(e, cfg[e.storage])
            if ok then cfg[e.storage] = value else cfg[e.storage] = e.default end
        end
    end
end
