const $=s=>document.querySelector(s)
const games={
  farmer:['Quantum Farmer',null,'TIC-80'],
  miner4:['Quantum Miner 4Q · TIC-80'],
  miner3:['Quantum Miner 3Q · PICO-8','ex_quantum_miner_'],
  qilin:['Qilin Remastered M2.6.5 Lite','ex_qilin_remastered_','3Qv'],
  photon:['Photon Runner','photon_runner','3Qv'],
  orchard:['Quantum Orchard','ex_quantum_orchard_','4Qv'],
  pong:['Quantum Pong','ex_qpong_pvp_','3Qv PVP']
}
const variants={
  '3Qv':[3,5,['qilin','photon']],
  '4Qv':[4,5,['orchard']],
  '4Qh':[4,4,[]],
  pvp:[3,3,['pong']]
}
let zh=localStorage.getItem('qarcade-lang')==='zh'
const t=(en,tw)=>zh?tw:en
const base='https://github.com/wslu42/QArcade/tree/main/0UsefulExamples/'
const label=id=>games[id]?.[0]||(id==='pvp'?'3Qv PVP':id)
const source=id=>id==='farmer'?'https://github.com/wslu42/QArcade/tree/main/ports/tic80/farmer':base+(games[id]?.[1]||'qilin-game-framework/framework/qilin_game_framework_'+(id==='pvp'?'3Qv_pvp':id)+'.p8')
function controls(id){
  if(id==='farmer')return [
    t('Click CIRC, PLANT or INFO · Right-click to cancel or delete a gate · INFO → GUIDE','點選 CIRC、PLANT 或 INFO · 右鍵取消或刪閘 · INFO → GUIDE'),
    t('←/→ Guided Tour or Free Play · ↑/↓ stage · Z confirm','←/→ 循序引導或自由試玩 · ↑/↓ 選關 · Z 確認'),
    t('←/→ qubit · Z H · X flip · hold X + ←/→ for CX','←/→ 選位 · Z 放 H · X 翻轉 · 按住 X 加 ←/→ 放 CX'),
    t('S run · ↓ clear · ↑ plant at dawn from II · A inspect, then S guide','S 執行 · ↓ 清除 · 第 II 關起黎明按 ↑ 種植 · A 檢視後按 S 看指南')
  ].join('\n')
  if(id==='miner3'||id==='miner4')return [
    t('Click ▶, then press Z to start.','點 ▶ 後按 Z 開始。')+(id==='miner3'?t(' Choose Duel or Academy with ↑↓.','用 ↑↓ 選擇對戰或學院。'):''),
    t('2P left · S/F select · E run · D clear · Q = H · W = X','左側 2P　S/F 選位 · E 執行 · D 清除 · Q 放 H · W 放 X'),
    t('1P right · ←/→ select · ↑ run · ↓ clear · Z = H · X = X','右側 1P　←/→ 選位 · ↑ 執行 · ↓ 清除 · Z 放 H · X 放 X'),
    t('CX · Hold W (2P) or X (1P), select a target and release.','CX　按住 W（2P）或 X（1P），選好目標後放開。')
  ].join('\n')
  if(id==='pvp')return [
    t('Left · 2P    S/F select · E run · D clear · Q = H · W = X','左側 2P　S/F 選位 · E 執行 · D 清除 · Q 放 H · W 放 X'),
    t('Right · 1P    ←/→ select · ↑ run · ↓ clear · N/Z = H · M/X = X','右側 1P　←/→ 選位 · ↑ 執行 · ↓ 清除 · N/Z 放 H · M/X 放 X'),
    t('CNOT · Hold W (2P) or M/X (1P), select a target and release.','CNOT　按住 W（2P）或 M/X（1P），選好目標後放開。')
  ].join('\n')
  const keys=id==='4Qh'?'↑↓ / → / ←':'←→ / ↑ / ↓'
  return t('Select / fire or run / clear','選位／執行或射擊／清除')+'　'+keys+'　·　X → X　 Z → H　·　'+t('Hold X + select for CNOT','按住 X 並選位加入 CNOT')
}
function languageAnchor(){
  return t('#english','#zh-tw')
}
function render(){
  document.querySelectorAll('a[data-doc]').forEach(a=>a.hash=languageAnchor())
  document.documentElement.lang=zh?'zh-TW':'en'
  $('#lang').textContent=zh?'EN':'繁中'
  document.querySelectorAll('[data-zh]').forEach(el=>{
    el.dataset.en??=el.textContent
    el.textContent=t(el.dataset.en,el.dataset.zh)
  })
  $('#cards').innerHTML=['farmer','photon','orchard','pong'].map(id=>
    `<button class="card" data-game="${id}"><canvas width="160" height="64"></canvas><span>${label(id)}<small>${games[id][2]} · ${id==='pong'?t('NPC MATCH','電腦對戰'):t('SOLO','單人')}</small></span></button>`).join('')
  document.querySelectorAll('.card').forEach(el=>illustrate(el.firstChild,el.dataset.game))
  $('#layouts').innerHTML=Object.entries(variants).map(([id,[n,d,list]])=>
    `<article><b>${label(id)} · ${id==='4Qh'?t('Horizontal','橫向'):t('Vertical','縱向')} · ${t('Depth ','深度 ')}${d}</b>
    ${layoutDiagram(id,n,d)}
    <a href="${source(id)}">${t('Source','原始碼')} ↗</a><p>${controls(id)}</p>
    <button class="play" data-game="${id}">▶ ${t('Test','測試')} ${label(id)}</button>
    <p>${list.length?t('Games','對應遊戲'):t('No linked game yet','目前沒有對應遊戲')}</p>
    ${list.map(key=>'<button data-game="'+key+'">▶ '+label(key)+'</button>').join('')}</article>`).join('')
}
function layoutDiagram(id,n,depth){
  const dual=id==='pvp', horizontal=id==='4Qh'
  const title=label(id)+' · '+t('Screen layout','畫面配置')
  const box=(x,y,w,h,fill,stroke='#6482a7')=>
    `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="${fill}" stroke="${stroke}" stroke-width=".36"/>`
  const text=(x,y,value,size=4,color='#dcecff')=>
    `<text x="${x}" y="${y}" font-size="${size}" fill="${color}">${value}</text>`
  const h=dual?94:78, rows=n===4?4:2
  let svg=box(0,0,128,h,'#101b35')+text(64,6,'RESPONSE · GAMEPLAY',4.3,'#c3d9ff')
  for(let i=0;i<2**n;i++){
    const x=4+i%4*30.7, pitch=(h-18)/rows, y=12+Math.floor(i/4)*pitch
    svg+=box(x,y,27.2,pitch-3.5,'#1d344f','#45688f')
    svg+=text(x+13.6,y+(pitch-3.5)/2,i.toString(2).padStart(n,'0'),4,'#88c7ff')
  }
  function grid(x,w,name){
    const cols=horizontal?depth:n, lines=horizontal?n:depth
    svg+=box(x,h,w,128-h,'#25324b','#9bb9ef')
    svg+=text(x+w/2,h+5,name,dual?3.7:4)
    const pitch=dual?7:7.2
    for(let r=0;r<lines;r++)for(let c=0;c<cols;c++){
      const left=x+(w-cols*pitch)/2, top=h+9+(119-h-lines*pitch)/2
      svg+=box(left+c*pitch+.6,top+r*pitch+.6,pitch-1.2,pitch-1.2,(r+c)%2?'#3e5173':'#59799e','none')
    }
  }
  if(dual){
    grid(0,29,'2P · 3×3')
    grid(99,29,'1P · 3×3')
    svg+=box(29,94,70,34,'#1b263c')+text(64,101,'KEY MAP')
    svg+=text(64,111,'2P   E D S F   Q W',3.9,'#9bd5ff')+text(64,120,'1P   ↑ ↓ ← →   N M',3.9,'#9bd5ff')
  }else{
    svg+=box(0,78,86,26,'#162c3a')+text(43,91,'MISSION',4.5)
    svg+=box(0,104,86,6,'#263040')+text(43,107,'FEEDBACK',3.5)
    svg+=box(0,110,86,18,'#1b263c')+text(43,119,'KEY MAP')
    grid(86,42,n+'Q × '+depth+(horizontal?' →':' ↑'))
  }
  return `<svg class="layout" viewBox="-.25 -.25 128.5 128.5" role="img" aria-label="${title}" text-anchor="middle" dominant-baseline="central">${svg}</svg>`
}

