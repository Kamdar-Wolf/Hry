local C=KamdarCombatDataV1
local db,preview,lastRecord
local function say(s) DEFAULT_CHAT_FRAME:AddMessage("|cff60d8ffKCM|r "..s) end
local function number(n) if n>=10000 then return string.format("%.1fk",n/1000) else return string.format("%.0f",n) end end
local function text(parent,x,y,size,align,width)
 local t=parent:CreateFontString(nil,"OVERLAY");t:SetFont(STANDARD_TEXT_FONT,size,"OUTLINE");t:SetPoint("TOPLEFT",x,y)
 if width then t:SetWidth(width) end;t:SetJustifyH(align or "LEFT");return t
end
local function texture(parent,layer,r,g,b,a)
 local t=parent:CreateTexture(nil,layer);t:SetTexture(r,g,b,a);return t
end
local function bg(parent,r,g,b,a)
 local t=texture(parent,"BACKGROUND",r,g,b,a);t:SetAllPoints();return t
end
local function bar(parent,x,y,w,h,r,g,b)
 local s=CreateFrame("StatusBar",nil,parent);s:SetSize(w,h);s:SetPoint("TOPLEFT",x,y);s:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar");s:SetMinMaxValues(0,1);s:SetStatusBarColor(r,g,b);bg(s,.12,.17,.22,.85);return s
