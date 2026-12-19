-- Use the native edit box if the shared copy window cannot be built.
local _, ns = ...

local R = {}
ns.Report = R

local NAME = "ClosestVendorReport"
local frame, window, provider
local L = ns.L

local function sharedReport(text)
    local lib, minor
    if ns.LTTProvider then lib, minor = ns.LTTProvider(14, "NewCopyWindow") end
    if not lib then return false end
    if window and provider ~= minor then window.Close(); window = nil end
    local gui = LibStub("AceGUI-3.0", true) -- LibStub also returns a minor, not copy options.
    window = window or lib.NewCopyWindow(gui)
    provider = minor
    if not window then return false end
    local shown, why = window.Show("diagnostics", L["Closest Vendor debug report"], text,
        L["Press Ctrl+A to select everything, then Ctrl+C to copy."])
    if shown and frame then frame:Hide() end
    R.reason = why
    return shown or why == "busy"
end

local function build()
    local f = CreateFrame("Frame", NAME, UIParent)
    f:SetSize(560, 380)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(true)
    local bg = f:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, 0.85)
    local box = CreateFrame("EditBox", nil, f)
    box:SetMultiLine(true)
    box:SetAutoFocus(false)
    box:SetFontObject(ChatFontNormal)
    box:SetPoint("TOPLEFT", 10, -10)
    box:SetPoint("BOTTOMRIGHT", -10, 10)
    box:SetScript("OnEscapePressed", function() f:Hide() end)
    f.box = box
    tinsert(UISpecialFrames, NAME) -- Escape closes it
    return f
end

function R.Show(text)
    local ok, shown = pcall(sharedReport, text)
    if ok and shown then return true end
    if not ok then R.reason=shown end
    -- A partially constructed Ace window must not cover the working fallback.
    if window then pcall(window.Close); window = nil end
    frame = frame or build()
    frame.box:SetText(text)
    frame.box:HighlightText()
    frame:Show()
    frame.box:SetFocus()
    return true
end
