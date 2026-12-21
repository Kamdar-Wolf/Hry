local f=CreateFrame("Frame","KamdarFeralDamageFrame",UIParent)
f:SetSize(300,215)
f:SetPoint("TOPLEFT",TargetFrame or UIParent,TargetFrame and "TOPRIGHT" or "TOPLEFT",12,0)
f:SetFrameStrata("HIGH")
f:SetMovable(true)
f:SetClampedToScreen(true)
f:RegisterForDrag("LeftButton")
f:Hide()
local tip=CreateFrame("GameTooltip","KFDScan",UIParent,"GameTooltipTemplate")
local spells={{id=1079,label="Rip",icon="ability_ghoulfrenzy"},{id=22568,label="Ferocious Bite",icon="ability_druid_ferociousbite"}}
local preview=false
local db,root
local C=KamdarCombatDataV1
local function say(msg) DEFAULT_CHAT_FRAME:AddMessage("|cffffcc00KFD:|r "..msg) end
local function savePosition()
 if not db then return end
 local x,y=f:GetCenter()
 if not x or not y then return end
 local ratio=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
 db.x=x*ratio/UIParent:GetWidth()
 db.y=y*ratio/UIParent:GetHeight()
end
local function restore()
 f:SetScale(db.scale or 1)
 f:ClearAllPoints()
 if db.x and db.y then
  local ratio=UIParent:GetEffectiveScale()/f:GetEffectiveScale()
  f:SetPoint("CENTER",UIParent,"BOTTOMLEFT",db.x*UIParent:GetWidth()*ratio,db.y*UIParent:GetHeight()*ratio)
 else
  f:SetPoint("TOPLEFT",TargetFrame or UIParent,TargetFrame and "TOPRIGHT" or "TOPLEFT",12,-20)
 end
end
local handle=f:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
handle:SetPoint("BOTTOM",f,"TOP",0,3)
handle:SetText("PŘESUŇ HUD - /kfd lock")
handle:Hide()
local energyLine=f:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
energyLine:SetPoint("BOTTOMLEFT",f,"BOTTOMLEFT",0,2)

local dirty=true
local function font(x,y,size)
 local t=f:CreateFontString(nil,"OVERLAY")
 t:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE")
 t:SetPoint("TOPLEFT",f,"TOPLEFT",x,y)
 return t
end
for j,s in ipairs(spells) do
 local x=(j-1)*135
 local icon=f:CreateTexture(nil,"ARTWORK")
 icon:SetSize(18,18)
 icon:SetPoint("TOPLEFT",f,"TOPLEFT",x,0)
 icon:SetTexture("Interface\\Icons\\"..s.icon)
 s.title=font(x+21,-2,10)
 s.rows={}
 for i=1,5 do s.rows[i]=font(x+21,-18-(i-1)*13,10) end
 s.footer=font(x+21,-85,9)
