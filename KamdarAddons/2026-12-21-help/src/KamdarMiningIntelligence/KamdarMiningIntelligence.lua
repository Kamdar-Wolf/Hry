local db,pending,lastTooltip,lastCast,sessionStart
local sessionOre={}
local pins,route={},{}
local function say(s) DEFAULT_CHAT_FRAME:AddMessage("|cff60d8ffKMI|r "..s) end
-- Standardní WotLK 3.3.5a požadavky, server může mít upravené hodnoty.
local nodes={
 ["Copper Vein"]={1,2770,2840},["Tin Vein"]={65,2771,3576},["Silver Vein"]={75,2775,2842},
 ["Iron Deposit"]={125,2772,3575},["Gold Vein"]={155,2776,3577},["Mithril Deposit"]={175,3858,3860},
 ["Truesilver Deposit"]={230,7911,6037},["Small Thorium Vein"]={245,10620,12359},["Rich Thorium Vein"]={275,10620,12359},
 ["Fel Iron Deposit"]={275,23424,23445},["Adamantite Deposit"]={325,23425,23446},["Rich Adamantite Deposit"]={350,23425,23446},
 ["Khorium Vein"]={375,23426,23449},["Cobalt Deposit"]={350,36909,36916},["Rich Cobalt Deposit"]={375,36909,36916},
 ["Saronite Deposit"]={400,36912,36913},["Rich Saronite Deposit"]={425,36912,36913},["Titanium Vein"]={450,36910,41163}
}
local oreIDs={}; for _,v in pairs(nodes) do oreIDs[v[2]]=true end
local function money(v)
 if not v then return "bez dat" end
 v=math.floor(v+.5); return string.format("%dg %02ds %02dc",math.floor(v/10000),math.floor(v/100)%100,v%100)
end
local function price(id)
 if not KamdarAuctionPriceV1 then return "KAA nenainstalován" end
 local _,v,t,n=KamdarAuctionPriceV1(id)
 return v and string.format("%s (%d min, %d nab.)",money(v),math.floor(math.max(0,time()-t)/60),n) or "bez dat"
end
local function mapKey()
 local id=GetCurrentMapAreaID and GetCurrentMapAreaID()
 local map=GetMapInfo and GetMapInfo()
 local floor=GetCurrentMapDungeonLevel and GetCurrentMapDungeonLevel() or 0
 if id and id>0 then return "id"..id..":"..floor end
 if map and map~="" then return "map"..map..":"..floor end
end
local function position()
 if WorldMapFrame and WorldMapFrame:IsShown() then return nil end
 if SetMapToCurrentZone then SetMapToCurrentZone() end
 local key=mapKey()
 local x,y=GetPlayerMapPosition("player")
 if key and x and y and x>0 and y>0 and x<=1 and y<=1 then return key,x,y end
end
local function skill()
 if not GetNumSkillLines then return nil end
 local name=GetSpellInfo(2575) or "Mining"
 for i=1,GetNumSkillLines() do
  local s,header,_,rank,temp,modifier=GetSkillLineInfo(i)
  if not header and s==name then return (rank or 0)+(temp or 0)+(modifier or 0) end
 end
end
local function matching(name)
 if not name or name=="" then return nil end
 if nodes[name] then return name end
 for k in pairs(nodes) do if k:lower()==name:lower() then return k end end
