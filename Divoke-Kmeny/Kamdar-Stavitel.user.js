// ==UserScript==
// @name         Kamdar – Divoké kmeny | Automatický stavitel
// @namespace    @@marcosvinicius.santosmarques
// @version      1.2.2
// @description  Eko / Off / Deff, automatická výstavba, predikce skladu a nastavitelný přechod.
// @author       Kamdar (česká úprava a správce); původní autor Marcos v.s Marques
// @homepageURL  https://github.com/Kamdar-Wolf/Hry
// @supportURL   https://github.com/Kamdar-Wolf/Hry/issues
// @updateURL    https://raw.githubusercontent.com/Kamdar-Wolf/Hry/main/Divoke-Kmeny/Kamdar-Stavitel.user.js
// @downloadURL  https://raw.githubusercontent.com/Kamdar-Wolf/Hry/main/Divoke-Kmeny/Kamdar-Stavitel.user.js
// @icon         https://raw.githubusercontent.com/Kamdar-Wolf/Hry/main/Divoke-Kmeny/stavitel.svg
// @match        https://*.divokekmeny.cz/game.php*
// @license      AGPL-3.0-or-later
// @grant        GM_addStyle
// @grant        unsafeWindow
// @require      https://code.jquery.com/jquery-1.12.4.min.js
// ==/UserScript==
(function(){
'use strict';
const gd=()=>unsafeWindow.game_data||window.game_data;
const screen=()=>new URLSearchParams(location.search).get('screen');
const vid=()=>String(new URLSearchParams(location.search).get('village')||gd()?.village?.id||'vychozi');
const key=()=> 'dk_stavitel_'+(gd()?.player?.id||'neznamy')+'_'+vid();
const get=(suffix,def)=>{try{return localStorage.getItem(key()+suffix)??def}catch{return def}};
const set=(suffix,v)=>{try{localStorage.setItem(key()+suffix,String(v))}catch(e){console.warn(e)}};
const pauseKey=()=> 'dk_stavitel_pause_'+(gd()?.player?.id||'neznamy');
let pauseFallback=false;
function paused(){try{return localStorage.getItem(pauseKey())==='1'}catch{return pauseFallback}}
function setPaused(v){pauseFallback=v;try{localStorage.setItem(pauseKey(),v?'1':'0')}catch(e){console.warn(e)}syncPause()}
function syncPause(){clearTimeout(timer);deadline=0;if(!paused()&&screen()==='overview')schedule();render()}
const profiles={eko:['Eko','Ekonomická vesnice','#2e7d32'],off:['Off','Ofenzivní vesnice','#c62828'],deff:['Deff','Defenzivní vesnice','#1565c0']};
const mode=()=>{let m=get('',localStorage.getItem('dk_automat_stavitel_rezim_'+vid())||'eko');return profiles[m]?m:'eko'};
const names={main:'Hlavní budova',barracks:'Kasárna',stable:'Stáj',garage:'Dílna',snob:'Panský dvůr',smith:'Kovárna',statue:'Socha',market:'Tržiště',wood:'Dřevorubec',stone:'Jíloviště',iron:'Železný důl',farm:'Selský dvůr',storage:'Skladiště',hide:'Skrýš',wall:'Hradby'};
const seq=s=>{const out=[],levels={};for(const token of s.split(' ')){const [,b,n]=token.match(/^([a-z]+)(\d+)$/);for(let i=(levels[b]||0)+1;i<=+n;i++)out.push({b,n:i,id:'main_buildlink_'+b+'_'+i});levels[b]=Math.max(levels[b]||0,+n)}return out};
const plans={
eko:seq('wood1 stone1 iron1 wood2 stone2 main3 barracks1 wood3 stone3 storage3 iron2 farm2 statue1 iron3 market1 main5 smith1 wall1 hide3 wood6 stone6 iron4 storage5 farm4 wood10 stone10 iron8 storage9 farm6 market5 main10 wood14 stone14 iron12 storage14 farm10 market10 wood18 stone18 iron16 storage18 farm14 main15 wood22 stone22 iron20 storage22 farm18 main20 market15 wood25 stone25 iron24 storage26 farm22 wood28 stone28 iron27 storage29 farm25 wood30 stone30 iron30 storage30 market20 barracks10 smith10 wall15 farm28 wall20 farm30'),
off:seq('wood1 stone1 iron1 wood3 stone3 main3 barracks1 storage3 iron2 farm2 statue1 barracks3 wood5 stone5 iron4 storage5 farm4 main5 smith2 wall1 market1 wood8 stone8 iron8 storage8 farm8 barracks5 smith5 main10 stable3 wood12 stone12 iron12 storage12 farm12 barracks10 stable6 smith10 garage2 farm16 storage16 wood16 stone16 iron16 main15 barracks15 stable10 garage5 wall10 farm20 storage20 wood20 stone20 iron20 main20 market10 smith15 farm24 storage24 barracks20 stable15 garage10 smith20 snob1 farm28 storage28 wood25 stone25 iron25 barracks25 stable20 farm30 storage30 wood30 stone30 iron30 wall20 garage15 market20'),
deff:seq('wood1 stone1 iron1 wood3 stone3 main3 barracks1 wall3 storage3 iron3 farm3 statue1 hide5 barracks3 wall5 wood6 stone6 iron6 storage6 farm6 main5 smith2 market1 wood10 stone10 iron10 storage10 farm10 wall10 barracks8 smith5 main10 stable3 wood14 stone14 iron14 storage14 farm14 wall15 barracks12 hide10 wood18 stone18 iron18 storage18 farm18 wall20 main15 barracks18 smith10 stable8 farm22 storage22 wood22 stone22 iron22 main20 smith15 stable15 barracks22 farm26 storage26 wood26 stone26 iron26 market10 smith20 snob1 barracks25 farm30 storage30 wood30 stone30 iron30 stable20 market20')};
const STAVET_V_PORADI=true;
const label=p=>names[p.b]+' ('+p.n+')';
const visible=e=>e&&e.getClientRects().length&&!e.classList.contains('btn-disabled')&&!e.classList.contains('inactive');
function next(){for(const p of plans[mode()]){const e=document.getElementById(p.id);if(e?.classList.contains('btn-build'))return {p,e}}return null}
function build(){if(paused()||screen()!=='main')return;for(const p of plans[mode()]){const e=document.getElementById(p.id);if(!e?.classList.contains('btn-build'))continue;if(visible(e)){e.click();break}if(STAVET_V_PORADI)break}render()}
let timer,deadline=0;
const delay=()=>{const n=Number(get('_prechod',30));return Number.isFinite(n)?Math.max(0,Math.min(86400,Math.round(n))):30};
function go(){if(paused())return;(document.querySelector('#l_main a')||document.querySelector('a[href*="screen=main"]'))?.click()}
function schedule(){clearTimeout(timer);deadline=0;if(paused())return;deadline=Date.now()+delay()*1000;timer=setTimeout(()=>{deadline=0;if(!paused()&&screen()==='overview')go()},delay()*1000)}
function forecast(r){const v=gd()?.village;if(!v)return 'Neznámé';const cap=Number(v.storage_max),raw=document.getElementById(r)?.textContent?.replace(/[^\d]/g,''),stock=Number(raw||v[r]),rate=Number(v[r+'_prod']);if(!Number.isFinite(cap)||cap<=0||!Number.isFinite(stock))return 'Neznámé';if(stock>=cap)return 'PLNÝ';if(!(rate>0))return 'Bez produkce';const s=(cap-stock)/rate,m=Math.ceil(s/60),d=new Date(Date.now()+s*1000);if(!Number.isFinite(d.getTime()))return 'Neznámé';return (m>=1440?Math.floor(m/1440)+' d ':'')+Math.floor(m%1440/60)+' h '+m%60+' min ('+(d.toDateString()===new Date().toDateString()?'':d.toLocaleDateString('cs-CZ',{day:'numeric',month:'numeric'})+' ')+d.toLocaleTimeString('cs-CZ',{hour:'2-digit',minute:'2-digit'})+')'}
let panel,signature='';
function render(){if(!panel)return;const stop=paused(),toggle=panel.querySelector('.pause-toggle');toggle.textContent=stop?'▶ Pokračovat':'Ⅱ Pozastavit';toggle.style.background=stop?'#a65c00':'#2e7d32';toggle.style.color='white';toggle.setAttribute('aria-pressed',String(stop));toggle.title=stop?'Automatizace pozastavena':'Automatizace aktivní';const m=mode(),plan=plans[m],v=gd()?.village,remaining=plan.filter(p=>Number(v?.buildings?.[p.b]||0)<p.n),n=screen()==='main'?next():null;
panel.querySelectorAll('[data-mode]').forEach(e=>{const active=e.dataset.mode===m;e.style.background=active?profiles[m][2]:'';e.style.color=active?'white':'';e.setAttribute('aria-pressed',String(active))});
panel.querySelector('.info').textContent=screen()==='main'?(n?'Další: '+label(n.p):remaining.length?'Další stavba nedostupná':'Profil dokončen'):profiles[m][1];
panel.querySelector('.count').textContent=stop?'Pozastaveno':screen()==='overview'&&deadline?'Hlavní budova za '+Math.max(0,Math.ceil((deadline-Date.now())/1000))+' s':'';
for(const r of ['wood','stone','iron']){const e=panel.querySelector('[data-resource="'+r+'"]'),t=forecast(r);e.textContent=t;e.style.color=t==='PLNÝ'?'#b71c1c':Number(v?.[r])/Number(v?.storage_max)>=.9?'#a65c00':''}
const sig=JSON.stringify([m,remaining.map(p=>p.id),n?.p.id]);if(sig!==signature){signature=sig;panel.querySelector('summary').textContent=Math.round(100*(plan.length-remaining.length)/plan.length)+' % · zbývá '+remaining.length+' staveb';panel.querySelector('ol').replaceChildren(...remaining.map(p=>{const e=document.createElement('li');e.textContent=label(p);return e}));document.querySelectorAll('.dk-plan-highlight').forEach(e=>e.classList.remove('dk-plan-highlight'));n?.e.closest('tr')?.classList.add('dk-plan-highlight')}}
function init(){GM_addStyle('#dk-stavitel-panel{display:flex;flex-wrap:wrap;align-items:center;gap:5px;padding:4px 8px;margin:3px 0 6px;background:#f4e4bc;border:1px solid #7d510f;border-radius:3px;font:11px Verdana,Arial;color:#3b2408}#dk-stavitel-panel button{cursor:pointer;padding:2px 8px;border:1px solid #7d510f;border-radius:3px;background:#e3cfa0;color:#3b2408;font:bold 11px Verdana}#dk-stavitel-panel .info{margin-left:auto}#dk-stavitel-panel .line,#dk-stavitel-panel details{flex-basis:100%}#dk-stavitel-panel .line{border-top:1px solid #c9b17c;padding-top:4px}#dk-stavitel-panel ol{max-height:180px;overflow:auto}#dk-stavitel-panel summary{cursor:pointer}#dk-stavitel-panel [hidden]{display:none!important}.dk-plan-highlight>td:first-child{box-shadow:inset 3px 0 #7d510f}');
panel=document.createElement('div');panel.id='dk-stavitel-panel';panel.innerHTML='<b>Kamdar · Stavitel:</b><button type="button" class="pause-toggle"></button><span class="count"></span><span class="info"></span><button type="button" class="settings">⚙</button><div class="line" title="Odhad bez výdajů a transportů"><b>Plný sklad:</b> <span class="icon header wood"></span> <span data-resource="wood"></span> | <span class="icon header stone"></span> <span data-resource="stone"></span> | <span class="icon header iron"></span> <span data-resource="iron"></span></div><div class="line config" hidden>Přechod do hlavní budovy: <input type="number" min="0" max="86400" step="1" style="width:65px"> s <button type="button" class="save">Uložit</button> <button type="button" class="reset">Výchozí</button></div><details><summary>Stavební plán</summary><ol></ol></details>';
for(const [m,p] of Object.entries(profiles)){const b=document.createElement('button');b.type='button';b.dataset.mode=m;b.textContent=p[0];b.title=p[1];b.onclick=()=>{set('',m);render();build()};panel.insertBefore(b,panel.querySelector('.pause-toggle'))}
panel.querySelector('.pause-toggle').onclick=()=>setPaused(!paused());window.addEventListener('storage',e=>{if(e.key===pauseKey()||e.key===null)syncPause()});
const config=panel.querySelector('.config'),input=config.querySelector('input');input.value=delay();panel.querySelector('.settings').onclick=()=>config.hidden=!config.hidden;function save(){if(input.value===''||!input.checkValidity())return;set('_prechod',input.value);if(screen()==='overview')schedule();config.hidden=true;render()}config.querySelector('.save').onclick=save;config.querySelector('.reset').onclick=()=>{input.value=30;save()};input.onkeydown=e=>{if(e.key==='Enter'){e.preventDefault();save()}};
const details=panel.querySelector('details');details.open=get('_detail','0')==='1';details.ontoggle=()=>set('_detail',details.open?'1':'0');(document.getElementById('content_value')||document.getElementById('contentContainer')||document.body).prepend(panel);
if(screen()==='overview')schedule();if(screen()==='main')setInterval(build,1000);setInterval(render,1000);setTimeout(build,800000+Math.floor(Math.random()*100000));render();
setInterval(()=>{if(paused())return;const row=$('#buildqueue').find('tr').eq(1),m=/^(\d+):(\d+):(\d+)$/.exec(row.find('td').eq(1).find('span').eq(0).text().replace(/\s+/g,''));if(m&&(+m[1]*3600+ +m[2]*60+ +m[3])<180){const free=row.find('.btn-instant-free:visible').first();if(free.length)free.click();else{const fallback=row.find('td').eq(2).find('a').eq(2);if(fallback.is(':visible'))fallback.click()}}$('.btn.btn-confirm-yes:visible').first().click()},500)}
if(document.readyState==='loading')document.addEventListener('DOMContentLoaded',init);else init();
})();