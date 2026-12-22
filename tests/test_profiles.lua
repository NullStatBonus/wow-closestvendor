package.path = "tests/?.lua;" .. package.path
local H=require("harness")
local ns=H.locale({})
for _,name in ipairs({"Commands","Profiles"}) do
    assert(loadfile("ClosestVendor/"..name..".lua"))("ClosestVendor",ns)
end
local eq=H.eq
local db,alice,bob={},"Alice - Realm","Bob - Realm"
local function settings(n)
    return {cfg={x=n,nested={}},hud={x=n},toast={y=n}}
end
local changes=0
local function mount(char,key,first)
    return ns.Profiles.New(db,char,key,first,function(c) c.x=c.x or 2 end,
        function() end,function() changes=changes+1 end)
end
local a=settings(41)
local ref=a.cfg
local p=mount(a,alice,false)
eq(p.read().active,alice,"upgrade personal")
eq(p.apply("switch","Default",alice),true,"switch")
eq(a.cfg,ref,"stable ref")
eq(a.cfg.x,2,"new shared defaults")
a.cfg.x=22
p.save()
local b=settings(90)
local q=mount(b,bob,true)
eq(b.cfg.x,22,"new character shares Default")
a.cfg.x=24
eq(p.apply("switch",alice,"Default"),true,"restore")
eq(db.settingsProfiles.saved.Default.cfg.x,24,"last edit saved on switch")
eq(a.cfg.x,41,"restore value")
eq(a.toast.y,41,"restore toast")
eq(a.hud.x,41,"restore tracker")
eq(p.apply("create","Raid",alice),true,"new")
eq(a.cfg.x,2,"factory defaults")
eq(p.apply("copy",alice,"Raid"),true,"copy")
a.cfg.nested.y=5
eq(db.settingsProfiles.saved[alice].cfg.nested.y,nil,"deep copy")
eq(p.apply("reset","Raid","Raid"),true,"reset")
eq(a.cfg.x,2,"reset value")
for _,name in ipairs({""," Raid","raid","Default","Test settings",alice,"|c",("x"):rep(51)}) do
    eq(p.apply("create",name,"Raid"),false,"reject invalid or reserved")
end
eq(q.apply("delete","Raid","Default"),false,"assigned elsewhere")
eq(q.apply("delete",alice,"Default"),false,"protected personal")
eq(p.apply("switch","Default","Raid"),true,"leave named")
eq(p.apply("delete","Raid","Raid"),false,"stale origin")
eq(p.apply("delete","Raid","Default"),true,"unused")
eq(p.apply("switch","Raid","Default"),false,"deleted")
eq(changes,6,"one refresh per settings swap")
local test=settings(1)
test.realSettings=settings(42)
local t=mount(test,"Test - Realm",false)
eq(t.read(),nil,"locked")
eq(t.apply("create","Bad","Test - Realm"),false,"locked write")
t.save()
eq(db.settingsProfiles.saved["Test - Realm"].cfg.x,42,"stash migrates instead of temporary values")
eq(test.cfg.x,1,"temporary values remain live")
local backup=db.settingsProfiles
db.settingsProfiles={}
eq(q.apply("reset","Default","Default"),false,"replaced owner")
db.settingsProfiles=backup
local bad=settings(6)
db.settingsProfiles.saved[alice]="corrupt"
db.settingsProfiles.assigned[alice]=alice
eq(mount(bad,alice,false),nil,"invalid profile locks management")
eq(bad.cfg.x,6,"retain last working settings")
local badStore=db.settingsProfiles
db.settingsProfiles=false
eq(mount(b,bob,false),nil,"preserve invalid storage")
eq(db.settingsProfiles,false,"no silent replacement")
db.settingsProfiles=badStore
local escaped={cfg={},hud={},toast={}}
local name="A|B"
db.settingsProfiles.assigned[bob]=name
db.settingsProfiles.saved[name]=escaped
eq(mount(b,bob,false).scope(),"Profile: A||B","literal profile header")
H.done()
