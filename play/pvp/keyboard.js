// Only the 3Qv PVP web demo uses this QWERTY mapping.
// Translate before the exported player registers its keyboard listeners.
function mapSecondPlayer(event) {
  const swap = {KeyQ: 'w', KeyW: 'q'}
  const key = swap[event.code]
  if (!key) return
  if (event.type === 'keydown' && (event.ctrlKey || event.altKey || event.metaKey || event.isComposing)) return
  const upper = key.toUpperCase()
  const number = upper.charCodeAt(0)
  Object.defineProperties(event, {
    code: {value: 'Key' + upper},
    key: {value: event.shiftKey ? upper : key},
    keyCode: {value: number},
    which: {value: number}
  })
}
for (const type of ['keydown', 'keyup']) window.addEventListener(type, mapSecondPlayer, true)
