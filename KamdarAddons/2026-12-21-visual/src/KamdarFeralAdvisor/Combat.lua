-- Společná pasivní telemetrie, WoW 3.3.5a (combat log s 8 základními argumenty).
if KamdarCombatDataV1 then return end
local C={active=false,history={}}
KamdarCombatDataV1=C
local function reset(now)
 C.biteEstimate=nil; C.start=now; C.out=0; C.incoming=0; C.hits=0; C.crit=0; C.spells={}; C.targets={}; C.attackers={}; C.active=true
end
local function target(guid,now)
 if not C.targets[guid] then C.targets[guid]={start=now,damage=0,hits=0,spells={}} end
 return C.targets[guid]
end
function C:elapsed() return self.active and math.max(0,GetTime()-self.start) or (self.duration or 0) end
function C:target(guid)
 local t=self.active and self.targets[guid]
 if not t then return nil end
 local duration=math.max(1,GetTime()-t.start)
 local dps=t.damage/duration
 return t,dps,duration
end
local f=CreateFrame("Frame")
for _,e in ipairs({"PLAYER_REGEN_DISABLED","PLAYER_REGEN_ENABLED","COMBAT_LOG_EVENT_UNFILTERED","PLAYER_ENTERING_WORLD"}) do f:RegisterEvent(e) end
f:SetScript("OnEvent",function(_,event,...)
 local now=GetTime()
 if event=="PLAYER_ENTERING_WORLD" then C.active=false; return end
 if event=="PLAYER_REGEN_DISABLED" then
  if not C.active then reset(now) end
  local guid=UnitGUID("target"); if guid then target(guid,now) end
  return
 end
 if event=="PLAYER_REGEN_ENABLED" then
  if C.active then
   C.duration=math.max(0.1,now-C.start); C.active=false
   table.insert(C.history,1,{time=time(),duration=C.duration,out=C.out,incoming=C.incoming,hits=C.hits,crit=C.crit,spells=C.spells})
   if #C.history>20 then table.remove(C.history) end
  end
  return
 end
 local _,kind,src,srcname,srcflags,dst,dstname,dstflags,a,b,c,d,e,g,h,i,j,k,l=...
 local amount,over,critical,school,spell
 if kind=="SWING_DAMAGE" then amount,over,school,critical=a,b,c,h; spell="Auto Attack"
 elseif kind=="SPELL_DAMAGE" or kind=="SPELL_PERIODIC_DAMAGE" or kind=="RANGE_DAMAGE" or kind=="DAMAGE_SHIELD" then amount,over,school,critical=d,e,g,k; spell=b
 elseif kind=="ENVIRONMENTAL_DAMAGE" then amount,over,critical=b,c,i; spell=a
 else return end
 if type(amount)~="number" or amount<=0 then return end
 local me=UnitGUID("player")
 if not me or (src~=me and dst~=me) then return end
 if not C.active then
  if not UnitAffectingCombat("player") then return end
  reset(now)
 end
 critical=critical==true or critical==1
 local effective=math.max(0,amount-math.max(0,tonumber(over) or 0))
 if src==me and dst and dst~=me then
  local t=target(dst,now)
  C.out=C.out+effective; C.hits=C.hits+1
  t.damage=t.damage+effective; t.hits=t.hits+1
  if critical then C.crit=C.crit+1 end
  spell=spell or "?"
  local function add(tab)
   local s=tab[spell] or {damage=0,hits=0,crit=0,normal=0,normalDamage=0}
   tab[spell]=s; s.damage=s.damage+effective; s.hits=s.hits+1
   if critical then s.crit=s.crit+1 elseif (tonumber(over) or 0)<=0 then s.normal=s.normal+1; s.normalDamage=s.normalDamage+amount end
  end
  add(C.spells); add(t.spells)
  -- Srovnání poslední předpovědi Bite s reálným ne-kritickým zásahem.
  local est=C.biteEstimate
  if est and kind=="SPELL_DAMAGE" and spell==GetSpellInfo(22568) and est.guid==dst and now-est.time<1.2 and est.mid>0 and not critical and (tonumber(over) or 0)<=0 then
   local ratio=math.max(0,math.min(2,amount/est.mid))
   t.biteSamples=(t.biteSamples or 0)+1
   t.biteRatio=((t.biteRatio or 0)*(t.biteSamples-1)+ratio)/t.biteSamples
   C.biteEstimate=nil
  end
 end
 if dst==me and src~=me then
  C.incoming=C.incoming+effective
  if src then C.attackers[src]=true end
 end
end)
