local cmd=SlashCmdList.DBMFOREVERPOSITION
local packed=voice.packed
voice.packed=true
local doom,chaos=1295704,1295767
local function contains(i,key)
 return plays[i] and plays[i]:find(key,1,true)
end
local function tick(t) now=now+t;if q.shown then q:OnUpdate(t) end end
local function change(u) q:OnEvent('UNIT_AURA',u) end
local function match(u,id,part)
 assert(has(u..":"..id,part),file(u..":"..id) or u)
end
local boss=DBM.mods.Umbrinoth
raid,party,combat,lock=10,0,false,false
for i=1,40 do members[i]=math.ceil(i/5)end
cmd('class on');settle()
match('raid1',doom,'doom\\PRIEST\\g1s1.ogg')
match('raid5',chaos,'chaos2\\MAGE\\g1s5.ogg')
match('raid4',chaos,'chaos2\\plain\\g1s4.ogg')
match('player',chaos,'chaos2\\plain\\g1s3.ogg')
match('player',doom,'doom\\g1s3.ogg')
match('raid2',1308855,'banish_3_3\\PRIEST')
option(1292375,true);settle()
match('raid1',1292397,'finale_4_1\\PRIEST')
match('raid1',1292407,'finale_4_2\\PRIEST')
match('raid1',1292375,'charm_4_3\\PRIEST')
match('raid1',1292376,'charm_4_4\\PRIEST')
option(1292375,false);settle()
plays={};cmd("test");tick(.03);assert(#plays==0);tick(.065)
assert(#plays==1 and contains(1,'doom\\PRIEST'));tick(1.8);assert(#plays==1)
tick(.3);assert(contains(2,'chaos\\MAGE'));drain()
option('ClassUmbrinoth',false);settle()
match('raid1',doom,'doom\\g1s1.ogg')
cmd('class on');settle()
local marks={}
C_UnitAuras.GetUnitAuraBySpellID=function(u,id)
 return marks[u..":"..id]
end
C_Secrets.GetSpellAuraSecrecy=function(id) return id==doom and 0 or 2 end
ev();settle();assert(file('raid1:'..doom))
C_Secrets.GetSpellAuraSecrecy=function()return 0 end
C_UnitAuras.AuraIsPrivate=function(id)return id==chaos end
ev();settle();assert(file('raid1:'..doom))
C_UnitAuras.AuraIsPrivate=nil
ev();settle();assert(not file('raid1:'..doom) and q.UNIT_AURA)
local function set(u,id,duration)
 marks[u..":"..id]=duration and {spellId=id,expirationTime=now+duration} or nil
 change(u)
end
combat=true;lock=true;plays={}
-- Lower priority arrives first. One unit has both. One debuff falls off in the queue.
set('raid5',chaos,10);tick(.025);set('raid1',doom,10);set('raid1',chaos,10)
set('raid2',doom,10);set('raid4',doom,1)
change('raid1');change('raid2');tick(.06)
assert(#plays==1 and contains(1,'doom\\PRIEST\\g1s1'))
set('raid2',doom,nil);tick(1.9);assert(#plays==1);tick(.2)
assert(#plays==2 and contains(2,'chaos\\MAGE\\g1s5'))
tick(2);assert(#plays==3 and contains(3,'chaos\\PRIEST\\g1s1'))
change('raid1');drain();assert(#plays==3)
set('raid1',doom,nil);set('raid1',doom,10);tick(.1);assert(#plays==4)
set('raid2',doom,10);q:OnEvent("ENCOUNTER_END");drain();assert(#plays==4)
combat=false;lock=false;C_Secrets.GetSpellAuraSecrecy=nil
C_UnitAuras.GetUnitAuraBySpellID=nil
cmd("class off");voice.packed=packed;ev();settle()
assert(not q.UNIT_AURA and file('raid1:'..doom))
f:OnEvent('PLAYER_LOGOUT');assert(adds==removes and err==0)
plays={}
