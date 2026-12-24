Enum={AddOnRestrictionType={Combat=1,Encounter=2,PvPMatch=3},AddOnRestrictionState={Inactive=0},UnitAuraSoundTrigger={Added=0}}
map,raid,party,me,lock,combat=3052,10,0,3,false,false
members={}
for i=1,40 do members[i]=math.ceil(i/5) end
function GetInstanceInfo() return nil,nil,nil,nil,nil,nil,nil,map end
function Group() return raid>0 end
IsInRaid=Group
now=1
function GetTime()return now end
function UnitClass(u)
 if u=="raid4" then return nil,nil end
 if u=="raid5" then return "法师","MAGE" end
 return "牧师","PRIEST"
end
function drain()
 for i=1,15 do
  now=now+3
  if frames[3] and frames[3].shown then frames[3]:OnUpdate(3) end
 end
end
function UnitName(id) return id end
function UnitIsUnit(id) return id=="raid"..me end
function UnitExists(id) return id~=absent end
function GetNumGroupMembers() return raid end
function GetNumSubgroupMembers() return party end
function GetRaidRosterInfo(i) return "P"..i,0,members[i] end
function InCombatLockdown() return combat end
function issecretvalue() return false end
C_RestrictedActions={GetAddOnRestrictionState=function() return lock and 1 or 0 end}
C_Secrets={ShouldAurasBeSecret=function()return lock end}
log,trigger,timers,opts,plays={}, {}, {}, {}, {}
C_Timer={NewTicker=function(s,cb)ticker=cb end}
function PlaySoundFile(file,c) plays[#plays+1]=file return true end
function print(s)log[#log+1]=s end
SlashCmdList={}
last,adds,removes,err=0,0,0,0
handles,live={},{}
C_UnitAuras={
 AddAuraSound=function(t,a)
   if combat or lock or t~=0 then err=err+1;error('locked') end
   if reject then reject=false;error('refused') end
   local key=a.unitToken..':'..a.spellID
   if live[key] then err=err+1;error('duplicate') end
   last=last+1;adds=adds+1;live[key]=a;handles[last]=key;return last
 end,
 RemoveAuraSound=function(id)
   if combat or lock or not handles[id] then err=err+1;error('locked or absent') end
   if failremove then failremove=false;error('refused') end
   removes=removes+1;live[handles[id]]=nil;handles[id]=nil
 end}
frames={}
function CreateFrame()
  local f={shown=true,Show=function(self) self.shown=true end,Hide=function(self) self.shown=false end,
  RegisterEvent=function(self,e) self[e]=true end,UnregisterEvent=function(self,e) self[e]=nil end,SetScript=function(self,t,fn)self[t]=fn end}
  frames[#frames+1]=f;return f
end
function debugprofilestop()return 0 end
function hooksecurefunc(obj,key,f)
  local fn=assert(obj[key]);obj[key]=function(...)fn(...);f(...)end
end
DBM={Options={UseSoundChannel='Master'},mods={},RegisterCallback=function(self,event,fn)self[event]=fn;if event=="DBM_UpdateZone" then self.cb=fn end end,
Enable=function()disable=false end,Disable=function()disable=true end,IsEnabled=function()return not disable end,
GetModByName=function(self,n) return self.mods[n] end,LoadModOptions=function()end}
function nop()end
checkDuplicateObjects={}
bossModPrototype={SetOptionCategory=function(self,k,c)assert(c=='misc');opts[k]=self end,SetRevision=nop,EnableGenericTrash=nop,SetEncounterID=nop,SetZone=nop,RegisterCombat=nop}
function DBM:NewMod(id)
 self.mods[id]=setmetatable({Options={},DefaultOptions={},localization={options={}}},{__index=bossModPrototype})
 return self.mods[id]
end
function bossModPrototype:NewNextTimer(t,id)
  return {Start=function(self,s)timers[id]=s end}
end
function bossModPrototype:NewBerserkTimer(t)return {Start=function(self,s)timers.b=t+s end}end
function bossModPrototype:NewSpecialWarningSoak()
 return {Schedule=function(self,t)timers.warn=t end,ScheduleVoice=function(self,t,n)timers.voice=n end}
end

local target="DBM-Raids-Forever"
C_AddOns={
 IsAddOnLoaded=function(n) assert(n==target); return loaded end,
 GetAddOnMetadata=function(n,k)
  assert(n=="DBM-VPWOP" and k=="X-WOP-PositionVoice")
  if style=="default" then error("absent") end
  return style=="wop" and "1" or "0"
 end
}
if style~="default" then DBM.VoiceVersions={WOP=21};DBM.Options.ChosenVoicePack2="WOP" end
function loadRaid()
 loaded=true
 if frames[1] and frames[1].ADDON_LOADED then frames[1]:OnEvent("ADDON_LOADED",target) end
end
function DBM:LoadModByName(name, force)
 assert(not combat and name==target and force)
 if unavailable then return end
 loadRaid()
 assert(opts.ForeverPosSeparated and opts.ForeverPos1295704)
 DBM:LoadModOptions(name, false, true)
end
