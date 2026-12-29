local _, ns = ...
local L, R = ns.L, {}
ns.Report = R

local window, provider
function R.Close()
    if window then pcall(window.Close) end
end

function R.Show(text)
    local lib, minor = ns.LTTProvider(17, "NewCopyWindow")
    if window and (not lib or provider ~= minor) then window.Close(); window = nil end
    if not lib then return false end
    window = window or lib.NewCopyWindow(nil, ns.Notices.Styled({native=true,closeStyle=ns.Notices.CloseStyle(lib)}))
    if not window then return false end
    provider = minor
    local ok, shown, why = pcall(window.Show, "diagnostics", L["Closest Vendor debug report"], text,
        L["Press Ctrl+A to select everything, then Ctrl+C to copy."])
    if ok and shown then R.reason=nil; return true end
    R.reason = ok and why or shown
    if R.reason ~= "busy" then pcall(window.Close); window=nil end
    return false
end
