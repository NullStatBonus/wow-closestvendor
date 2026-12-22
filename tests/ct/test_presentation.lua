local ct=...
-- covers: Notification sound channel
-- covers: Character settings window
ct.test("presentation plan",{
    scenario="presentation",savedVariables={ClosestVendorDB={},ClosestVendorCharDB={}},
    predicts={"cv.s33.1","cv.s33.2","cv.s34.1","cv.s34.2","cv.s34.4","cv.s34.7","cv.s35.1"},
},function(ctx)
    ctx.eq(ctx.entry("external"),"not found","base data")
    ctx.eq(ctx.entry("nav"),ct.client=="forever" and "native" or "chat","client routing")
    ctx.run("start")
    ctx.ok(ctx.entry("version")>=11704,"version")
    ctx.slash("/cvn debug on")
    ctx.reload()
    ctx.ok(ClosestVendorCharDB.realSettings,"restored after reload")
    ctx.slash("/cvn settings sound")
    local o=ctx.ns.Options
    ctx.eq(o.window.id,"appearance","opens Appearance")
    ctx.eq(o.tabs.appearance,"sound","sound opens")
    local picker=o.widgets.sound
    picker.channel.options.set("Master")
    ctx.advance(2)
    ctx.eq(ClosestVendorCharDB.cfg.soundChannel,"Master","channel saved")
    ctx.ok(picker.play:IsEnabled(),"play available")
    ctx.slash("/cvn hud row bags always")
    ctx.eq(ClosestVendorCharDB.cfg.hudRow.bags,"always","bag row")
    ctx.slash("/cvn settings restock")
    ctx.eq(o.window.id,"restock","restock opens")
    ctx.slash("/cvn testsettings off")
    ctx.eq(ClosestVendorCharDB.realSettings,nil,"settings restored")
end)
