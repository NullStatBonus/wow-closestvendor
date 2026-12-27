-- Joins LibThatThat's shared notices. The host decides what to say; players place, size and mute there.
local _, ns = ...
local L = ns.L
local N = { ICON = "Interface/Icons/INV_Misc_Map_01" }
ns.Notices = N

local function escaped(text) return (text:gsub("|", "||")) end

-- Where the player's old toast stood, or nil when it was never moved.
local function oldPlace(lib, pos, scale)
    if type(pos) ~= "table" or next(pos) == nil then return end
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(280, 40)
    f:SetScale(math.max(.5, math.min(2, (tonumber(scale) or 100) / 100)))
    f:SetClampedToScreen(true)
    f:SetPoint(pos.point or "TOP", UIParent, pos.relPoint or pos.point or "TOP", pos.x or 0, pos.y or -200)
    local spot, why = lib.CapturePosition(f, UIParent, "TOP")
    f:Hide()
    return spot, not spot and (why or "position") or nil
end

-- env: saved (account table), log(text). Returns nil and why when this provider has no shared notices.
function N.New(env)
    local lib, why = ns.LTTProvider(21, "RegisterNotices", "CapturePosition")
    if not lib then return nil, why end
    local source, state = lib.RegisterNotices("ClosestVendor", {
        title = L["Closest Vendor"], saved = env.saved, category = "supplies", icon = N.ICON })
    if not source then return nil, state end
    if state then env.log("shared notices: saved settings are read-only: " .. state) end
    local self = {}

    -- Follow the active profile. pos and scale are its old toast place, moved over once; nil scope
    -- (test settings, or no profile) uses a set of its own and moves nothing.
    function self.Join(scope, pos, scale)
        source.SetScope(scope or "Closest Vendor test")
        if not scope then return end
        local spot, failed = oldPlace(lib, pos, scale)
        if failed then env.log("FAILED: old notice place not read: " .. tostring(failed)) return end
        local moved, reason = source.Migrate(spot)
        if moved then env.log(spot and "shared notices: old place kept" or "shared notices: joined the shared stack")
        elseif reason ~= "migrated" then env.log("FAILED: old notice place not moved: " .. tostring(reason)) end
    end

    -- note: { type, title, detail, temporary }. True when accepted; a muted notice is accepted too.
    function self.Show(note, sound, seconds)
        local ok, reason = source.Send({ type = note.type, title = escaped(note.title), detail = escaped(note.detail),
            image = N.ICON, duration = seconds or 5, sound = sound, temporary = note.temporary })
        if ok then
            env.log("notice: " .. note.type .. (reason and " " .. reason or ""))
            return true
        end
        env.log("FAILED: notice not shown: " .. note.type .. " " .. tostring(reason))
    end
    function self.Cancel() source.Cancel() end
    function self.OpenSettings() return source.OpenSettings() end
    return self
end
