-- 240x136 layout study. Fixed scene; do not start the 3Q game loop.
X,Y=0,0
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

local function terrain4()
 srand(197)
 edge={}
 _G.clip(0,11,240,83)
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
   edge[y*128+x]=t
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
end

local function deposit(a,id,flip)
 local x,y=mx(a),my(a)
 local k=({1,1,2,4,6,2})[id+1]
 local size=k<4 and 22 or 24
 local top=y-size+(size==24 and 2 or 1)
 for i=0,size-1 do
  local u=x+i-size//2
  local t=edge[y*128+u]
  local tx=id%5*24+(flip and size-1-i or i)*24//size
  for v=top,t-1 do
   local c=sget(tx,id//5*24+(v>=y and 22 or (v-top)*24//size))
   if c>0 then pset(u,v,c) end
  end
 end
 if k>=4 then facets(x,y,{kind=k,id=id,flip=flip},7) end
end

local function configure(ctrl,left)
 ctrl.x,ctrl.y,ctrl.w,ctrl.h=left and 3 or 199,94,38,42
 ctrl.depth_index.x=left and 0 or 35
 ctrl.qubit_index.y=33
 ctrl.qubit_selector.y=39
end

local function composer4()
 configure(layout.controller_left,true)
 configure(layout.controller,false)
 reset_player_ui()
 reset_player_states()
 local left,right=player_states[2],player_states[1]
 local function prepare(p,a,b)
  p.grid=blank_grid()
  for q=0,3 do
   if a&(1<<q)~=0 then assert(append_gate(p.grid,q,"x")>0) end
  end
  assert(append_gate(p.grid,0,"h")==1)
  for q=1,3 do
   if (a~b)&(1<<q)~=0 then assert(append_gate(p.grid,0,"c"..q)>0) end
  end
  local counts=simulate(compile_grid(p.grid),"expected_counts",16)
  assert(abs(counts[states[a+1]]-8)<.001 and abs(counts[states[b+1]]-8)<.001)
 end
 prepare(left,0,3)
 prepare(right,12,7)
 left.cursor_q,right.cursor_q=1,0
 draw_circuits()
 print("^",87,100,6) print("run",99,100,7)
 print("~",129,100,6) print("clear",141,100,7)
 print("}",87,112,6) draw_target_plus(100,111,13)
 print("{",129,112,6) draw_h_gate(144,111,13)
 print("}$ / }@",91,124,6)
 line(139,126,150,126,13)
 draw_control_dot(136,123,13)
 draw_target_plus(147,123,13)
end

local rendered=false
function TIC()
 if rendered then return end
 rendered=true
 _G.clip()
 _G.cls(0)
 terrain4()
 helix(0,3,false,7)
 helix(7,12,true,7)
 deposit(0,3) deposit(3,3,true)
 deposit(6,0) deposit(7,4)
 deposit(8,2) deposit(9,1) deposit(10,5)
 deposit(15,0) deposit(12,4,true)
 _G.clip()
 print("p2 018",4,3,14)
 print("0:47",112,3,7)
 print("p1 024",212,3,12)
 composer4()
end
