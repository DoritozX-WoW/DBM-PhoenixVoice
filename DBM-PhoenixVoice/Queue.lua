local _, ns = ...
-- The packager sets this after including the pre-joined CallVoice files.
ns.packed = false

-- Choose one owner for a boss before combat. Current out-of-combat visibility
-- alone is not evidence that an aura will stay readable during the encounter.
local function readable(id)
    if not C_UnitAuras.GetUnitAuraBySpellID then return false end
    if C_UnitAuras.AuraIsPrivate then
        local hidden=C_UnitAuras.AuraIsPrivate(id)
        if (issecretvalue and issecretvalue(hidden)) or hidden then return false end
    end
    if not C_Secrets then return true end
    if C_Secrets.HasSecretRestrictions and C_Secrets.HasSecretRestrictions()==false then return true end
    if not C_Secrets.GetSpellAuraSecrecy then return false end
    local level=C_Secrets.GetSpellAuraSecrecy(id)
    if issecretvalue and issecretvalue(level) then return false end
    return level==((Enum.SecrecyLevel and Enum.SecrecyLevel.NeverSecret) or 0)
end
function ns.queueable(id)
    local ok,result=pcall(readable,id)
    return ok and result==true
end

function ns.makeQueue(notify)
    local frame=CreateFrame("Frame")
    frame:Hide()
    local watched, present, pending = {}, {}, {}
    local untilTime, nextBatch, serial = 0,0,0
    local q={}
    local function reset()
        pending,present,nextBatch={},{},0
        frame:Hide()
    end
    function q.replace(list)
        watched=list
        present={}
        -- Option refreshes also happen in town while a preview is playing.
        for i=#pending,1,-1 do
            if pending[i].item.key then table.remove(pending,i) end
        end
        if next(list) then frame:RegisterEvent("UNIT_AURA") else frame:UnregisterEvent("UNIT_AURA") end
    end
    function q.idle(now) return now>=untilTime and #pending==0 end
    function q.reserve(now,length) untilTime=math.max(untilTime,now+length) end
    function q.add(item)
        serial=serial+1
        if #pending==0 then nextBatch=GetTime()+0.075 end
        pending[#pending+1]={item=item,seq=serial}
        frame:Show()
    end
    local function check(item)
        if not item.key then return true end
        if not DBM:IsEnabled() or DBM.Options.DontPlayPrivateAuraSound or not item.enabled() then return false end
        if C_Secrets and C_Secrets.ShouldSpellAuraBeSecret and C_Secrets.ShouldSpellAuraBeSecret(item.id) then return false end
        if UnitIsDeadOrGhost then
            local dead=UnitIsDeadOrGhost(item.unit)
            if (issecretvalue and issecretvalue(dead)) or dead then return false end
        end
        local a=C_UnitAuras.GetUnitAuraBySpellID(item.unit,item.id)
        if (issecretvalue and issecretvalue(a)) or not a then return false end
        if (issecretvalue and issecretvalue(a.spellId)) or a.spellId~=item.id then return false end
        local t=a.expirationTime
        if issecretvalue and issecretvalue(t) then return false end
        return not t or t==0 or t>GetTime()+0.25
    end
    local function valid(item)
        local ok,res=pcall(check,item)
        return ok and res
    end
    local function observe(item)
        if valid(item) then
            if not present[item.key] then
                present[item.key]=true
                q.add(item)
            end
        elseif present[item.key] then
            present[item.key]=nil
            for i=#pending,1,-1 do
                if pending[i].item.key==item.key then table.remove(pending,i) end
            end
        end
    end
    local function before(a,b)
        if a.item.rank==b.item.rank then return a.seq<b.seq end
        return a.item.rank<b.item.rank
    end
    frame:SetScript("OnUpdate",function(self)
        local now=GetTime()
        if now<untilTime or now<nextBatch then return end
        table.sort(pending,before)
        while #pending>0 do
            local item=table.remove(pending,1).item
            if valid(item) then
                local ok,played=pcall(PlaySoundFile,item.file,item.channel)
                if ok and played then
                    q.reserve(now,item.length)
                    break
                elseif not item.key then notify("试听失败，请检查音库和游戏音效。") end
            elseif item.key then present[item.key]=nil end
        end
        if #pending==0 then self:Hide() end
    end)
    frame:SetScript("OnEvent",function(_,event,unit)
        if event~="UNIT_AURA" then
            if event=="ENCOUNTER_START" then
                for i=#pending,1,-1 do
                    if not pending[i].item.key then table.remove(pending,i) end
                end
            else reset() end
            return
        end
        if issecretvalue and issecretvalue(unit) then return end
        local list=watched[unit]
        if list then for _,item in ipairs(list) do observe(item) end end
    end)
    for _,event in ipairs({"ENCOUNTER_START","ENCOUNTER_END","PLAYER_LEAVING_WORLD","PLAYER_LOGOUT"}) do frame:RegisterEvent(event) end
    if DBM.RegisterCallback then
        DBM:RegisterCallback("DBM_Wipe",reset)
        DBM:RegisterCallback("DBM_Kill",reset)
    end
    return q
end
