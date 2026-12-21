const $=s=>document.querySelector(s)
const games={
  qilin:['Qilin Remastered M2.5','ex_qilin_remastered_','3Qv'],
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
const source=id=>base+(games[id]?.[1]||'qilin-game-framework/framework/qilin_game_framework_'+(id==='pvp'?'3Qv_pvp':id)+'.p8')
function controls(id){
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
  $('#cards').innerHTML=['photon','orchard','pong'].map(id=>
    `<button class="card" data-game="${id}"><canvas width="160" height="64"></canvas><span>${label(id)}<small>${games[id][2]} · ${id==='pong'?t('NPC MATCH','電腦對戰'):t('SOLO','單人')}</small></span></button>`).join('')
  document.querySelectorAll('.card').forEach(el=>illustrate(el.firstChild,el.dataset.game))
  $('#layouts').innerHTML=Object.entries(variants).map(([id,[n,d,list]])=>
    `<article><b>${label(id)} · ${id==='4Qh'?t('Horizontal','橫向'):t('Vertical','縱向')} · ${t('Depth ','深度 ')}${d}</b>
    <canvas width="180" height="76" id="${id}"></canvas>
    <a href="${source(id)}">${t('Source','原始碼')} ↗</a><p>${controls(id)}</p>
    <button class="play" data-game="${id}">▶ ${t('Test','測試')} ${label(id)}</button>
    <p>${list.length?t('Games','對應遊戲'):t('No linked game yet','目前沒有對應遊戲')}</p>
    ${list.map(key=>'<button data-game="'+key+'">▶ '+label(key)+'</button>').join('')}</article>`).join('')
  for(const [id,[n,d]] of Object.entries(variants)){
    const c=document.getElementById(id).getContext('2d'), horizontal=id==='4Qh'
    c.font='9px monospace'
    for(const center of id==='pvp'?[47,133]:[90]){
      for(let i=0;i<n;i++){
        const x=horizontal?center-30:center-10*n+i*20
        const y=horizontal?12+i*15:60
        c.fillStyle='#fff5df'
        c.fillText('Q'+(n-i-1),horizontal?x-14:x+2,horizontal?y+8:74)
        for(let j=0;j<d;j++){
          c.fillStyle=i===n-1&&!j?'#54f4cb':'#69558b'
          c.fillRect(horizontal?x+20*j:x,horizontal?y:y-12*j-8,17,10)
        }
      }
    }
  }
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
  $('#source').href=id==='qilin'?$('.guide').href:source(id)
  $('#keys').textContent=t('Click ▶ inside the player. ','點播放器內的 ▶ 開始。')+ (id==='qilin'?t('↑↓ choose a mode, Z to start or advance. ','↑↓ 選模式，按 Z 開始或繼續對話。'):id==='pong'?t('Press Z to start. ','按 Z 開始。'):'')+controls(id)
  const frame=document.createElement('iframe')
  frame.title=label(id)
  frame.allowFullscreen=true
  frame.src='play/'+id+'/index.html'
  screenBox.replaceChildren(frame)
  modal.showModal()
})
$('#close').onclick=()=>modal.close()
modal.onclose=()=>screenBox.replaceChildren()
$('#full').onclick=async()=>{
  try{await screenBox.requestFullscreen();screenBox.firstChild.focus()}
  catch{window.open(screenBox.firstChild.src,'_blank','noopener')}
}
$('#lang').onclick=()=>{
  zh=!zh
  localStorage.setItem('qarcade-lang',zh?'zh':'en')
  render()
}
window.onhashchange=route
illustrate($('#sky'),'sky')
render()
route()
