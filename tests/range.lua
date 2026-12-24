now=now+40;raid=10;party=0;map=3052;me=3;combat=true;lock=true
function GetTime() return now end
function UnitIsDeadOrGhost(u) return u==dead end
function UnitIsConnected(u) return u~=offline end
function UnitPosition(u)
 if u==truncated then return 0,3052 end
 if u==redacted then return "SECRET","SECRET",0,3052 end
 if u==wrong then return 100,100,0,2981 end
 return 100+(positions[u]or 0),100,0,3052
end
function issecretvalue(v) return v=="SECRET" end
function C_Secrets.ShouldSpellAuraBeSecret(id)return hidden end
function C_UnitAuras.GetUnitAuraBySpellID(u,id)
 if denied then error('not allowed')end
 if not targets[id] or targets[id]~=u then return nil end
 if opaque then return 'SECRET' end
 if scrambled then return {spellId='SECRET'} end
 return {spellId=id,expirationTime=expires}
end
D=1295704;C=1295767
function begin()
 s:OnEvent('ENCOUNTER_END',3488);now=now+30
 positions={};targets={[D]='raid1'};expires=now+10;plays={};truncated=nil;hidden=false;opaque=false;denied=false;redacted=nil;dead=nil;offline=nil;wrong=nil;scrambled=false;UnitDistanceSquared=nil;absent=nil
 s:OnEvent('ENCOUNTER_START',3488)
end
function wait(t) for j=1,math.ceil(t/0.11)do now=now+0.11;if s.shown then s:OnUpdate(0.11)end end end
function sounded(i,tag) return plays[i]and plays[i]:find("separation\\"..tag..".ogg",1,true)end
begin();positions.raid1=5;wait(4);assert(#plays==0);positions.raid1=5.1;wait(.22);positions.raid1=4;wait(.11);positions.raid1=6;wait(.33);assert(#plays==0);wait(.33);assert(sounded(1,"doom"));wait(2);assert(#plays==1)
begin();positions.raid1=25;positions.raid9=24;wait(5);assert(#plays==0);positions.raid9=1;wait(.66);assert(sounded(1,"doom"))
begin();targets[C]='raid1';positions.raid1=10;wait(style=="wop" and 2.38 or 3.6);assert(#plays==0);wait(1.2);assert(#plays==1 and sounded(1,"both"))
begin();targets[C]='raid5';positions.raid1=12;positions.raid5=-10;wait(style=="wop" and 3.13 or 4.35);assert(#plays==1 and sounded(1,'doom'));wait(1.32);assert(sounded(2,'chaos'))
begin();targets[C]='raid5';positions.raid1=12;positions.raid5=-10;wait(style=="wop" and 3.13 or 4.35);positions.raid5=1;wait(1.4);assert(#plays==1)
begin();targets[C]='raid5';positions.raid1=12;positions.raid5=-10;wait(2);targets[D]=nil;wait(2.3);assert(#plays==1 and sounded(1,'chaos'))
begin();targets={[C]='raid3'};positions.raid3=-7;wait(5);assert(sounded(1,'chaos'))
begin();positions.raid1=8;wait(1);targets[D]=nil;wait(5);assert(#plays==0)
begin();positions.raid1=8;wait(1);s:OnEvent('ENCOUNTER_END',3488);wait(5);assert(#plays==0)
for _,prop in ipairs({'hidden','opaque','denied','redacted','offline','absent','wrong','scrambled','truncated'}) do
 begin();positions.raid1=9;_G[prop]='raid10';wait(5.5);assert(#plays==0,prop)
end
begin();positions.raid1=9;positions.raid2=9;dead='raid2';wait(4);assert(sounded(1,'doom'))
begin();positions.raid1=9;truncated='raid1';UnitDistanceSquared=function(u)return 1000000,false end;wait(4);assert(#plays==0)
UnitDistanceSquared=function(u)return u=='raid1' and 100 or 81,true end;wait(1);assert(#plays==0)
UnitDistanceSquared=function(u)return u=='raid1' and 100 or 4,true end;wait(.66);assert(sounded(1,'doom'))
begin();option('Separated',false);positions.raid1=12;wait(4);assert(#plays==0);option('Separated',true)
begin();positions.raid1=12;wait(4);assert(sounded(1,'doom'));targets[D]=nil;wait(12);expires=now+10;targets[D]='raid1';wait(3);assert(sounded(2,'doom'))
begin();targets[C]='raid5';positions.raid5=9;wait(4);assert(sounded(1,'chaos'));DBM.DBM_Wipe('DBM_Wipe',DBM.mods.Umbrinoth);assert(not s.shown)
SlashCmdList.DBMFOREVERPOSITION('range');SlashCmdList.DBMFOREVERPOSITION('test range');drain();assert(sounded(2,'doom'))
