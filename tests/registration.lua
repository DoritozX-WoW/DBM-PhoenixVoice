function step()
 local was=adds+removes
 f:OnUpdate(40)
 assert(adds+removes-was<=20)
end
function settle()
 for i=1,110 do if not f.shown then return end;step() end
 error("never settled")
end
function ev() f:OnEvent('GROUP_ROSTER_UPDATE') end
function file(key) return (live[key]or{}).soundFileName end
function has(k,s) return file(k)and file(k):find(s,1,true) end
function option(k,v)
 k="ForeverPos"..k;opts[k].Options[k]=v;opts[k].optionFuncs[k]()
end
function count(t)local n=0;for k in pairs(t)do n=n+1 end;return n end
assert(count(opts)==26)
reject=true;settle()
if style=="wop" then
 assert(has("player:1295704","DBM-VPWOP\\PositionVoice"))
 DBM.Options.ChosenVoicePack2='VEM';ticker();settle()
 assert(has("player:1295704","DBM-PhoenixVoice\\PositionVoice"))
 DBM.Options.ChosenVoicePack2='WOP';ticker();settle()
 assert(has("player:1295704","DBM-VPWOP\\PositionVoice"))
else
 assert(has("player:1295704","DBM-PhoenixVoice\\PositionVoice"))
end
assert(has("player:1295704","doom\\g1s3.ogg")and has("raid8:1295767","chaos2\\g2s3.ogg"))
assert(not file("raid3:1295704")and not file("raid8:1295809"))
assert(has("raid2:1292407","finale2\\g1s2.ogg")and not file("raid1:1292376"))
assert(not file("player:1308207") and file('raid1:1308207'))
assert(not file("raid8:1327369"))
local old=adds;ev();settle();assert(old==adds)
combat=true;members[1]=2;members[8]=1;ev();step()
assert(has("raid1:1295704","g1s1.ogg"))
combat=false;lock=true;step();lock=false;failremove=true;settle()
assert(has("raid1:1295704","g2s1.ogg")and has("raid8:1295704","g1s5.ogg"))
option(1295704,false);settle();assert(not file("player:1295704") and has("player:1295767","chaos\\"))
option(1295704,true);settle()
absent='raid10';ev();step();absent=nil;settle()
ForeverDispelVoiceDB={enabled=true,raid=true,spells={[1295704]={enabled=true}}}
ev();settle();assert(not file("raid4:1295704")and file("player:1295704"))
ForeverDispelVoiceDB=nil
map=2981;raid=40;DBM.cb();step();lock=true;step();lock=false;settle()
assert(has("raid40:1327369","soul\\g8s5.ogg") and not file("player:1327369")and not file("raid8:1295704"))
DBM.Options.DontPlayPrivateAuraSound=true;ticker();settle();assert(count(live)==0)
DBM.Options.DontPlayPrivateAuraSound=false;ticker();settle()
DBM:Disable();settle();assert(count(live)==0)
DBM:Enable();settle();assert(count(live)>0)
option(1271351,true);settle();assert(file("raid1:1271351"))
map=123;DBM.cb();settle();assert(count(live)==0)
map=3052;raid=0;party=4;ev();settle();assert(has('party4:1295704','p4.ogg') and has('player:1295704','self.ogg'))
for _,s in ipairs({'','roster','test','test soul 2 3','test chaos 8 5','list','test wrong','test soul 9 2','refresh'})do SlashCmdList.DBMFOREVERPOSITION(s)end
assert(#plays==4 and plays[3]:find('soul\\g2s3.ogg',1,true))
DBM.mods.Umbrinoth:OnLimitedCombatStart(1)
assert(timers.b==513 and timers.warn==7 and timers.voice=='gathershare'and timers[1296016]==14.9)
timers={};DBM.mods.Umbrinoth:OnLimitedCombatStart(16)
assert(not timers.warn and not timers[1295903]and not timers[1296016]and timers[1295719])
f:OnEvent("PLAYER_LOGOUT");assert(count(live)==0 and err==0 and adds==removes)
