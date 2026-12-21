local C=KamdarCombatDataV1
local db,preview,lastRecord
local function say(s) DEFAULT_CHAT_FRAME:AddMessage("|cff60d8ffKCM|r "..s) end
local f=CreateFrame("Frame","KamdarCombatMonitorHUD",UIParent)
f:SetSize(300,190); f:SetPoint("CENTER",UIParent,"CENTER",240,100); f:SetClampedToScreen(true); f:SetMovable(true); f:RegisterForDrag("LeftButton"); f:EnableMouse(false); f:Hide()
local lines={}
for i=1,10 do
 local l=f:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
 l:SetPoint("TOPLEFT",6,-(i-1)*17-6); l:SetWidth(290); l:SetJustifyH("LEFT"); l:SetTextColor(.9,.95,1); lines[i]=l
end
lines[1]:SetTextColor(.4,.8,1)
local function position()
 f:ClearAllPoints()
 f:SetPoint("CENTER",UIParent,"CENTER",db.x or 240,db.y or 100)
 f:SetScale(db.scale or 1)
end
local function save()
 local x,y=f:GetCenter(); local a,b=UIParent:GetCenter()
 if x and y then local scale=f:GetEffectiveScale()/UIParent:GetEffectiveScale(); db.x=x*scale-a; db.y=y*scale-b end
end
f:SetScript("OnDragStart",function(self) if preview then self:StartMoving() end end)
f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing(); save() end)
local function sorted(spells)
 local list={}
 for name,v in pairs(spells or {}) do list[#list+1]={name=name,v=v} end
 table.sort(list,function(a,b) return a.v.damage>b.v.damage end)
 return list
end
local function sync()
 local r=C.history[1]
 if r and r~=lastRecord then
  lastRecord=r; table.insert(db.history,1,r)
  while #db.history>20 do table.remove(db.history) end
 end
end
local function update()
 if not db then return end
 sync()
 if db.hidden and not preview or not C.active and not preview then f:Hide(); return end
 f:Show(); f:SetAlpha(db.opacity or 1)
 local dur=math.max(1,C:elapsed()); local out=C.out or 0; local inc=C.incoming or 0
 local t,dps,sec=C:target(UnitGUID("target"))
 local hp=UnitHealth("player") or 0
 local targetHP=UnitHealth("target") or 0
 local hitters=0; for _ in pairs(C.attackers or {}) do hitters=hitters+1 end
 lines[1]:SetText(preview and "KCM – přetáhni HUD, potom /kcm lock" or string.format("Boj %.0f s • DPS %.1f • DMG %d",dur,out/dur,out))
 lines[2]:SetText(string.format("Příjem %.1f/s • celkem %d • útočníci %d",inc/dur,inc,hitters))
 lines[3]:SetText(string.format("Kritické zásahy %.1f %% (%d/%d)",100*(C.crit or 0)/math.max(1,C.hits or 0),C.crit or 0,C.hits or 0))
 lines[4]:SetText(t and t.hits>=3 and sec>=2 and dps>0 and string.format("Cíl: %.1f DPS • zbývá ~%.1f s",dps,targetHP/dps) or "Cíl: zatím málo dat pro prognózu")
 lines[5]:SetText(inc>0 and dur>=3 and string.format("Vlastní HP: ~%.1f s bez léčení (odhad)",hp/(inc/dur)) or "Vlastní HP: prognóza nedostupná")
 local v=sorted(C.spells)
 for i=1,5 do local s=v[i]; lines[5+i]:SetText(s and string.format("%s: %d (%d%%)",s.name,s.v.damage,math.floor(100*s.v.damage/math.max(1,out)+.5)) or "") end
end
local ev=CreateFrame("Frame"); ev:RegisterEvent("ADDON_LOADED"); ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent",function(_,event,name)
 if event=="ADDON_LOADED" and name=="KamdarCombatMonitor" then
  KamdarCombatMonitorDB=KamdarCombatMonitorDB or {}; db=KamdarCombatMonitorDB; db.history=db.history or {}; position()
 elseif event=="PLAYER_REGEN_ENABLED" and db then sync() end
end)
local elapsed=0
ev:SetScript("OnUpdate",function(_,dt) elapsed=elapsed+dt; if elapsed>=.25 then elapsed=0; update() end end)
SLASH_KCM1="/kcm"
SlashCmdList.KCM=function(msg)
 if not db then return end
 msg=msg:lower():match("^%s*(.-)%s*$")
 if msg=="unlock" then preview=true; f:EnableMouse(true)
 elseif msg=="lock" then f:StopMovingOrSizing(); save(); preview=false; f:EnableMouse(false)
 elseif msg=="toggle" then db.hidden=not db.hidden
 elseif msg=="reset" then db.x=nil; db.y=nil; db.scale=1; db.opacity=1; db.hidden=false; position()
 elseif msg=="history" then
  if #db.history==0 then say("Historie zatím prázdná.") end
  for i,r in ipairs(db.history) do say(string.format("%d. %s | %.1fs | DPS %.1f | DMG %d | přijato %d",i,date("%d.%m. %H:%M",r.time),r.duration,r.out/r.duration,r.out,r.incoming)) end
 elseif msg:match("^detail %d+$") then
  local r=db.history[tonumber(msg:sub(8))]
  if r then for _,s in ipairs(sorted(r.spells)) do say(string.format("%s: %d DMG / %d zásahů / %d krit.",s.name,s.v.damage,s.v.hits,s.v.crit)) end else say("Boj nenalezen.") end
 elseif msg:match("^scale ") then local n=tonumber(msg:sub(7)); if n and n>=.5 and n<=2 then db.scale=n; position() end
 elseif msg:match("^opacity ") then local n=tonumber(msg:sub(9)); if n and n>=.3 and n<=1 then db.opacity=n end
 else
  say("Kamdar Combat Monitor 1.0.1 – nápověda")
  say("/kcm nebo /kcm help – Zobrazí tuto nápovědu")
  say("/kcm unlock – Odemkne HUD pro přesunutí (i mimo boj)")
  say("/kcm lock – Uzamkne HUD a uloží polohu")
  say("/kcm toggle – Zobrazí/skryje HUD, záznam boje pokračuje")
  say("/kcm reset – Obnoví polohu, velikost, průhlednost a viditelnost")
  say("/kcm scale 0.5-2 – Změní velikost, např. /kcm scale 1.2")
  say("/kcm opacity 0.3-1 – Změní krytí, 1 = plné krytí")
  say("/kcm history – Historie posledních až 20 bojů")
  say("/kcm detail 1 – Rozpis schopností v posledním uloženém boji; číslo dle historie")
  return
 end
 update()
end
