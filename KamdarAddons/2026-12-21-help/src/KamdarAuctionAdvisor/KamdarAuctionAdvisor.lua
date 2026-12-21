local db
local function say(s) DEFAULT_CHAT_FRAME:AddMessage("|cff60d8ffKAA|r "..s) end
local function money(c)
 if not c then return "bez dat" end
 local sign=c<0 and "-" or ""; c=math.floor(math.abs(c)+.5)
 return string.format("%s%dg %02ds %02dc",sign,math.floor(c/10000),math.floor(c/100)%100,c%100)
end
-- Standardní WotLK recepty: ID rudy, ID slitku, ruda na jeden slitek.
local recipes={
 {"Copper",2770,2840,1},{"Tin",2771,3576,1},{"Silver",2775,2842,1},{"Iron",2772,3575,1},
 {"Gold",2776,3577,1},{"Mithril",3858,3860,1},{"Truesilver",7911,6037,1},{"Thorium",10620,12359,1},
 {"Fel Iron",23424,23445,2},{"Adamantite",23425,23446,2},{"Eternium",23427,23447,2},{"Khorium",23426,23449,2},
 {"Cobalt",36909,36916,1},{"Saronite",36912,36913,2},{"Titanium",36910,41163,2}
}
local function latest(id) return db and db.prices[id] and db.prices[id][1] end
function KamdarAuctionPriceV1(id)
 local p=latest(id); if p then return p.min,p.median,p.time,p.n end
end
local function median(t)
 table.sort(t); local n=#t
 return n%2==1 and t[(n+1)/2] or (t[n/2]+t[n/2+1])/2
