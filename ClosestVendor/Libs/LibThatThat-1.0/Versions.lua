local _, ns = ...
ns.LibThatThatPins = {
    {major="LibThatThat-1.0", minor=14, sha256="3a47386530f27582d15a8d10a259287b20f522233ee6a10e15d812c4cdb2d213", revision="5de0f3eff1ec62d9abef9588ea747061f5dd2f89"},
    {major="CallbackHandler-1.0", minor=8, sha256="24f7342068e0d1b8d38ee1b8c7ceeea625bea079a01f0222e341660c7b104432"},
    {major="AceGUI-3.0", minor=41, sha256="3e67dead580af45abbdfdef8dd7afa3f7dddb77a6d0beaef192410101785fd01"},
    {major="AceGUI-3.0-DropDown-ItemBase", minor=2000, sha256="5687b70a88e42854fa2422b4664625a7517331d288733f33d059527311fb30ae"},
    {major="AceConfigRegistry-3.0", minor=22, sha256="283d4d4e82fed2eff7a440daf0b70cabf77ce2307f642b3e28493eff33dd1578"},
    {major="AceConfigDialog-3.0", minor=93, sha256="cd2d55ad034759e7ee8ae7d1d8777c2df5c9174d4b916d1d551494e47bc2d122"},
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
