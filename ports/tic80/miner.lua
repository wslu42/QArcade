-- 83 scanlines in unused map RAM. TIC screen pitch is 120 bytes.
local function cavern_cache(save)
 for j=0,82 do
  local screen=(Y+11+j)*120+X//2
  local pitch=screen_w//2
  local cache=0x8000+j*pitch
  if save then memcpy(cache,screen,pitch) else memcpy(screen,cache,pitch) end
 end
end

-- The simulation advances every second TIC frame. Keep the intervening
-- draw cosmetic: no ore mutations, input polling or simulator RNG here.
local swings,rocks={},{}
local function reset_iron() swings,rocks={},{} end

local function iron_swing(p,hits,points)
 local span=#hits==2 and distance(hits[1],hits[2]) or 0
 local base=#hits==1 and 96 or (span>=3 and 224 or 192)
 -- Keep an earlier scoring strike through contact on rapid resubmission.
 for i=#swings,1,-1 do
  local old=swings[i]
  if old.player==p and (old.points==0 or tick-old.start>=8) then
   table.remove(swings,i)
  end
 end
 table.insert(swings,{player=p,start=tick+1,hits=hits,base=base,points=points,violet=span==4})
 if points==0 then sfx(0,p-1) end
end

-- Divide the actual mirrored ore into jagged cells before M1 removes it.
-- Fragments retain the facet colors. Their paths are deterministic.
local function fracture(a,m)
 local size=m.kind<4 and 22 or 24
 local x,y=mx(a),my(a)
 local top=y-size+(size==24 and 2 or 1)
 local rock={start=tick,kind=m.kind,bits={},ink=({12,8,0,9,0,10,0,3})[m.kind]}
 rocks[a]=rock
 for i=0,size-1 do
  local u=x+i-size//2
  local sx=m.id%5*24+(m.flip and size-1-i or i)*24//size
  for v=top,edge[y*screen_w+u]-1 do
   local j=v-top
   local c=sget(sx,m.id//5*24+(v>=y and 22 or j*24//size))
   if c~=0 then
    local col=(i+(j%9)//2)//8
    local row=(j+abs(i%8-4))//8
    local id=row*4+col
    local bit=rock.bits[id]
    if not bit then
     bit={dx=(col-1.35)*0.63+(id*7%5)*0.09,
          dy=-1.55+row*0.33-(id*3%5)*0.13, pixels={}}
     rock.bits[id]=bit
    end
    local seam=(i+(j%9)//2)%8==0 or (j+abs(i%8-4))%8==0
    table.insert(bit.pixels,{u,v,c,seam})
   end
  end
 end
end

local function shatter(a,r,t)
 local x,y=mx(a),my(a)-9
 local dt=max(0,t-18)
 for id,b in pairs(r.bits) do
  local dx=flr(b.dx*dt)
  local dy=flr(b.dy*dt+0.14*dt*dt)
  for _,v in ipairs(b.pixels) do
   local u,h,c=v[1]+dx,v[2]+dy,v[3]
   if t==14 or t==15 then c=7
   elseif t>=16 and v[4] then c=dt==0 and 7 or 0 end
   if c>0 and h<my(a)+3 and dt<13+id%5 then pset(u,h,c) end
  end
 end
 if t<14 then return end
 local f=t-14
 -- White contact star, then an expanding broken ring and ballistic chips.
 if f<4 then
  line(x-9+f,y,x+9-f,y,7)
  line(x,y-8,x,y+7,7)
  circfill(x,y,4-f,7)
 end
 for i=1,(r.kind>=6 and 20 or 13) do
  local angle=i*2.4
  local vx,vy=math.cos(angle),math.sin(angle)
  if f<9 then
   local d=3+1.45*f
   line(x+vx*d,y+vy*d*0.68,x+vx*(d+2),y+vy*(d+2)*0.68,f<4 and 7 or r.ink)
  end
  local speed=0.55+i%5*0.27
  local u=x+vx*speed*f
  local v=y+(vy*speed-0.9)*f+0.09*f*f
  if f<14+i%10 and v<y+18 then
   local c=(f+i)%5==0 and 7 or r.ink
   if f<8 then line(u,v,u-2*vx,v-2*vy,c)
   elseif i%3==0 and f<15 then rectfill(u,v,u+1,v+1,c)
   else pset(u,v,c) end
  end
 end
end

-- Pose, offset and contact hold in 60 Hz frames.
local keys={{0,0,0,0},{5,1,1,0},{9,1,2,0},{11,2,0,2},
 {14,3,-6,6},{17,3,-6,6},{20,4,-5,5},{24,4,-4,4},
 {28,5,-3,3},{33,6,-1,1},{38,0,0,0}}
local function pick(a,s,p,t)
 local x,y=mx(a),my(a)-25
 if #s.hits>2 then spr(238,x,y,2,2) return end
 if p==2 then
  for _,other in ipairs(swings) do
   if other.player==1 and tick-other.start<21 then
    for _,h in ipairs(other.hits) do
     if h==a then x=mx(a)-6 y=my(a)-19 end
    end
   end
  end
 end
 local team=p==1 and 12 or 14
 local ink=s.violet and 3 or s.base==96 and 6 or s.base==192 and 8 or 10
 local k=keys[1]
 for _,v in ipairs(keys) do if v[1]<=t then k=v end end
 if t>=10 and t<19 then
  for i=0,min(8,t-10) do
   local angle=i*0.20
   local u=x+11-15*math.sin(angle)
   local v=y+15-13*math.cos(angle)
   pset(u,v,ink)
   if i>1 then pset(u+1,v+1,team) end
  end
 end
 pal(3,team)
 if s.violet then pal(10,7) pal(9,3) end
 spr(s.base+k[2]*2,x+k[3],y+k[4],2,2)
 pal()
end

local function draw_iron(subframe)
 if waiting or game_complete then return end
 clip(0,11,screen_w,83)
 for a,r in pairs(rocks) do
  local t=2*(tick-r.start)+subframe
  if t<40 then shatter(a,r,t) else rocks[a]=nil end
 end
 for i=#swings,1,-1 do
   local s=swings[i]
   local p=s.player
   local t=2*(tick-s.start)+subframe
   if t==14 and s.points>0 then
    sfx(({[1]=1,[2]=2,[4]=3,[6]=4,[8]=4})[s.points],p-1)
   end
   if t<42 then
    for _,a in ipairs(s.hits) do pick(a,s,p,t) end
   else table.remove(swings,i) end
 end
 clip()
end

-- Routes are stable for the life of the cart. Mirror across the source
-- column for leftward pairs, and cross beds only between address bars.
local paths={}
local function route(a,b)
 local key=a*16+b
 if paths[key] then return paths[key] end
 local x,u=mx(a),mx(b)
 local sign=sgn(u-x)
 local width=abs(u-x)
 local path={}
 local function segment(ax,ay,bx,by)
  local n=max(abs(bx-ax),abs(by-ay))
  for i=0,n-1 do
   path[#path+1]={x+sign*flr(ax+(bx-ax)*i/n+.5),
                   flr(ay+(by-ay)*i/n+.5),abs(bx-ax)>=abs(by-ay)}
  end
 end
 if my(a)==my(b) then
  for i=5,width-5 do
   local h=flr(my(a)-22+12*((i-width/2)/(width/2-5))^4+.5)
   path[#path+1]={x+sign*i,h,true}
  end
 elseif width<=32 then
  segment(5,25,16,34)
  segment(16,34,16,62)
  segment(16,62,width-5,68)
 else
  segment(6,25,16,34)
  segment(16,34,16,46)
  segment(16,46,21,51)
  segment(21,51,width-21,51)
  segment(width-21,51,width-16,56)
  segment(width-16,56,width-16,62)
  segment(width-16,62,width-5,68)
 end
 paths[key]=path
 return path
end

local function spark(px,py,f,star,violet)
 local c=f<3 and 7 or f<10 and 10 or f<15 and 9 or 4
 if violet then c=f<3 and 7 or f<11 and 3 or 13 end
 if star and f>=4 and f<7 then
  line(px-1,py,px+1,py,violet and 3 or 10)
  line(px,py-1,px,py+1,violet and 3 or 10)
  c=7
 end
 pset(px,py,c)
end

local function helix(a,b,ghz,t,violet,reveal)
 local path=route(a,b)
 local function dot(v,d,c)
  pset(v[1]+(v[3] and 0 or -d),v[2]+(v[3] and d or 0),c)
 end
 for i,v in ipairs(path) do
  local m=i-#path//2
  local phase=m*.32-t*math.pi/12
  if violet then
   -- Four quarter-cycle offsets braid two opposing pulses.
   local front=min(i-1,#path-i)*2/(#path-1)
   for j=0,3 do
    local d=flr(2.6*math.sin(phase+j*math.pi/2)+.5)
    local pulse=(m+j*6+(j%2==0 and t or -t))%24
    local ink=pulse<3 and 7 or j%2==0 and 13 or 3
    dot(v,d,front>reveal and 2 or ink)
   end
  else
   local d=flr(1.65*math.sin(phase)+.5)
   dot(v,-d,(m+t)%24<4 and (ghz and 7 or 10) or (ghz and 9 or 4))
   dot(v,d,(m-t)%24<3 and 7 or ghz and 10 or 9)
   if ghz then dot(v,0,(m-t*2)%24<4 and 7 or 10) end
  end
 end
 if not ghz or (violet and reveal<1) then return end
 for n=0,(#path-8)//4 do
  local f=(t+n*7)%24
  if f<18 then
   local v=path[5+n*4]
   local d=(n%2==0 and 1 or -1)*(2+f*.24)
   local px=flr(v[1]+(v[3] and f*.13 or -d)+.5)
   local py=flr(v[2]+(v[3] and d or f*.14)-f*.09+.5)
   spark(px,py,f,n%5==2,violet)
  end
 end
end

-- Follow the mirrored sprite's nontransparent facets. Paired glints
-- share a clock, independent of sampling and ore generation.
local function facets(x,y,m,t,reveal)
 local ghz=m.kind>=6
 local phase=(t*1.2)%46-8
 if m.kind==8 and reveal<1 then phase=reveal*32 end
 for i=0,23 do
  local u=x-12+(m.flip and 23-i or i)
  local j=flr(phase-i*.52)
  for v=j,j+2 do
   if v>=0 and v<21 and y-22+v<edge[y*screen_w+u] then
    local ink=sget(m.id%5*24+i,m.id//5*24+v)
    if ink>0 then
     local shine=v==j+1 and 7 or ink==4 and 9 or 10
     if m.kind==8 then shine=v==j+1 and 7 or 3 end
     pset(u,y-22+v,shine)
    end
   end
  end
 end
 if ghz and (m.kind~=8 or reveal>=1) then
  for i=0,5 do
   local f=(t+i*11+x/4)%24
   if f<17 then
    local side=i%2==0 and 1 or -1
    local h=y-5-(i//2)*4-f*.68
    local u=x+side*(10+1.6*math.sin(i+f*.25))
    spark(flr(u),flr(h),f,i==2 or i==5,m.kind==8)
   end
  end
 end
end

local function resonance()
 local first={}
 local t=(tick*2+(half and 1 or 0))*16/60
 clip(0,11,screen_w,83)
 for a=0,(wide_mine and 15 or 7) do
  local m=ores[a]
  if m and m.kind>=4 then
   local b=first[m.kind]
   -- Both ends light toward the middle over 0.8s. Hits stay live throughout.
   local reveal=m.kind==8 and min(1,(tick-m.born+(half and .5 or 0))/24) or 1
   local light=m.kind==8 and t*1.5 or t
   if b then helix(b,a,m.kind>=6,light,m.kind==8,reveal) end
   first[m.kind]=a
   facets(mx(a),my(a),m,light,reveal)
  end
 end
 clip()
end

local host_frame=TIC
function TIC()
 host_frame()
 if half and started and not waiting and not game_complete then
  field()
  draw_iron(1)
 end
end