end
local function record()
 if not db or not AuctionFrame or not AuctionFrame:IsShown() then return end
 local n,total=GetNumAuctionItems("list")
 local items={}; local bargains={}
 for i=1,n or 0 do
  local link=GetAuctionItemLink("list",i)
  local id=link and tonumber(link:match("item:(%d+)"))
  local name,_,count,_,_,_,_,_,_,buyout=GetAuctionItemInfo("list",i)
  if id and count and count>0 and buyout and buyout>0 then
   local r=items[id] or {name=name,values={}}; items[id]=r
   local unit=buyout/count; r.values[#r.values+1]=unit
   local old=latest(id)
   if old and old.n>=3 and time()-old.time<=86400 and unit<old.median*.8 then
    local prev=bargains[id]; if not prev or unit<prev.unit then bargains[id]={name=name,unit=unit,old=old.median} end
   end
  end
 end
 local now=time()
 for id,r in pairs(items) do
  local p=median(r.values)
  local h=db.prices[id] or {}; db.prices[id]=h
  local old=h[1]
  if not old or old.min~=r.values[1] or old.median~=p or old.n~=#r.values or now-old.time>=60 then
   table.insert(h,1,{min=r.values[1],median=p,time=now,n=#r.values,name=r.name})
   while #h>30 do table.remove(h) end
  end
 end
 db.last={time=now,n=n or 0,total=total or 0}; db.bargains=bargains
end
local panel=CreateFrame("Frame","KamdarAuctionAdvisorPanel",UIParent)
panel:SetSize(610,420); panel:SetPoint("CENTER"); panel:SetClampedToScreen(true); panel:SetFrameStrata("DIALOG")
panel:SetBackdrop({bgFile="Interface\\DialogFrame\\UI-DialogBox-Background",edgeFile="Interface\\DialogFrame\\UI-DialogBox-Border",edgeSize=16,insets={left=5,right=5,top=5,bottom=5}})
panel:EnableMouse(true); panel:SetMovable(true); panel:RegisterForDrag("LeftButton"); panel:SetScript("OnDragStart",panel.StartMoving); panel:SetScript("OnDragStop",panel.StopMovingOrSizing); panel:Hide()
local title=panel:CreateFontString(nil,"OVERLAY","GameFontNormal"); title:SetPoint("TOP",0,-14); title:SetText("Kamdar Auction Advisor")
local scroll=CreateFrame("ScrollFrame","KAAResultScroll",panel,"UIPanelScrollFrameTemplate"); scroll:SetPoint("TOPLEFT",15,-85); scroll:SetPoint("BOTTOMRIGHT",-35,16)
local edit=CreateFrame("EditBox",nil,scroll); edit:SetMultiLine(true); edit:SetFontObject(ChatFontNormal); edit:SetWidth(550); edit:SetAutoFocus(false); edit:EnableMouse(true); scroll:SetScrollChild(edit)
edit:SetScript("OnEscapePressed",function(self) self:ClearFocus() end)
local function output(lines) edit:SetText(table.concat(lines,"\n")); edit:SetHeight(math.max(310,#lines*23)); edit:ClearFocus(); panel:Show(); scroll:SetVerticalScroll(0) end
local function age(p) return p and string.format("%d min / %d nab.",math.floor(math.max(0,time()-p.time)/60),p.n) or "chybí" end
local function ores()
 local result={"Odhady z navštívených stránek aukce, nikoli celý trh.","Medián za kus • stáří v minutách • počet nabídek.",string.format("Poplatek %.1f %% | náklady/slitek %s",db.fee,money(db.cost)),""}
 local fee=1-db.fee/100
 for _,r in ipairs(recipes) do
  local a,b=latest(r[2]),latest(r[3])
  result[#result+1]=r[1].." ("..r[4].." rudy / slitek)"
  result[#result+1]="  Ruda "..money(a and a.median).." ("..age(a)..") | slitek "..money(b and b.median).." ("..age(b)..")"
  if a and b then
   local diff=b.median*fee-r[4]*a.median*fee-db.cost
   local buy=b.median*fee-r[4]*a.min-db.cost
   local stale=(time()-a.time>86400 or time()-b.time>86400 or a.n<3 or b.n<3)
   result[#result+1]="  "..(stale and "NEJISTÉ: " or "")..(diff>0 and "výhodnější slitek" or "výhodnější ruda").." | rozdíl "..money(diff).." | nákup a tavba "..money(buy)
  end
 end
 output(result)
end
local function history(query)
 local id=tonumber(query); local ids={}
 for k,h in pairs(db.prices) do if k==id or (not id and h[1] and h[1].name and h[1].name:lower():find(query:lower(),1,true)) then ids[#ids+1]=k end end
 table.sort(ids)
 local r={"Historie pozorování (min., medián za kus; počet nabídek)"}
 for _,k in ipairs(ids) do for _,p in ipairs(db.prices[k]) do r[#r+1]=string.format("%s %s | %s / %s | %d",date("%d.%m. %H:%M",p.time),p.name or k,money(p.min),money(p.median),p.n) end end
 if #r==1 then r[#r+1]="Nenalezena žádná cenová data." end
 output(r)
end
local function bargains()
 local r={"Aktuální sledovaná stránka: nabídky pod 80 % posledního mediánu (<24 h).","Nejde o záruku prodeje ani globální srovnání."}
 if db.last then r[#r+1]="Poslední vzorek: "..date("%d.%m. %H:%M",db.last.time).." | "..db.last.n.." z "..db.last.total.." výsledků." end
 for _,b in pairs(db.bargains or {}) do r[#r+1]=(b.name or "?")..": "..money(b.unit).." vs. "..money(b.old) end
 if #r<=3 then r[#r+1]="Žádné zachycené nabídky." end
 output(r)
end
local function sales()
 local r={"Vlastní ručně zaznamenané čisté výnosy (měď, po poplatcích)."}
 local sum=0; for _,s in ipairs(db.sales) do sum=sum+s.value; r[#r+1]=date("%d.%m. %H:%M",s.time).." | "..money(s.value).." | "..s.note end
 r[#r+1]="Celkem: "..money(sum); output(r)
end
local function button(text,x,command)
 local b=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate"); b:SetSize(135,25); b:SetPoint("TOPLEFT",x,-42); b:SetText(text); b:SetScript("OnClick",function() SlashCmdList.KAA(command) end)
end
button("Ruda / slitky",12,"ore"); button("Levné nabídky",157,"bargains"); button("Prodeje",302,"sales"); button("Zavřít",447,"close")
local f=CreateFrame("Frame"); f:RegisterEvent("ADDON_LOADED"); f:RegisterEvent("AUCTION_ITEM_LIST_UPDATE")
f:SetScript("OnEvent",function(_,event,name)
 if event=="ADDON_LOADED" and name=="KamdarAuctionAdvisor" then
  KamdarAuctionAdvisorDB=KamdarAuctionAdvisorDB or {}; db=KamdarAuctionAdvisorDB; db.prices=db.prices or {}; db.sales=db.sales or {}; db.fee=db.fee or 5; db.cost=db.cost or 0
 elseif event=="AUCTION_ITEM_LIST_UPDATE" then record() end
end)
SLASH_KAA1="/kaa"
SlashCmdList.KAA=function(msg)
 if not db then return end
 local cmd,arg=msg:match("^%s*(%S*)%s*(.-)%s*$"); cmd=cmd:lower()
 if cmd=="ore" then ores()
 elseif cmd=="history" and arg~="" then history(arg)
 elseif cmd=="bargains" then bargains()
 elseif cmd=="sales" then sales()
 elseif cmd=="close" then panel:Hide()
 elseif cmd=="fee" then local n=tonumber(arg); if n and n>=0 and n<=100 then db.fee=n; say("Poplatek "..n.." %.") end
 elseif cmd=="cost" then local n=tonumber(arg); if n and n>=0 then db.cost=n; say("Náklady/slitek "..money(n)) end
 elseif cmd=="sale" then
  local v,note=arg:match("^(%d+)%s*(.*)$"); v=tonumber(v)
  if v and v>0 then table.insert(db.sales,1,{time=time(),value=v,note=note}); while #db.sales>200 do table.remove(db.sales) end; say("Uloženo: "..money(v)) end
 else
  say("Kamdar Auction Advisor 1.0.1 – nápověda")
  say("/kaa nebo /kaa help – Zobrazí tuto nápovědu")
  say("/kaa ore – Otevře porovnání cen rudy a slitků a odhad zisku")
  say("/kaa bargains – Zobrazí zachycené nabídky pod 80 % posledního mediánu")
  say("/kaa history Copper Ore – Historie cen; použij anglický název nebo ID předmětu")
  say("/kaa sales – Zobrazí ručně zaznamenané čisté výnosy")
  say("/kaa fee 5 – Nastaví aukční poplatek v procentech (0–100)")
  say("/kaa cost 100 – Nastaví dodatečný náklad na slitek v mědi")
  say("/kaa sale 10000 Copper Ore – Uloží čistý výnos (10000 mědi = 1 zlato) a poznámku")
  say("/kaa close – Zavře okno addonu")
  say("Pro záznam cen stačí ručně vyhledat předmět v aukci.")
 end
end
