-- QArcade note player for the fixed looping pattern and one-shots used here.
-- TIC clears sound registers every frame. Restore all four voices at 60 Hz.
local effects,tracks={},{}
local age,fade=0,1
local function sfx(index,channel)
 effects[channel or 2]={notes[index+1],0}
end
local function music(index,ms)
 tracks={}
 age,fade=0,math.max(1,ms*60/1000)
 for ch=0,3 do
  local n=patterns[index+1][ch+1]
  if n<64 then tracks[ch]=notes[n+1] end
 end
end
local function number(s,i,n) return tonumber(s:sub(i,i+n-1),16) end
local function voice(ch,s,t,gain)
 local pos=t*128/(60*math.max(1,number(s,3,2)))
 if pos>=32 then
  if gain==1 then return false end
  pos=pos%32
 end
 local j=9+5*math.floor(pos)
 local pitch=number(s,j,2)
 local wave=number(s,j+2,1)%8
 local level=number(s,j+3,1)
 local fx=number(s,j+4,1)
 local f=pos%1
 if fx==1 and j>9 then pitch=pitch*f+number(s,j-5,2)*(1-f)
 elseif fx==2 then pitch=pitch+0.3*math.sin(t)
 elseif fx==3 then pitch=pitch-24*f
 elseif fx==4 then level=level*f
 elseif fx==5 then level=level*(1-f) end
 local addr=0xff9c+18*ch
 local hz=math.min(4095,math.floor(65.406*2^(pitch/12)+0.5))
 poke(addr,hz%256)
 poke(addr+1,(hz//256)+16*math.floor(level*gain+0.5))
 for i=0,15 do poke(addr+2+i,waves[wave+1][i+1]) end
 return true
end
local function audio_tick()
 for ch=0,3 do
  local e=effects[ch]
  if e then
   if not voice(ch,e[1],e[2],1) then effects[ch]=nil end
   e[2]=e[2]+1
  end
  if not effects[ch] and tracks[ch] then
   voice(ch,tracks[ch],age,0.68*math.min(1,age/fade))
  end
 end
 age=age+1
end
