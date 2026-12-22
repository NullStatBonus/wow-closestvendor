local ct=...
-- covers: KeepThat profile management
ct.test("profiles plan",{
    scenario="profiles",savedVariables={ClosestVendorDB={},ClosestVendorCharDB={}},
    predicts={"cv.s36.1","cv.s36.2","cv.s37.1","cv.s38.1"},
},function(ctx)
    ctx.eq(ctx.entry("external"),"not found","base data")
    ctx.eq(ctx.entry("nav"),ct.client=="forever" and "native" or "chat","client routing")
    ctx.run("start")
    ctx.ok(ctx.entry("version")>=11705,"version")
    ctx.slash("/cvn debug on")
    ctx.reload()
    ctx.ok(ClosestVendorCharDB.realSettings,"restored after reload")
    ctx.slash("/cvn settings profiles")
    ctx.eq(ctx.ns.Options.window.profiles.groups[1]:IsShown(),false,"profiles locked")
    ctx.slash("/cvn testsettings off")
    ctx.eq(ClosestVendorCharDB.realSettings,nil,"settings restored")
end)
