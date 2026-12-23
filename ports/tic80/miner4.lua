-- Four-qubit, 16-address duel. The shared controller owns the two grids.
num_qubits,circuit_depth=4,4
states={}
local positions={}
for i=0,15 do
 local a=(i&8)|((i&7)~((i&7)>>1))
 positions[a]=15+30*(i%8)
 states[i+1]=(i>>3)..((i>>2)&1)..((i>>1)&1)..(i&1)
end
function mx(a) return positions[a] end
function my(a) return a<8 and 36 or 77 end

function bake()
 local seed=rnd(30000)
 srand(197)
 edge={}
 _G.clip(0,11,240,83)
 rectfill(0,11,239,93,0)
 for x=0,239 do
  local d=max(0,11-min(x,239-x))+2*sin(x/13)
  line(x,51,x,53+d+2*sin(x/33),1)
  line(x,93,x,91-d,1)
 end
 for i=1,84 do
  local x=rnd(240)
  local h=rnd(5)+max(0,9-abs(x-98)*.65,11-abs(x-195)*.6)
  for j=0,h do
   local w=flr((h-j)*.36)
   line(x-w,11+j,x+w,11+j,1)
  end
 end
 for _,x in ipairs({0,239}) do
  for y=11,94,6 do
   circfill(x,y,4+rnd(5),1)
   circfill(x,y,2+rnd(3),2)
  end
 end
 for i=1,105 do pset(rnd(240),11+rnd(80),i%4==0 and 5 or 1) end
 for row=0,1 do
  local y=36+row*41
  for x=0,239 do
   local t=y+flr(sin(x/31+.3*row)*1.6+sin(x/13)*1.3+rnd(1.5))
   local d=y+6+flr(2*sin(x/23+row*.5)+rnd(2))
   line(x,t,x,d+1,0)
   line(x,t,x,d-1,5)
   line(x,t,x,t+1,13)
   edge[y*240+x]=t
   if rnd(1)<.55 then pset(x,t+2+rnd(3),1) end
   if x%17==6 then
    line(x,t,x+3,t+3,0)
    line(x+3,t+3,x,t+6,0)
   end
  end
 end
 for a=0,15 do
  local y=my(a)
  for j=0,3 do
   local x=mx(a)-7+j*4
   local on=a&(8>>j)~=0
   local v=y+(on and 13 or 9)
   rectfill(x,y+6,x+2,v,on and 6 or 13)
   pset(x+1,v+1,on and 6 or 13)
  end
 end
 cavern_cache(true)
 clip()
 srand(seed)
end

