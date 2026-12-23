-- Map the arcade's second keyboard layout alongside native pads.
local pad,padp=btn,btnp
local keys={[8]=5,[9]=4,[10]=19,[11]=6,[12]=17,[13]=23}
function btn(i)
 return pad(i) or (keys[i] and key(keys[i]))
end
function btnp(i)
 return padp(i) or (keys[i] and keyp(keys[i]))
end
