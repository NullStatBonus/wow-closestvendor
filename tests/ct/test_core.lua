local ct = ...
-- CheckThat resolves the "npc" unit from trade.partner for both windows.
local function npc(id,name)
    return {partner={name=name,guid="Creature-0-4372-0-55-"..id.."-0000A1B2C3",faction="Alliance"}}
end
local function logged(text)
    for _,entry in ipairs(ClosestVendorCharDB.log.entries) do
        if entry.msg:find(text,1,true) then return true end
    end
    return false
end

-- covers: Core plan proves the foundation
ct.test("core journey", {
    scenario="core",savedVariables={ClosestVendorDB={},ClosestVendorCharDB={}},
    predicts={"cv.s0.1","cv.s0.2","cv.s0.3","cv.s0.4",ct.client=="era" and "cv.s1.2" or "cv.s1.1",
        "cv.s1.3","cv.s1.5","cv.s2.5","cv.s2.7","cv.s6.2","cv.s6.3"},
    state={
        player={faction="Alliance"}, location={mapID=1453,x=0.5,y=0.5},
        bags={[0]={size=21,slots={{id=117,count=7}}}},
    },
},function(ctx)
    ctx.run("start")
    ctx.eq(ctx.entry("external"),"not found","base data")
    ctx.eq(ctx.entry("nav"),ct.client=="forever" and "native" or "chat","client routing")
    ctx.ok(ctx.entry("version")>=11703,"version")
    ctx.same(ctx.ns.Adapter.skills(),{},"no player skills required")
    ctx.slash("/cvn debug on")
    ctx.slash("/cvn buy off")
    ctx.slash("/cvn ammo off")
    ctx.eq(ClosestVendorCharDB.cfg.ammoBuyEnabled,false,"buying off")
    for _,key in ipairs({"supplies","reagents","trade","dur"}) do ctx.slash("/cvn "..key.." off") end
    ctx.eq(ClosestVendorCharDB.cfg.durEnabled,false,"isolated")
    ctx.reload()
    ctx.ok(ClosestVendorCharDB.realSettings,"test settings persisted")
    ctx.slash(ct.client=="forever" and "/cvn nav native" or "/cvn nav auto")
    ctx.slash("/cvn bags 2")
    ctx.slash("/cvn bags 200")
    ctx.advance(2)
    ctx.eq(ctx.entry("active"),"sell","sell request")
    ctx.click(ctx.ns.Decisions.Current().confirm)
    ctx.ok(logged("bags low"),"low bag row")
    ctx.ok(logged("accepted: "),"route accepted")
    ctx.character({trade=npc(999001,"Test Merchant"),merchant={canRepair=true}})
    ctx.eq(ctx.entry("learned","vendors",999001),true,"merchant learned")
    ctx.character({merchant=false,trade=false})
    ctx.slash("/cvn bags 2")
    ctx.reload()
    ctx.advance(2)
    ctx.eq(ctx.entry("learned","vendors",999001),true,"merchant persisted")
    ctx.eq(ClosestVendorCharDB.cfg.bagThreshold,2,"threshold restored")
    ctx.character({trade=npc(999002,"Test Trainer"),merchant={tradeskillTrainer=true}})
    ctx.character({trainer={open=true,services={{skillLine="Mining",name="Mining",category="available"}}}})
    ctx.eq(ctx.entry("learned","trainers",999002),true,"trainer learned")
    ctx.character({trainer=false,merchant=false,trade=false})
    ctx.slash("/cvn test trainer")
    ctx.click(ctx.ns.Decisions.Current().cancel)
    ctx.ok(logged("question declined: trainer"),"trainer declined")
    -- Exercise the two additional questions offline only.
    ctx.slash("/cvn test repair")
    ctx.ok(logged("question shown: repair,"),"repair target")
    ctx.click(ctx.ns.Decisions.Current().cancel)
    ctx.ok(logged("question declined: repair"),"repair declined")
    ctx.slash("/cvn test food")
    ctx.ok(logged("question shown: supply food,") and logged(", 7 left"),"food target")
    ctx.click(ctx.ns.Decisions.Current().cancel)
    ctx.ok(logged("question declined: supply"),"food declined")
    ctx.character({trade=npc(999001,"Test Merchant"),merchant={canRepair=true}})
    ctx.ok(logged("vendor learned: Test Merchant (npc 999001), unchanged"),"merchant recognized")
    ctx.slash("/cvn testsettings off")
    ctx.eq(ClosestVendorCharDB.realSettings,nil,"settings restored")
end)
