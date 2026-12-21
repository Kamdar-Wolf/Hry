-- Jediné dynamické doporučení je informační, nikoli cast button.
-- Pevná tlačítka používají SecureActionButtonTemplate a mění atributy jen mimo boj.
local C=KamdarCombatDataV1
local db,preview,barPreview,dirty,lastScan=nil,false,false,true,0
local spells={
 {id=1082,key="Claw",cost=45,icon="Ability_Druid_Rake"},
 {id=33876,key="Mangle",cost=45,icon="Ability_Druid_Mangle2"},
 {id=1822,key="Rake",cost=40,icon="Ability_Druid_Disembowel"},
 {id=1079,key="Rip",cost=30,icon="Ability_GhoulFrenzy",finish=true},
 {id=22568,key="Bite",cost=35,icon="Ability_Druid_FerociousBite",finish=true},
 {id=52610,key="Roar",cost=25,icon="Ability_Druid_SkinTeeth",self=true,finish=true},
 {id=5217,key="Fury",cost=0,icon="Ability_Mount_JungleTiger",self=true},
 {id=5221,key="Shred",cost=60,icon="Spell_Shadow_VampiricAura"}
}
local byID={}
for _,s in ipairs(spells) do byID[s.id]=s;s.texture="Interface\\Icons\\"..s.icon end
local function say(s) DEFAULT_CHAT_FRAME:AddMessage("|cff8fe9a3KFA|r "..s) end
local function locked() return (InCombatLockdown and InCombatLockdown()) or UnitAffectingCombat("player") end
local function cat()
 for i=1,GetNumShapeshiftForms() do local _,name,active=GetShapeshiftFormInfo(i); if active and name==GetSpellInfo(768) then return true end end
 return false
end
local function text(parent,size,x,y)
 local t=parent:CreateFontString(nil,"OVERLAY");t:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE");t:SetPoint("TOPLEFT",x,y);return t
end
local function rect(parent,layer,r,g,b,a)
 local t=parent:CreateTexture(nil,layer);t:SetTexture(r,g,b,a);return t
end
local f=CreateFrame("Frame","KamdarFeralAdvisorHUD",UIParent)
f:SetSize(86,111);f:SetFrameStrata("HIGH");f:SetMovable(true);f:SetClampedToScreen(true);f:RegisterForDrag("LeftButton");f:EnableMouse(false);f:Hide()
local border=rect(f,"BACKGROUND",.12,.15,.18,.9);border:SetAllPoints()
local glow=rect(f,"BORDER",.32,.81,.45,.95);glow:SetPoint("TOPLEFT",8,-5);glow:SetSize(70,70)
local icon=f:CreateTexture(nil,"ARTWORK");icon:SetSize(64,64);icon:SetPoint("TOPLEFT",11,-8);icon:SetTexCoord(.07,.93,.07,.93)
local overlay=rect(f,"OVERLAY",0,0,0,.7);overlay:SetAllPoints(icon);overlay:Hide()
local wait=text(f,14,0,-29);wait:ClearAllPoints();wait:SetPoint("CENTER",icon,"CENTER",0,0)
local eta=text(f,10,5,-78);eta:SetWidth(76);eta:SetJustifyH("CENTER")
local energy=CreateFrame("StatusBar",nil,f);energy:SetPoint("TOPLEFT",6,-91);energy:SetSize(74,7);energy:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar");energy:SetMinMaxValues(0,100);energy:SetStatusBarColor(1,.76,.19)
local energyBg=rect(energy,"BACKGROUND",.25,.21,.10,1);energyBg:SetAllPoints()
local combo={}
for i=1,5 do local t=rect(f,"ARTWORK",.25,.27,.3,1);t:SetSize(12,6);t:SetPoint("TOPLEFT",6+(i-1)*15,-102);combo[i]=t end
local drag=text(f,10,0,12);drag:SetText("PŘESUŇ /kfa lock");drag:Hide()
local function save(frame,prefix)
 local x,y=frame:GetCenter()
 if x and y then local scale=frame:GetEffectiveScale()/UIParent:GetEffectiveScale();db[prefix.."x"]=x*scale/UIParent:GetWidth();db[prefix.."y"]=y*scale/UIParent:GetHeight() end
