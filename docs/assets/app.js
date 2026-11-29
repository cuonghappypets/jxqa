(() => {
"use strict";
const root=document.documentElement;root.classList.add("jx-enhanced");
const $=(s)=>document.querySelector(s);
const theme=$("#theme");
function setTheme(t){root.classList.add("theme-switching");root.dataset.theme=t;void root.offsetWidth;root.classList.remove("theme-switching");theme?.setAttribute("aria-pressed",String(t==="dark"));theme?.setAttribute("aria-label",t==="dark"?"Chuyển sang chế độ sáng":"Chuyển sang chế độ tối")}
try{setTheme(localStorage.getItem("jxqa-r03-theme")==="dark"?"dark":"light")}catch{setTheme("light")}
theme?.addEventListener("click",()=>{const t=root.dataset.theme==="dark"?"light":"dark";setTheme(t);try{localStorage.setItem("jxqa-r03-theme",t)}catch{}});
// Native links + one-page reader. No scroll hijacking or per-section hiding.
const groups=[...document.querySelectorAll(".quest-group[data-group]")];
const groupSelect=$("#group-select");
const mast=$(".mast"),nav=$(".context-nav"),bar=$(".reading-progress");
const reduced=matchMedia("(prefers-reduced-motion: reduce)");
const compact=matchMedia("(max-width:700px)");
let active=null,scheduled=false;
function measure(){
 root.style.setProperty("--mast-h",Math.ceil(mast?.getBoundingClientRect().height||0)+"px");
 root.style.setProperty("--toc-h",compact.matches?Math.ceil(nav?.getBoundingClientRect().height||0)+"px":"0px");
}
function setActive(g){
 if(!g||g===active)return;active=g;
 if(groupSelect)groupSelect.value="#"+g.dataset.group;
 document.querySelectorAll(".group-link").forEach(a=>{
   if(a.dataset.group===g.dataset.group)a.setAttribute("aria-current","location");
   else a.removeAttribute("aria-current");
 });
 groups.forEach(x=>x.classList.toggle("reading-active",x===g));
 // Keep the current entry visible without scrolling the article.
 if(!compact.matches&&nav){
  const link=nav.querySelector('.group-link[aria-current="location"]');
  if(link){
   const r=link.getBoundingClientRect(),n=nav.getBoundingClientRect();
   if(r.top<n.top+4)nav.scrollTop+=r.top-n.top-4;
   else if(r.bottom>n.bottom-4)nav.scrollTop+=r.bottom-n.bottom+4;
  }
 }

}
function sync(){
 scheduled=false;
 if(!groups.length)return;
 const offset=(mast?.getBoundingClientRect().height||0)+(compact.matches?(nav?.getBoundingClientRect().height||0):0)+26;
 let g=groups[0];
 for(const item of groups){if(item.getBoundingClientRect().top<=offset)g=item;else break}
 const last=groups.at(-1);
 if(last&&last.getBoundingClientRect().top<innerHeight*.65&&scrollY+innerHeight>=document.documentElement.scrollHeight-3)g=last;
 setActive(g);
 if(bar){
  const start=groups[0].getBoundingClientRect().top+scrollY-offset;
  const end=last.getBoundingClientRect().bottom+scrollY-innerHeight*.55;
  bar.style.setProperty("--read-progress",Math.min(1,Math.max(0,(scrollY-start)/Math.max(1,end-start))));
 }
}
function schedule(){if(!scheduled){scheduled=true;requestAnimationFrame(sync)}}
function target(){try{return document.getElementById(decodeURIComponent(location.hash.slice(1)))}catch{return null}}
function reveal(scroll=false){
 const t=target();
 if(t){
  let d=t.closest("details");while(d){d.open=true;d=d.parentElement?.closest("details")}
  const g=t.closest(".quest-group[data-group]");if(g)setActive(g);
  if(scroll)requestAnimationFrame(()=>{t.scrollIntoView({block:"start",behavior:"instant"});schedule()});
 }else if(groups.length)schedule();
}
function jump(hash){
 if(!hash||hash==="#")return;
 const id=decodeURIComponent(hash.slice(1)),t=document.getElementById(id);
 if(!t)return;
 if(location.hash!==hash)history.pushState(null,"",hash);
 const g=t.closest(".quest-group[data-group]");if(g)setActive(g);
 t.scrollIntoView({block:"start",behavior:reduced.matches?"instant":"smooth"});
 schedule();
}
if(groups.length){
 measure();setActive(groups[0]);
 groupSelect?.addEventListener("change",()=>jump(groupSelect.value));
 document.querySelectorAll(".group-link").forEach(a=>a.addEventListener("click",e=>{
  if(e.button||e.metaKey||e.ctrlKey||e.shiftKey||e.altKey)return;
  e.preventDefault();jump(a.hash);
 }));
 addEventListener("scroll",schedule,{passive:true});
 addEventListener("resize",()=>{measure();schedule()},{passive:true});
 if("ResizeObserver" in window){const ro=new ResizeObserver(()=>{measure();schedule()});if(mast)ro.observe(mast);if(nav)ro.observe(nav);}
 if(document.fonts)document.fonts.ready.then(()=>{measure();schedule()});
}
addEventListener("hashchange",()=>reveal(true));
addEventListener("popstate",()=>reveal(false));
reveal(Boolean(location.hash));schedule();
// R05a: hover-capable pointer support; native summary remains keyboard/touch operable.
const dropdowns=[...document.querySelectorAll(".nav-dropdown")];
const menuState=new WeakMap();
const canHover=matchMedia("(any-hover: hover) and (any-pointer: fine)");
const closeTime=500, leaveDelay=125;
function stateOf(d){return menuState.get(d)}
function cancel(d){
 const s=stateOf(d);clearTimeout(s.leave);clearTimeout(s.close);cancelAnimationFrame(s.frame);
 s.leave=s.close=s.frame=0;
}
function shut(d,immediate=false){
 const s=stateOf(d);cancel(d);if(!d.open)return;
 d.classList.remove("menu-visible");
 d.querySelector(".nav-popover").inert=true;
 const finish=()=>{d.open=false;s.close=0};
 if(immediate||reduced.matches)finish();else s.close=setTimeout(finish,closeTime);
}
function closeMenus(except=null,immediate=false){for(const d of dropdowns)if(d!==except)shut(d,immediate)}
function show(d){
 const s=stateOf(d);cancel(d);closeMenus(d,true);
 const already=d.open;
 d.open=true;d.querySelector(".nav-popover").inert=false;
 if(already||reduced.matches)d.classList.add("menu-visible");
 else {
  // Commit the hidden start state before the transition.
  d.querySelector(".nav-popover").getBoundingClientRect();
  s.frame=requestAnimationFrame(()=>{d.classList.add("menu-visible");s.frame=0});
 }
}
for(const d of dropdowns){
 menuState.set(d,{leave:0,close:0,frame:0,pointerType:""});
 const summary=d.querySelector("summary"),panel=d.querySelector(".nav-popover");
 panel.inert=true;
 d.addEventListener("pointerenter",e=>{
  if(e.pointerType==="mouse"&&canHover.matches)show(d);
 });
 d.addEventListener("pointerleave",e=>{
  if(e.pointerType!=="mouse"||!canHover.matches)return;
  const s=stateOf(d);clearTimeout(s.leave);
  s.leave=setTimeout(()=>{if(!d.matches(":hover")&&!panel.contains(document.activeElement))shut(d)},leaveDelay);
 });
 summary.addEventListener("pointerdown",e=>{stateOf(d).pointerType=e.pointerType});
 summary.addEventListener("click",e=>{
  e.preventDefault();
  // Hover already opened the menu: an ordinary mouse click keeps it open.
  // Touch and keyboard clicks toggle as usual.
  if(e.detail>0&&stateOf(d).pointerType==="mouse"&&canHover.matches&&d.matches(":hover")&&d.classList.contains("menu-visible"))return;
  if(d.open&&d.classList.contains("menu-visible"))shut(d);else show(d);
 });
 d.addEventListener("focusout",e=>{
  if(!d.contains(e.relatedTarget)&&!d.matches(":hover"))shut(d);
 });
 panel.querySelectorAll("a").forEach(a=>a.addEventListener("click",()=>closeMenus(null,true)));
}
document.addEventListener("pointerdown",e=>{if(!e.target.closest(".nav-dropdown"))closeMenus()});
document.addEventListener("keydown",e=>{
 if(e.key==="Escape"){
  const d=dropdowns.find(x=>x.open&&x.classList.contains("menu-visible"));
  if(d){shut(d,true);d.querySelector("summary").focus();e.preventDefault();}
 }
});


const form=$("#jx-quick-form"),panel=$("#tra-cuu-nhiem-vu"),trigger=$("#open-search");if(!form||!panel)return;
const q=$("#jx-query"),cat=$("#jx-category"),clear=$("#jx-clear"),results=$("#jx-results"),status=$("#jx-results-status"),more=$("#jx-more"),global=panel.classList.contains("global-search");
function openSearch(open){if(global){panel.hidden=!open;trigger.setAttribute("aria-expanded",String(open))}if(open){q.focus({preventScroll:true});panel.scrollIntoView({block:"start"})}}
trigger.addEventListener("click",e=>{e.preventDefault();openSearch(global?panel.hidden:true)});
document.addEventListener("keydown",e=>{if(e.key==="Escape"&&global&&!panel.hidden){openSearch(false);trigger.focus()}});
const norm=s=>String(s).toLowerCase().replace(/đ/g,"d").normalize("NFD").replace(/[\u0300-\u036f]/g,"");
const records=(window.JXQA_CATALOG||[]).map((r,i)=>({...r,i,titleKey:norm(r.title),contextKey:norm(r.context),key:norm([r.title,r.context,r.body].join(" "))}));
const homeURL=new URL(root.dataset.root,location.href);homeURL.hash="";
const storageKey="jxqa-r05-search:"+location.pathname;
const node=(tag,cls,text)=>{const e=document.createElement(tag);if(cls)e.className=cls;if(text)e.textContent=text;return e};
let matches=[],shown=0;const chunk=12;
function remember(){try{sessionStorage.setItem(storageKey,JSON.stringify({q:q.value,cat:cat.value,shown,open:!panel.hidden}))}catch{}}
function render(append=false){if(!append){results.replaceChildren();shown=0}for(const r of matches.slice(shown,shown+chunk)){const li=node("li"),a=node("a","jx-result-title");a.append(node("span","menu-label",r.title));a.href=new URL(r.href,homeURL).href;a.addEventListener("click",()=>{remember();if(global){const u=new URL(a.href);if(u.pathname===location.pathname){openSearch(false);if(u.hash===location.hash)reveal(true)}}});li.append(a,node("span","jx-result-context",r.context));if(r.archive)li.append(node("span","jx-result-archive","Lưu trữ / chưa thuộc phạm vi hiện hành"));results.append(li)}shown=Math.min(shown+chunk,matches.length);more.hidden=shown>=matches.length;status.textContent=q.value.trim()||cat.value?(matches.length?"Hiển thị "+shown+" / "+matches.length+" kết quả":"Không tìm thấy nhiệm vụ phù hợp. Thử từ khóa khác hoặc xóa lọc."):"Nhập từ khóa hoặc chọn tuyến để xem kết quả."}
function filter(){const phrase=norm(q.value).trim(),words=phrase.split(/\s+/).filter(Boolean);matches=!words.length&&!cat.value?[]:records.filter(r=>(cat.value?r.category===cat.value:r.category!=="Tài liệu kỹ thuật")&&words.every(w=>r.key.includes(w)));const score=r=>(phrase&&r.titleKey===phrase?120:0)+(phrase&&r.titleKey.includes(phrase)?60:0)+(phrase&&r.contextKey.includes(phrase)?20:0)+words.filter(w=>r.titleKey.includes(w)).length*10+words.filter(w=>r.contextKey.includes(w)).length*3-(r.archive?1:0);matches.sort((a,b)=>score(b)-score(a)||a.i-b.i);render()}
q.addEventListener("input",filter);cat.addEventListener("change",filter);form.addEventListener("submit",e=>{e.preventDefault();filter();results.querySelector("a")?.focus()});clear.addEventListener("click",()=>{q.value="";cat.value="";try{sessionStorage.removeItem(storageKey)}catch{}filter();q.focus()});more.addEventListener("click",()=>{const n=shown;render(true);results.children[n]?.querySelector("a")?.focus()});
try{const prev=JSON.parse(sessionStorage.getItem(storageKey)||"null");if(prev&&performance.getEntriesByType("navigation")[0]?.type==="back_forward"){q.value=prev.q;cat.value=prev.cat;filter();while(shown<prev.shown&&shown<matches.length)render(true);if(global&&prev.open){panel.hidden=false;trigger.setAttribute("aria-expanded","true")}}else filter()}catch{filter()}
})();

