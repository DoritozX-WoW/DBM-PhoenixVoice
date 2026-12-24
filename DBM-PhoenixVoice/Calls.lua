-- Register sound files outside combat. The client triggers them on aura application.
local addon, ns = ...
function ns.attachCalls(um)
    local base = "Interface\\AddOns\\" .. addon .. "\\PositionVoice\\"
    -- map, mod ID, display, audio bank, default, exact aura IDs. Earlier rows have priority within each boss.
    local catalog = {
        {3052, "Umbrinoth", "末日印记", "doom", true, {1295704}},
        {3052, "Umbrinoth", "混沌标记", "chaos", true, {1295767}},
        {3052, "TormentoftheSayaad", "爆炸谢幕", "finale", true, {1292397, 1292407}},
        {3052, "TormentoftheSayaad", "原始吸引", "charm", false, {1292375, 1292376}},
        {3052, "KhaliththeDreadspinner", "凝视", "stare", true, {1308207}},
        {3052, "Chillhowl", "刺骨寒意", "chill", true, {1302609}},
        {3052, "Amethrax", "不稳定的紫水晶", "crystal", false, {1306262}},
        {3052, "ElderTangleclaw", "怒涛碾压", "crush", true, {1301177}},
        {3052, "ElderTangleclaw", "厄运诅咒", "curse", true, {1308856}},
        {3052, "ElderTangleclaw", "放逐术", "banish", true, {1308855}},
        {3052, "DellynarSongwood", "符文风暴", "rune", true, {1295651}},
        {3052, "DellynarSongwood", "溢出法力", "mana", false, {1297904}},
        {3052, "SonyaDarkhallow", "渡鸦印记", "raven", false, {1310753}},
        {2981, "TheWildKing", "凝视（灵魂追人）", "soul", true, {1327369}},
        {2981, "CouncilofThorns", "月火术", "moon", true, {1280468}},
        {2981, "CouncilofThorns", "奥术虚弱", "weak", false, {1335345}},
        {2981, "TimeLostBattalion", "山脉诅咒", "mountain", true, {1313152}},
        {2981, "TimeLostBattalion", "混沌烙印", "brand", true, {1290793}},
        {2981, "TimeLostBattalion", "相位撕裂", "rend", true, {1291147}},
        {2981, "GharalistheAbyssal", "恶臭瘴气", "stink", false, {1298627}},
        {2981, "KathristheHaunted", "恐惧光环", "fear", false, {1294620}},
        {2981, "PriestessoftheEclipse", "月光印记", "lunar", false, {1271351}},
        {2981, "PriestessoftheEclipse", "晦暗印记", "umbral", false, {1271352}},
        {2981, "NythustheDreambound", "碾压荆棘", "bramble", false, {1271000}},
        {2981, "TrackerStillwind", "冰冻陷阱", "trap", false, {1294353}},
    }
    local frame = CreateFrame("Frame")
    local active, jobs, cursor, dirty, wait, failed = {}, {}, 1, true, 0, false
    local entries, lookup, blocked, watch = {}, {}, {}, {}
    local rosterCache, status, expected, retries = {}, "等待注册", 0, 0
    local function wake()
        dirty, wait, retries = true, 0, 0
        frame:Show()
    end
    local function notify(s) print("|cff6ae5d0DBM 点名|r  " .. s) end
    for _, label in ipairs({"Combat","Encounter","ChallengeMode","PvPMatch"}) do
        local key = Enum.AddOnRestrictionType and Enum.AddOnRestrictionType[label]
        if key then watch[key] = true end
    end
    local function restricted()
        if InCombatLockdown() or next(blocked) then return true end
        if C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret() then return true end
        if C_RestrictedActions and C_RestrictedActions.GetAddOnRestrictionState then
            for key in pairs(watch) do
                if C_RestrictedActions.GetAddOnRestrictionState(key) ~= Enum.AddOnRestrictionState.Inactive then return true end
            end
        end
        return false
    end

    local queue=ns.makeQueue(notify)
    ns.queue=queue
    local classKeys, queuedBoss, queuedCount={}, {}, 0
    function ns.queuedBoss(mod) return queuedBoss[mod] end
    local classes={WARRIOR="战士",PALADIN="圣骑士",HUNTER="猎人",ROGUE="盗贼",
        PRIEST="牧师",SHAMAN="萨满",MAGE="法师",WARLOCK="术士",DRUID="德鲁伊"}
    local function unitClass(token)
        if token=="player" or not UnitClass then return end
        local ok,_,value=pcall(UnitClass,token)
        if ok and not (issecretvalue and issecretvalue(value)) and classes[value] then return value end
    end
    local function classOn(e) return ns.packed and e.mod.Options[classKeys[e.mod]] end
    for rank, row in ipairs(catalog) do
        local map, boss, title, bank, default, ids = unpack(row)
        local mod = DBM:GetModByName(boss)
        if mod and mod.AddBoolOption and mod.localization then
            if not classKeys[mod] then
                local opt="ForeverPosClass"..boss
                classKeys[mod]=opt
                local saved=mod.Options[opt]
                mod:AddBoolOption(opt,false,"misc",wake)
                if saved~=nil then mod.Options[opt]=saved end
                mod.localization.options[opt]="中文点名 · 加报队友职业（队号、位置、职业、技能）"
            end
            local key = "ForeverPos" .. ids[1]
            local label = "中文点名 · " .. title .. "（几队几号）"
            if not default then label = label .. " 默认关闭" end
            local saved = mod.Options[key]
            mod:AddBoolOption(key, default, "misc", wake)
            if saved ~= nil then mod.Options[key] = saved end
            mod.localization.options[key] = label
            local entry = {mod=mod, map=map, title=title, key=key, bank=bank, ids=ids, rank=rank}
            entries[#entries+1] = entry
            lookup[bank] = entry
        end
    end

    local function roster()
        local rows = {}
        local me = {token="player", clip="self", name=UnitName("player") or "自己", pos="自己"}
        if not IsInRaid() then
            rows[1] = me
            for i = 1, GetNumSubgroupMembers() do
                local token = "party"..i
                if not UnitExists(token) or not UnitName(token) then return {me},false end
                rows[#rows+1] = {token=token,class=unitClass(token),clip="p"..i,name=UnitName(token),pos="小队"..i.."号"}
            end
            return rows,true
        end
        local slots, found = {},false
        for i=1,GetNumGroupMembers() do
            local name,_,group = GetRaidRosterInfo(i)
            local unit = "raid"..i
            if not name or not group or group<1 or group>8 or not UnitExists(unit) then return {me},false end
            local slot = (slots[group] or 0)+1
            if slot>5 then return {me},false end
            slots[group] = slot
            local own = UnitIsUnit(unit,"player")
            if own then found=true end
            rows[#rows+1]={token=own and "player" or unit,class=not own and unitClass(unit) or nil,clip="g"..group.."s"..slot,name=name,
                pos=group.."队"..slot.."号"}
        end
        if not found then return {me},false end
        return rows,true
    end

    local function channel() return (DBM.Options and DBM.Options.UseSoundChannel) or "Master" end
    -- Only the adapted WOP pack supplies the short lines. Ordinary WOP copies
    -- and other packs keep the local bank for the original callouts.
    local wopBase="Interface\\AddOns\\DBM-VPWOP\\PositionVoice\\"
    local adapted=false
    if C_AddOns and C_AddOns.GetAddOnMetadata then
        local ok,version=pcall(C_AddOns.GetAddOnMetadata,"DBM-VPWOP","X-WOP-PositionVoice")
        adapted=ok and version=="1"
    end
    local function wop()
        return adapted and DBM.Options and DBM.Options.ChosenVoicePack2=="WOP"
            and DBM.VoiceVersions and (tonumber(DBM.VoiceVersions.WOP) or 0)>=21
    end
    local function path(bank,clip) return (wop() and wopBase or base)..bank.."\\"..clip..".ogg" end
    local function enabled(e)
        return e and e.mod.Options.Enabled~=false and e.mod.Options[e.key]
    end
    local function ownsPersonal(mod,id)
        -- A DBM personal warning and a raidN warning can refer to the same character.
        local name="PrivateAuraSound"..id
        return (mod.paSounds and mod.paSounds[id] and next(mod.paSounds[id])) or mod.Options[name]
    end
    local function claimed(row,id)
        local d=ForeverDispelVoiceDB
        if not (d and d.enabled and d.spells and d.spells[id] and d.spells[id].enabled) then return false end
        if row.token=="player" then return d.self end
        if row.token:sub(1,4)=="raid" then return d.raid end
        return d.party
    end
    local longBase="Interface\\AddOns\\"..addon.."\\CallVoice\\"
    local function line(e,clip,class,total,index)
        local lane=index>1 and "2" or ""
        if total>=3 then lane="_"..total.."_"..index end
        local original=lane=="" or (lane=="2" and (e.bank=="chaos" or e.bank=="finale" or e.bank=="charm"))
        if ns.packed and ((classOn(e) and (class or index>1)) or not original) then
            local role=classOn(e) and class or "plain"
            return longBase..e.bank..lane.."\\"..role.."\\"..clip..".ogg", e.bank=="doom" and 2.04 or (e.bank=="chaos" and 1.96 or 2.36)
        end
        if not original then lane="" end
        local short=wop() and (e.bank=="doom" or e.bank=="chaos")
        return path(e.bank..lane,clip), short and 1.24 or 1.99
    end
    function ns.nativeQuiet(e,paired)
        if classOn(e) then return paired and 4.04 or 2.10 end
        if wop() then return paired and 2.45 or 1.23 end
        return paired and 3.74 or 1.85
    end
    local function makePlan()
        local map=select(8,GetInstanceInfo())
        local complete=true
        rosterCache={}
        local desired, ordered, watchList, groups = {}, {}, {}, {}
        queuedBoss,queuedCount={},0
        if (map==3052 or map==2981) and DBM:IsEnabled() and not DBM.Options.DontPlayPrivateAuraSound then
            rosterCache,complete=roster()
            for _,e in ipairs(entries) do
                if e.map==map and enabled(e) then
                    local g=groups[e.mod] or {total=0,idx=0,readable=true}
                    groups[e.mod]=g
                    for _,id in ipairs(e.ids) do
                        g.total=g.total+1
                        g.readable=g.readable and ns.queueable(id)
                    end
                end
            end
            for _,e in ipairs(entries) do
                local g=groups[e.mod]
                if g and enabled(e) then
                    queuedBoss[e.mod]=g.readable
                    for n,id in ipairs(e.ids) do
                        g.idx=g.idx+1
                        for _,row in ipairs(rosterCache) do
                            if not ((row.token=="player" and ownsPersonal(e.mod,id)) or claimed(row,id)) then
                                local key=row.token..":"..id
                                local file,length=line(e,row.clip,row.class,g.readable and 1 or g.total,g.readable and 1 or g.idx)
                                local q={key=key,unit=row.token,id=id,file=file,channel=channel(),length=length,rank=e.rank*10+n}
                                if g.readable then
                                    q.enabled=function() return enabled(e) end
                                    local list=watchList[row.token] or {}
                                    watchList[row.token]=list
                                    list[#list+1]=q
                                    queuedCount=queuedCount+1
                                else
                                    desired[key]=q
                                    ordered[#ordered+1]=q
                                end
                            end
                        end
                    end
                end
            end
        end
        queue.replace(watchList)
        dirty,failed,cursor,jobs,expected = false,not complete,1,{},#ordered
        local function same(a,b) return a and b and a.file==b.file and a.channel==b.channel end
        for k,a in pairs(active) do
            if not same(a,desired[k]) then jobs[#jobs+1]={key=k,remove=a.handle} end
        end
        for _,q in ipairs(ordered) do
            if not same(active[q.key],q) then jobs[#jobs+1]=q end
        end
    end
    local function apply(q)
        if q.remove then
            local ok,r=pcall(C_UnitAuras.RemoveAuraSound,q.remove)
            if not ok or r==false then return false end
            active[q.key]=nil
            return true
        end
        if active[q.key] then return false end
        local ok,handle=pcall(C_UnitAuras.AddAuraSound,Enum.UnitAuraSoundTrigger.Added,{
            unitToken=q.unit,spellID=q.id,soundFileName=q.file,outputChannel=q.channel,throttleSeconds=2,
        })
        if not ok or (issecretvalue and issecretvalue(handle)) or type(handle)~="number" then return false end
        q.handle=handle
        active[q.key]=q
        return true
    end

    frame:SetScript("OnUpdate",function(self,elapsed)
        wait=wait-elapsed
        if wait>0 then return end
        if restricted() then
            dirty,wait,status=true,0.5,"战斗锁定，沿用战前队序"
            return
        end
        if not DBM.Options then wait=0.5;return end
        if dirty then makePlan() end
        status="更新中"
        local start=debugprofilestop()
        for i=1,20 do
            local job=jobs[cursor]
            if not job then
                if failed then
                    retries=math.min(5,retries+1)
                    dirty,wait,status=true,2^retries,"名单未齐或注册被拒，稍后重试"
                else
                    jobs={}
                    status=expected+queuedCount>0 and "已就绪" or "当前没有待播报的团队点名"
                    self:Hide()
                end
                return
            end
            if not apply(job) then failed=true end
            cursor=cursor+1
            if debugprofilestop()-start>=2 then return end
        end
    end)
    frame:SetScript("OnEvent",function(self,event,k,state)
        if event=="PLAYER_LOGOUT" then
            if not restricted() then
                for _,a in pairs(active) do pcall(C_UnitAuras.RemoveAuraSound,a.handle) end
            end
            self:Hide()
            return
        elseif event=="ADDON_RESTRICTION_STATE_CHANGED" and watch[k] then
            blocked[k]=state~=Enum.AddOnRestrictionState.Inactive or nil
        elseif event=="PLAYER_ENTERING_WORLD" then blocked={} end
        wake()
    end)
    for _,event in ipairs({"GROUP_ROSTER_UPDATE","PLAYER_ENTERING_WORLD","ZONE_CHANGED_NEW_AREA",
        "PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED","PLAYER_LOGOUT","ADDON_RESTRICTION_STATE_CHANGED",
        "PLAYER_SPECIALIZATION_CHANGED","ENCOUNTER_END"}) do frame:RegisterEvent(event) end
    -- DBM can swap options tables after character/profile changes.
    if DBM.LoadModOptions then hooksecurefunc(DBM,"LoadModOptions",wake) end
    if DBM.RegisterCallback then DBM:RegisterCallback("DBM_UpdateZone",wake) end
    wake()



    if DBM.Enable then hooksecurefunc(DBM,"Enable",wake) end
    if DBM.Disable then hooksecurefunc(DBM,"Disable",wake) end
    -- DBM GUI checkboxes for the stock personal alerts are separate from our options.
    -- Refresh only if relevant settings change; never poll auras or names in combat.
    local signature
    if C_Timer and C_Timer.NewTicker then
        C_Timer.NewTicker(3,function()
            if restricted() or not DBM.Options then return end
            local map=select(8,GetInstanceInfo())
            if map~=2981 and map~=3052 and not next(active) then return end
            local s=tostring(map)..channel()..(wop() and "WOP" or "FDV")..tostring(DBM.Options.DontPlayPrivateAuraSound)..tostring(DBM:IsEnabled())
            for _,e in ipairs(entries) do
                if e.map==map then
                    s=s..(enabled(e) and "Y" or "N")..(classOn(e) and "C" or "-")
                    for _,id in ipairs(e.ids) do s=s..(ownsPersonal(e.mod,id) and "P" or "-") end
                end
            end
            if signature~=s then signature=s;wake() end
        end)
    end

    local function play(bank,clip,role)
        local e=lookup[bank]
        local file,length
        if e then
            file,length=line(e,clip,role,1,1)
        else
            file,length=path(bank,clip),1.14
        end
        queue.add({file=file,channel=channel(),length=length,rank=e and e.rank*10 or 500})
    end
    local function command(msg)
        local op,arg,g,n=msg:lower():match("^%s*(%S*)%s*(%S*)%s*(%d*)%s*(%d*)%s*$")
        if op=="class" then
            if arg~="on" and arg~="off" then notify("/dbmpos class on 全开，/dbmpos class off 全关。也可在首领杂项里单独调整。");return end
            if restricted() then notify("请脱战后设置职业播报。");return end
            if not ns.packed then notify("职业音库尚未打包，请安装完整 ZIP。");return end
            for mod,key in pairs(classKeys) do mod.Options[key]=arg=="on" end
            wake()
            notify("当前专精全部首领的职业播报已"..(arg=="on" and "开启" or "关闭"))
        elseif op=="test" then
            if restricted() then notify("战斗中不播放试听。");return end
            if not arg or arg=="" then
                notify(lookup.doom and classOn(lookup.doom) and "双点名试听 · 二队三号牧师末日，一队五号法师混沌" or "双点名试听 · 二队三号末日，一队五号混沌")
                play("chaos","g1s5","MAGE")
                play("doom","g2s3","PRIEST")
            elseif arg=="wop" then
                if wop() then
                    notify("凤凰之翼原声试听 · 集合分担")
                    queue.add({file="Interface\\AddOns\\DBM-VPWOP\\gathershare.ogg",channel=channel(),length=1.7,rank=500})
                else notify("此扩展不含 WOP 原声，输入 /dbmpos test 试听自带点名。") end
            elseif lookup[arg] then
                g,n=tonumber(g) or 2,tonumber(n) or 3
                if g<1 or g>8 or n<1 or n>5 then notify("队号 1 至 8，队内位置 1 至 5") return end
                local clip="g"..g.."s"..n
                local role="PRIEST"
                for _,r in ipairs(rosterCache) do if r.clip==clip then role=r.class;break end end
                play(arg,clip,role)
            else notify("可用 /dbmpos list 查找试听代号") end
        elseif op=="list" then
            for _,e in ipairs(entries) do
                notify((enabled(e) and "|cff52dd87开|r " or "|cffbbbbbb关|r ")..e.title.."  ·  "..e.bank..(classOn(e) and "  ·  加报职业" or ""))
            end
        elseif op=="roster" then
            if restricted() then notify("战斗锁定，脱战后再查队序。") return end
            local rows,complete=roster()
            if not complete then notify("名单未齐，暂不报队序。") return end
            for _,r in ipairs(rows) do notify(r.pos.."  "..r.name.."  "..(classes[r.class] or "")) end
        elseif op=="refresh" then wake();notify("已请求更新，战斗锁定期间将等待解锁。")
        else
            local count=0
            for _ in pairs(active) do count=count+1 end
            notify("独立模块 1.1.0 · "..(wop() and "凤凰之翼 WOP" or "自带中文点名").."  ·  "..status.."  ·  "..(count+queuedCount).."/"..(expected+queuedCount).." 项就绪。只在深穴或海山注册。")
            notify("动态排队 "..queuedCount.." 项，客户端预排 "..count.." 项。/dbmpos class on 或 off 统一设置职业。")
            if not ns.packed then notify("当前为源码目录，请安装打包后的 ZIP 以启用完整音库。") end
            if lookup.doom and lookup.chaos then
                local function label(e) return enabled(e) and "|cff52dd87开|r" or "|cffbbbbbb关|r" end
                notify("老九点名开关 · 末日印记 "..label(lookup.doom).."  混沌标记 "..label(lookup.chaos).."  职业 "..(classOn(lookup.doom) and "开" or "关"))
            end
            notify("/dbmpos test 双点名试听   /dbmpos range 离群检测   /dbmpos test soul 2 3 灵魂试听")
            notify("/dbmpos roster 查队序   /dbmpos list 技能开关   /dbmpos refresh 刷新")
            notify("在 DBM 对应首领的杂项中调整中文点名。已有个人提醒时，自己沿用 DBM 的原声。")
        end
    end

    if um and um.OnLimitedCombatStart and lookup.doom and lookup.chaos then
        return ns.attachSeparation(um, lookup, enabled, wop, channel, path, notify, play, command)
    end
    return command
end
