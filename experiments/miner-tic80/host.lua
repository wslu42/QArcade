-- title: Quantum Miner M1 / Phase 0
-- script: lua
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
local function sfx() end -- Phase 0 is silent.

local X,Y=56,4
local function clip(x,y,w,h)
 if x then _G.clip(X+flr(x),Y+flr(y),w,h)
 else _G.clip(X,Y,128,128) end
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

-- 83 scanlines in unused map RAM. TIC screen pitch is 120 bytes.
local function cavern_cache(save)
 for j=0,82 do
  local screen=(Y+11+j)*120+X//2
  local cache=0x8000+j*64
  if save then memcpy(cache,screen,64) else memcpy(screen,cache,64) end
 end
end
local function sget(x,y)
 return peek4(0x8000+((y//8)*16+x//8)*64+(y%8)*8+x%8)
end
-- M1 scales ore one vertical strip at a time, keyed on black.
local function sspr(sx,sy,w,h,x,y,dw,dh)
 for j=0,dh-1 do
  local c=sget(sx,sy+j*h//dh)
  if c~=0 then pset(x,y+j,c) end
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
 ['/']='11244',['^']='27222',v='22272',['<']='24742',['>']='21712',
 -- TIC A / B, replacing PICO O / X in prompts.
 ['{']='25755',['}']='65656'
}
local function print(value,x,y,c)
 for ch in tostring(value):gmatch('.') do
  local rows=glyph[ch]
  local wide=ch:find('[{}<>^v]')
  if rows then
   for j=1,5 do
    local mask=tonumber(rows:sub(j,j))
    for i=0,2 do
     if mask & (4>>i) ~= 0 then
      pset(x+i+(wide and 2 or 0),y+j-1,c)
     end
    end
   end
  end
  x=x+(wide and 8 or 4)
 end
end

-- Latch both 60 Hz samples for each M1 update, including short taps.
local held,pressed={},{}
local function id(b,p) return (p or 0)*8+b end
local function btn(b,p) return held[id(b,p)] end
local function btnp(b,p) return pressed[id(b,p)] end
local mapping={2,3,0,1,4,5}
local half=false
local started=false
function TIC()
 if not started then cls() _init() started=true end
 for p=0,1 do
  for b=0,5 do
   local i,k=id(b,p),id(mapping[b+1],p)
   held[i]=held[i] or _G.btn(k)
   pressed[i]=pressed[i] or _G.btnp(k)
  end
 end
 half=not half
 if not half then
  _update()
  _draw()
  held,pressed={},{}
 end
end
