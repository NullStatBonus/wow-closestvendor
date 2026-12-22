local _, ns = ...
ns.LibThatThatPins = {
    {major="LibThatThat-1.0", minor=17, sha256="d51258ac28d82bf483713559b97efcb6ad5fbc38b5d70f5e6507382c282797e5", revision="793d01fd8cdda5ee18992f908873db8327a7e2f1"},
    {major="CallbackHandler-1.0", minor=8, sha256="24f7342068e0d1b8d38ee1b8c7ceeea625bea079a01f0222e341660c7b104432", revision="ac3d1225037e0dc74e025a72342c0f7824aae147"},
    {major="AceConfigRegistry-3.0", minor=22, sha256="283d4d4e82fed2eff7a440daf0b70cabf77ce2307f642b3e28493eff33dd1578", revision="ac3d1225037e0dc74e025a72342c0f7824aae147"},
}
-- Look up the current provider at use time, including after a LibStub upgrade.
function ns.LTTProvider(minimum, ...)
    local stub = _G.LibStub
    if type(stub) ~= "table" then return nil, "missing" end
    local ok, lib, minor = pcall(stub.GetLibrary, stub, "LibThatThat-1.0", true)
    if not ok or type(lib) ~= "table" or type(minor) ~= "number" then return nil, "missing" end
    if minor < minimum then return nil, "older" end
    for i = 1, select("#", ...) do
        local method = select(i, ...)
        if type(lib[method]) ~= "function" then return nil, method end
    end
    return lib, minor
end
