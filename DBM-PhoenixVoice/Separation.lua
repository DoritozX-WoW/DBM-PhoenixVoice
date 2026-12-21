-- Umbrinoth: the registration API has no distance event. A second call needs
-- independently readable, current aura AND geometry. Never trust DBM's 1000
-- "unknown distance" sentinel, timers, or the number of players near the healer.
local _, ns = ...
function ns.attachSeparation(um, lookup, enabled, wop, channel, path, notify, play, command)
    local key="ForeverPosSeparated"
    local radius,hold,step=5,0.40,0.10
    local flow=CreateFrame("Frame")
    flow:Hide()
    local state,quiet,scan,spoken={},0,0,0
    local reason="还没有本次登录后的战斗记录"
    local running=false
    local function secret(x) return issecretvalue and issecretvalue(x) end
    local function valid(x) return not secret(x) and type(x)=="number" and x==x and math.abs(x)<100000 end
    local function resetClear()
        for _,v in pairs(state) do v.since=nil end
    end
    local function allowed()
        return DBM:IsEnabled() and not DBM.Options.DontPlayPrivateAuraSound and um.Options[key] and um.Options.Enabled~=false
    end
    local saved=um.Options[key]
    um:AddBoolOption(key,true,"misc",resetClear)
    if saved~=nil then um.Options[key]=saved end
    um.localization.options[key]="末日 / 混沌 · 离群复报（全员超过 5 码，距离未知时静默）"

    local function members()
        if not IsInRaid() then return end
        local list={}
        local count=GetNumGroupMembers()
        if count<2 or count>40 then return end
        local self
        for i=1,count do
            local token="raid"..i
            local exists=UnitExists(token)
            if secret(exists) or not exists then return end
            local own=UnitIsUnit(token,"player")
            if secret(own) then return end
            if own then self=token end
            local dead=UnitIsDeadOrGhost(token)
            if secret(dead) or type(dead)~="boolean" then return end
            if not dead then
                local online=UnitIsConnected(token)
                if secret(online) or not online then return end
                list[#list+1]=token
            elseif own then return end
        end
        if not self or #list<2 then return end
        return list,self
    end
    local function readMark(list,id,now)
        if C_Secrets and C_Secrets.ShouldSpellAuraBeSecret then
            local hidden=C_Secrets.ShouldSpellAuraBeSecret(id)
            if secret(hidden) or hidden then return nil,"标记受限" end
        elseif C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret() then
            return nil,"标记受限"
        end
        local found
        for _,unit in ipairs(list) do
            local a=C_UnitAuras.GetUnitAuraBySpellID(unit,id)
            if secret(a) then return nil,"标记受限" end
            if a then
                if found or secret(a.spellId) or a.spellId~=id or secret(a.expirationTime)
                    or type(a.expirationTime)~="number" or not (a.expirationTime>now+0.35) then
                    return nil,"目标不唯一或光环即将结束"
                end
                found={token=unit,expires=a.expirationTime}
            end
        end
        return found
    end

    -- Prefer a common coordinate system for every living player. If coordinates
    -- are unavailable, verified radial distances can only prove a LOWER bound.
    -- |d(A,me) - d(B,me)| <= d(A,B). A small difference proves nothing.
    local function coordinates(list)
        if not UnitPosition or (DBM.HasMapRestrictions and DBM:HasMapRestrictions()) then return end
        local pos,map={}
        for _,unit in ipairs(list) do
            local x,y,_,m=UnitPosition(unit)
            if not valid(x) or not valid(y) or not valid(m) or m<=0 or (x==0 and y==0) or (map and map~=m) then return end
            pos[unit]={x=x,y=y}
            map=m
        end
        return pos
    end
    local function radial(list,me)
        if not UnitDistanceSquared then return end
        local pos={[me]=0}
        for _,unit in ipairs(list) do
            if unit~=me then
                local value,checked=UnitDistanceSquared(unit)
                if secret(checked) or checked~=true or not valid(value) or value<0 or value>40000 then return end
                pos[unit]=math.sqrt(value)
            end
        end
        return pos
    end
    local function clear(unit,list,pos,isXY)
        local p=pos[unit]
        for _,other in ipairs(list) do
            if other~=unit then
                local q=pos[other]
                if isXY then
                    local dx,dy=p.x-q.x,p.y-q.y
                    if dx*dx+dy*dy<=radius*radius then return false end
                elseif math.abs(p-q)<=radius then return false end
            end
        end
        return true
    end
    local function inspect(now)
        if not allowed() then resetClear();reason="复报或 DBM 声音已关闭";return end
        local list,me=members()
        if not list then resetClear();reason="团队名单、存活或在线状态不完整";return end
        if not C_UnitAuras.GetUnitAuraBySpellID then resetClear();reason="客户端没有标记查询接口";return end
        local waiting,blockedReason={},nil
        for _,tag in ipairs({"doom","chaos"}) do
            local e=lookup[tag]
            local mark,why
            if enabled(e) then mark,why=readMark(list,e.ids[1],now) end
            local v=state[tag]
            if not mark then
                if why then blockedReason=why end
                if v then v.since=nil end
            else
                if not v or math.abs(v.expires-mark.expires)>12 then
                    v=mark
                    state[tag]=v
                    local paired=tag=="chaos" and enabled(lookup.doom)
                    local length
                    if wop() then length=paired and 2.45 or 1.23
                    else length=tag=="doom" and 1.84 or (paired and 3.74 or 1.85) end
                    quiet=math.max(quiet,now+length)
                elseif mark.token~=v.token then
                    v.since=nil
                    v.token=mark.token
                end
                if not v.spoken then waiting[tag]=v end
            end
        end
        if not next(waiting) then
            if blockedReason then reason=blockedReason end
            return
        end
        local pos=coordinates(list)
        local isXY=pos~=nil
        if not pos then pos=radial(list,me) end
        if not pos then resetClear();reason="没有可核实的全团坐标或距离";return end
        reason=isXY and "已读取全团坐标" or "仅有到自己的距离，按距离差保守判断"
        local ready={}
        for tag,v in pairs(waiting) do
            if clear(v.token,list,pos,isXY) then
                if not v.since or not v.last or now-v.last>0.24 then v.since=now end
                v.last=now
                if now-v.since>=hold then ready[tag]=v end
            else v.since=nil end
        end
        if now<quiet then return end
        local tag=ready.doom and "doom" or ready.chaos and "chaos"
        if not tag then return end
        if ready.doom and ready.chaos and ready.doom.token==ready.chaos.token then
            tag="both"
            ready.doom.spoken=true
            ready.chaos.spoken=true
        else ready[tag].spoken=true end
        quiet=now+1.10
        local ok=PlaySoundFile(path("separation",tag),channel())
        if ok then spoken=spoken+1 else reason="复报音频无法播放" end
    end

    local function stop()
        running=false
        state={}
        flow:Hide()
    end
    local function start()
        if running then return end
        state,scan,quiet,spoken,running={},0,0,0,true
        reason="尚未读到有效标记"
        flow:Show()
    end
    flow:SetScript("OnUpdate",function()
        local now=GetTime()
        if now<scan then return end
        scan=now+step
        local ok=pcall(inspect,now)
        if not ok then
            resetClear()
            reason="客户端不允许本次检查"
            scan=now+1
        end
    end)
    flow:SetScript("OnEvent",function(_,event,id)
        if event=="GROUP_ROSTER_UPDATE" then resetClear()
        elseif event=="ENCOUNTER_START" then
            if not secret(id) and id==3488 then start() end
        else stop() end
    end)
    for _,ev in ipairs({"GROUP_ROSTER_UPDATE","ENCOUNTER_START","ENCOUNTER_END","PLAYER_LEAVING_WORLD","PLAYER_LOGOUT"}) do
        flow:RegisterEvent(ev)
    end
    hooksecurefunc(um,"OnLimitedCombatStart",start)
    local function finish(_,mod) if mod==um then stop() end end
    DBM:RegisterCallback("DBM_Wipe",finish)
    DBM:RegisterCallback("DBM_Kill",finish)
    return function(msg)
        local cmd=msg:lower():match("^%s*(.-)%s*$")
        if cmd=="range" then
            notify("离群复报 · "..(allowed() and "已开" or "已关").." · 5 码 / 0.4 秒")
            notify((running and "本场" or "最近一场").." · "..reason.." · 已复报 "..spoken.." 次")
        elseif cmd=="test range" then
            if running then notify("首领战中不试听离群语音。") else
                notify("仅试听，未检测实际站位。")
                play("separation","doom")
            end
        else
            command(msg)
            if cmd=="" then notify("/dbmpos range 查看最近离群检测   /dbmpos test range 试听") end
        end
    end
end
