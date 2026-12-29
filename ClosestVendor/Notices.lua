-- Joins LibThatThat's shared notices and themes. The host decides what to say; players set the look there.
local _, ns = ...
local L = ns.L
local N = { ICON = "Interface/AddOns/ClosestVendor/Media/icon.tga" }
ns.Notices = N

local function escaped(text) return (text:gsub("|", "||")) end

-- Where the player's old toast stood.
local function oldPlace(lib, pos, scale)
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(280, 40)
    f:SetScale(math.max(.5, math.min(2, (tonumber(scale) or 100) / 100)))
    f:SetClampedToScreen(true)
    f:SetPoint(pos.point or "TOP", UIParent, pos.relPoint or pos.point or "TOP", pos.x or 0, pos.y or -200)
    local spot, why = lib.CapturePosition(f, UIParent, "TOP")
    f:Hide()
    return spot, not spot and (why or "position") or nil
end

-- The old toast's place and look, or nil when the player changed nothing. The saved values stay.
-- A changed look moves whole, with its place: a value left out would come from the look of all notices.
local function old(lib, pos, cfg)
    pos = type(pos) == "table" and pos or {}
    local function part(key) return (tonumber(cfg[key]) or 100) / 100 end
    local scale, opacity, text = part("toastScale"), part("toastAlpha"), part("toastTextAlpha")
    local styled = scale ~= 1 or opacity ~= 1 or text ~= 1
    if not styled and next(pos) == nil then return end
    local spot, failed = oldPlace(lib, pos, cfg.toastScale)
    if spot and styled then -- the old text setting dimmed icons too
        spot.scale, spot.opacity, spot.textOpacity, spot.iconOpacity = scale, opacity, text, text
    end
    return spot, failed
end

-- The theme of every LibThatThat window. env: saved (account table), cfg() (the live settings), applied().
-- Nil when this provider has no theme tab: the windows are then plain black.
function N.Themes(env)
    local lib = ns.LTTProvider(21, "NewThemes")
    if not lib then return end
    local themes, why = lib.NewThemes({ id = "ClosestVendor", addon = L["Closest Vendor"], saved = env.saved,
        strings = { classic = L["Classic"] },
        look = function() return env.cfg().look end,
        get = function() return env.cfg().theme end,
        set = function(id) env.cfg().theme = id; if env.changed then env.changed() end return true end,
        applied = env.applied,
        themes = { { id = "black", title = L["Black"], style = { ["surface.panel.fill"] = { 0, 0, 0 } } } } })
    if not themes then return nil, why end
    return type(themes.SettingsTab) == "function" and themes or nil
end
-- Color a window's options: the player's theme, or black without themes.
function N.Styled(options)
    if N.themes then options.style = N.themes.Style() else options.rgb, options.popupRgb = { 0, 0, 0 }, { 0, 0, 0 } end
    return options
end

-- The shared close button, or nil when the provider only knows the older ones.
function N.CloseStyle(lib) return lib.NewTitleControls and "glyph" or nil end

-- The style and fill of the status window: theme colors, but its own opacity and size. Nil without themes.
function N.PanelStyle()
    if not N.themes then return end
    local style = N.themes.Style({ look = false })
    return style, style["surface.panel.fill"] or style.surface or { .055, .059, .067 }
end

-- Answers the "keep-item" question of addons that sell, delete or mail items (LibThatThat docs/MESSAGES.md).
-- keep(id) -> true (and "buy" when it is only bought, not watched), false or nil. Returns nil and why when this provider has no messages.
function N.Answer(keep)
    local lib, why = ns.LTTProvider(21, "RegisterMessages")
    if not lib then return nil, why end
    local bus, failed = lib.RegisterMessages("ClosestVendor")
    if not bus then return nil, failed end
    return bus.Answer("keep-item", function(question)
        local id = type(question) == "table" and question.itemID
        if type(id) ~= "number" then return nil end
        local kept, buy = keep(id)
        if kept then return { keep = true, reason = buy and L["You buy this at merchants"] or L["A supply you watch"] } end
        if kept == false then return { keep = false } end
    end)
end

-- env: saved (account table), log(text). Returns nil and why when this provider has no shared notices.
function N.New(env)
    local lib, why = ns.LTTProvider(21, "RegisterNotices", "CapturePosition")
    if not lib then return nil, why end
    local source, state = lib.RegisterNotices("ClosestVendor", {
        title = L["Closest Vendor"], saved = env.saved, category = "supplies", icon = N.ICON })
    if not source then return nil, state end
    if not (source.SettingsTab and source.Look and source.SetLook) then source.Release() return nil, "SettingsTab" end
    if state then env.log("shared notices: saved settings are read-only: " .. state) end
    local self = {}

    -- Follow the active profile. pos and cfg hold its old toast, moved over once; nil scope
    -- (test settings, or no profile) uses a set of its own and moves nothing.
    function self.Join(scope, pos, cfg)
        source.SetScope(scope or "Closest Vendor test")
        if not scope then return end
        local spot, failed = old(lib, pos, cfg)
        if failed then env.log("FAILED: old notice place not read: " .. tostring(failed)) return end
        local moved, reason = source.Migrate(spot)
        if moved then env.log(spot and "shared notices: old place and look kept" or "shared notices: joined the shared stack")
        elseif reason ~= "migrated" then env.log("FAILED: old notice place not moved: " .. tostring(reason)) end
    end

    -- note: { type, title, detail, temporary }. True when accepted; a muted notice is accepted too.
    function self.Show(note, sound, seconds)
        local ok, reason = source.Send({ type = note.type, title = escaped(note.title), detail = escaped(note.detail),
            duration = seconds or 5, sound = sound, temporary = note.temporary })
        if ok then
            env.log("notice: " .. note.type .. (reason and " " .. reason or ""))
            return true
        end
        env.log("FAILED: notice not shown: " .. note.type .. " " .. tostring(reason))
    end
    function self.Cancel() source.Cancel() end
    -- Profile changes: copy the settings of another profile to the active one, or forget one (the active one).
    function self.Copy(from) source.CopyScope(from) end
    function self.Forget(scope) source.ForgetScope(scope) end
    -- Is the addon in the stack of all compatible addons? A look change then changes them all.
    function self.InStack() return source.Look().shared == true end
    self.Look, self.SetLook, self.SettingsTab = source.Look, source.SetLook, source.SettingsTab
    return self
end
