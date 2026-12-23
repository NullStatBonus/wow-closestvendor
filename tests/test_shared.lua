-- Load the actual embed before and after another provider. LibStub keeps the newest minor.
package.path = "tests/?.lua;" .. package.path
local eq = require("harness").eq
local root = "ClosestVendor/Libs/LibThatThat-1.0/"
local function load(order)
    local ns, env = {}, setmetatable({}, {__index=_G})
    env._G=env
    local function run(path)
        local chunk=assert(loadfile(path))
        setfenv(chunk,env)
        chunk("ClosestVendor",ns)
    end
    run("ClosestVendor/Libs/LibStub/LibStub.lua")
    run(root.."Versions.lua")
    local stub=env.LibStub
    local function peer(minor)
        local provider=stub:NewLibrary("LibThatThat-1.0",minor)
        if provider then provider.NewSoundPicker=function() return minor end end
    end
    if order then peer(order) end
    run(root.."LibThatThat-1.0.lua")
    return ns,peer
end

local ns,peer=load(16)
local lib,minor=ns.LTTProvider(14,"NewTracker","NewSoundPicker")
eq(minor,20,"upgrade older peer")
eq(type(lib.NewTracker),"function","active tracker")
peer(16)
eq(ns.LTTProvider(16,"NewProfilesPage"),lib,"older peer loaded later leaves the active provider intact")
peer(21)
eq(ns.LTTProvider(14,"NewSoundPicker").NewSoundPicker(),21,"later newer peer wins")
eq(lib.VersionReport(ns.LibThatThatPins):find("embedded=20 active=21 status=newer",1,true)~=nil,true,"report reads active provider")
ns=load(21)
eq(ns.LTTProvider(14,"NewSoundPicker").NewSoundPicker(),21,"do not downgrade newer peer")
eq(ns.LTTProvider(14,"NewTracker"),nil,"reject missing methods")

-- The package has one presentation path.
local files=assert(io.popen("ls ClosestVendor/*.lua"))
for path in files:lines() do
    local file=assert(io.open(path))
    local code=file:read("*a")
    file:close()
    for _, forbidden in ipairs({"AceGUI", "StaticPopup", "EnableKeyboard", "UIDropDownMenu"}) do
        eq(code:find(forbidden,1,true),nil,path.." avoids "..forbidden)
    end
    eq(code:match(":Create%s*%("),nil,path.." does not create Ace widgets")
    eq(code:match("AceConfigDialog%-3%.0"),nil,path.." does not open a second Ace dialog")
end
files:close()
require("harness").done()