end
energyLine:ClearAllPoints()
energyLine:SetPoint("TOPLEFT",f,"TOPLEFT",0,-103)
local advice=font(0,-120,12)
local reason=font(0,-137,10)
local stats=font(0,-153,10)
local efficiency=font(0,-169,10)
local calibration=font(0,-185,10)
for _,line in ipairs({advice,reason,stats,efficiency,calibration}) do line:SetWidth(300); line:SetJustifyH("LEFT") end
local function scan(s)
 s.values={} s.slot=nil s.rank=nil s.ratio=nil s.cost=s.id==1079 and 30 or 35
 local wanted=GetSpellInfo(s.id)
 local slot,best=nil,-1
 for tab=1,GetNumSpellTabs() do
  local _,_,offset,count=GetSpellTabInfo(tab)
  for i=offset+1,offset+count do
   local name,rank=GetSpellName(i,BOOKTYPE_SPELL)
   if wanted and name==wanted then
    local n=tonumber((rank or ""):match("%d+")) or 0
    if n>=best then slot,best=i,n end
   end
  end
 end
 if not slot then return end
 s.rank=best; s.slot=slot
 tip:SetOwner(UIParent,"ANCHOR_NONE")
 tip:ClearLines()
 tip:SetSpell(slot,BOOKTYPE_SPELL)
 local lines={}
 for i=1,tip:NumLines() do
  local t=_G["KFDScanTextLeft"..i]
  if t and t:GetText() then lines[#lines+1]=t:GetText() end
 end
 tip:Hide()
 local text=table.concat(lines," "):lower():gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
 s.cost=tonumber(text:match("(%d+)%s+energy")) or s.cost
 s.ratio=tonumber(text:match("into%s+([%d%.]+)%s+additional"))
 s.cap=tonumber(text:match("maximum%s+of%s+(%d+)%s+extra")) or 30
 s.duration=tonumber(text:match("over%s+(%d+)%s+sec"))
 for i=1,5 do
  local p=i.."%s+points?%s*:%s*"
  local lo,hi=text:match(p.."(%d+)%s*%-%s*(%d+)")
  if not lo then lo=text:match(p.."(%d+)%s+damage") hi=lo end
  if lo then s.values[i]={tonumber(lo),tonumber(hi)} end
 end
end
local function round(n) return math.floor(n+0.5) end
local lastScan=0
local function aura(unit,id,filter)
 local wanted=GetSpellInfo(id)
 if not wanted then return 0 end
 for i=1,40 do
  local name,_,_,_,_,duration,expires,caster=UnitAura(unit,i,filter)
  if not name then break end
  if name==wanted and (unit=="player" or caster=="player") then
   return expires and math.max(0,expires-GetTime()) or 0
  end
 end
 return 0
end
local function learned(id)
 local wanted=GetSpellInfo(id)
 if not wanted then return nil end
 local slot
 for tab=1,GetNumSpellTabs() do
  local _,_,offset,count=GetSpellTabInfo(tab)
  for i=offset+1,offset+count do if GetSpellName(i,BOOKTYPE_SPELL)==wanted then slot=i end end
 end
 return slot
end
local known={}
local function ready(id)
 local slot=known[id]
 if not slot then return false end
 local start,duration,enabled=GetSpellCooldown(slot,BOOKTYPE_SPELL)
 local usable,noEnergy=IsUsableSpell(slot,BOOKTYPE_SPELL)
 if not usable or noEnergy or enabled==0 or ((duration or 0)>1.5 and (start or 0)+(duration or 0)>GetTime()+0.1) then return false end
 local range=IsSpellInRange(slot,BOOKTYPE_SPELL,"target")
 return range~=0
end
local function recommend(cp,energy,hp,ttd,rip,bite,ratio)
 local ripLeft=aura("target",1079,"HARMFUL")
 local rakeLeft=aura("target",1822,"HARMFUL")
 if cp>0 and bite and ready(22568) and hp>0 and ratio and bite>=hp then
  return "Ferocious Bite","Odhad podle zásahů v tomto boji"
 end
 if cp>0 and ready(52610) and aura("player",52610,"HELPFUL")<2 and (not ttd or ttd>6) then
  return "Savage Roar","Obnov bonus fyzického poškození"
 end
 if cp>=4 then
  if rip and ready(1079) and ripLeft<1 and ttd and ttd>=6 then
   local usableRip=rip*math.min(1,math.floor(ttd/2)*2/(spells[1].duration or 12))
   if not bite or usableRip>bite then return "Rip",string.format("Odhad využitého krvácení: %.0f",usableRip) end
  end
  if bite and ready(22568) then return "Ferocious Bite",ripLeft>1 and "Rip již běží" or (ttd and "Krátký boj / okamžité DMG" or "DPS zatím nejisté") end
 end
 if energy<=40 and ready(5217) and aura("player",5217,"HELPFUL")<1 then return "Tiger's Fury","Dostupný cooldown" end
 if ready(1822) and rakeLeft<1 and (not ttd or ttd>=6) then return "Rake","Obnov krvácení" end
 if ready(33876) then return "Mangle (Cat)","Získej combo pointy" end
 if ready(1082) then return "Claw","Získej combo pointy" end
 return "Počkej","Energie, dosah nebo cooldown"
end
local prevEnergy,prevTime,regenRate= nil,nil,10
local function update()
 if not db then return end
 local cat=false
 for i=1,GetNumShapeshiftForms() do
  local _,name,active=GetShapeshiftFormInfo(i)
  if active and name==GetSpellInfo(768) then cat=true end
 end
 if not preview and not (cat and UnitAffectingCombat("player") and UnitExists("target") and UnitCanAttack("player","target") and not UnitIsDeadOrGhost("target")) then prevEnergy=nil; prevTime=nil; f:Hide() return end
 if dirty or GetTime()-lastScan>2 then
  for _,s in ipairs(spells) do scan(s); known[s.id]=s.slot end
  for _,id in ipairs({52610,5217,1822,33876,1082}) do known[id]=learned(id) end
  dirty=false; lastScan=GetTime()
 end
 f:Show()
 local cp=GetComboPoints("player","target") or 0
 local energy=UnitPower("player",3) or 0
 local now=GetTime()
 if not cat then prevEnergy=nil; prevTime=nil end
 if cat and prevEnergy and prevTime and now>prevTime and now-prevTime<1 and energy<100 then
  local delta=energy-prevEnergy
  if delta>0 and delta<=5 then regenRate=math.max(7,math.min(15,regenRate*.8+.2*delta/(now-prevTime))) end
 end
 if cat then prevEnergy,prevTime=energy,now end
 local hp=UnitExists("target") and UnitHealth("target") or 0
 local guid=UnitGUID("target")
 local t,dps,seconds=C:target(guid)
 local reliable=t and t.hits>=3 and seconds>=2 and dps>0
 local ttd=reliable and hp>0 and hp/dps or nil
 local ratio=t and t.biteRatio
 local rip,bite,ripCost,biteCost
 local base,positive,negative=UnitAttackPower("player")
 local ap=(base or 0)+(positive or 0)+(negative or 0)
 local crit=GetCritChance and GetCritChance() or 0
 advice:SetText(""); reason:SetText(""); stats:SetText(""); efficiency:SetText(""); calibration:SetText("")
 f:SetAlpha(db.opacity or 1)
 f:SetHeight(db.compact and 150 or 215)
 energyLine:SetText("")
 for _,s in ipairs(spells) do
  s.title:SetText(s.label..(s.rank and " R"..s.rank or ""))
  local bonus=0
  if s.id==22568 and s.ratio then bonus=math.min(s.cap,math.max(0,energy-s.cost))*s.ratio end
  for i=1,5 do
   local v=s.values[i]
   local str="--"
   if v then
    local lo,hi=round(v[1]+bonus),round(v[2]+bonus)
    str=lo==hi and tostring(lo) or lo.."-"..hi
   end
   local row=s.rows[i]
   row:SetText(i..": "..str)
   row:ClearAllPoints()
   if db.compact then
    row:SetPoint("TOPLEFT",f,"TOPLEFT",(s.id==1079 and 0 or 135)+21,-20)
    if i==(cp>0 and cp or 1) then row:Show() else row:Hide() end
   else
    row:SetPoint("TOPLEFT",f,"TOPLEFT",(s.id==1079 and 0 or 135)+21,-18-(i-1)*13)
    row:Show()
   end
   if i==cp and v then
    if s.id==1079 then rip=(v[1]+v[2])/2; ripCost=s.cost
    else
     local mid=(v[1]+v[2])/2+bonus; bite=mid*(ratio or 1); biteCost=s.cost+math.min(s.cap or 30,math.max(0,energy-s.cost))
     if guid and energy>=s.cost then C.biteEstimate={guid=guid,time=GetTime(),mid=mid} end
    end
   end
   if i==cp then
    row:SetAlpha(1)
    if energy<s.cost then row:SetTextColor(1,.25,.25)
    elseif hp>0 and v and (s.id==1079 and ttd and ttd>=(s.duration or 12) and v[1]>=hp or s.id==22568 and ratio and v[1]+bonus>=hp/(math.max(.01,ratio))) then row:SetTextColor(.3,1,.4)
    else row:SetTextColor(1,.85,.1) end
   else row:SetTextColor(.85,.85,.85) row:SetAlpha(.8) end
  end
  if s.id==22568 and s.ratio then
   energyLine:SetText(string.format("Energie: %d/%d | Bonus +%d/%d | ~%.1fs",energy,s.cost+s.cap,round(bonus),round(s.cap*s.ratio),math.max(0,s.cost+s.cap-energy)/regenRate))
   energyLine:SetTextColor(energy<s.cost and 1 or .8,energy<s.cost and .3 or .8,.5)
  end
  s.footer:ClearAllPoints()
  s.footer:SetPoint("TOPLEFT",f,"TOPLEFT",(s.id==1079 and 0 or 135)+21,db.compact and -35 or -85)
  s.footer:SetText(not s.rank and "Nenaučeno" or not s.values[1] and "Chybí údaje" or energy<s.cost and "Málo energie" or s.id==1079 and ("Celkem / "..(s.duration or 12).."s") or s.ratio and ("+"..round(bonus).." DMG") or "Základní DMG")
 end
 local shift=db.compact and 65 or 0
 local ys={103,120,137,153,169,185}
 for j,line in ipairs({energyLine,advice,reason,stats,efficiency,calibration}) do
  line:ClearAllPoints(); line:SetPoint("TOPLEFT",f,"TOPLEFT",0,-ys[j]+shift)
 end
 if db.advisor~=false then
  local name,why=recommend(cp,energy,hp,ttd,rip,bite,ratio)
  advice:SetText("Doporučení: "..name); advice:SetTextColor(.5,1,.6)
  reason:SetText(why)
 end
 stats:SetText(reliable and string.format("DPS cíle %.0f | prům. zásah %.0f | zbývá ~%.1fs",dps,t.damage/t.hits,ttd or 0) or "DPS cíle: sbírám data (min. 3 zásahy / 2 s)")
 if rip or bite then efficiency:SetText(string.format("DMG/energie: Rip %s | Bite %s",rip and string.format("%.1f",rip/ripCost) or "--",bite and string.format("%.1f",bite/biteCost) or "--")) end
 calibration:SetText(string.format("AP %.0f | Krit %.1f%% | Bite %s",ap,crit,ratio and string.format("x%.2f (%d)",ratio,t.biteSamples) or "odhad"))
end
local c=CreateFrame("Frame")
for _,e in ipairs({"PLAYER_ENTERING_WORLD","SPELLS_CHANGED","UNIT_ATTACK_POWER","UNIT_AURA","UNIT_STATS","PLAYER_EQUIPMENT_CHANGED","UPDATE_SHAPESHIFT_FORM","PLAYER_REGEN_DISABLED"}) do c:RegisterEvent(e) end
c:RegisterEvent("ADDON_LOADED")
c:SetScript("OnEvent",function(_,event,unit)
 if event=="ADDON_LOADED" then
  if unit~="KamdarFeralDamage" then return end
  KamdarFeralDamageDB=KamdarFeralDamageDB or {}
  root=KamdarFeralDamageDB
  root.profiles=root.profiles or {PC={x=root.x,y=root.y,scale=root.scale},Mobil={}}
  root.profile=root.profile=="Mobil" and "Mobil" or "PC"
  db=root.profiles[root.profile]
  restore()
  f:EnableMouse(false)
 elseif (event=="UNIT_AURA" or event=="UNIT_STATS" or event=="UNIT_ATTACK_POWER") and unit~="player" then return end
 dirty=true
end)
local elapsed=0
c:SetScript("OnUpdate",function(_,dt) elapsed=elapsed+dt if elapsed>=.2 then elapsed=0 update() end end)
f:SetScript("OnDragStart",function(self) if preview then self:StartMoving() end end)
f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() savePosition() end)
local panel=CreateFrame("Frame","KFDSettings",UIParent)
panel:SetSize(320,270); panel:SetPoint("CENTER"); panel:SetFrameStrata("DIALOG")
panel:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",edgeSize=16,insets={left=5,right=5,top=5,bottom=5}})
panel:EnableMouse(true); panel:Hide()
local label=panel:CreateFontString(nil,"OVERLAY","GameFontNormal")
label:SetPoint("TOP",0,-15); label:SetText("Kamdar Feral Damage – nastavení")
local function btn(text,x,y,w,command)
 local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
 b:SetSize(w,25); b:SetPoint("TOPLEFT",x,y); b:SetText(text)
 b:SetScript("OnClick",function() SlashCmdList.KFD(command) end)
