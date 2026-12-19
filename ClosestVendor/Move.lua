-- A position transaction. Only Done writes; Cancel restores the live frame from saved state.
local _, ns = ...
local M = {}
ns.Move = M
function M.New(env)
    local self = { active = false }
    local lib = ns.LTTProvider and ns.LTTProvider(14, "NewMove")
    if lib then
        local session
        local move = assert(lib.NewMove({
            owner=env.owner or function() return env end,
            locked=function() return not not env.locked() end,
            preview=function() self.active=true; env.placeholder() end,
            stop=env.stop, candidate=function() return true end, commit=env.save,
            apply=function() self.active=false; env.apply() end,
            finish=env.finish,
        }))
        function self.Begin()
            session=move.Begin()
            return session~=nil
        end
        function self.Cancel() if session then move.Cancel(session);session=nil end end
        function self.Done() if session then move.Done(session);session=nil end end
        return self
    end
    function self.Cancel()
        if not self.active then return end
        env.stop(); self.active = false; env.apply(); env.finish(false)
    end
    function self.Begin()
        if env.locked() then return false end
        self.Cancel(); self.active = true; env.placeholder(); return true
    end
    function self.Done()
        if not self.active then return end
        if env.locked() then self.Cancel(); return end
        env.stop(); env.save(); self.active = false; env.apply(); env.finish(true)
    end
    return self
end