end
local function sorted(spells)
 local list={}
 for name,v in pairs(spells or {}) do list[#list+1]={name=name,v=v} end
 table.sort(list,function(a,b) if a.v.damage==b.v.damage then return a.name<b.name end;return a.v.damage>b.v.damage end)
 return list
end
local function spellIcon(name)
 local _,_,icon=GetSpellInfo(name)
 return icon or (name=="Auto Attack" and "Interface\\Icons\\Ability_MeleeDamage" or "Interface\\Icons\\INV_Misc_QuestionMark")
end
local f=CreateFrame("Frame","KamdarCombatMonitorHUD",UIParent)
f:SetSize(304,326);f:SetFrameStrata("HIGH");f:SetClampedToScreen(true);f:SetMovable(true);f:RegisterForDrag("LeftButton");f:EnableMouse(false);f:Hide()
bg(f,.035,.06,.09,.83)
local border=texture(f,"ARTWORK",.22,.67,.95,.9);border:SetPoint("TOPLEFT",0,0);border:SetSize(304,2)
local header=text(f,10,-10,11,"LEFT",172);header:SetTextColor(.6,.81,1)
local elapsedText=text(f,187,-10,11,"RIGHT",107)
local outLabel=text(f,10,-31,10);outLabel:SetText("VLASTNÍ DPS")
local inLabel=text(f,157,-31,10);inLabel:SetText("PŘÍJEM / s")
local outValue=text(f,10,-46,25,"LEFT",138);outValue:SetTextColor(.34,.91,.58)
local inValue=text(f,157,-46,25,"LEFT",137);inValue:SetTextColor(1,.46,.39)
local outTotal=text(f,10,-76,10,"LEFT",140)
local inTotal=text(f,157,-76,10,"LEFT",137)
local hpBar=bar(f,10,-99,284,15,.20,.74,.40)
local targetBar=bar(f,10,-120,284,15,.83,.31,.25)
local selfLabel=text(hpBar,4,-2,10,"LEFT",190);local selfTime=text(hpBar,196,-2,10,"RIGHT",84)
local targetLabel=text(targetBar,4,-2,10,"LEFT",190);local targetTime=text(targetBar,196,-2,10,"RIGHT",84)
local graphLabel=text(f,10,-143,10);graphLabel:SetText("DMG/s  | odchozí / příchozí");graphLabel:SetTextColor(.71,.81,.9)
local graphMax=text(f,230,-143,10,"RIGHT",64)
local function graph(parent,x,y,w,h)
 local holder=CreateFrame("Frame",nil,parent);holder:SetPoint("TOPLEFT",x,y);holder:SetSize(w,h);bg(holder,.08,.12,.17,.9)
 local bars={};local n=20;local cell=w/n
 for i=1,n do
  local a=texture(holder,"ARTWORK",.26,.84,.48,1);a:SetSize(math.max(1,cell/2-1),1);a:SetPoint("BOTTOMLEFT",(i-1)*cell,0)
  local b=texture(holder,"ARTWORK",.96,.37,.31,1);b:SetSize(math.max(1,cell/2-1),1);b:SetPoint("BOTTOMLEFT",(i-1)*cell+cell/2,0)
  bars[i]={a=a,b=b}
 end
 return {holder=holder,bars=bars,h=h}
end
local function renderGraph(g,samples)
 local high=1;local start=math.max(1,#samples-19)
 for i=start,#samples do high=math.max(high,samples[i].out,samples[i].inc) end
 for i,v in ipairs(g.bars) do
  local s=samples[#samples-20+i]
  if s then
   if s.out>0 then v.a:SetHeight(math.max(1,s.out/high*g.h));v.a:Show() else v.a:Hide() end
   if s.inc>0 then v.b:SetHeight(math.max(1,s.inc/high*g.h));v.b:Show() else v.b:Hide() end
  else v.a:Hide();v.b:Hide() end
 end
 return high
end
local liveGraph=graph(f,10,-158,284,42)
local crit=text(f,10,-207,10,"LEFT",284)
local function abilityRows(parent,x,y,w)
 local rows={}
 local colors={{.22,.72,.95},{.27,.82,.53},{.95,.68,.26},{.71,.54,.91},{.64,.72,.81}}
 for i=1,5 do
  local row=CreateFrame("Frame",nil,parent);row:SetSize(w,18);row:SetPoint("TOPLEFT",x,y-(i-1)*21)
  local icon=row:CreateTexture(nil,"ARTWORK");icon:SetSize(16,16);icon:SetPoint("LEFT",0,0);icon:SetTexCoord(.07,.93,.07,.93)
  local c=colors[i];local b=bar(row,20,0,w-20,18,c[1],c[2],c[3]);local label=text(b,4,-3,10,"LEFT",w-94);local value=text(b,w-90,-3,10,"RIGHT",65)
  rows[i]={row=row,icon=icon,bar=b,label=label,value=value}
 end
 return rows
end
local liveRows=abilityRows(f,10,-224,284)
local function renderRows(rows,spells,damage)
 local list=sorted(spells)
 for i,row in ipairs(rows) do local s=list[i]
  if s then local p=s.v.damage/math.max(1,damage);row.row:Show();row.icon:SetTexture(spellIcon(s.name));row.bar:SetValue(math.max(0,math.min(1,p)));row.label:SetText(s.name);row.value:SetText(number(s.v.damage).."  "..math.floor(p*100+.5).."%")
  else row.row:Hide() end
 end
end
local samples,sampleStart,sampleOut,sampleIn,combatStart={},nil,0,0,nil
local function addSample(now)
 if not sampleStart then return end
 local dt=now-sampleStart
 if dt>=.75 then
  samples[#samples+1]={out=math.max(0,(C.out or 0)-sampleOut)/dt,inc=math.max(0,(C.incoming or 0)-sampleIn)/dt}
  while #samples>20 do table.remove(samples,1) end
  sampleStart=now;sampleOut=C.out or 0;sampleIn=C.incoming or 0
 end
end
local function sample()
 if not C.active then return end
 if combatStart~=C.start then combatStart=C.start;samples={};sampleStart=C.start;sampleOut=0;sampleIn=0 end
 if GetTime()-sampleStart>=1 then addSample(GetTime()) end
end
local function sync()
 local r=C.history[1]
 if r and r~=lastRecord then
  if combatStart and sampleStart then addSample(combatStart+r.duration) end
  lastRecord=r;r.series={}
  for i,s in ipairs(samples) do r.series[i]={out=s.out,inc=s.inc} end
  table.insert(db.history,1,r);while #db.history>20 do table.remove(db.history) end
  sampleStart=nil;combatStart=nil;samples={}
 end
end
local function position()
 f:SetScale(db.scale or 1);f:ClearAllPoints()
 f:SetPoint("CENTER",UIParent,"CENTER",db.x or 240,db.y or 100)
end
local function save()
 local x,y=f:GetCenter();local a,b=UIParent:GetCenter()
 if x and y then local scale=f:GetEffectiveScale()/UIParent:GetEffectiveScale();db.x=x*scale-a;db.y=y*scale-b end
end
f:SetScript("OnDragStart",function(self) if preview then self:StartMoving() end end)
f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing();save() end)
local function showLive()
 if not db then return end
 sync();sample()
 if db.hidden and not preview or not C.active and not preview then f:Hide();return end
 f:Show();f:SetAlpha(db.opacity or 1);f:SetHeight(db.compact and 222 or 336)
 local dur=math.max(1,C:elapsed());local out=C.active and (C.out or 0) or 0;local inc=C.active and (C.incoming or 0) or 0
 local t,dps,sec=C:target(UnitGUID("target"))
 local hp=UnitHealth("player") or 0;local hpMax=(UnitHealthMax and UnitHealthMax("player")) or hp
 local thp=UnitHealth("target") or 0;local tmax=(UnitHealthMax and UnitHealthMax("target")) or thp
 local hitters=0;for _ in pairs(C.active and C.attackers or {}) do hitters=hitters+1 end
 header:SetText(preview and "PŘESUŇ /kcm lock" or "BOJOVÝ MONITOR");elapsedText:SetText(string.format("%02d:%02d",math.floor(dur/60),math.floor(dur%60)))
 outValue:SetText(number(out/dur));inValue:SetText(number(inc/dur))
 outTotal:SetText("Celkem "..number(out));inTotal:SetText("Celkem "..number(inc))
 hpBar:SetValue(math.min(1,hp/math.max(1,hpMax)));targetBar:SetValue(math.min(1,thp/math.max(1,tmax)))
 selfLabel:SetText("Já  "..number(hp).."/"..number(hpMax));targetLabel:SetText("Cíl  "..number(thp).."/"..number(tmax))
 selfTime:SetText(inc>0 and dur>=3 and string.format("~%.0fs",hp/(inc/dur)) or "–")
 targetTime:SetText(t and t.hits>=3 and sec>=2 and dps>0 and string.format("~%.0fs",thp/dps) or "–")
 graphMax:SetText("max "..number(renderGraph(liveGraph,samples)))
 local hits=C.active and (C.hits or 0) or 0;local critical=C.active and (C.crit or 0) or 0
 crit:SetText(string.format("Krit %.0f%%  •  Zásahy %d  •  Útočníci %d",100*critical/math.max(1,hits),hits,hitters))
 if db.compact then for _,r in ipairs(liveRows) do r.row:Hide() end else renderRows(liveRows,C.active and C.spells or {},out) end
end
-- Samostatný graf posledních bojů; staré záznamy bez průběhu stále fungují.
local hist=CreateFrame("Frame","KamdarCombatMonitorHistory",UIParent)
hist:SetSize(330,310);hist:SetPoint("CENTER");hist:SetFrameStrata("DIALOG");hist:SetMovable(true);hist:SetClampedToScreen(true);hist:EnableMouse(true);hist:RegisterForDrag("LeftButton");hist:SetScript("OnDragStart",hist.StartMoving);hist:SetScript("OnDragStop",hist.StopMovingOrSizing);hist:Hide()
bg(hist,.04,.07,.11,.96)
local ht=text(hist,10,-12,13,"LEFT",310)
local hd=text(hist,10,-40,12,"LEFT",310)
local hg=graph(hist,10,-70,310,45)
local hnote=text(hist,10,-121,10,"LEFT",310)
local hr=abilityRows(hist,10,-145,310)
local index=1
local function button(parent,label,x,y,w,fn)
 local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate");b:SetSize(w,23);b:SetPoint("TOPLEFT",x,y);b:SetText(label);b:SetScript("OnClick",fn);return b
end
local function history(i)
 if not db then return end
 sync();index=math.max(1,math.min(math.max(1,#db.history),i or 1));local r=db.history[index]
 hist:Show();ht:SetText("Historie bojů  "..(#db.history>0 and index or 0).."/"..#db.history)
 if r then
  hd:SetText(date("%d.%m. %H:%M",r.time).."  •  "..string.format("%.0fs",r.duration).."  •  "..number(r.out/r.duration).." DPS")
  renderGraph(hg,r.series or {});hnote:SetText(r.series and #r.series>0 and "Posledních ~20 s • zelená vlastní, červená příjem" or "Starší záznam – bez grafu průběhu")
  renderRows(hr,r.spells,r.out)
 else hd:SetText("Zatím žádný dokončený boj.");renderGraph(hg,{});hnote:SetText("");renderRows(hr,{},0) end
end
button(hist,"Novější",10,-275,100,function() history(index-1) end)
button(hist,"Starší",115,-275,100,function() history(index+1) end)
button(hist,"Zavřít",220,-275,100,function() hist:Hide() end)
local settings=CreateFrame("Frame","KamdarCombatMonitorSettings",UIParent)
settings:SetSize(270,218);settings:SetPoint("CENTER");settings:SetFrameStrata("DIALOG");settings:EnableMouse(true);settings:Hide();bg(settings,.05,.08,.12,.97)
local label=text(settings,10,-12,13,"CENTER",250);label:SetText("Combat Monitor – nastavení")
local function command(label,x,y,cmd) button(settings,label,x,y,120,function() SlashCmdList.KCM(cmd) end) end
command("Odemknout",10,-37,"unlock");command("Uzamknout",140,-37,"lock")
command("Kompaktní",10,-65,"compact");command("Zap/vyp HUD",140,-65,"toggle")
command("Menší",10,-93,"smaller");command("Větší",140,-93,"larger")
command("Průhlednější",10,-121,"fade");command("Méně průhledný",140,-121,"solid")
command("Historie",10,-149,"history");command("Výchozí",140,-149,"reset")
button(settings,"Zavřít",75,-180,120,function() settings:Hide() end)
local ev=CreateFrame("Frame");ev:RegisterEvent("ADDON_LOADED");ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent",function(_,event,name)
 if event=="ADDON_LOADED" and name=="KamdarCombatMonitor" then
  KamdarCombatMonitorDB=KamdarCombatMonitorDB or {};db=KamdarCombatMonitorDB;db.history=db.history or {};position()
 elseif event=="PLAYER_REGEN_ENABLED" and db then sync() end
end)
local dt=0;ev:SetScript("OnUpdate",function(_,delta) dt=dt+delta;if dt>=.25 then dt=0;showLive() end end)
SLASH_KCM1="/kcm"
SlashCmdList.KCM=function(msg)
 if not db then return end
 msg=msg:lower():match("^%s*(.-)%s*$")
 if msg=="unlock" then settings:Hide();preview=true;f:EnableMouse(true)
 elseif msg=="lock" then f:StopMovingOrSizing();save();preview=false;f:EnableMouse(false)
 elseif msg=="toggle" then db.hidden=not db.hidden
 elseif msg=="compact" then db.compact=not db.compact
 elseif msg=="settings" then if settings:IsShown() then settings:Hide() else settings:Show() end
 elseif msg=="reset" then db.x=nil;db.y=nil;db.scale=1;db.opacity=1;db.hidden=false;db.compact=false;position()
 elseif msg=="history" then settings:Hide();history(1)
 elseif msg:match("^detail %d+$") then if db.history[tonumber(msg:sub(8))] then history(tonumber(msg:sub(8))) else say("Boj nenalezen.") end
 elseif msg=="historychat" then
  if #db.history==0 then say("Historie zatím prázdná.") end
  for i,r in ipairs(db.history) do say(string.format("%d. %s | %.1fs | DPS %.1f | DMG %d | přijato %d",i,date("%d.%m. %H:%M",r.time),r.duration,r.out/r.duration,r.out,r.incoming)) end
 elseif msg=="smaller" or msg=="larger" then db.scale=math.max(.5,math.min(2,(db.scale or 1)+(msg=="smaller" and -.1 or .1)));position()
 elseif msg=="fade" or msg=="solid" then db.opacity=math.max(.3,math.min(1,(db.opacity or 1)+(msg=="fade" and -.1 or .1)))
 elseif msg:match("^scale ") then local n=tonumber(msg:sub(7));if n and n>=.5 and n<=2 then db.scale=n;position() end
 elseif msg:match("^opacity ") then local n=tonumber(msg:sub(9));if n and n>=.3 and n<=1 then db.opacity=n end
 else
  say("Kamdar Combat Monitor 1.1.0 – nápověda")
  say("/kcm nebo /kcm help – nápověda")
  say("/kcm settings – grafické nastavení")
  say("/kcm unlock – odemkni HUD pro přesun; /kcm lock – uzamkni a ulož")
  say("/kcm toggle – zobraz/skryj HUD (záznam běží dál)")
  say("/kcm compact – skryje/zobrazí rozpis útoků")
  say("/kcm scale 1.2 – velikost 0.5–2")
  say("/kcm smaller – zmenši; /kcm larger – zvětši o 0.1")
  say("/kcm opacity 0.7 – krytí 0.3–1")
  say("/kcm fade – průhlednější; /kcm solid – méně průhledný")
  say("/kcm history – grafická historie; /kcm detail 1 – konkrétní boj")
  say("/kcm historychat – textová historie; /kcm reset – výchozí nastavení")
  say("Zelená = vlastní DMG/s, červená = přijaté DMG/s. Časy u HP jsou odhady bez léčení a cizího DPS.")
  return
 end
 showLive()
end
