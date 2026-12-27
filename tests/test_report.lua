package.path="tests/?.lua;"..package.path
local H=require("harness")
local eq=H.eq
local ns=H.locale({})
local active,fail,shown,closed,count=17,nil,nil,0,0
function ns.LTTProvider(minimum)
    if minimum>active then return nil,"older" end
    return {NewCopyWindow=function(gui,opts)
        eq(gui,nil,"native only")
        eq(opts.native,true,"native mode")
        count=count+1
        return {Close=function()closed=closed+1 end,Show=function(kind,title,text,hint)
            if fail then error("unavailable") end
            eq(kind,"diagnostics","owner")
            eq(title,"Closest Vendor debug report","title")
            eq(hint:find("Ctrl+C",1,true)~=nil,true,"copy instructions")
            shown=text
            return true
        end}
    end},active
end
assert(loadfile("ClosestVendor/Notices.lua"))("ClosestVendor",ns)
assert(loadfile("ClosestVendor/Report.lua"))("ClosestVendor",ns)
eq(ns.Report.Show("first"),true,"opens")
ns.Report.Show("second")
eq(shown,"second","fresh snapshot")
eq(count,1,"one controller")
fail=true
eq(ns.Report.Show("third"),false,"failed show")
eq(closed,1,"retire broken controller")
fail=false
eq(ns.Report.Show("retry"),true,"explicit retry")
eq(shown,"retry","current snapshot only")
active=16
eq(ns.Report.Show("older"),false,"no fallback")
eq(closed,2,"close on provider loss")
H.done()