end
local function put(key,x,y,name,verified,stamp)
 if not key or not nodes[name] or not x or not y or x<=0 or x>1 or y<=0 or y>1 then return end
 local list=db.maps[key]
 if not list then local count=0; for _ in pairs(db.maps) do count=count+1 end; if count>=250 then return end; list={}; db.maps[key]=list end
 for _,p in ipairs(list) do
  if p.name==name and (p.x-x)^2+(p.y-y)^2<.000025 then
   if verified then p.last=stamp; p.first=p.first or stamp; p.count=(p.count or 0)+1; p.verified=true end
   return p
  end
 end
 if #list>=2000 then return end
 local p={x=x,y=y,name=name,verified=verified and true or false,count=verified and 1 or 0,first=verified and stamp or nil,last=verified and stamp or nil}
 list[#list+1]=p; return p
end
local function tooltipName()
 if not GameTooltip or not GameTooltip:IsShown() or not GameTooltipTextLeft1 then return nil end
 return matching(GameTooltipTextLeft1:GetText())
end
local function isMining(spell)
 return spell and (spell=="Mining" or spell==GetSpellInfo(2575))
end
local function capture(spell,target)
 if not isMining(spell) then return end
 local name=matching(target) or tooltipName() or (lastTooltip and GetTime()-lastTooltip.time<.7 and lastTooltip.name)
 local key,x,y=position()
 pending=key and name and {key=key,x=x,y=y,name=name,time=GetTime()} or nil
end
local function pinTooltip(self)
 local p=self.p; if not p then return end
 local v=nodes[p.name]; local s=skill()
 GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetText(p.name)
 GameTooltip:AddLine(string.format("Těžba: %d%s",v[1],s and (s>=v[1] and " – můžeš těžit" or " – nízký skill") or ""),1,1,1)
 GameTooltip:AddLine(p.verified and ("Vytěženo: "..(p.count or 0).."×") or "Ruční / importovaný bod (neověřeno)",.8,.8,.8)
 if p.last then GameTooltip:AddLine("Naposledy: "..date("%d.%m. %H:%M",p.last),.8,.8,.8) end
 GameTooltip:AddLine("Ruda: "..price(v[2]),.8,.9,1)
 GameTooltip:AddLine("Slitek: "..price(v[3]),.8,.9,1)
 GameTooltip:Show()
end
local function refresh()
 if not db or not WorldMapFrame or not WorldMapFrame:IsShown() then return end
 local parent=WorldMapButton or WorldMapDetailFrame
 if not parent or parent:GetWidth()<=0 or parent:GetHeight()<=0 then return end
 local k=mapKey(); local list=k and db.maps[k] or {}; local j=0; local s=skill()
 if not db.hidden then for _,p in ipairs(list) do
  if (p.verified or db.manual) and (not db.mineable or not s or s>=nodes[p.name][1]) then
   j=j+1; if j>500 then break end
   local b=pins[j]
   if not b then
    b=CreateFrame("Button",nil,parent); b:SetSize(13,13); b:SetFrameLevel(parent:GetFrameLevel()+5)
    b.tex=b:CreateTexture(nil,"ARTWORK"); b.tex:SetAllPoints()
    b.label=b:CreateFontString(nil,"OVERLAY","GameFontNormalSmall"); b.label:SetPoint("CENTER"); b.label:SetTextColor(1,1,1)
    b:SetScript("OnEnter",pinTooltip); b:SetScript("OnLeave",function() GameTooltip:Hide() end); pins[j]=b
   end
   b.p=p; b:ClearAllPoints(); b:SetPoint("CENTER",parent,"TOPLEFT",p.x*parent:GetWidth(),-p.y*parent:GetHeight())
   local icon=select(10,GetItemInfo(nodes[p.name][2])) or "Interface\\Icons\\INV_Misc_Gem_Stone_01"
   b.tex:SetTexture(icon); b.tex:SetVertexColor(p.verified and 1 or .5,p.verified and 1 or .5,p.verified and 1 or .5)
   b.label:SetText(route.key==k and route[p] or ""); b:Show()
  end
 end end
 for i=j+1,#pins do pins[i]:Hide() end
end
local function routeHere()
 local key,x,y=position()
 if not key then say("Zavři mapu; pokud nejsou dostupné souřadnice, trasa nejde vytvořit."); return end
 local source=db.maps[key] or {}; local list={}; local s=skill()
 for _,p in ipairs(source) do if p.verified and (not s or s>=nodes[p.name][1]) then list[#list+1]=p end end
 route={key=key}
 local count=#list
 say("Trasa nejbližších ověřených bodů (nejde o záruku aktivní rudy):")
 for n=1,math.min(#list,20) do
  local best,d
  for i,p in ipairs(list) do local a=(p.x-x)^2+(p.y-y)^2; if not d or a<d then best,d=i,a end end
  local p=table.remove(list,best); route[p]=n; x,y=p.x,p.y
  say(string.format("%d. %s %.1f, %.1f (mapa)",n,p.name,x*100,y*100))
 end
 if count==0 then say("Žádné vlastní body na této mapě.") end
end
local frame=CreateFrame("Frame")
for _,e in ipairs({"ADDON_LOADED","UNIT_SPELLCAST_SENT","UNIT_SPELLCAST_START","UNIT_SPELLCAST_SUCCEEDED","UNIT_SPELLCAST_FAILED","UNIT_SPELLCAST_INTERRUPTED","LOOT_OPENED","LOOT_SLOT_CLEARED","LOOT_CLOSED","WORLD_MAP_UPDATE"}) do frame:RegisterEvent(e) end
local loot={}
frame:SetScript("OnEvent",function(_,event,unit,spell,rank,target)
 if event=="ADDON_LOADED" and unit=="KamdarMiningIntelligence" then
  KamdarMiningIntelligenceDB=KamdarMiningIntelligenceDB or {}; db=KamdarMiningIntelligenceDB; db.maps=db.maps or {}; sessionStart=GetTime()
 elseif not db then return
 elseif event=="UNIT_SPELLCAST_SENT" and unit=="player" then capture(spell,target)
 elseif event=="UNIT_SPELLCAST_START" and unit=="player" and isMining(spell) and not pending then capture(spell)
 elseif event=="UNIT_SPELLCAST_SUCCEEDED" and unit=="player" and isMining(spell) then
  lastCast=GetTime()
  if pending and lastCast-pending.time<15 then
   local p=put(pending.key,pending.x,pending.y,pending.name,true,time()); if p then say("Ověřený bod: "..p.name.." ("..p.count.."×)") end
  end
  pending=nil
 elseif (event=="UNIT_SPELLCAST_FAILED" or event=="UNIT_SPELLCAST_INTERRUPTED") and unit=="player" and isMining(spell) then pending=nil
 elseif event=="LOOT_OPENED" then
  loot={}
  if lastCast and GetTime()-lastCast<4 then
   for i=1,GetNumLootItems() do
    local link=GetLootSlotLink(i); local id=link and tonumber(link:match("item:(%d+)"))
    local _,_,qty=GetLootSlotInfo(i)
    if id and oreIDs[id] then loot[i]={id=id,qty=qty or 1} end
   end
  end
  lastCast=nil
 elseif event=="LOOT_SLOT_CLEARED" then
  local l=loot[unit]; if l then sessionOre[l.id]=(sessionOre[l.id] or 0)+l.qty; loot[unit]=nil end
 elseif event=="LOOT_CLOSED" then loot={}
 elseif event=="WORLD_MAP_UPDATE" then refresh() end
end)
local dt=0
frame:SetScript("OnUpdate",function(_,elapsed)
 dt=dt+elapsed; if dt>=.25 then dt=0; local n=tooltipName(); if n and not (WorldMapFrame and WorldMapFrame:IsShown()) then lastTooltip={name=n,time=GetTime()} end; refresh() end
end)
local panel=CreateFrame("Frame","KMIPanel",UIParent)
panel:SetSize(550,360); panel:SetPoint("CENTER"); panel:SetFrameStrata("DIALOG")
panel:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",edgeSize=16,insets={left=5,right=5,top=5,bottom=5}}); panel:EnableMouse(true); panel:Hide()
local label=panel:CreateFontString(nil,"OVERLAY","GameFontNormal"); label:SetPoint("TOP",0,-15); label:SetText("KMI – textový export / import neověřených bodů")
local scroll=CreateFrame("ScrollFrame","KMIScroll",panel,"UIPanelScrollFrameTemplate"); scroll:SetPoint("TOPLEFT",15,-45); scroll:SetPoint("BOTTOMRIGHT",-35,50)
local edit=CreateFrame("EditBox",nil,scroll); edit:SetMultiLine(true); edit:SetAutoFocus(false); edit:SetFontObject(ChatFontNormal); edit:SetWidth(490); edit:SetHeight(500); scroll:SetScrollChild(edit); edit:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
local function export()
 local r={"KMI1"}
 for key,list in pairs(db.maps) do for _,p in ipairs(list) do r[#r+1]=string.format("%s;%s;%.6f;%.6f",key,p.name,p.x,p.y) end end
 edit:SetText(table.concat(r,"\n")); edit:SetHeight(math.max(250,#r*15)); panel:Show(); edit:HighlightText(); edit:SetFocus()
end
local function import()
 local str=edit:GetText() or ""; if #str>500000 or not str:match("^KMI1[\r\n]") then say("Neplatný formát KMI1."); return end
 local n=0
 for line in str:gmatch("[^\r\n]+") do
  local key,name,x,y=line:match("^([%w_:%-]+);([^;]+);([%d%.]+);([%d%.]+)$")
  if key and #key<100 and n<5000 and put(key,tonumber(x),tonumber(y),name,false) then n=n+1 end
 end
 say("Zpracováno "..n.." bodů; importované body nejsou ověřené."); panel:Hide(); refresh()
end
local function button(text,x,fn)
 local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate"); b:SetSize(155,25); b:SetPoint("BOTTOMLEFT",x,15); b:SetText(text); b:SetScript("OnClick",fn)
end
button("Importovat",15,import); button("Exportovat",185,export); button("Zavřít",355,function() panel:Hide() end)
SLASH_KMI1="/kmi"
SlashCmdList.KMI=function(msg)
 if not db then return end
 local cmd,arg=msg:match("^%s*(%S*)%s*(.-)%s*$"); cmd=cmd:lower()
 if cmd=="toggle" then db.hidden=not db.hidden
 elseif cmd=="manual" then db.manual=not db.manual; say("Neověřené body: "..(db.manual and "viditelné" or "skryté"))
 elseif cmd=="mineable" then db.mineable=not db.mineable; say("Filtr skillu: "..(db.mineable and "zapnut" or "vypnut"))
 elseif cmd=="route" then routeHere()
 elseif cmd=="mark" then
  local key,x,y=position(); local p=put(key,x,y,matching(arg),false)
  say(p and "Ruční neověřený bod uložen. /kmi manual zobrazí." or "Zavři mapu a zadej přesný anglický název ložiska.")
 elseif cmd=="export" then export()
 elseif cmd=="import" then edit:SetText(""); edit:SetHeight(500); panel:Show(); edit:SetFocus()
 elseif cmd=="stats" then
  local n,v=0,0; for _,list in pairs(db.maps) do for _,p in ipairs(list) do n=n+1; if p.verified then v=v+1 end end end
  local h=math.max(1,GetTime()-sessionStart)/3600; say("Body: "..n.." (ověřené "..v.."). Session "..string.format("%.1f min",h*60))
  local total=0; for id,q in pairs(sessionOre) do
   local name=GetItemInfo(id) or tostring(id); local min,med
   if KamdarAuctionPriceV1 then min,med=KamdarAuctionPriceV1(id) end
   if med then total=total+q*med end
   say(string.format("%s: %d ks | %.1f ks/h | cena/ks %s",name,q,q/h,money(med)))
  end
  say("Hrubá hodnota známých cen: "..money(total).." | "..money(total/h).."/h (odhad)")
 elseif cmd=="prices" then
  for name,v in pairs(nodes) do say(name.." | skill "..v[1].." | ruda "..price(v[2]).." | slitek "..price(v[3])) end
 else
  say("Kamdar Mining Intelligence 1.0.1 – nápověda")
  say("/kmi nebo /kmi help – Zobrazí tuto nápovědu")
  say("/kmi stats – Statistika bodů, zachycené rudy a odhad hodnoty těžby za hodinu")
  say("/kmi route – Trasa k ověřeným bodům; nejprve zavři mapu, potom ji znovu otevři")
  say("/kmi prices – Požadovaný skill a dostupné ceny rudy/slitku z KAA")
  say("/kmi toggle – Zobrazí/skryje značky na mapě")
  say("/kmi mineable – Zapne/vypne filtr podle těžební dovednosti")
  say("/kmi manual – Zobrazí/skryje neověřené ruční a importované body")
  say("/kmi mark Copper Vein – Uloží neověřený bod; použij anglický název ložiska")
  say("/kmi export – Otevře textový export bodů")
  say("/kmi import – Otevře okno pro vložení exportu; body budou neověřené")
  say("Záznam míst vzniká těžbou, nezobrazuje aktuální výskyt rudy.")
  return
 end
 refresh()
end
