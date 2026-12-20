// ==UserScript==
// @name         Lasthavens Addon Manager – Android
// @namespace    lasthavens-addon-manager-userscript
// @version      0.3.6
// @description  Import vlastních addonů pro Lasthavens 3.3.5a
// @match        https://*.lasthavens.com/play*
// @run-at       document-start
// @sandbox      raw
// @grant        GM_getValue
// @grant        GM_registerMenuCommand
// @grant        unsafeWindow
// @noframes
// @license      MIT
// @updateURL    https://raw.githubusercontent.com/Kamdar-Wolf/Hry/main/Lasthavens-Addon-Manager.user.js
// @downloadURL  https://raw.githubusercontent.com/Kamdar-Wolf/Hry/main/Lasthavens-Addon-Manager.user.js
// ==/UserScript==

/*
Adaptace projektu:
https://github.com/Jamba777/lasthavens-addon-manager

MIT License
Copyright (c) 2026 Lasthavens Addon Manager contributors
Copyright (c) 2026 Arjun Barrett

Permission is hereby granted, free of charge, to any person
obtaining a copy of this software and associated documentation
files (the "Software"), to deal in the Software without
restriction, including without limitation the rights to use,
copy, modify, merge, publish, distribute, sublicense, and/or
sell copies of the Software, and to permit persons to whom
the Software is furnished to do so, subject to the following
conditions:

The above copyright notice and this permission notice shall
be included in all copies or substantial portions of the
Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY
KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE
WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR
PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS
OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
*/

