-- Native TIC-80 host for the 128-square PICO-8 playfield.
local flr,abs,min,max=math.floor,math.abs,math.min,math.max
local tonum,sub,deli=tonumber,string.sub,table.remove
local function sgn(n) return n<0 and -1 or 1 end
local function sin(n) return -math.sin(n*math.pi*2) end
local function mid(a,b,c) return min(c,max(a,b)) end
local function band(a,b) return a&b end
local function bxor(a,b) return a~b end
local function srand(n) math.randomseed(flr(n)) end
local function rnd(n)
 if type(n)=="table" then return n[math.random(#n)] end
 return math.random()*(n or 1)
end
local function add(t,v) t[#t+1]=v return v end
local function all(t)
 local i=0
 return function() i=i+1 return t[i] end
end
local tostr=tostring
local function del(t,x)
 for i,v in ipairs(t) do if v==x then return table.remove(t,i) end end
end
local function split(s,sep)
 sep=sep or ","
 local values,i={},1
 repeat
  local j=s:find(sep,i,true)
  local v=s:sub(i,j and j-1 or -1)
  values[#values+1]=tonumber(v) or v
  if not j then return values end
  i=j+#sep
 until false
end

-- Reserve single-byte punctuation for the six gamepad glyphs.
local function wide_icon(c) return c:find('[{}$@^~]') end
local function ord(c) return wide_icon(c) and 128 or string.byte(c) end
local function cartdata(name) assert(name==save_name) end
local function dget(slot) return min(32767,pmem(slot)) end
local function dset(slot,n) pmem(slot,n) end

-- Use the hardware draw remap. The 48 RGB bytes never change.
local function pal(a,b)
 if type(a)=="table" then
  for i,c in ipairs(a) do poke4(0x7fe0+i,c) end
 elseif a then poke4(0x7fe0+a,b)
 else for i=0,15 do poke4(0x7fe0+i,i) end end
end

local wide_mine=save_name=="quantum_miner_4q"
local X,Y=wide_mine and 0 or 56,wide_mine and 0 or 4
local screen_w,screen_h=240-2*X,136-2*Y
local function clip(x,y,w,h)
 if x then
  x,y=flr(x),flr(y)
  local a,b=max(0,x),max(0,y)
  _G.clip(X+a,Y+b,max(0,min(screen_w,x+w)-a),max(0,min(screen_h,y+h)-b))
 else _G.clip(X,Y,screen_w,screen_h) end
end
local function cls() _G.clip() _G.cls(0) clip() end
local function pset(x,y,c) pix(X+flr(x),Y+flr(y),c) end
local function line(x,y,u,v,c)
 _G.line(X+flr(x),Y+flr(y),X+flr(u),Y+flr(v),c)
end
local function box(fn,x,y,u,v,c)
 x,y,u,v=flr(x),flr(y),flr(u),flr(v)
 fn(X+min(x,u),Y+min(y,v),abs(u-x)+1,abs(v-y)+1,c)
end
local function rect(...) box(rectb,...) end
local function rectfill(...) box(_G.rect,...) end
local function circfill(x,y,r,c) _G.circ(X+flr(x),Y+flr(y),flr(r),c) end
local function circ(x,y,r,c) circb(X+flr(x),Y+flr(y),flr(r),c) end

local function sget(x,y)
 return peek4(0x8000+((y//8)*16+x//8)*64+(y%8)*8+x%8)
end
local function spr(n,x,y,w,h,flip,fy)
 _G.spr(n,X+flr(x),Y+flr(y),0,1,(flip and 1 or 0)+(fy and 2 or 0),0,w or 1,h or 1)
end
local function sspr(sx,sy,w,h,x,y,dw,dh,flip,fy)
 dw,dh=flr(dw or w),flr(dh or h)
 for j=0,dh-1 do
  local v=sy+(fy and dh-1-j or j)*h//dh
  for i=0,dw-1 do
   local c=sget(sx+(flip and dw-1-i or i)*w//dw,v)
   if c~=0 then pset(x+i,y+j,c) end
  end
 end
end

-- Three pixels plus one space. Each octal digit describes one row.
local glyph={
 ['0']='75557',['1']='26227',['2']='71747',['3']='71717',['4']='55711',
 ['5']='74717',['6']='74757',['7']='71111',['8']='75757',['9']='75717',
 a='25755',b='65656',c='74447',d='65556',e='74647',f='74644',g='74557',
 h='55755',i='72227',j='11157',k='55655',l='44447',m='57755',n='65555',
 o='75557',p='75744',q='75573',r='75655',s='74717',t='72222',u='55557',
 w='55775',x='55255',y='55222',z='71247',[':']='02020',['+']='02720',
 ['/']='11244',['^']='27222',['~']='22272',v='55552', ['.']='00002',[',']='00024',
 ["'"]='22000',['-']='00700',['?']='71202',['!']='22202',['=']='07070',
 ['$']='24742',['@']='21712',['>']='42124',
 -- TIC A / B, replacing PICO O / X in prompts.
 ['{']='25755',['}']='65656'
}
local function print(value,x,y,c)
 for ch in tostring(value):gmatch('.') do
  local rows=glyph[ch]
  local wide=wide_icon(ch)
  if wide then
   rectfill(x,y,x+6,y+4,c)
   rectfill(x+1,y-1,x+5,y+5,c)
  end
  if rows then
   for j=1,5 do
    local mask=tonumber(rows:sub(j,j))
    for i=0,2 do
     if mask & (4>>i) ~= 0 then
      pset(x+i+(wide and 2 or 0),y+j-1,wide and 0 or c)
     end
    end
   end
  end
  x=x+(wide and 8 or 4)
 end
end

-- Latch both 60 Hz samples for each game update, including short taps.
local held,pressed={},{}
local function id(b,p) return (p or 0)*8+b end
local function btn(b,p) return held[id(b,p)] end
local function btnp(b,p) return pressed[id(b,p)] end
local mapping={2,3,0,1,4,5}

-- The spare TIC X button opens the game's own context menu.
local actions,selection={},nil
local function menuitem(index,title,fn)
 actions[index]=title and {title,fn} or nil
end
local function overlay()
 local items={{"resume"}}
 for i=1,3 do if actions[i] then add(items,actions[i]) end end
 if btnp(2) then selection=(selection-2)%#items+1 end
 if btnp(3) then selection=selection%#items+1 end
 if btnp(4) or btnp(5) then
  local fn=btnp(4) and items[selection][2]
  selection=nil
  if fn then fn() end
  return
 end
 clip()
 pal()
 rectfill(14,32,113,94,0)
 rect(14,32,113,94,13)
 print("paused",52,38,12)
 for i,item in ipairs(items) do
  if i==selection then print(">",18,41+i*10,10) end
  print(item[1],28,41+i*10,i==selection and 10 or 7)
 end
end

local half,started,lock=false,false,false
function TIC()
 if not started then cls() _init() started=true end
 for p=0,1 do
  for b=0,6 do
   local i,k=id(b,p),id(mapping[b+1] or 6,p)
   held[i]=held[i] or _G.btn(k)
   pressed[i]=pressed[i] or _G.btnp(k)
  end
 end
 half=not half
 if not half then
  if lock then
   lock=false
   for i=0,6 do if btn(i) then lock=true end end
  elseif btnp(6) and actions[3] then
   if selection then selection=nil lock=true else selection=1 end
  elseif not selection then _update() end
  _draw()
  if selection then
   overlay()
   if not selection then lock=true end
  end
  held,pressed={},{}
 end
 audio_tick()
end
