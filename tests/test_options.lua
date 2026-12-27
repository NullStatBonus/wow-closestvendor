package.path = "tests/?.lua;" .. package.path
local H, fake = require("harness"), require("fake_ace")
local eq = H.eq
local function boot(opts, class, cfg)
    local stub, rec = fake.new(opts)
    local env = setmetatable({LibStub = stub}, {__index = _G})
    local ns = H.locale({})
    ns.LTTProvider=function(_,method)
        if method=="NewSettingsRegistry" then return {NewSettingsRegistry=function()
            local reg=stub("AceConfigRegistry-3.0")
            if reg then return {
                Register=function(...) return pcall(reg.RegisterOptionsTable,reg,...) end,
                Notify=function(app) reg:NotifyChange(app) end,
            } end
        end} end
        if method=="NewProfilesPage" then return {
            NewProfilesPage=function(host)
                rec.readProfile=host.read
                return {id="profiles",render=function() end}
            end,
        } end
        if method=="NewSettingsWindow" then return {
            NewTabbedPage=function(p) p.render=function() end;return p end,
            NewFeaturePage=function() return function() end end,
            NewFormPage=function(p) p.render=function() end;return p end,
            NewSettingsWindow=function(host)
            rec.host=host
            return {Open=function(id)
                for _,page in ipairs(host.pages) do
                    if page.id==id then assert(page.render and not page.path);rec.page=id;return true end
                end
            end}
        end} end
    end
    for _, name in ipairs({"Reagents","Supplies","Nav","Status","Presentation","Commands","Shared","Options"}) do
        local chunk = assert(loadfile("ClosestVendor/"..name..".lua")); setfenv(chunk,env); chunk("ClosestVendor", ns)
    end
    cfg = cfg or {bagThreshold=2,bagEnabled=true,hudAlpha=37,hudRow={},suppliesEnabled=true,reagentsEnabled=true}
    ns.Presentation.Migrate(cfg)
    local changes=0
    local picker
    local panel = ns.Options.Register(cfg,{},function() changes=changes+1 end,class or "MAGE",
        function(r,g,b,fn) picker={r,g,b,fn} end)
    return ns,rec,cfg,panel,function() return changes end,function() return picker end