end
btn("Odemknout",15,-45,140,"unlock"); btn("Uzamknout",165,-45,140,"lock")
btn("Doprostřed",15,-75,140,"center"); btn("Výchozí",165,-75,140,"reset")
btn("Kompaktní režim",15,-105,140,"compact"); btn("Rádce zap/vyp",165,-105,140,"advisor")
btn("Profil PC",15,-135,140,"pc"); btn("Profil Mobil",165,-135,140,"mobil")
btn("Menší HUD",15,-165,140,"smaller"); btn("Větší HUD",165,-165,140,"larger")
btn("Průhlednější",15,-195,140,"fade"); btn("Méně průhledný",165,-195,140,"solid")
btn("Zavřít",90,-230,140,"settings")
SLASH_KFD1="/kfd"
SlashCmdList.KFD=function(msg)
 if not db then return end
 msg=msg:lower():match("^%s*(.-)%s*$")
 if msg=="unlock" then panel:Hide(); preview=true f:EnableMouse(true) handle:Show()
 elseif msg=="lock" then f:StopMovingOrSizing() savePosition() preview=false f:EnableMouse(false) handle:Hide()
 elseif msg=="center" then f:ClearAllPoints() f:SetPoint("CENTER",UIParent,"CENTER",0,0) savePosition()
 elseif msg=="reset" then db.x=nil db.y=nil db.scale=1 db.opacity=1 db.compact=false db.advisor=true restore()
 elseif msg=="settings" then if panel:IsShown() then panel:Hide() else panel:Show() end
 elseif msg=="stats" then
  local t=C:target(UnitGUID("target"))
  if not t then say("Zatím žádné zásahy proti cíli.") else for name,v in pairs(t.spells) do say(string.format("%s: %d zásahů, %.0f DMG, %.0f průměr, %d krit.",name,v.hits,v.damage,v.damage/v.hits,v.crit)) end end
 elseif msg=="compact" then db.compact=not db.compact
 elseif msg=="advisor" then db.advisor=db.advisor==false
 elseif msg=="pc" or msg=="mobil" then root.profile=msg=="pc" and "PC" or "Mobil"; db=root.profiles[root.profile]; restore(); say("Profil: "..root.profile)
 elseif msg=="smaller" or msg=="larger" then savePosition(); db.scale=math.max(.5,math.min(2,(db.scale or 1)+(msg=="smaller" and -.1 or .1))); restore()
 elseif msg=="fade" or msg=="solid" then db.opacity=math.max(.3,math.min(1,(db.opacity or 1)+(msg=="fade" and -.1 or .1)))
 elseif msg:match("^scale ") then local n=tonumber(msg:sub(7)) if n and n>=.5 and n<=2 then savePosition() db.scale=n restore() end
 else
  local chat=DEFAULT_CHAT_FRAME
  chat:AddMessage("|cffffcc00Kamdar Feral Damage 1.3.1|r - Příkazy:")
  chat:AddMessage("/kfd nebo /kfd help - Zobrazí tuto nápovědu")
  chat:AddMessage("/kfd unlock - Odemkne HUD pro přesunutí (i mimo boj)")
  chat:AddMessage("/kfd lock - Uzamkne HUD a uloží polohu")
  chat:AddMessage("/kfd center - Přesune HUD doprostřed obrazovky")
  chat:AddMessage("/kfd scale 0.5-2 - Změní velikost HUD (např. /kfd scale 1.2)")
  chat:AddMessage("/kfd reset - Obnoví výchozí nastavení")
  chat:AddMessage("/kfd settings - Grafické nastavení")
  chat:AddMessage("/kfd compact - Kompaktní režim")
  chat:AddMessage("/kfd stats - Skutečné zásahy proti cíli")
  chat:AddMessage("/kfd advisor - Zapne/vypne rádce")
  chat:AddMessage("/kfd pc - Přepne na profil PC")
  chat:AddMessage("/kfd mobil - Přepne na profil mobilu")
  chat:AddMessage("/kfd smaller - Zmenší HUD o 0.1")
  chat:AddMessage("/kfd larger - Zvětší HUD o 0.1")
  chat:AddMessage("/kfd fade - Zvýší průhlednost HUD")
  chat:AddMessage("/kfd solid - Sníží průhlednost HUD")
  chat:AddMessage("Odhady využívají bojový log; zelené DMG není zaručené.")
  return
 end
 dirty=true update()
end
