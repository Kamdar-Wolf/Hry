-- Offline mock of selected 3.3.5a API shape; not an actual client test.
local clock=10
GetTime=function() return clock end
time=function() return 1700000000+math.floor(clock) end
date=os.date
local frames={}
local methods={}
function methods:SetScript(k,v) self.scripts[k]=v end
function methods:RegisterEvent(e) self.events[e]=true end
function methods:CreateFontString() return CreateFrame("FontString") end
function methods:CreateTexture() return CreateFrame("Texture") end
function methods:SetText(v) self.text=v end
function methods:GetText() return self.text end
function methods:Show() self.shown=true end
function methods:Hide() self.shown=false end
function methods:IsShown() return self.shown end
function methods:GetCenter() return 500,400 end
function methods:GetEffectiveScale() return 1 end
function methods:GetWidth() return 1000 end
function methods:GetHeight() return 800 end
function methods:GetFrameLevel() return 1 end
function methods:NumLines() return 7 end
function methods:SetSpell(slot)
 local strings=slot==1 and {"Rip","30 Energy","1 point: 100 damage","2 points: 200 damage","3 points: 300 damage","4 points: 400 damage","5 points: 500 damage over 12 sec"} or {"Ferocious Bite","35 Energy","1 point: 45 - 55","2 points: 90 - 110","3 points: 135 - 165","4 points: 180 - 220","5 points: 225 - 275 into 2 additional damage maximum of 30 extra energy"}
 for i,s in ipairs(strings) do _G["KFDScanTextLeft"..i]={GetText=function() return s end} end