end
local function restore(frame,prefix,scale,dx,dy)
 frame:SetScale(scale);frame:ClearAllPoints()
 local x,y=db[prefix.."x"],db[prefix.."y"]
 if x and y then local ratio=UIParent:GetEffectiveScale()/frame:GetEffectiveScale();frame:SetPoint("CENTER",UIParent,"BOTTOMLEFT",x*UIParent:GetWidth()*ratio,y*UIParent:GetHeight()*ratio)
 else frame:SetPoint("CENTER",UIParent,"CENTER",dx,dy) end
end
f:SetScript("OnDragStart",function(self) if preview then self:StartMoving() end end)
f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing();save(self,"") end)
-- Statická řada. Nesmí být rodičem ani kotvou dynamického HUD.
local bar=CreateFrame("Frame","KamdarFeralAdvisorCastBar",UIParent)
bar:SetSize(296,48);bar:SetMovable(true);bar:SetClampedToScreen(true);bar:SetFrameStrata("HIGH");bar:RegisterForDrag("LeftButton");bar:EnableMouse(false);bar:Hide()
local bg=rect(bar,"BACKGROUND",.05,.07,.09,.75);bg:SetAllPoints()
local barHint=text(bar,10,0,12);barHint:SetText("Pevná tlačítka – /kfa barlock");barHint:Hide()
local secureOK=true
for i,s in ipairs(spells) do
 local ok,b=pcall(CreateFrame,"Button","KFA_Cast_"..s.key,bar,"SecureActionButtonTemplate")
 if not ok or not b then secureOK=false;break end
 s.button=b;b:SetSize(32,32);b:SetPoint("TOPLEFT",bar,"TOPLEFT",5+(i-1)*36,-5);b:RegisterForClicks("LeftButtonUp")
 s.back=rect(b,"BACKGROUND",.22,.25,.28,1);s.back:SetAllPoints()
 s.pic=b:CreateTexture(nil,"ARTWORK");s.pic:SetPoint("TOPLEFT",2,-2);s.pic:SetPoint("BOTTOMRIGHT",-2,2);s.pic:SetTexture(s.texture);s.pic:SetTexCoord(.07,.93,.07,.93)
 s.caption=text(b,8,0,-33);s.caption:SetWidth(32);s.caption:SetJustifyH("CENTER");s.caption:SetText(s.key)
 b:SetScript("OnEnter",function(self) if GameTooltip then GameTooltip:SetOwner(self,"ANCHOR_TOP");if s.slot then GameTooltip:SetSpell(s.slot,BOOKTYPE_SPELL) else GameTooltip:SetText("Nenaučeno: "..s.key) end;GameTooltip:Show() end end)
 b:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