end
local ns,r,c,p,changed,picker=boot()
eq(p,ns.Options.APP,"namespaced app")
eq(r.defaultSize,nil,"shared settings own window dimensions")
local pages=r.tree.args
local names={"home","restock","navigation","appearance","advanced","about"}
for i,k in ipairs(names) do eq(pages[k].order,i,"landmark order"); eq(pages[k].args.scope,nil,"scope not repeated on pages") end
eq(r.tree.name,"Closest Vendor","title contains only the addon name")
eq(pages.appearance.childGroups,"tab","Appearance separates dense surfaces into tabs")
eq(pages.appearance.args.hud.inline,nil,"Status window has its own tab")
eq(pages.appearance.args.notices.order..","..pages.appearance.args.hud.order,"1,2","two tabs: Notifications, Status window")
eq(pages.appearance.args.toast,nil,"no separate Toast tab")
eq(pages.about.args.title.fontSize,"large","About matches KT title hierarchy")
eq(pages.about.args.version.fontSize,"small","About version is secondary")
do
    local keys={}; for k in pairs(pages.about.args) do keys[#keys+1]=k end; table.sort(keys)
    eq(table.concat(keys,","),"gap0,purpose,title,version","About shows only name, version and purpose")
end
local function checkWidths(args)
    for _,opt in pairs(args) do
        if opt.type=="select" then
            eq(type(opt.width),"number","dropdown width fits content instead of stretching")
            eq(opt.width>=1.5 and opt.width<=2.2,true,"dropdown labels and choices have bounded room")
        elseif opt.type=="range" or opt.type=="execute" then eq(opt.width,1.5,"sliders and buttons use KT compact widths")
        elseif opt.type=="toggle" then eq(opt.width,"full","checkbox labels retain readable rows") end
        if opt.args then checkWidths(opt.args) end
    end
end
checkWidths(pages)
local R=pages.restock.args
eq(R.ammo.order..","..R.reagents.order..","..R.supplies.order,"1,2,3","Restock holds Ammo, Reagents and Supplies")
pages.ammo,pages.reagents,pages.supplies,pages.sound=R.ammo,R.reagents,R.supplies,pages.appearance.args.sound
eq(pages.sound.order,3,"Sound is the third Appearance tab")
for _,k in ipairs({"vendorMode","vendorPrefer","autoNotice","bagEnabled","ammoEnabled","suppliesEnabled"}) do
    eq(pages.home.args[k]~=nil,true,"critical switch on Home: "..k)
end
eq(pages.navigation.args.vendorMode,nil,"no second destination control on Navigation")
eq(pages.appearance.args.notices.args.autoNotice,nil,"On-screen notice is on Home, not Appearance")
for _,key in ipairs({"home","restock","ammo","reagents","supplies","navigation","appearance","sound","advanced"}) do
    local intro=pages[key].args.intro.name
    eq(type(type(intro)=="function" and intro() or intro),"string","page explains its purpose: "..key)
    eq(pages[key].args.intro.order,0,"intro comes first; Ace sorts negative orders last")
end
for _,key in ipairs({"notices","hud"}) do
    eq(type(pages.appearance.args[key].args.intro.name),"string","Appearance tab has context: "..key)
end
eq(pages.ammo.args.buyingHelp.order<pages.ammo.args.ammoBuyEnabled.order,true,"purchase consequence is shown before decision")
eq(pages.reagents.args.buyingHelp.name:find("without confirmation",1,true)~=nil,true,"automatic buying consequence visible")
eq(pages.appearance.args.notices.args.styleHelp.name:find("does not change your settings",1,true)~=nil,true,"safe preview meaning visible")
eq(pages.advanced.args.debugHelp.name:find("Repeat the problem",1,true)~=nil,true,"diagnostic workflow explained")
local bag=pages.home.args["bags.threshold"]
bag.set(nil,4);eq(c.bagThreshold,4,"shared setter writes storage");eq(changed(),1,"refresh")
ns.Commands.Run(c,"set bags.threshold 7");eq(bag.get(),7,"CLI/UI parity")
bag.set(nil,201);eq(c.bagThreshold,7,"UI shares validation")
c.bagEnabled=false;eq(bag.disabled(),true,"dependent disabled")
local hud=pages.appearance.args.hud.args
local toast=pages.appearance.args.notices.args
eq(hud["appearance.hud.locked"].order<hud["appearance.hud.scale"].order,true,"lock first")
eq(hud["appearance.hud.background-opacity"].get(),37,"old alpha retained")
for key in pairs(toast) do eq(key:find("appearance.toast",1,true),nil,"notices have no look of their own") end
eq(toast.move,nil,"and no place of their own")
local runs={};ns.Options.Run=function(cmd) runs[#runs+1]=cmd end
hud.preview.func();eq(runs[1],"preview hud","preview action")
toast.preview.func();eq(runs[#runs],"preview notice","one notification preview")
eq(toast.remindSound,nil,"no sound control on Appearance")
local beforeSound=#runs;pages.sound.args.remindSound.set(nil,"none");eq(c.remindSound,"none","one notification sound, on the Sound page")
eq(pages.supplies.args.remindSound,nil,"no second sound control on Supplies")
eq(#runs,beforeSound,"choosing a sound is silent")
local channel=pages.sound.args.soundChannel
eq(channel.get(),"SFX","default client route")
eq(c.soundChannel,nil,"no migration on read")
channel.set(nil,"Music");eq(c.soundChannel,"Music","channel saved")
channel.set(nil,"oops");eq(c.soundChannel,"Music","invalid channel ignored")
do
    -- Find supplies: one standard input, last on Home, that runs /cvn find and saves nothing.
    local f=pages.home.args.findSupplies
    eq(f.type,"input","Find supplies is a standard text input")
    eq(f.name,"Item name or link","the input says what to type")
    eq(pages.home.args.findHeading.name,"Find supplies","the section is labeled Find supplies")
    local lastControl=0
    for k,opt in pairs(pages.home.args) do
        if k~="findSupplies" and (opt.type=="toggle" or opt.type=="select" or opt.type=="range") and opt.order>lastControl then lastControl=opt.order end
    end
    eq(f.order>lastControl,true,"warning choices come before Find supplies")
    local before,n=changed(),#runs
    eq(f.get(),"","the box starts empty")
    f.set(nil,"Melon Juice")
    eq(runs[#runs],"find Melon Juice","submitting runs the find command")
    f.set(nil,"   ")
    f.set(nil,"")
    eq(#runs,n+1,"empty text runs nothing")
    eq(changed(),before,"Find supplies saves nothing and refreshes nothing")
end
do
    local v = pages.sound.args.remindSound.values
    eq(type(v),"function","sound choices are read when the dropdown opens")
    eq(v().whisper..","..tostring(v()["lsm:Bell"]),"Whisper ping,nil","built-ins only without sound packs")
    ns.Supplies.media={list=function() return {"Bell"} end}
    eq(v()["lsm:Bell"],"Bell (sound pack)","a pack that loads later is listed")
    ns.Supplies.media=nil; c.remindSound="lsm:Gone"
    eq(v()["lsm:Gone"],"Gone (sound pack)","a saved but missing sound still shows by name")
    c.remindSound="none"
end
c.notificationStyle="toast";eq(toast.shared.hidden(),false,"Shared notices offered for Toast")
eq(toast.shared.disabled(),true,"but not without shared notices")
local opened=0;ns.Options.OpenNotices=function() opened=opened+1 end
eq(toast.shared.disabled(),false,"available");toast.shared.func();eq(opened,1,"opens the shared window")
eq(toast.warningLook.hidden(),true,"no Warning note for Toast")
c.notificationStyle="warning";eq(toast.shared.hidden(),true,"Shared notices hidden for Warning")
eq(toast.warningLook.hidden(),false,"Warning explains why")
c.notificationStyle="toast"
local moved;ns.Options.Move=function() moved=true end;hud.move.func();eq(moved,true,"the status window can move")
local color=hud.color;color.func();local pick=picker();pick[4](1,0,.5);eq(c.hudColor,"ff0080","guarded picker callback")
pick[4](pick[1],pick[2],pick[3]);eq(c.hudColor,"000000","cancel restores original")
ns.Options.Register(c,{},function()end,"MAGE");eq(r.registrations,1,"no duplicate registration")
ns.Options.Open(p);eq(r.page,"home","default Home");eq(r.host.app,p,"opens through LTT")
ns.Options.Open(p,"appearance");eq(r.page,"appearance","explicit page")
ns.Options.Open(p,"ammo");eq(r.page,"restock","a Restock tab opens by its own name");eq(ns.Options.tabs.restock,"ammo")
ns.Options.Open(p,"sound");eq(r.page,"appearance","the Sound tab opens by name");eq(ns.Options.tabs.appearance,"sound")
eq(r.host.personalProfiles,true,"personal profile display")
eq(r.host.formLayout.headings,"rule","section headings")
eq(r.host.formLayout.actions,"flow","inline actions")
eq(r.host.formLayout.maxWidth,600,"form width")
eq(#r.host.pages,7,"one route per sidebar heading")
eq(r.host.pages[5].id,"advanced","advanced before profiles")
eq(r.host.pages[6].id,"profiles","profiles available without storage")
eq(r.host.pages[7].id,"about","about remains last")
eq(r.readProfile(),nil,"locked without a profile store")
for _,page in ipairs(r.host.pages) do
    eq(page.sub,nil,"the sidebar has no duplicate tab links")
    if page.tabs then
        local expected=page.id=="appearance" and "notifications,status-window,sound" or "ammo,reagents,supplies"
        eq(page.tabs[1].id..","..page.tabs[2].id..","..page.tabs[3].id,expected,page.id.." tab order")
    end
end
eq(r.categories,0,"no second Ace settings UI")
-- Reagent toggles name the item in the player's language when the game has it, English before.
do
    local args = r.tree.args.restock.args.reagents.args
    local t = args.item17020
    eq(args.itemsHeading.order<t.order and args.itemsHeading.order>args.reagentThreshold.order,true,"item choices have a separate heading")
    c.reagentsEnabled=false
    c.reagentBuyEnabled=true
    eq(t.disabled(),false,"items still used for purchases")
    eq(args.reagentThreshold.disabled(),true,"warning threshold independent")
    eq(args.reagentBuyTarget.disabled(),false,"buy target independent")
    c.reagentBuyEnabled=false
    eq(t.disabled(),true,"both off")
    c.reagentsEnabled=true
    eq(t.disabled(),false,"items still used for warnings")
    eq(args.reagentBuyTarget.disabled(),true,"buying still off")
    eq(type(t.name), "function", "reagent label is computed when shown")
    eq(t.name(), "Reagent: Arcane Powder", "English until the game has the name")
    ns.Options.itemName = function(id) return id == 17020 and "Arkanpulver" or nil end
    eq(t.name(), "Reagent: Arkanpulver", "the game's name once loaded")
    ns.Options.itemName = nil
end
ns,r=boot({noNative=true});eq(ns.Options.Open(ns.Options.APP),true,"standalone without native API")
ns,r,c,p=boot({missing=true});eq(p,nil,"missing libraries tolerated");eq(ns.Options.Open(p),false,"missing libraries fail clearly")
ns,r,c,p=boot({failRegister=true});eq(p,nil,"failed registration tolerated")
ns,r=boot({},"WARRIOR");eq(r.tree.args.appearance.args.hud.args.rowreagents.disabled,true,"irrelevant row disabled")
-- Food and water settings (spec food-and-water): every class sees the food controls, and only a class
-- that uses mana sees the water controls (Supplies.UsesMana, as the water warning itself).
do
    local function supplies(class) local _,rr=boot({},class); return rr.tree.args.restock.args.supplies.args end
    local w,m=supplies("WARRIOR"),supplies("MAGE")
    eq(w.foodEnabled~=nil and w.foodThreshold~=nil,true,"a warrior sees the food controls")
    eq(w.waterEnabled==nil and w.waterThreshold==nil,true,"a warrior uses no mana, so no water controls")
    eq(m.waterEnabled~=nil and m.waterThreshold~=nil,true,"a mage uses mana, so the water controls show")
    -- Pet food settings (spec pet-food): the pet food controls show to hunters only.
    local h=supplies("HUNTER")
    eq(h.petFoodEnabled~=nil and h.petFoodThreshold~=nil,true,"a hunter sees the pet food controls")
    eq(m.petFoodEnabled==nil and m.petFoodThreshold==nil,true,"a mage sees no pet food controls")
    eq(w.petFoodEnabled==nil,true,"a warrior sees no pet food controls")
end
-- Validate the actual option table using the bundled upstream implementation.
dofile("ClosestVendor/Libs/LibStub/LibStub.lua")
dofile("ClosestVendor/Libs/CallbackHandler-1.0/CallbackHandler-1.0.lua")
dofile("ClosestVendor/Libs/AceConfig-3.0/AceConfigRegistry-3.0/AceConfigRegistry-3.0.lua")
LibStub("AceConfigRegistry-3.0"):ValidateOptionsTable(r.tree,"ClosestVendor")
H.done()
