-- Account profiles hold settings and positions only. Live tables belong to the character.
local _, ns = ...
local L = ns.L
local P = {}
ns.Profiles = P

local function valid(profile)
    return type(profile)=="table" and type(profile.cfg)=="table"
        and type(profile.hud)=="table" and type(profile.toast)=="table"
end

local function snapshot(source)
    local result={cfg={},hud={},toast={}}
    ns.Commands.LoadSettings(result,source)
    return result
end

function P.New(db,char,character,first,normalize,before,after,removed)
    if not character then
        return nil,L["Could not identify this character. Reload the interface and try again."]
    end
    local store=db.settingsProfiles
    if store==nil then store={saved={},assigned={}} end
    if type(store)~="table" or type(store.saved)~="table" or type(store.assigned)~="table" then return end
    local saved,assigned=store.saved,store.assigned
    local active=assigned[character]
    local real=char.realSettings or char
    if not valid(real) then return end
    if active==nil then
        active=first and "Default" or character
        -- An unassigned personal save is ambiguous. Never overwrite either copy.
        if not first and saved[active]~=nil then return end
    elseif type(active)~="string" or not valid(saved[active]) then return end
    if saved[active]~=nil then
        if not valid(saved[active]) then return end
        ns.Commands.LoadSettings(real,saved[active])
    end
    normalize(real.cfg,true)
    saved[active]=snapshot(real)
    assigned[character]=active
    db.settingsProfiles=store

    local api={}
    function api.kind()
        if char.realSettings then return "test" end
        if active==character then return "character" end
        return active=="Default" and "default" or "named"
    end
    -- The profile that shared notices follow; nil while test settings are on.
    function api.key() if not char.realSettings then return active end end
    function api.scope(display)
        if char.realSettings then return L["Test settings"] end
        local shown=display and display(active,character,saved)
        return L["Profile: %s"]:format(shown or (active:gsub("|","||")))
    end
    local function current()
        return db.settingsProfiles==store and store.saved==saved and store.assigned==assigned
            and assigned[character]==active and valid(saved[active])
    end
    function api.save()
        if current() then
            saved[active]=snapshot(char.realSettings or char)
        end
    end
    local function protected(key)
        if key=="Default" or key==character or assigned[key] then return true end
        for _,name in pairs(assigned) do if key==name then return true end end
    end
    function api.read()
        if char.realSettings ~= nil then return nil,L["Profile changes are unavailable while test settings are on."] end
        if not current() then return nil,L["Profile management is unavailable."] end
        local names,deletable={},{}
        for key,value in pairs(saved) do
            if type(key)=="string" and valid(value) then
                names[#names+1]=key
                if not protected(key) then deletable[key]=true end
            end
        end
        return {owner=store,character=character,active=active,names=names,deletable=deletable}
    end
    function api.apply(op,key,from)
        local state,why=api.read()
        if not state then return false,why end
        local stale=L["Profile changed. Select it again."]
        if from~=active or type(key)~="string" then return false,stale end
        if op=="delete" then
            if not state.deletable[key] then return false,stale end
            saved[key]=nil
            if removed then removed(key) end
            return true
        end
        local target=active
        local source
        if op=="create" then
            local lower=key:lower()
            if not key:match("%S") or key:find("[|%c]") or key:find(" - ",1,true)
                or key:match("^%s") or key:match("%s$") or select(2,key:gsub("[^\128-\191]",""))>50
                or lower=="default" or lower=="test settings" or lower=="closest vendor test"
                or lower==L["Test settings"]:lower() then return false,L["Choose another profile name."] end
            for name in pairs(saved) do
                if type(name)=="string" and name:lower()==lower then return false,L["Choose a unique profile name."] end
            end
            target=key
        elseif op=="switch" or op=="copy" then
            if key==active then return false,stale end
            source=saved[key]
            if not valid(source) and (source~=nil or op=="copy" or (key~=character and key~="Default")) then
                return false,stale
            end
            if op=="switch" then target=key end
        elseif op~="reset" or key~=active then return false,stale end
        local nextSettings=source and snapshot(source) or {cfg={},hud={},toast={}}
        normalize(nextSettings.cfg,source~=nil)
        before()
        if target~=active then api.save() end
        ns.Commands.LoadSettings(char,nextSettings)
        active,assigned[character],saved[target]=target,target,nextSettings
        after(op,key)
        return true
    end
    return api
end
