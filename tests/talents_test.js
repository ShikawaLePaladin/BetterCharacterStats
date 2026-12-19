// talents_test.js : passe les textes des talents de toutes les classes (talents.json, releves dans les fichiers du jeu) dans le VRAI helper.lua,
// et verifie que l anglais et le francais donnent les memes statistiques
const fs=require('fs'),{lua,lauxlib,lualib,to_luastring}=(()=>{try{return require('C:/Temp/ccx/luatest/node_modules/fengari')}catch(e){return require('fengari')}})();
const dir=process.argv[2]||__dirname+'/..',T=JSON.parse(fs.readFileSync(__dirname+'/talents.json','utf8'));
const CL=['WARRIOR','PALADIN','HUNTER','ROGUE','PRIEST','SHAMAN','MAGE','WARLOCK','DRUID'];let bad=0,tot=0;
for(const c of CL){
 const L=lauxlib.luaL_newstate();lualib.luaL_openlibs(L);
 const run=(s,n)=>{s=typeof s==='string'?to_luastring(s):new Uint8Array(s);if(lauxlib.luaL_loadbuffer(L,s,s.length,to_luastring('@'+n))||lua.lua_pcall(L,0,1,0)){console.log('LUA',c,n,lua.lua_tojsstring(L,-1));process.exit(1)}const r=lua.lua_tojsstring(L,-1);lua.lua_pop(L,1);return r};
 run(`table.getn=function(t) return #t end getn=table.getn format=string.format strfind=string.find strlower=string.lower strupper=string.upper strsub=string.sub gsub=string.gsub max=math.max min=math.min floor=math.floor ceil=math.ceil
 ITEM_SPELL_TRIGGER_ONEQUIP="Equip:" DODGE="" PARRY="" BLOCK="" GREEN_FONT_COLOR_CODE="" FONT_COLOR_CODE_CLOSE="" TOOLTIP_TALENT_NEXT_RANK="Next rank:" WorldFrame={} BOOKTYPE_SPELL="s" SPELLS_PER_PAGE=12
 TXT={} BetterCharacterStatsTooltip={SetOwner=function() end,NumLines=function() return #TXT end,SetTalent=function() end,ClearLines=function() end,SetInventoryItem=function() return nil end,SetPlayerBuff=function() end,SetSpell=function() end,SetHyperlink=function() end}
 for i=1,5 do _G["BetterCharacterStatsTooltipTextLeft"..i]={GetText=function() return TXT[i] end} end
 UnitClass=function() return "x","${c}" end UnitLevel=function() return 60 end UnitStat=function() return 2000,2000 end UnitRace=function() return "Orc","Orc" end UnitArmor=function() return 5000 end
 GetNumTalentTabs=function() return 1 end GetNumTalents=function() return 1 end GetTalentInfo=function() return "n","i",1,1,1 end OffhandHasWeapon=function() return 1 end
 GetInventoryItemLink=function(_,s) if s~=16 then return nil end return "item:1:0:0:0" end GetItemInfo=function() return "n","l",1,1,"Weapon",SUBT or "Two-Handed Maces" end GetPlayerBuff=function() return -1 end GetNumSpellTabs=function() return 0 end GetInventorySlotInfo=function() return 1 end UnitAttackBothHands=function() return 300,0,300,0 end`,'mock');
 for(const f of ['BCS_Rules.lua','Localization.lua',...(fs.existsSync(dir+'/BCS_Talents.lua')?['BCS_Talents.lua']:[]),'helper.lua'])run(fs.readFileSync(dir+'/'+f),f);
 const probe=`BCS.needScanGear=true BCS.needScanTalents=true BCS.needScanAuras=true BCS:RunScans()
 local o={} local function a(n,...) local t={...} for i=1,#t do o[#o+1]=n..i.."="..string.format("%.2f",tonumber(t[i]) or 0) end end
 a("hit",BCS:GetHitRating()) a("rhit",BCS:GetRangedHitRating()) a("oh",BCS.GetOffhandHitBonus and BCS:GetOffhandHitBonus() or 0) a("shit",BCS:GetSpellHitRating()) a("rcrit",BCS:GetRangedCritChance()) a("scrit",BCS:GetSpellCritChance())
 a("cls",BCS:GetSpellCritFromClass("${c}")) a("haste",BCS:GetHaste()) a("apen",(BCS:GetArmorPen())) a("spen",BCS:GetSpellPen()) a("bv",BCS:GetBlockValue()) a("sp",(BCS:GetSpellPower())) local h,t,th=BCS:GetHealingPower() a("heal",h) local _,cs=BCS:GetManaRegen() a("cast",cs) return table.concat(o," ")`;
 const go=(txt,sub)=>{const b=[...to_luastring(txt)].map(x=>'\\'+String(x).padStart(3,'0')).join('');return run(`TXT={"Nom","Rang","${b}"} SUBT="${sub}" `+probe,'probe').split(' ')};
 if(fs.existsSync(dir+'/BCS_Talents.lua'))for(const t of T.filter(t=>t.c===c&&t.last&&/Inner Fire|Enhancing Totems|Vengeful|Toughness|Ironclad/.test(t.n)))console.log('clefs FR',c,t.n,run('local o="" BCS.ReadTalentText("'+[...to_luastring(t.fr)].map(x=>'\\'+String(x).padStart(3,'0')).join('')+'",function(k,v) o=o..k.."="..v.." " end) return o','k'));
 const z=go('x','Two-Handed Maces');
 for(const t of T.filter(t=>t.c===c)){
  const d=(x,s)=>{const r=go(x,s);return r.filter((v,i)=>v!==z[i]).map(v=>{const k=v.split('=')[0],a=+v.split('=')[1],b=+z[r.indexOf(v)].split('=')[1];return k+'+'+(a-b).toFixed(1)}).join(' ')};
  const e=t.en.map(x=>d(x,'Two-Handed Maces')),f=d(t.fr,'Masses à deux mains');
  if(e.some(Boolean)||f){tot++;const same=e[0]===f;if(!same)bad++;if(!same||t.last)console.log((same?'ok  ':'DIFF'),c,t.n,t.r,'|',e.join(' || '),same?'':'| FR '+f)}
 }}
console.log(tot,'rangs avec effet,',bad,'differences EN/FR');

process.exit(bad||!tot?1:0);