function route(){
  const lab=location.hash==='#framework'
  $('#home').hidden=lab
  $('#framework').hidden=!lab
  document.querySelectorAll('nav a').forEach(a=>a.toggleAttribute('aria-current',a.hash===(lab?'#framework':'#home')))
  scrollTo(0,0)
}
const modal=$('dialog'), screenBox=$('#screen')
document.addEventListener('click',e=>{
  const id=e.target.closest('[data-game]')?.dataset.game
  if(!id)return
  $('#title').textContent=label(id)
  const guide=id==='qilin'?$('#featureQilin .guide'):e.target.closest('.hero')?.querySelector('.guide')
  $('#source').href=guide?.href||source(id)
  $('#keys').textContent=id.startsWith('miner')?controls(id):t('Click ▶ inside the player. ','點播放器內的 ▶ 開始。')+(id==='pvp'?'\n':id==='qilin'?t('↑↓ choose a mode, Z to start or advance. ','↑↓ 選模式，按 Z 開始或繼續對話。'):id==='pong'?t('Press Z to start. ','按 Z 開始。'):'')+controls(id)
  const frame=document.createElement('iframe')
  frame.title=label(id)
  frame.allowFullscreen=true
  frame.src='play/'+id+'/index.html'+(id==='qilin'?'?v=m265-lite':'')
  screenBox.replaceChildren(frame)
  modal.showModal()
  schedule()
})
$('#close').onclick=()=>modal.close()
modal.onclose=()=>{screenBox.replaceChildren();schedule()}
$('#full').onclick=async()=>{
  try{await screenBox.requestFullscreen();screenBox.firstChild.focus()}
  catch{window.open(screenBox.firstChild.src,'_blank','noopener')}
}
$('#lang').onclick=()=>{
  zh=!zh
  localStorage.setItem('qarcade-lang',zh?'zh':'en')
  render()
}
const featured=$('#featured'),slides=[...featured.querySelectorAll('.hero')]
const buttons=[...featured.querySelectorAll('[data-slide]')]
let current=0,timer,paused=matchMedia('(prefers-reduced-motion: reduce)').matches
function schedule(){
  clearTimeout(timer)
  const active=featured.querySelector('.hero:focus-within,.hero button:hover,.hero a:hover')
  if(!paused&&!document.hidden&&!modal.open&&!$('#home').hidden&&!active)
    timer=setTimeout(()=>showSlide(current+1),7000)
}
function showSlide(index){
  current=(index+slides.length)%slides.length
  slides.forEach((slide,i)=>{
    slide.inert=i!==current
    if(i===current)buttons[i].setAttribute('aria-current','true')
    else buttons[i].removeAttribute('aria-current')
  })
  $('.reel').style.transform='translateX('+(-100*current)+'%)'
  schedule()
}
function rotation(){
  $('#rotation').textContent=paused?'▶':'Ⅱ'
  $('#rotation').setAttribute('aria-label',paused?'Resume / 繼續':'Pause / 暫停')
  schedule()
}
$('#rotation').onclick=()=>{
  paused=!paused
  if(!paused)$('#rotation').blur()
  rotation()
}
buttons.forEach((button,i)=>button.onclick=()=>showSlide(i))
$('#back').onclick=()=>showSlide(current-1)
$('#forward').onclick=()=>showSlide(current+1)
for(const link of featured.querySelectorAll('.hero a,.hero button')){
  link.addEventListener('mouseenter',schedule)
  link.addEventListener('mouseleave',schedule)
}
let swipe
featured.addEventListener('touchstart',e=>{swipe=e.touches[0];clearTimeout(timer)},{passive:true})
featured.addEventListener('touchend',e=>{
  const end=e.changedTouches[0]
  if(swipe&&Math.abs(end.clientX-swipe.clientX)>Math.max(48,Math.abs(end.clientY-swipe.clientY)))
    showSlide(current+(end.clientX<swipe.clientX?1:-1))
  swipe=null
  schedule()
},{passive:true})
featured.addEventListener('touchcancel',()=>{swipe=null;schedule()})
featured.addEventListener('focusin',schedule)
featured.addEventListener('focusout',()=>setTimeout(schedule,0))
document.addEventListener('visibilitychange',schedule)
window.onhashchange=()=>{route();schedule()}
galleryArt($('#featureFarmer canvas'),'farmer')
galleryArt($('#feature4 canvas'),'miner4')
galleryArt($('#feature3 canvas'),'miner3')
illustrate($('#sky'),'sky')
render()
route()
rotation()
