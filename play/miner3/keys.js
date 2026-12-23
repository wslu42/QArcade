// Use PICO-8's second virtual controller for consistent ESDF controls.
const minerKeys={KeyS:1,KeyF:2,KeyE:4,KeyD:8,KeyQ:16,KeyW:32}
for(const type of ['keydown','keyup']) addEventListener(type,e=>{
  const bit=minerKeys[e.code]
  if(!bit||!window.pico8_buttons)return
  if(type==='keydown'&&(e.ctrlKey||e.metaKey||e.altKey))return
  e.preventDefault()
  e.stopImmediatePropagation()
  if(type==='keydown')pico8_buttons[1]|=bit
  else pico8_buttons[1]&=~bit
},true)
addEventListener('blur',()=>{if(window.pico8_buttons)pico8_buttons[1]=0})