end
local mt={__index=function(_,k) return methods[k] or function() end end}
function CreateFrame(kind,name)
 local f=setmetatable({scripts={},events={},shown=true},mt); frames[#frames+1]=f
 if name then _G[name]=f end
 return f
end
local function fire(e,...)
 for _,f in ipairs(frames) do if f.events[e] and f.scripts.OnEvent then f.scripts.OnEvent(f,e,...) end end
end
local function tick()
 for _,f in ipairs(frames) do if f.scripts.OnUpdate then f.scripts.OnUpdate(f,.25) end end
end
UIParent=CreateFrame("Frame"); TargetFrame=CreateFrame("Frame"); WorldMapFrame=CreateFrame("Frame"); WorldMapFrame:Hide(); WorldMapButton=CreateFrame("Frame")
AuctionFrame=CreateFrame("Frame"); AuctionFrame:Show()
local messages={}
DEFAULT_CHAT_FRAME={AddMessage=function(_,s) messages[#messages+1]=s; print(s) end}
STANDARD_TEXT_FONT="test"; BOOKTYPE_SPELL="spell"; SlashCmdList={}
GameTooltip=CreateFrame("GameTooltip"); GameTooltip:Hide()
local names={[1079]="Rip",[22568]="Ferocious Bite",[768]="Cat Form",[1082]="Claw",[2575]="Mining",[1822]="Rake",[5217]="Tiger's Fury",[33876]="Mangle (Cat)",[52610]="Savage Roar"}
GetSpellInfo=function(id) return names[id] end
GetNumSpellTabs=function() return 1 end
GetSpellTabInfo=function() return "Feral",nil,0,3 end
GetSpellName=function(i) return ({"Rip","Ferocious Bite","Claw"})[i],"Rank 1" end
GetNumShapeshiftForms=function() return 1 end
GetShapeshiftFormInfo=function() return nil,"Cat Form",true end
GetSpellCooldown=function() return 0,0,1 end
IsUsableSpell=function() return true,false end
IsSpellInRange=function() return 1 end
UnitAura=function() return nil end
UnitAffectingCombat=function() return true end
UnitGUID=function(u) return u=="target" and "T" or "P" end
UnitExists=function() return true end
UnitCanAttack=function() return true end
UnitIsDeadOrGhost=function() return false end
UnitPower=function() return 70 end
UnitHealth=function(u) return u=="target" and 250 or 1000 end
UnitAttackPower=function() return 100,10,-5 end
GetCritChance=function() return 20 end
GetComboPoints=function() return 5 end
GetCurrentMapAreaID=function() return 141 end
GetCurrentMapDungeonLevel=function() return 0 end
SetMapToCurrentZone=function() end
GetPlayerMapPosition=function() return .4,.6 end
GetNumSkillLines=function() return 1 end
GetSkillLineInfo=function() return "Mining",false,false,100,0,0 end
GetItemInfo=function(id) return tostring(id) end
GetNumLootItems=function() return 1 end
GetLootSlotLink=function() return "item:2770:0" end
GetLootSlotInfo=function() return "", "Copper Ore",3 end
local offers={{2770,2,200},{2770,1,120},{2770,1,140},{2840,1,200},{2840,1,220},{2840,1,240}}
GetNumAuctionItems=function() return #offers,#offers end
GetAuctionItemLink=function(_,i) return "item:"..offers[i][1]..":0" end
GetAuctionItemInfo=function(_,i) local o=offers[i]; return tostring(o[1]),nil,o[2],nil,nil,nil,nil,nil,nil,o[3] end
local root="src/"
local function load(addon,name) dofile(root..addon.."/"..name..".lua") end
load("KamdarFeralDamage","Combat"); load("KamdarFeralDamage","KamdarFeralDamage")
load("KamdarCombatMonitor","Combat"); load("KamdarCombatMonitor","KamdarCombatMonitor")
load("KamdarMiningIntelligence","KamdarMiningIntelligence"); load("KamdarAuctionAdvisor","KamdarAuctionAdvisor")
for _,a in ipairs({"KamdarFeralDamage","KamdarCombatMonitor","KamdarMiningIntelligence","KamdarAuctionAdvisor"}) do fire("ADDON_LOADED",a) end

-- Bare invocation and explicit help must list every implemented subcommand.
local expected={
 KFD={" unlock"," lock"," center"," scale"," reset"," settings"," stats"," compact"," advisor"," pc"," mobil"," smaller"," larger"," fade"," solid"},
 KCM={" unlock"," lock"," toggle"," reset"," history"," detail"," scale"," opacity"},
 KMI={" toggle"," manual"," mineable"," route"," mark"," export"," import"," stats"," prices"},
 KAA={" ore"," history"," bargains"," sales"," close"," fee"," cost"," sale"}
}
for addon,commands in pairs(expected) do
 for _,arg in ipairs({"","help"}) do
  messages={}
  SlashCmdList[addon](arg)
  local all=table.concat(messages,"\n")
  for _,cmd in ipairs(commands) do
   assert(all:find("/"..addon:lower()..cmd,1,true),addon.." help missing "..cmd)
  end
 end
end
assert(not KFDSettings:IsShown(), "Bare KFD must not open settings")
assert(not KamdarAuctionAdvisorPanel:IsShown(), "Bare KAA must not open pricing panel")
print("OK: all four bare / commands and help aliases list all implemented commands in chat only")

fire("PLAYER_REGEN_DISABLED")
local C=KamdarCombatDataV1
clock=11; fire("COMBAT_LOG_EVENT_UNFILTERED",clock,"SWING_DAMAGE","P","Player",0,"T","Target",0,100,-1,1,0,0,10,false,false,false)
clock=12; fire("COMBAT_LOG_EVENT_UNFILTERED",clock,"SPELL_DAMAGE","P","Player",0,"T","Target",0,123,"Claw",1,150,-1,1,0,0,0,true,false,false)
clock=13; fire("COMBAT_LOG_EVENT_UNFILTERED",clock,"SPELL_PERIODIC_DAMAGE","P","Player",0,"T","Target",0,1079,"Rip",1,50,-1,1,0,0,0,false,false,false)
clock=14; fire("COMBAT_LOG_EVENT_UNFILTERED",clock,"SWING_DAMAGE","T","Target",0,"P","Player",0,60,-1,1,0,0,0,false,false,false)
assert(C.out==300 and C.hits==3 and C.crit==1 and C.incoming==60)
local t,dps,sec=C:target("T"); assert(t.hits==3 and dps==75 and sec==4)
tick(); SlashCmdList.KFD("stats"); SlashCmdList.KCM("unlock"); SlashCmdList.KCM("lock")
clock=15; fire("COMBAT_LOG_EVENT_UNFILTERED",clock,"SPELL_DAMAGE","P","Player",0,"T","Target",0,22568,"Ferocious Bite",1,250,-1,1,0,0,0,false,false,false)
assert(t.biteSamples==1 and t.biteRatio>0)
fire("PLAYER_REGEN_ENABLED"); assert(#KamdarCombatMonitorDB.history==1)
fire("AUCTION_ITEM_LIST_UPDATE")
local min,med,_,n=KamdarAuctionPriceV1(2770); assert(min==100 and med==120 and n==3)
SlashCmdList.KAA("ore"); SlashCmdList.KAA("sale 200 test"); assert(KamdarAuctionAdvisorDB.sales[1].value==200)
clock=20; fire("UNIT_SPELLCAST_SENT","player","Mining","","Copper Vein"); clock=23; fire("UNIT_SPELLCAST_SUCCEEDED","player","Mining","",1)
local list=KamdarMiningIntelligenceDB.maps["id141:0"]; assert(#list==1 and list[1].verified and list[1].count==1)
fire("LOOT_OPENED"); fire("LOOT_SLOT_CLEARED",1); fire("LOOT_CLOSED")
clock=24; fire("UNIT_SPELLCAST_SENT","player","Mining","","Copper Vein"); clock=27; fire("UNIT_SPELLCAST_SUCCEEDED","player","Mining","",1)
assert(#list==1 and list[1].count==2)
SlashCmdList.KMI("route"); SlashCmdList.KMI("stats"); SlashCmdList.KMI("mark Tin Vein"); assert(#list==2 and not list[2].verified)
WorldMapFrame:Show(); fire("WORLD_MAP_UPDATE")
print("OK: combat, DPS, critical payload, calibration, persistence, auction median, mining dedup / manual distinction")
