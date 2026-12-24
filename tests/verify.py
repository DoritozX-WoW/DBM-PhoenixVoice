"""Run with python verify.py <AddOns directory> [custom addon directory]. Requires lupa (lua51)."""
from pathlib import Path
import sys,re
from lupa.lua51 import LuaRuntime
tests=Path(__file__).resolve().parent
a=Path(sys.argv[1])
core=a/'DBM-Core'
base=a/'DBM-Raids-Forever'
name='DBM-PhoenixVoice'
addon=Path(sys.argv[2]) if len(sys.argv)>2 else tests.parent/name
raid='DBM-Raids-Forever'
def read(p):return p.read_text(encoding='utf-8-sig')
def files(folder):
 return [folder/q.strip().split(' [')[0].replace('\\','/') for q in read(folder/(folder.name+'.toc')).splitlines() if q.strip().split(' [')[0].endswith('.lua')]
code=files(addon)
assert code[-1].name=='Bootstrap.lua'
assert '## RequiredDeps: DBM-Core' in read(addon/(name+'.toc'))
assert 'PositionVoice' not in read(base/(raid+'.toc'))
op=read(next(core.rglob('BossModOptions.lua')))
add=re.search(r'function bossModPrototype:AddBoolOption\(.*?\nend\b',op,re.S)[0]
mods=[]
for path in files(base):
 src=read(path)
 ident=re.search(r'DBM:NewMod\("([^"]+)"',src)
 if not ident:continue
 if ident[1]=='Umbrinoth':mods.append(src)
 else:mods.append(f'DBM:NewMod("{ident[1]}")')
 for sp in re.findall(r'(?m)^mod:AddAuraSoundOption\((\d+)',src):
  mods.append(f'DBM.mods["{ident[1]}"].Options.PrivateAuraSound{sp}=true')
def run(style,order):
 lua=LuaRuntime(unpack_returned_tuples=True)
 G=lua.globals()
 G.style=style
 exe=lua.execute
 exe(read(tests/'mock.lua'))
 exe(add)
 if order=='profile':
  options=read(next(core.rglob('CoreOptions.lua')))
  exe(re.search(r'function DBM:LoadModOptions\(.*?\nend\b', options, re.S)[0])
  exe('''profile=1
  DBM.Debug=nop
  DBM.GetProfileID=function()return "example",profile,"Spec" end
  DBM.ModLists={["DBM-Raids-Forever"]={"Umbrinoth"}}
  DBMRaidsForever_AllSavedVars={example={Umbrinoth={{ForeverPosClassUmbrinoth=true,ForeverPos1295704=false,ForeverPos1295767=true,ForeverPosSeparated=true}}}}
  ''')
 def loadMods():
  for src in mods:exe(src)
 def loadAddon():
  ns=lua.table()
  G.voice=ns
  for file in code:exe(read(file),name,ns)
 if order=='late':
  loadMods()
  G.loaded=True
  loadAddon()
 else:
  loadAddon()
  exe('assert(#frames==1 and SLASH_DBMFOREVERPOSITION1=="/dbmpos"); frames[1]:OnEvent("ADDON_LOADED","Other"); assert(not next(opts))')
  exe('combat=true; SlashCmdList.DBMFOREVERPOSITION("test"); combat=false;assert(not loaded and #plays==0)')
  exe('unavailable=true; SlashCmdList.DBMFOREVERPOSITION("");unavailable=false;assert(not loaded and #plays==0)')
  loadMods()
  if order=='profile':
   exe('''SlashCmdList.DBMFOREVERPOSITION("")
   local u=DBM.mods.Umbrinoth
   assert(u.Options.ForeverPosClassUmbrinoth and u.Options.ForeverPos1295704==false and u.Options.ForeverPos1295767 and u.Options.ForeverPosSeparated)
   for i=1,15 do frames[2]:OnUpdate(4) end
   assert(not live['player:1295704'] and live['player:1295767'].soundFileName:find("chaos\\\\g1s3.ogg",1,true))
   profile=2
   DBM:LoadModOptions("DBM-Raids-Forever",false,false)
   for i=1,15 do frames[2]:OnUpdate(4) end
   assert(not u.Options.ForeverPosClassUmbrinoth)
   assert(live['player:1295704'] and live['player:1295767'].soundFileName:find("chaos2\\\\g1s3.ogg",1,true))
   profile=1
   DBM:LoadModOptions("DBM-Raids-Forever",false,false)
   assert(u.Options.ForeverPos1295704==false)
   ''')
   print('Native DBM LoadModOptions + dual profiles OK')
   return
  elif order=='manual':
   exe('SlashCmdList.DBMFOREVERPOSITION("test"); drain(); assert(loaded and #plays==2); plays={}')
  elif order=='legacy':
   exe('SlashCmdList.DBMFOREVERPOSITION=nop; loadRaid();assert(not next(opts) and #frames==1 and SlashCmdList.DBMFOREVERPOSITION==nop)')
   return
  elif order=='noapi':
   exe('C_UnitAuras=nil; loadRaid(); SlashCmdList.DBMFOREVERPOSITION(""); assert(not next(opts)); DBM.mods.Umbrinoth:OnLimitedCombatStart(1); assert(timers.b==513 and timers.warn==7)')
   return
  elif order=='stock':
   exe('u=DBM.mods.Umbrinoth; u.timers={{spellId=1295903}};u.specwarns={{spellId=1295903}};u.Options.ForeverPos1295704=false;u.Options.ForeverPosSeparated=false;loadRaid();u:OnLimitedCombatStart(1); assert(not timers.warn and not timers[1295903] and timers[1296016] and timers.b==513);assert(u.Options.ForeverPos1295704==false and u.Options.ForeverPosSeparated==false)')
   return
  else:
   exe('loadRaid()')
 exe('frames[1]:OnEvent("ADDON_LOADED","DBM-Raids-Forever"); assert(not frames[1].ADDON_LOADED and #frames==4);f=frames[2];q=frames[3];s=frames[4]')
 exe(read(tests/'registration.lua'))
 exe(read(tests/'queue.lua'))
 exe(read(tests/'range.lua'))
 if style=='wop':
  exe('combat=false;lock=false;SlashCmdList.DBMFOREVERPOSITION("test wop");drain();assert(plays[#plays]:find("gathershare.ogg",1,true))')
 print(style,order,'OK registration/cleanup',G.adds,G.removes)