(()=>{"use strict";if(!["/play","/play/"].includes(location.pathname))return
;const e="0.3.6",t=1048576,n=t,o=new TextDecoder,r=/^[A-Za-z0-9_-]+$/;let s,i,a,c,l,d="",h=!1;function f(e){d=e,
s&&(s.textContent=e),console.info("[LH Addon Manager 0.3.6]",e)}class u extends Error{constructor(e,t=""){super(e),
this.code=e,this.detail=t}}function p(e){return"QuotaExceededError"===e.name?"Nedostatek místa v úložišti.":({
zip:"Neplatný nebo neúplný ZIP.",toc:"V ZIPu chybí soubor .toc.",unsupported:"Nepodporovaný formát ZIP.",
integrity:"Soubor v ZIPu je poškozený.",path:"Nepovolená cesta v ZIPu.",duplicate:"Duplicitní cesta v ZIPu.",
folder:"Neplatný název složky addonu."}[e.code]||e.message||String(e))+(e.detail?" "+e.detail:"")}function m(e){
const t=e.replaceAll("\\","/"),n=t.replace(/\/$/,"").split("/")
;if(/[\x00-\x1f:]/.test(t)||n.some(e=>!e||"."===e||".."===e))throw new u("path",e);return t}const w=Uint32Array.from({
length:256},(e,t)=>{for(let e=0;e<8;e++)t=t>>>1^(1&t?3988292384:0);return t});async function g(e,t,n){
if(t<0||n<0||t+n>e.size)throw new u("zip");return new DataView(await e.slice(t,t+n).arrayBuffer())}async function b(e,t,n){
if(1&t.flags||t.disk||![0,8].includes(t.method)||40960==(61440&t.mode)||4294967295===t.offset||4294967295===t.compressed||4294967295===t.size)throw new u("unsupported",t.name)
;if(t.offset+30>n)throw new u("zip",t.name);const r=await g(e,t.offset,30)
;if(67324752!==r.getUint32(0,!0)||r.getUint16(6,!0)!==t.flags||r.getUint16(8,!0)!==t.method)throw new u("zip",t.name)
;const s=r.getUint16(26,!0),i=t.offset+30,a=i+s+r.getUint16(28,!0)
;if(a+t.compressed>n||0===t.method&&t.compressed!==t.size)throw new u("zip",t.name)
;if(o.decode(await g(e,i,s))!==t.name)throw new u("zip",t.name);const c=e.slice(a,a+t.compressed)
;let l=c.stream(),d=0,h=4294967295;8===t.method&&(l=l.pipeThrough(new DecompressionStream("deflate-raw")))
;const f=new TransformStream({transform(e,n){if(d+=e.length,d>t.size)throw new u("integrity",t.name)
;for(const t of e)h=h>>>8^w[255&(h^t)];8===t.method&&n.enqueue(e)},flush(){
if(d!==t.size||(4294967295^h)>>>0!==t.crc)throw new u("integrity",t.name)}}),p=await new Response(l.pipeThrough(f)).blob()
;return 0===t.method?c:p}function v(e=""){return e.replace(/\|T[^|]*\|t|\|A[^|]*\|a|\|c[0-9a-f]{8}|\|r/gi,"").trim()}
function y(e){return String(e.interface||"").match(/\b\d{4,6}\b/g)?.map(Number)||[]}function L(e,t){
const n=[],o=new Set,r=[],s=new Set(Object.keys(t).map(e=>e.replaceAll("\\","/").toLowerCase()));let i="",a=""
;for(const t of e.replace(/^\uFEFF/,"").split(/\r\n|\n|\r/)){const e=t.trim(),c=e.match(/^##\s*([^:]+):\s*(.*)$/);if(c){
const e=c[1].trim().toLowerCase(),t=c[2].trim();if("interface"===e&&n.push(...y({interface:t})),"title"===e&&(i=v(t)),
"version"===e&&(a=v(t)),
["dependencies","requireddeps","deps"].includes(e))for(const e of t.split(/[,\s]+/).filter(Boolean))o.add(e)
}else if(e&&!e.startsWith("#")){const t=e.replaceAll("\\","/").replace(/^\.\//,"");s.has(t.toLowerCase())||r.push(t)}}return{
title:i,version:a,interface:[...new Set(n)].join(", "),dependencies:[...o],missing:r}}function k(e){
return e.forever?"Tento balík je pro Forever.":y(e).includes(30300)?e.missing?.length?"V ZIPu chybí: "+e.missing.slice(0,5).join(", "):e.requiresCanonicalToc?"Chybí použitelný TOC.":"":"TOC deklaruje "+(e.interface||"žádnou verzi")+"; je potřeba výslovné Interface 30300."
}async function z(e){if(!e||!r.test(e.folder)||!e.files||/^blizzard_/i.test(e.folder))return null
;const t=Object.create(null),o=new Set;for(const[n,r]of Object.entries(e.files)){const e=m(n),s=e.toLowerCase()
;if(o.has(s))throw new u("duplicate",e);if(!(r instanceof Blob))throw new u("integrity",e);o.add(s),t[e]=r}
const s=e.folder+".toc",i=Object.keys(t).filter(t=>!t.includes("/")&&t.toLowerCase().endsWith(".toc")&&(t.toLowerCase()===s.toLowerCase()||t.toLowerCase().startsWith(e.folder.toLowerCase()+"_")||t.toLowerCase().startsWith(e.folder.toLowerCase()+"-"))),a=[]
;for(const e of i){if(t[e].size>n)throw new u("toc",e);const o=await t[e].text();a.push({path:e,content:o,info:L(o,t)})}
const c=a.find(e=>e.path.toLowerCase()===s.toLowerCase()),l=a.filter(e=>y(e.info).includes(30300)),d=l.find(e=>!e.info.missing.length&&e===c)||l.find(e=>!e.info.missing.length&&/[-_](?:wrath|wotlk)\.toc$/i.test(e.path))||l.find(e=>!e.info.missing.length)||l[0]||c||a[0]
;if(!d)return{...e,files:t,requiresCanonicalToc:!0};if(l.includes(d)){
for(const e of Object.keys(t))e.toLowerCase()===s.toLowerCase()&&delete t[e];t[s]=new Blob([(h=d.content,
h.replace(/^\uFEFF/,"").split(/\r\n|\n|\r/).filter(e=>!/^\s*##\s*Interface\s*:/i.test(e)).map(e=>e.trimStart().startsWith("#")?e:e.trim().replace(/^\.[\\/]/,"")).reduce((e,t)=>e+t+"\n","## Interface: 30300\n"))])
}var h;return{...e,...d.info,files:t,forever:!l.length&&!!e.forever,requiresCanonicalToc:!1}}async function S(e,t){
const{entries:n,start:s}=await async function(e){if(e.size>536870912)throw new Error("ZIP překračuje 512 MiB.")
;const t=Math.min(e.size,65557),n=await g(e,e.size-t,t);let r=t-22
;for(;r>=0&&(101010256!==n.getUint32(r,!0)||r+22+n.getUint16(r+20,!0)!==t);r--);if(r<0)throw new u("zip")
;const s=n.getUint16(r+10,!0),i=n.getUint32(r+16,!0),a=n.getUint32(r+12,!0)
;if(n.getUint16(r+4,!0)||n.getUint16(r+6,!0)||n.getUint16(r+8,!0)!==s||65535===s||4294967295===i||4294967295===a)throw new u("unsupported")
;if(i+a>e.size-t+r||a>16777216)throw new u("zip");const c=await g(e,i,a),l=new Uint8Array(c.buffer),d=new Map,h=new Set
;let f=0;for(let e=0;e<s;e++){if(f+46>a||33639248!==c.getUint32(f,!0))throw new u("zip")
;const e=c.getUint16(f+28,!0),t=f+46+e+c.getUint16(f+30,!0)+c.getUint16(f+32,!0);if(!e||t>a)throw new u("zip")
;const n=o.decode(l.subarray(f+46,f+46+e)),r=m(n),s=r.toLowerCase();if(h.has(s))throw new u("duplicate",r);h.add(s),
r.endsWith("/")||s.startsWith("__macosx/")||/(^|\/)\.(git|svn)(\/|$)/i.test(r)||d.set(r,{name:n,size:c.getUint32(f+24,!0),
compressed:c.getUint32(f+20,!0),crc:c.getUint32(f+16,!0),offset:c.getUint32(f+42,!0),flags:c.getUint16(f+8,!0),
method:c.getUint16(f+10,!0),disk:c.getUint16(f+34,!0),mode:c.getUint32(f+38,!0)>>>16}),f=t}if(f!==a)throw new u("zip")
;return{entries:d,start:i}}(e),i=function(e){const t=new Map;for(const[n,o]of e){if(!/\.toc$/i.test(n))continue
;const e=n.lastIndexOf("/"),s=e<0?"":n.slice(0,e),i=n.slice(e+1),a=i.slice(0,-4),c=a.match(/[-_](forever|vanilla|classic|mainline|retail|bcc|tbc|wrath|wotlk|cata|mists|mop)$/i),l=c?a.slice(0,c.index):a
;r.test(l)&&(t.has(s)||t.set(s,[]),t.get(s).push({path:n,entry:o,name:l,filename:i,flavor:c?.[1].toLowerCase()}))}const n=[]
;for(const[e,o]of t){
const t=e.split("/").pop()||"",r=o.filter(e=>e.name.toLowerCase()===t.toLowerCase()||e.filename.toLowerCase()===t.toLowerCase()+".toc"),s=r.length?r:o
;1===new Set(s.map(e=>e.name.toLowerCase())).size&&(!e||r.length||t.toLowerCase().startsWith(s[0].name.toLowerCase()+"-"))&&n.push({
dir:e,folder:r.length?t:s[0].name,tocs:s})}return n.filter(e=>!n.some(t=>t!==e&&(!t.dir||e.dir.startsWith(t.dir+"/"))))}(n)
;if(!i.length)throw new u("toc");const a=[],c=new Set;for(const e of i){const t=e.folder.toLowerCase()
;if(t.startsWith("blizzard_")||c.has(t))throw new u("folder",e.folder);c.add(t)
;const o=e.dir?e.dir+"/":"",r=[...n].filter(([e])=>e.startsWith(o)),s=r.reduce((e,[,t])=>e+t.size,0);a.push({...e,id:t,
prefix:o,selected:r,size:s})}const l=a.reduce((e,t)=>e+t.size,0)
;if(l>1610612736)throw new Error("Rozbalené addony překračují 1,5 GiB.");const d=[];let h=0,f=0;for(const n of a){
const o=Object.create(null);for(const[r,i]of n.selected)o[r.slice(n.prefix.length)]=await b(e,i,s),h+=i.size,
performance.now()-f>200&&(t(Math.floor(h/(l||1)*100)),f=performance.now());const r=await z({id:n.id,folder:n.folder,
forever:/[-_]forever\.zip$/i.test(e.name),enabled:!1,size:n.size,source:e.name,files:o});r&&d.push(r)}return d}
const j="lasthavens-addons",C="addons",x="settings";function U(e,t,n,o){return new Promise((r,s)=>{const i=e.transaction(t,n)
;let a,c;function l(e){try{e()}catch(e){c=e,i.abort()}}
i.oncomplete=()=>r(a),i.onabort=()=>s(c||i.error||new Error("Transakce byla přerušena."));const d=(e,t)=>{
e.onsuccess=()=>l(()=>t(e.result))};l(()=>o(i,d,e=>{a=e}))})}function R(e){return U(e,C,"readonly",(e,t,n)=>{
t(e.objectStore(C).getAll(),n)})}function P(e,t,n){return U(e,C,"readwrite",(e,o)=>{const r=e.objectStore(C);o(r.get(t),e=>{
e&&r.put({...e,enabled:n})})})}function O(e,t){return U(e,C,"readwrite",e=>e.objectStore(C).delete(t))}
function E(e,t,n=globalThis){const o=n.XMLHttpRequest,r=Object.keys(e);if(!r.length)return
;const s=new URL(t).origin,i=new Map(r.map(t=>[t.toLowerCase(),e[t]])),a=new Set(r.map(e=>e.split("/").slice(0,3).join("/").toLowerCase())),c=r.map(t=>e[t].size+"\t"+t).join("\n")
;function l(e){try{return decodeURIComponent(e)}catch{return e}}function d(e){
const t=e.match(/^\/blocks\/(.+)\/\d+-(\d+)-(\d+)k\.bin$/);if(!t)return null
;const n=l(t[1]),o=i.get(n.toLowerCase()),r=1024*Number(t[3])
;return o&&Number.isSafeInteger(r)&&Number.isSafeInteger(Number(t[2])*r)?{file:o,start:Number(t[2])*r,length:r}:null}
function h(e){const t=l(e);return t.startsWith("/game/")?i.get(t.slice(6).toLowerCase()):null}function f(e,t,n){
const o=n.searchParams.get("range");if(!t&&null===o)return null
;const r=/^(\d+)-(\d+)$/.exec(o||""),s=t?t.start:r?Number(r[1]):NaN,i=t?s+t.length:r?Number(r[2])+1:NaN
;return!Number.isSafeInteger(s)||!Number.isSafeInteger(i)||s>=e.size||i<=s?{invalid:!0}:{start:s,end:Math.min(i,e.size)}}
function u(e){const t=/^\/blocks\/(.+)\/bundle-[a-f0-9]+\.bin$/i.exec(e);return!!t&&a.has(l(t[1]).toLowerCase())}
if("function"==typeof n.fetch){const e=n.fetch.bind(n);n.fetch=async(o,r)=>{
const i="function"==typeof n.Request&&o instanceof n.Request,a=new URL(i?o.url:String(o),t),l=(r?.method||(i?o.method:"GET")).toUpperCase()
;if(a.origin!==s||"GET"!==l)return e(o,r);if("/game-manifest.txt"===a.pathname){const t=await e(o,r);if(!t.ok)return t
;const s=await t.text(),i=new n.Headers(t.headers);return i.delete("Content-Length"),i.delete("Content-Encoding"),
new n.Response(s.trimEnd()+"\n"+c+"\n",{status:t.status,headers:i})}if(u(a.pathname))return new n.Response(null,{status:404})
;const p=d(a.pathname),m=p?.file||h(a.pathname);if(!m)return e(o,r);const w=f(m,p,a)
;if(w?.invalid)return new n.Response(null,{status:416});const g=await e(m.url,{signal:r?.signal||(i?o.signal:void 0)})
;if(!g.ok||!w)return g;const b=await g.blob();return new n.Response(b.slice(w.start,w.end,"application/octet-stream"))}}
"function"==typeof o&&(n.XMLHttpRequest=class extends o{open(e,n,...o){this.lhRange=null,this.lhLocal=null,this.lhBlock=null,
this.lhSlice=null,this.lhSynthetic=0,this.lhMethod=String(e).toUpperCase();const r=new URL(String(n),t)
;return this.lhPath=r.origin===s?r.pathname:"","GET"===this.lhMethod&&(this.lhBlock=d(this.lhPath),
this.lhLocal=this.lhBlock?.file||h(this.lhPath),this.lhLocal?(this.lhSlice=f(this.lhLocal,this.lhBlock,r),
this.lhSlice?.invalid&&!1===o[0]&&(this.lhSynthetic=416)):!1===o[0]&&u(this.lhPath)&&(this.lhSynthetic=404)),
super.open(e,this.lhLocal?.url||r.href,...o)}setRequestHeader(e,t){
if(!this.lhLocal||"range"!==e.toLowerCase())return super.setRequestHeader(e,t);this.lhRange=t}send(e){if(!this.lhSynthetic){
if(this.lhLocal){const e=this.lhSlice
;e&&!e.invalid?super.setRequestHeader("Range","bytes="+e.start+"-"+(e.end-1)):this.lhRange&&super.setRequestHeader("Range",this.lhRange)
}return super.send(e)}}get status(){
return this.lhSynthetic?this.lhSynthetic:this.lhBlock&&206===super.status?200:super.status}get responseText(){
const e=super.responseText
;return"/game-manifest.txt"===this.lhPath&&"GET"===this.lhMethod&&200===super.status&&4===super.readyState?e.trimEnd()+"\n"+c+"\n":e
}get response(){
return this.lhSynthetic?null:"/game-manifest.txt"!==this.lhPath||this.responseType&&"text"!==this.responseType?super.response:this.responseText
}})}function I(e,t){const n=document.createElement(e);return t&&(n.textContent=t),n}function W(e,t){const n=I("button",e)
;return n.type="button",n.addEventListener("click",t),n}function N(e){
return e<1024?e+" B":e<t?(e/1024).toFixed(1)+" KiB":(e/t).toFixed(1)+" MiB"}async function T(e,t=""){if(!h){h=!0,
l.disabled=!0,a.inert=!0;try{const t=await A,n=await e(t);!function(e){a.replaceChildren(),
e.length||a.append(I("p","Zatím žádné addony."));for(const t of e){const e=I("article"),n=v(t.title)||t.folder
;e.append(I("strong",n+(t.version?" · "+t.version:"")));const o=k(t)
;o?e.append(I("small",o)):y(t).includes(30300)||e.append(I("small","TOC neuvádí Interface 30300.")),
t.source&&e.append(I("small",t.source+" · "+N(t.size)));const r=I("div");o||r.append(W(t.enabled?"Vypnout":"Zapnout",()=>{
T(async e=>(await P(e,t.id,!t.enabled),"Uloženo. Obnov hru."))})),r.append(W("Odebrat",()=>{
!h&&window.confirm("Odebrat addon "+t.folder+"?")&&T(async e=>(await O(e,t.id),"Addon odebrán. Obnov hru."))})),e.append(r),
a.append(e)}}(await Promise.all((await R(t)).map(async e=>{try{return await z(e)||e}catch{return e}}))),i.textContent=n||""
}catch(e){i.textContent=t+p(e)}finally{h=!1,l.disabled=!1,a.inert=!1}}}function M(){const t=I("div")
;t.id="lasthavens-addon-manager",t.setAttribute("translate","no");const n=t.attachShadow({mode:"open"}),o=I("style")
;o.textContent="\n            * {\n                box-sizing: border-box;\n            }\n\n            button {\n                font: 15px system-ui;\n                color: #fff;\n                background: #23314c;\n                border: 1px solid #71819d;\n                border-radius: 6px;\n                padding: 8px 12px;\n                min-height: 44px;\n            }\n\n            dialog {\n                font: 15px system-ui;\n                color: #fff;\n                background: #182233;\n                border: 1px solid #71819d;\n                border-radius: 8px;\n                padding: 12px;\n                width: min(\n                    360px,\n                    calc(100vw - 24px)\n                );\n                max-height: 80vh;\n                overflow: auto;\n            }\n\n            dialog::backdrop {\n                background: transparent;\n            }\n\n            header, article div {\n                display: flex;\n                align-items: center;\n                gap: 8px;\n            }\n\n            header {\n                justify-content: space-between;\n                margin-bottom: 8px;\n            }\n\n            article {\n                border-top: 1px solid #596783;\n                padding: 8px 0;\n            }\n\n            article div {\n                margin-top: 6px;\n            }\n\n            small {\n                display: block;\n                color: #ffdd99;\n            }\n\n            p, strong, small {\n                overflow-wrap: anywhere;\n                white-space: pre-wrap;\n            }\n\n            p:empty {\n                display: none;\n            }\n        ",
c=I("dialog"),c.setAttribute("translate","no"),c.setAttribute("aria-label","Správce addonů");const r=I("header")
;r.append(I("strong","Lasthavens – addony "+e),W("Zavřít",()=>c.close()));const f=I("input");f.type="file",
f.accept=".zip,application/zip",f.hidden=!0,l=W("Importovat ZIP",()=>f.click()),f.addEventListener("change",()=>{
const e=f.files[0];f.value="",e&&!h&&(i.textContent="Načítám "+e.name+"…",T(async t=>{const n=await S(e,t=>{
i.textContent=e.name+" · "+t+" %"});return i.textContent="Ukládám "+e.name+"…",await function(e,t){
return U(e,C,"readwrite",(e,n)=>{const o=e.objectStore(C);for(const e of t)n(o.get(e.id),t=>{e.enabled=!!t?.enabled&&!k(e),
o.put(e)})})}(t,n),"Importováno: "+n.map(e=>e.title).join(", ")+". Obnov hru."},"Import selhal. "))}),i=I("p"),
i.setAttribute("role","status"),s=I("p",d),a=I("div"),c.append(r,f,l,i,s,a),n.append(o,c),document.body.append(t)}
GM_registerMenuCommand("Otevřít správce addonů",function e(){document.body?(c||M(),c.open||c.showModal(),
h||T(()=>i.textContent)):document.addEventListener("DOMContentLoaded",e,{once:!0})});const A=async function(){
const e=await new Promise((e,t)=>{const n=indexedDB.open("lasthavens-addon-manager",1);n.onupgradeneeded=()=>{
const e=n.result;e.objectStoreNames.contains(C)||e.createObjectStore(C,{keyPath:"id"}),
e.objectStoreNames.contains(x)||e.createObjectStore(x)},n.onerror=()=>t(n.error),
n.onblocked=()=>t(new Error("Úložiště blokuje jiná karta hry.")),n.onsuccess=()=>{const t=n.result
;t.onversionchange=()=>t.close(),e(t)}});return await U(e,[C,x],"readwrite",(e,t)=>{const n=e.objectStore(x);t(n.get(j),t=>{
if(t)return;const o=GM_getValue(j,{addons:[]});if(!Array.isArray(o.addons))throw new Error("Starší seznam nelze načíst.")
;const s=e.objectStore(C);for(const e of o.addons){if(!r.test(e.folder))continue
;const t=Object.fromEntries(Object.entries(e.files).map(([e,t])=>[e,new Blob([Uint8Array.from(atob(t),e=>e.charCodeAt(0))])]))
;s.put({...e,id:e.folder.toLowerCase(),files:t})}n.put(!0,j)})}),e}();A.catch(e=>{f("Úložiště nelze otevřít: "+p(e))});try{
const e="undefined"!=typeof unsafeWindow&&unsafeWindow?unsafeWindow:window;!function(e,t){const n=t.Worker
;if("function"!=typeof n)throw new Error("Worker není dostupný.")
;let o=0,r=0,s=0,i="Připravuji addony…",a="Čekám na herní Worker.",c="",l=!1
;const d=new Set,h=new Map,u=e=>(h.has(e)||h.set(e,(async()=>{const t=await fetch(e,{signal:AbortSignal.timeout(15e3)})
;if(!t.ok||!/javascript|ecmascript/i.test(t.headers.get("content-type")||""))return"";const n=new Blob([await t.blob()],{
type:"application/javascript"}),o=URL.createObjectURL(n);return d.add(o),o})().catch(()=>"")),h.get(e));function m(){
f(i+"\n"+(c||a)+"\nWorker: "+s+"/"+r+" inicializováno (není potvrzením spuštění Lua).")}let w
;window.addEventListener("pagehide",function(){for(const e of d)URL.revokeObjectURL(e);d.clear()},{once:!0})
;const g=new Promise((e,t)=>{w=setTimeout(()=>t(new Error("Příprava addonů překročila časový limit.")),2e4)
}),b=Promise.race([e.then(async function(e){const n=[],o=[];for(const t of e)if(t.enabled)try{const e=await z(t)
;e&&!k(e)?n.push(e):o.push(t.folder+": "+(e?k(e):"neplatný záznam"))}catch(e){o.push(t.folder+": "+p(e))}
if(l||!n.length)return i=["Žádné vlastní addony nejsou připravené.",...o].join("\n"),{files:{}}
;const r=await fetch("/game-manifest.txt",{signal:AbortSignal.timeout(1e4)})
;if(!r.ok)throw new Error("Manifest hry: HTTP "+r.status);const s=await r.text(),a=new Set
;for(const e of s.matchAll(/(?:^|[\t\n])Interface\/AddOns\/([^/\t\r\n]+)\//gim))a.add(e[1].toLowerCase());const c=new Map
;for(const e of n){const t=e.folder.toLowerCase();a.has(t)?o.push(e.folder+": stejné jméno má vestavěný addon."):c.set(t,e)}
let h;do{h=!1;for(const[e,t]of c){const n=(t.dependencies||[]).filter(e=>!a.has(e.toLowerCase())&&!c.has(e.toLowerCase()))
;n.length&&(o.push(t.folder+": chybí nebo je vypnuto "+n.join(", ")),c.delete(e),h=!0)}}while(h);const f=Object.create(null)
;if(l)return{files:{}};for(const e of c.values())for(const[t,n]of Object.entries(e.files)){const o=URL.createObjectURL(n)
;d.add(o),f["Interface/AddOns/"+e.folder+"/"+t]={size:n.size,url:o}}const u=[...c.values()].map(e=>e.folder)
;return i=u.length?"Připravené addony: "+u.join(", ")+". Soubory: "+Object.keys(f).length+".":"Žádné vlastní addony k načtení.",
o.length&&(i+="\n"+o.join("\n")),Object.keys(f).length&&E(f,location.href,t),m(),{files:f}}),g]).catch(e=>(l=!0,
i="Příprava addonů selhala.",c=p(e),m(),{files:{}})).finally(()=>{clearTimeout(w)})
;if(!Reflect.set(t,"Worker",class extends n{constructor(e,t){o++
;const i=new URL(String(e),location.href),l=t?.name||"",d="em-pthread"===l||/^em-pthread[-_]\d+$/.test(l),h=i.origin===location.origin&&/(?:^|\/)pthread(?:[-_.][\w.-]+)?\.js$/i.test(i.pathname)
;if(i.origin!==location.origin||"module"===t?.type||!d&&!h)return void super(e,t);const f=function(e,t){
return`\n(function () {\n    "use strict";\n\n    const lhPending = [];\n    const lhOriginalURL = ${JSON.stringify(e)};\n    const lhNativeImport = self.importScripts.bind(self);\n\n    let lhPhase = "Inicializace";\n\n    function lhReport(type, extra = {}) {\n        self.postMessage({\n            __lhManagerStatus: true,\n            version: "0.3.6",\n            type,\n            phase: lhPhase,\n            url: lhOriginalURL,\n            ...extra\n        });\n    }\n\n    // Relativní importy se vztahují\n    // k původnímu hernímu Workeru.\n\n    self.importScripts = function (...urls) {\n        const resolved = urls.map(url =>\n            new URL(\n                String(url),\n                lhOriginalURL\n            ).href\n        );\n\n        return lhNativeImport(...resolved);\n    };\n\n    function lhBoot(event) {\n        if (!event.data?.__lhBoot) {\n            lhPending.push(event);\n            return;\n        }\n\n        event.stopImmediatePropagation();\n\n        self.removeEventListener(\n            "message",\n            lhBoot\n        );\n\n        try {\n            const files = event.data.files || {};\n\n            lhPhase = "Připojení souborů addonů";\n            lhReport("progress");\n\n            if (Object.keys(files).length) {\n                (${t.toString()})(\n                    files,\n                    lhOriginalURL,\n                    self\n                );\n            }\n\n            lhPhase = "Import původního herního Workeru";\n            lhReport("progress");\n\n            lhNativeImport(event.data.scriptUrl || lhOriginalURL);\n\n            lhPhase = "Předání herních zpráv";\n            lhReport("progress");\n\n            for (const item of lhPending) {\n                self.dispatchEvent(\n                    new MessageEvent("message", {\n                        data: item.data,\n                        origin: item.origin,\n                        lastEventId: item.lastEventId,\n                        ports: item.ports\n                    })\n                );\n            }\n\n            lhPending.length = 0;\n\n            lhPhase = "Worker inicializován";\n            lhReport("started", {\n                files: Object.keys(files).length\n            });\n\n        } catch (error) {\n            lhReport("error", {\n                message: String(\n                    error.message || error\n                ),\n                stack: String(\n                    error.stack || ""\n                )\n            });\n\n            throw error;\n        }\n    }\n\n    self.addEventListener("message", lhBoot);\n\n    self.addEventListener("error", event => {\n        lhReport("runtime-error", {\n            message: event.message || "Chyba Workeru",\n            filename: event.filename || "",\n            line: event.lineno || 0,\n            column: event.colno || 0,\n            stack: event.error?.stack || ""\n        });\n    });\n\n    self.addEventListener(\n        "unhandledrejection",\n        event => {\n            lhReport("runtime-error", {\n                message: String(\n                    event.reason?.message ||\n                    event.reason ||\n                    "Nezpracovaná chyba"\n                ),\n                stack: String(\n                    event.reason?.stack || ""\n                )\n            });\n        }\n    );\n\n})();\n        `
}(i.href,E),p=URL.createObjectURL(new Blob([f],{type:"application/javascript"}));try{super(p,t)}catch(o){
return URL.revokeObjectURL(p),c="Worker odmítl inicializaci: "+o.message,m(),new n(e,t)}r++
;let w=!1,g="Spuštění Workeru",v=!1;function y(){w||(w=!0,URL.revokeObjectURL(p))}this.addEventListener("message",e=>{
const t=e.data;t?.__lhManagerStatus&&(e.stopImmediatePropagation(),g=t.phase||g,
"progress"===t.type?a=g:"started"===t.type?(v||(v=!0,s++),a="Worker inicializován. Předáno souborů: "+t.files+".",
y()):"error"!==t.type&&"runtime-error"!==t.type||(c=g+": "+t.message+(t.filename?"\n"+t.filename+":"+t.line:""),
console.error("[LH Worker]",t),y()),m())}),this.addEventListener("error",e=>{
c||(c=g+": "+(e.message||"Neznámá chyba Workeru.")),console.error("[LH Worker]",e.filename,e.lineno,e.colno,e.message),y(),
m()}),Promise.all([b,u(i.href)]).then(([e,t])=>{this.postMessage({__lhBoot:!0,files:e.files,scriptUrl:t})}).catch(e=>{
c="Předání addonů selhalo: "+e.message,m()}),m()}}))throw l=!0,new Error("Nelze zaregistrovat herní Worker.")
;setTimeout(()=>{r||(a="Herní Worker nezachycen. Zaznamenané konstruktory: "+o+".",m())},15e3),m()}(A.then(R),e)}catch(e){
f("Inicializace injektoru 0.3.6 selhala: "+p(e))}})();