end
bar:SetScript("OnDragStart",function(self) if barPreview and not locked() then self:StartMoving() end end)
bar:SetScript("OnDragStop",function(self) if not locked() then self:StopMovingOrSizing();save(self,"bar") end end)
local tip=CreateFrame("GameTooltip","KFAScan",UIParent,"GameTooltipTemplate")
local function scan()
 for _,s in ipairs(spells) do
  s.slot=nil;s.rank=-1;s.values={};s.cost=({[1082]=45,[33876]=45,[1822]=40,[1079]=30,[22568]=35,[52610]=25,[5217]=0,[5221]=60})[s.id]
  s.ratio=nil;s.cap=30;s.duration=12
  local name,_,tex=GetSpellInfo(s.id);s.name=name;if tex then s.texture=tex end
 end
 for tab=1,GetNumSpellTabs() do
  local _,_,offset,count=GetSpellTabInfo(tab)
  for slot=offset+1,offset+count do
   local name,rank=GetSpellName(slot,BOOKTYPE_SPELL)
   for _,s in ipairs(spells) do if name and name==s.name then local n=tonumber((rank or ""):match("%d+")) or 0;if n>=s.rank then s.slot=slot;s.rank=n end end end
  end
 end
 for _,s in ipairs(spells) do
  if s.slot then
   tip:SetOwner(UIParent,"ANCHOR_NONE");tip:ClearLines();tip:SetSpell(s.slot,BOOKTYPE_SPELL)
   local lines={}
   for i=1,tip:NumLines() do local l=_G["KFAScanTextLeft"..i];if l and l:GetText() then lines[#lines+1]=l:GetText() end end
   tip:Hide()
   local txt=table.concat(lines," "):lower():gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
   s.cost=tonumber(txt:match("(%d+)%s+energy")) or s.cost
   if s.id==1079 or s.id==22568 then
    s.ratio=tonumber(txt:match("into%s+([%d%.]+)%s+additional"));s.cap=tonumber(txt:match("maximum%s+of%s+(%d+)%s+extra")) or 30
    s.duration=tonumber(txt:match("over%s+(%d+)%s+sec")) or 12
    for i=1,5 do local pattern=i.."%s+points?%s*:%s*";local lo,hi=txt:match(pattern.."(%d+)%s*%-%s*(%d+)");if not lo then lo=txt:match(pattern.."(%d+)%s+damage");hi=lo end;if lo then s.values[i]=(tonumber(lo)+tonumber(hi))/2 end end
   end
  end
  if s.pic then s.pic:SetTexture(s.texture) end
 end
 dirty=false;lastScan=GetTime()
end
local secureDirty=true
local function configureBar()
 if not secureOK or locked() then return end
 if secureDirty then
  for _,s in ipairs(spells) do
   local b=s.button
   b:SetAttribute("type",s.slot and "spell" or nil)
   b:SetAttribute("spell",s.slot and s.name or nil)
   b:SetAttribute("unit",s.self and "player" or "target")
   s.boundName=s.slot and s.name or nil
  end
  secureDirty=false
 end
 if barPreview or (db.buttons~=false and cat()) then bar:Show() else bar:Hide() end
end
local function aura(unit,id,filter)
 local name=byID[id].name;if not name then return 0 end
 for i=1,40 do local n,_,_,_,_,_,exp,caster=UnitAura(unit,i,filter);if not n then break end;if n==name and (unit=="player" or caster=="player") then return exp and math.max(0,exp-GetTime()) or 0 end end
 return 0
end
local function cooldown(s)
 if not s.slot then return math.huge end
 local start,duration,enabled=GetSpellCooldown(s.slot,BOOKTYPE_SPELL)
 if enabled==0 then return math.huge end
 return math.max(0,(start or 0)+(duration or 0)-GetTime())
end
local function usable(s,e,cp,ignoreGCD)
 if not s.slot or (s.finish and cp==0) then return false end
 local use,noEnergy=IsUsableSpell(s.slot,BOOKTYPE_SPELL)
 if not use or noEnergy or e<s.cost then return false end
 if not s.self and IsSpellInRange(s.slot,BOOKTYPE_SPELL,"target")==0 then return false end
 if not ignoreGCD and cooldown(s)>.08 then return false end
 return true
end
local function known(id) local s=byID[id];return s and s.slot and s end
local function recommend(cp,e,hp,ttd,t)
 local bite,rip=known(22568),known(1079)
 local ripLeft=aura("target",1079,"HARMFUL")
 local rakeLeft=aura("target",1822,"HARMFUL")
 local biteValue=bite and bite.values[cp]
 if biteValue then
  biteValue=biteValue+math.min(bite.cap,math.max(0,e-bite.cost))*(bite.ratio or 0)
  if e>=bite.cost then C.biteEstimate={guid=UnitGUID("target"),time=GetTime(),mid=biteValue} end
  biteValue=biteValue*(t and t.biteRatio or 1)
 end
 local function pick(s,why)
  if not s then return nil end
  if usable(s,e,cp,false) then return s,why end
  if e<s.cost then return s,"energie" end
  if cooldown(s)>.08 then return s,"cooldown" end
  return s,"dosah"
 end
 -- Fury je okamžitá priorita jen pokud je použitelná a není na cooldownu.
 local fury=known(5217)
 if fury and e<=30 and aura("player",5217,"HELPFUL")<1 and usable(fury,e,cp,false) then return fury,"energie" end
 if cp>0 and biteValue and t and t.biteRatio and biteValue>=hp and bite then return pick(bite,"rychlé zakončení") end
 local roar=known(52610)
 if cp>0 and roar and aura("player",52610,"HELPFUL")<2 and (not ttd or ttd>6) then return pick(roar,"bonus poškození") end
 if cp>=4 then
  local ripValue=rip and rip.values[cp]
  if ripValue and ripLeft<1 and ttd and ttd>=6 then
   local effective=ripValue*math.min(1,math.floor(ttd/2)*2/rip.duration)
   if not biteValue or effective>biteValue then return pick(rip,"krvácení") end
  end
  if bite then return pick(bite,"okamžité poškození") end
  if rip and ripLeft<1 and (not ttd or ttd>=6) then return pick(rip,"krvácení") end
 end
 local rake=known(1822);if rake and rakeLeft<1 and (not ttd or ttd>=6) then return pick(rake,"krvácení") end
 local builder=known(33876) or known(1082)
 if builder then return pick(builder,"combo point") end
 return nil,"nenaučeno"
end
local function update()
 if not db then return end
 if dirty or GetTime()-lastScan>2 then scan();secureDirty=true end
 if not locked() then configureBar() end
 local active=cat() and UnitExists("target") and UnitCanAttack("player","target") and not UnitIsDeadOrGhost("target")
 if db.hidden and not preview or not active and not preview then f:Hide();for _,s in ipairs(spells) do if s.back then s.back:SetTexture(.22,.25,.28,1);s.pic:SetVertexColor(.65,.65,.65) end end;return end
 f:Show();f:SetAlpha(db.opacity or 1)
 local cp=GetComboPoints("player","target") or 0;local e=UnitPower("player",3) or 0
 local t,dps,sec=C:target(UnitGUID("target"));local hp=UnitHealth("target") or 0
 local ttd=t and t.hits>=3 and sec>=2 and dps>0 and hp/dps or nil
 local s,why=recommend(cp,e,hp,ttd,t)
 local ready=s and usable(s,e,cp,false)
 icon:SetTexture(s and s.texture or "Interface\\Icons\\INV_Misc_PocketWatch_01")
 glow:SetTexture(ready and .25 or .88,ready and .9 or .26,ready and .45 or .2,1)
 if ready then overlay:Hide();wait:SetText("");eta:SetText(s.key)
 else
  overlay:Show();wait:SetText("ČEKEJ")
  if s and e<s.cost then eta:SetText(string.format("+%d energie",math.ceil(s.cost-e)))
  elseif s and cooldown(s)<math.huge and cooldown(s)>.08 then eta:SetText(string.format("%.1f s",cooldown(s)))
  else eta:SetText(s and (why=="dosah" and "Mimo dosah" or why) or "Nenaučeno") end
 end
 energy:SetValue(e);for i,v in ipairs(combo) do if i<=cp then v:SetTexture(1,.72,.15,1) else v:SetTexture(.23,.25,.28,1) end end
 for _,v in ipairs(spells) do if v.back then
  local rec=ready and v==s and v.boundName
  v.back:SetTexture(rec and .22 or .18,rec and 1 or .2,rec and .42 or .25,1)
  v.pic:SetVertexColor(rec and 1 or .55,rec and 1 or .55,rec and 1 or .55)
 end end
end
local ev=CreateFrame("Frame")
for _,e in ipairs({"ADDON_LOADED","SPELLS_CHANGED","PLAYER_ENTERING_WORLD","UPDATE_SHAPESHIFT_FORM","PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED","PLAYER_TARGET_CHANGED","PLAYER_EQUIPMENT_CHANGED","UNIT_AURA"}) do ev:RegisterEvent(e) end
ev:SetScript("OnEvent",function(_,event,arg)
 if event=="ADDON_LOADED" then
  if arg~="KamdarFeralAdvisor" then return end
  KamdarFeralAdvisorDB=KamdarFeralAdvisorDB or {};db=KamdarFeralAdvisorDB
  restore(f,"",db.scale or 1,0,-125);if not locked() then restore(bar,"bar",db.barScale or 1,0,-205) end
  if not secureOK then say("Pevná tlačítka klient nepodporuje; grafický rádce funguje samostatně.") end
 elseif event=="UNIT_AURA" and arg~="player" then return end
 dirty=true
end)
local elapsed=0;ev:SetScript("OnUpdate",function(_,dt) elapsed=elapsed+dt;if elapsed>=.2 then elapsed=0;update() end end)
SLASH_KFA1="/kfa"
SlashCmdList.KFA=function(msg)
 if not db then return end
 local cmd,arg=msg:match("^%s*(%S*)%s*(.-)%s*$");cmd=cmd:lower()
 local barCommand=cmd=="buttons" or cmd=="barunlock" or cmd=="barlock" or cmd=="barscale"
 if barCommand and not secureOK then say("Pevná tlačítka nejsou v klientu dostupná.");return end
 if barCommand and locked() then say("Tuto změnu proveď mimo boj.");return end
 if cmd=="unlock" then preview=true;f:EnableMouse(true);drag:Show()
 elseif cmd=="lock" then f:StopMovingOrSizing();save(f,"");preview=false;f:EnableMouse(false);drag:Hide()
 elseif cmd=="center" then db.x=nil;db.y=nil;restore(f,"",db.scale or 1,0,-125)
 elseif cmd=="toggle" then db.hidden=not db.hidden
 elseif cmd=="scale" then local n=tonumber(arg);if n and n>=.5 and n<=2 then db.scale=n;restore(f,"",n,0,-125) end
 elseif cmd=="opacity" then local n=tonumber(arg);if n and n>=.3 and n<=1 then db.opacity=n end
 elseif cmd=="buttons" then db.buttons=db.buttons==false;configureBar();say("Pevná tlačítka: "..(db.buttons and "zapnuta" or "vypnuta"))
 elseif cmd=="barunlock" then barPreview=true;bar:EnableMouse(true);barHint:Show();bar:Show()
 elseif cmd=="barlock" then bar:StopMovingOrSizing();save(bar,"bar");barPreview=false;bar:EnableMouse(false);barHint:Hide()
 elseif cmd=="barscale" then local n=tonumber(arg);if n and n>=.5 and n<=2 then db.barScale=n;restore(bar,"bar",n,0,-205) end
 elseif cmd=="macros" then
  say("Každé makro je pevné. Přesuň ho do spell baru. Doporučení ho během boje nemění.")
  for _,s in ipairs(spells) do if s.slot then say(s.name..": /click KFA_Cast_"..s.key) end end
 elseif cmd=="reset" then
  if locked() then say("Obnovení proveď mimo boj.");return end
  for _,k in ipairs({"x","y","barx","bary","scale","barScale","opacity","hidden","buttons"}) do db[k]=nil end
  restore(f,"",1,0,-125);restore(bar,"bar",1,0,-205)
 else
  say("Kamdar Feral Advisor 1.0.0 – nápověda")
  say("/kfa nebo /kfa help – nápověda; zelená = doporučení, ČEKEJ = necastit")
  say("/kfa unlock – přesun HUD; /kfa lock – zámek; /kfa center – výchozí poloha")
  say("/kfa toggle – zobraz/skryj doporučení")
  say("/kfa scale 1.2 – velikost 0.5–2; /kfa opacity 0.7 – krytí 0.3–1")
  say("/kfa buttons – zapni/vypni pevnou řadu (mimo boj)")
  say("/kfa barunlock – přesun řady mimo boj; /kfa barlock – zámek")
  say("/kfa barscale 1.2 – velikost řady mimo boj (0.5–2)")
  say("/kfa macros – vypíše pevná makra pro spell bar; /kfa reset – výchozí nastavení")
  say("Dynamická ikona je jen rádce; bezpečná tlačítka mají pevné spelly. ČEKEJ neblokuje jiné klávesy.")
  return
 end
 update()
end