for style in ('default','wop','other'):
 for order in ('auto','manual','late'):run(style,order)
for order in ('legacy','noapi','stock','profile'):run('wop',order)
print('Legacy addon, unavailable aura API, existing DBM timers, profile overrides OK')
banks=set(re.findall(r'"\s*,\s*"([a-z]+)", (?:true|false), \{[0-9]',read(addon/'Calls.lua')))
assert len(banks)==25,banks
clips={'self',*(f'p{i}' for i in range(1,5)),*(f'g{i}s{j}' for i in range(1,9) for j in range(1,6))}
audio={f'{bank}/{c}.ogg' for c in clips for bank in banks|{'chaos2','charm2','finale2'}}|{f'separation/{s}.ogg' for s in ['doom','chaos','both']}
assert len(audio)==1263
w=a/'DBM-VPWOP'
adapted=(w/'DBM-VPWOP.toc').is_file() and 'X-WOP-PositionVoice: 1' in read(w/'DBM-VPWOP.toc')
for pack in ([addon,w] if adapted else [addon]):
 assert {p.relative_to(pack/'PositionVoice').as_posix() for p in (pack/'PositionVoice').rglob('*.ogg')} >= audio
 for path in audio:
  data=(pack/'PositionVoice'/path).read_bytes()
  assert data.startswith(b'OggS') and b'vorbis' in data[:100],path
 print(pack.name,len(audio),'positional audio files OK')
lua=LuaRuntime(unpack_returned_tuples=True)
lua.execute('priv={GetPrototype=function(self,n)return DBM end};DBM={Options={ChosenVoicePack2="WOP",ShowReminders=true},VoiceVersions={WOP=21},IsNoneValue=function()return false end};')
for fn in ['VoicePackSounds.lua','VoicePacks.lua']:
 lua.execute(read(next(core.rglob(fn))),'DBM-Core',lua.globals().priv)
lua.execute('DBM:CheckVoicePackVersion("WOP");assert(priv.swFilterDisabled==21 and not priv.voiceSessionDisabled);assert(DBM:GetVoicePackSounds().gathershare==0)')
sounds=list(lua.eval('DBM:GetVoicePackSounds()').keys())
print('DBM voice registry OK:',len(sounds),'regular sounds')
if adapted:
 assert 'X-DBM-Voice-Version: 21' in read(w/'DBM-VPWOP.toc')
 assert all((w/(i+'.ogg')).is_file() for i in sounds)
 assert all((w/f'count/{i}.ogg').is_file() for i in range(1,12))
 print('Native WOP registry OK:',len(sounds),'regular sounds, 11 countdown sounds')
