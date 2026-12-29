package.path = "tests/?.lua;" .. package.path
local H = require("harness")
local eq = H.eq
local ns = H.locale({})
for _, name in ipairs({"Status","Reagents","Supplies","Nav","Presentation","Move","Commands"}) do
    assert(loadfile("ClosestVendor/"..name..".lua"))("ClosestVendor",ns)
end
local P,C = ns.Presentation,ns.Commands
local function cfg()
    return {bagThreshold=2,durThreshold=20,ammoThreshold=200,tradeThreshold=10,reagentThreshold=5,
        hudAlpha=43,hudTextAlpha=38,hudScale=150,hudColor="123456",autoNotice=false,hudRow={}}
end
local c=cfg();P.Migrate(c)
eq(c.notificationStyle,"toast","default toast");eq(c.autoNotice,false,"style migration does not enable")
eq(c.hudAlpha,43,"old background brightness");eq(c.hudTextAlpha,38,"old text brightness")
local repaired=cfg();repaired.toastLocked="off";repaired.toastAlpha=999;repaired.notificationStyle="invalid";P.Migrate(repaired)
eq(P.KEYS["appearance.toast.locked"],nil,"toast has no lock control or public key");eq(repaired.toastAlpha,100,"invalid new appearance falls back");eq(repaired.notificationStyle,"toast","invalid style falls back")
local existing=cfg();existing.notificationStyle="warning";P.Migrate(existing)
eq(existing.notificationStyle,"warning","saved Warning choice survives default change")
local legacy=cfg();P.Migrate(legacy,true)
eq(legacy.notificationStyle,"warning","existing user without a choice keeps Warning")
legacy.notificationStyle="toast";P.Migrate(legacy,true)
eq(legacy.notificationStyle,"toast","existing saved Toast choice retained")
local second=cfg();P.Migrate(second)
for key,e in pairs(P.KEYS) do
    eq(e.scope,"profile","declared scope")
    local before,other=P.Value(c,key),P.Value(second,key)
    for _,bad in ipairs({"", "unknown", "1 extra", "1.5", "-1", "251", "nan"}) do
        C.Run(c,"set "..key.." "..bad)
        eq(P.Value(c,key),before,"invalid value does not mutate "..key)
    end
    C.Run(c,"get "..key.." extra");eq(P.Value(c,key),before,"get surplus read only")
    local good=e.kind=="enum" and "toast" or e.kind=="boolean" and "on" or tostring(C.LIMITS[e.limits][1])
    local out=C.Run(c,"set "..key.." "..good)
    eq(#out,1,"single acknowledgement")
    eq(P.Value(c,key),good,"effective typed value")
    eq(P.Value(second,key),other,"character isolation")
end
local _, readAction=C.Run(c,"get bags.threshold");eq(readAction[1],"read","get never schedules gameplay refresh")
local saved=c.bagThreshold
for _,msg in ipairs({"set", "set bags.threshold", "set cfg.bagThreshold 7", "set bags.threshold 7 extra", "get", "get bags.threshold extra"}) do
    C.Run(c,msg);eq(c.bagThreshold,saved,"malformed command read only")
end
local _,a=C.Run(c,"SETTINGS STATUS-WINDOW");eq(a[2],"status-window","case insensitive page name")
_,a=C.Run(c,"settings notifications");eq(a[2],"notifications","notifications page")
out=C.Run(c,"settings typo")
local ids=out[1]:match("^Unknown page%. Pages: (.+)%.$")
local named=0
for id in ids:gmatch("[^, ]+") do named=named+1;eq(P.PAGES[id]~=nil,true,"a named page opens: "..id) end
for id in pairs(P.PAGES) do named=named-1;eq((", "..ids..","):find(", "..id..",",1,true)~=nil,true,"each page is named: "..id) end
eq(named,0,"each page is named once")
-- /cvn get lists every setting; get and set of one key print the same line; a bad value names the values that fit.
local all=C.Run(c,"get")
local count=0;for _ in pairs(P.KEYS) do count=count+1 end
eq(#all,count,"get lists every setting")
for _,line in ipairs(all) do
    local key,value=line:match("^(%S+) = (.+)$")
    eq(C.Run(c,"get "..key)[1],line,"get prints that line: "..key)
    eq(C.Run(c,"set "..key.." "..value)[1],line,"set prints that line: "..key)
    local bad=C.Run(c,"set "..key.." nope")
    eq(#bad==1 and bad[1]:find("^Wrong value%. Use ")~=nil,true,"wrong value: "..key.." "..bad[1])
    eq(C.Run(c,"get "..key)[1],line,"a wrong value changes nothing: "..key)
    for _,word in ipairs(P.KEYS[key].values or {}) do eq(bad[1]:find(word,1,true)~=nil,true,key.." names "..word) end
end
_,a=C.Run(c,"options");eq(a[2],"home","Home alias")
for kind in pairs(P.KINDS) do _,a=C.Run(c,"preview "..kind);eq(a[2],kind,"preview allowlist") end
local out=C.Run(c,"preview unknown");eq(out[1]:find("hud",1,true)~=nil,true,"kinds listed")
out=C.Run(c,"help bad");eq(out[1]:find("topics",1,true)~=nil,true,"unknown help topic")
-- Position transaction: no persistence until Done; locking and Cancel never write.
local persisted,tentative,locked,finished=5,5,false,0
local move=ns.Move.New({ locked=function()return locked end,stop=function()end,
    placeholder=function()tentative=99 end, apply=function()tentative=persisted end,
    save=function()persisted=tentative end,finish=function()finished=finished+1 end })
eq(move.Begin(),true,"begin");eq(persisted,5,"no tentative save")
move.Cancel();eq(tentative,5,"cancel restores");eq(persisted,5,"cancel does not write")
move.Begin();move.Done();eq(persisted,99,"Done saves")
locked=true;eq(move.Begin(),false,"locked Begin blocked")
locked=false;move.Begin();locked=true;move.Done();eq(persisted,99,"locked mid move cancels")
H.done()
