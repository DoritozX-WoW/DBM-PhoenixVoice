-- First occurrence estimates only. The built-in berserk timer stays in DBM.
local _, ns = ...
local function present(objects, id)
    for _, obj in ipairs(objects or {}) do
        if tonumber(obj.spellId) == id then return true end
    end
end

function ns.attachOpeners(um)
    if not (um and um.OnLimitedCombatStart) then return end
    -- Defer to future stock timers/warnings for the same spell.
    local timers = {}
    local function add(seconds, id, color)
        if um.NewNextTimer and not present(um.timers, id) then
            timers[#timers+1] = {seconds, um:NewNextTimer(seconds, id, nil, nil, nil, color)}
        end
    end
    add(10.7, 1295903, 5)
    add(15.9, 1296016, 3)
    add(30.1, 1295719, 2)
    local soak
    if um.NewSpecialWarningSoak and not present(um.specwarns, 1295903) then
        soak = um:NewSpecialWarningSoak(1295903, nil, nil, nil, 1, 2, nil, nil, "gathershare")
    end
    if #timers == 0 and not soak then return end
    hooksecurefunc(um, "OnLimitedCombatStart", function(_, delay)
        delay = delay or 0
        for _, entry in ipairs(timers) do
            if delay < entry[1] then entry[2]:Start(entry[1] - delay) end
        end
        if soak and delay < 8 then
            soak:Schedule(8 - delay)
            soak:ScheduleVoice(8 - delay, "gathershare")
        end
    end)
end