local function deposit(a,id,flip)
 local x,y=mx(a),my(a)
 local k=({1,1,2,4,6,2,8})[id+1]
 local size=k<4 and 22 or 24
 local top=y-size+(size==24 and 2 or 1)
 for i=0,size-1 do
  local u=x+i-size//2
  local t=edge[y*240+u]
  local tx=id%5*24+(flip and size-1-i or i)*24//size
  for v=top,t-1 do
   local c=sget(tx,id//5*24+(v>=y and 22 or (v-top)*24//size))
   if c>0 then pset(u,v,c) end
  end
 end
end

local function configure(ctrl,left)
 ctrl.x,ctrl.y,ctrl.w,ctrl.h=left and 3 or 199,94,38,42
 ctrl.depth_index.x=left and 0 or 35
 ctrl.qubit_index.y=33
 ctrl.qubit_selector.y=39
end

configure(layout.controller_left,true)
configure(layout.controller,false)

function distance(a,b)
 local n=a~b
 return (n&1)+((n>>1)&1)+((n>>2)&1)+(n>>3)
end

local previous,pending,claims,flashes,discovered
local function plant(a,k,mirror)
 local id=k==1 and flr(rnd(2)) or k==2 and (mirror and 5 or 2)
          or k==4 and 3 or k==6 and 4 or 6
 ores[a]={kind=k,id=id,flip=mirror and k>=4,born=tick,until_tick=tick+(k>=4 and 1080 or 720)}
end

-- Each linked kind gets one active pair. Prefer routes that don't overlap
-- another helix, but never reject the last legal pair for visual reasons.
local function place4(k,neighbor)
 local choices,clear,backup={},{},nil
 local lo,hi=240,-1
 for a,m in pairs(ores) do
  if m.kind>=4 then lo=min(lo,mx(a)) hi=max(hi,mx(a)) end
 end
 for a=0,15 do
  if not ores[a] then
   if k==1 then
    add(choices,{a})
   else
    for b=a+1,15 do
     if not ores[b] and distance(a,b)==k//2 and
        (not neighbor or distance(a,neighbor)==1 or distance(b,neighbor)==1) then
      local pair={a,b}
      if previous[k]==16*a+b then
       backup=pair
      else
       add(choices,pair)
       if k>=4 and (max(mx(a),mx(b))<lo or min(mx(a),mx(b))>hi) then
        add(clear,pair)
       end
      end
     end
    end
   end
  end
 end
 local pair=#clear>0 and rnd(clear) or #choices>0 and rnd(choices) or backup
 if not pair then return end
 plant(pair[1],k,false)
 if pair[2] then plant(pair[2],k,true) end
 if k>=4 then previous[k]=16*pair[1]+pair[2] end
 return pair[1]
end

local function tier4()
 return tick>=3600 and 8 or tick>=2700 and 6 or tick>=1800 and 4 or 0
end

local function refill()
 local n,r,linked,active=0,0,0,{}
 for _,m in pairs(ores) do
  n=n+1
  if m.kind==2 then r=r+1 end
  if m.kind>=4 and not active[m.kind] then
   active[m.kind]=true
   linked=linked+1
  end
 end
 local tier=tier4()
 local limit=min(9-#pending,tier==8 and 7 or 9)
 -- Reserve the next vacancy for a rare pair instead of refilling it
 -- with one sapphire. Older pairs always finish on their own clock.
 for k=tier,4,-2 do
  if linked<2 and not active[k] then
   if n+2>limit then return end
   if place4(k) then
    linked=linked+1
    n=n+2
   elseif k==tier then
    limit=min(limit,6)
   end
  end
 end
 while n+2<=limit and r<3 and place4(2) do
  n=n+2
  r=r+2
 end
 for i=n+1,limit do place4(1) end
end

function start_round()
 reset_player_ui()
 reset_player_states()
 mode_chord,input_handoff,game_complete=false,false,false
 tick=0
 totals={0,0}
 previous,pending,claims,flashes,ores={},{},{},{},{}
 reset_iron()
 place4(2,place4(2))
 refill()
end

local function award4(hits)
 local a,b=hits[1],hits[2]
 if #hits>2 or not ores[a] then return 0 end
 local k=ores[a].kind
 if not b then return k<4 and 1 or 0 end
 if k==1 or not ores[b] or ores[b].kind~=k then return 0 end
 return distance(a,b)==k//2 and k or 0
end

function claim(p,counts)
 local hits={}
 for i,s in ipairs(states) do if counts[s]>=4 then add(hits,i-1) end end
 local points=award4(hits)
 if points==8 then discovered=true end
 iron_swing(p,hits,points)
 flashes[p]={points=points,stop=tick+21}
 totals[p]=totals[p]+points
 if points>0 then for _,a in ipairs(hits) do claims[a]=true end end
end

function settle()
 tick=tick+1
 for a=0,15 do
  local m=ores[a]
  if m and (claims[a] or m.until_tick<=tick) then
   if claims[a] then fracture(a,m) end
   ores[a]=nil
   add(pending,tick+30+15*(tick//1800))
  end
 end
 claims={}
 if tick>=5400 then
  sfx(5,2)
  game_complete=true
  ready=false
  begin_input_handoff()
 elseif pending[1] and tick>=pending[1] then
  repeat deli(pending,1) until not pending[1] or tick<pending[1]
  refill()
 end
end

function field()
 cavern_cache(false)
 clip(0,11,240,83)
 for a=0,15 do
  local m=ores[a]
  if m then
   deposit(a,m.id,m.flip)
   if m.until_tick-tick<180 and tick%16<8 then
    line(mx(a)-5,my(a)+15,mx(a)+5,my(a)+15,9)
   end
  end
 end
 resonance()
end

function _draw()
 cls()
 field()
 draw_iron(0)
 local left=180-tick//30
 print(string.format("%d:%02d",left//60,left%60),112,3,7)
 for p=1,2 do
  local c=p==1 and 12 or 14
  print(string.format("p%d %03d",p,totals[p]),p==1 and 212 or 4,3,c)
  local f=flashes[p]
  if f and tick<f.stop and not game_complete then
   local label=f.points==8 and "ghz4 +8" or f.points>0 and "+"..f.points or "miss"
   print(label,p==1 and 206-4*#label or 34,3,f.points==8 and 3 or c)
  end
 end
 draw_circuits()
 print("^",87,100,6) print("run",99,100,7)
 print("~",129,100,6) print("clear",141,100,7)
 print("}",87,112,6) draw_target_plus(100,111,13)
 print("{",129,112,6) draw_h_gate(144,111,13)
 print("}$ / }@",91,124,6)
 line(139,126,150,126,13)
 draw_control_dot(136,123,13)
 draw_target_plus(147,123,13)
 if waiting or game_complete then
  local title="quantum miner 4q"
  if game_complete then
   title=totals[1]==totals[2] and "draw" or totals[1]>totals[2] and "p1 wins" or "p2 wins"
  end
  rectfill(47,27,192,76,0)
  rect(47,27,192,76,13)
  print(title,120-2*#title,33,7)
  print("x 1",57,46,12)
  print("h 1/2",76,46,8)
  print("bell 4",103,46,9)
  print("ghz3 6",133,46,10)
  print(discovered and "ghz4 8" or "???? ?",163,46,discovered and 3 or 13)
  print("16 shots   4 per hit   3 min",64,55,6)
  print(game_complete and "{ replay" or "{ start",102,66,11)
 end
end
