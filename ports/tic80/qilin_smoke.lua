-- Only appended to the test build. Exercise the real controller and director.
local step=TIC
local function run()
 local pad={}
 _G.btn=function(k) return pad[k] or false end
 _G.btnp=_G.btn
 local function frame(...)
  pad={}
  for _,k in ipairs({...}) do pad[k]=true end
  step()
  step()
 end
 local function tap(...)
  frame(...)
  frame()
 end
 local function snapshot(name)
  trace("scene "..name)
  for y=0,135 do
   local row=""
   for x=0,239 do
    local c=pix(x,y)
    if x<56 or x>=184 or y<4 or y>=132 then assert(c==0,"border")
    else row=row..string.format("%x",c) end
   end
   if #row>0 then trace(row) end
  end
 end
 frame()
 assert(menu and choice==1,"title")
 assert(wide_icon("@") and not wide_icon(">"),"CX feedback width")
 assert(peek(0xff9c)>0 or peek(0xff9d)>0,"music register")
 local original=pmem(0)
 for n=0,3 do
  local g=blank_grid()
  g[1][1]=n==0 and "x" or "h"
  if n>=2 then g[1][2]="c1" end
  if n==3 then g[2][3]="c2" end
  local qc=compile_grid(g)
  local vector=simulate(qc,"statevector",16)
  local counts=simulate(qc,"expected_counts",16)
  local target=({1,1,3,7})[n+1]
  for i,s in ipairs(states) do
   local p=(i==target+1 or (n>0 and i==1)) and (n==0 and 1 or 0.5) or 0
   assert(abs(vector[i][1]-math.sqrt(p))<1e-6 and vector[i][2]==0,"state")
   assert(abs((counts[s] or 0)-16*p)<1e-6,"probability")
  end
 end
 snapshot("title")
 tap(4)
 assert(coach and #coach.steps==18,"training")
 tap(4)
 snapshot("dialogue")
 local completed=0
 local function bell()
  tap(4)
  tap(5,2)
 end
 for attempt=1,400 do
  if not coach then break end
  if coach.state=="practice" then
   if input_handoff then frame() end
   local i=coach.i
   trace("run "..i)
   if not coach.saved then
    if i==2 or i==7 then tap(5)
    elseif i==3 then tap(1) tap(2) tap(2) tap(5)
    elseif i==5 or i==8 or i==14 then tap(4)
    elseif i==9 then tap(5) tap(5,2)
    elseif i==10 or i==13 then bell()
    elseif i==11 then tap(2) tap(5,2)
    elseif i==16 then tap(2) tap(5)
    elseif i==17 then tap(2) tap(2) tap(4)
    elseif i==18 then tap(2) bell() end
   end
   if i==11 then snapshot("ghz") end
   tap(0)
   assert(coach.state=="resolve","submit")
   assert(grid[1][1]=="-","clear")
   if coach.result=="pass" then completed=i end
  elseif coach.state=="resolve" then
   for k=1,100 do
    frame()
    if coach.state~="resolve" then break end
   end
  else tap(4) end
 end
 assert(completed==18 and not coach and not menu,"graduation")
 frame()
 snapshot("survival")
 local function back()
  tap(6)
  tap(0)
  tap(4)
  frame()
  assert(menu,"main menu")
 end
 back()
 tap(1)
 tap(4)
 frame()
 assert(free and enemies[1].dy==0,"practice")
 assert(pmem(0)==original,"training wrote best score")
 snapshot("practice")
 back()
 tap(1)
 tap(4)
 frame()
 assert(not coach and not menu,"survival")
 enemies={{a=7,mask=1,y=0,dy=0}}
 tap(0)
 assert(killed==1 and enemies[1].dead,"hit")
 assert(pmem(0)==best and best>=1,"survival best")
 assert(peek(0xff9d+36)>0,"shot register")
 assert(attack_mask({["000"]=3,["111"]=4})==128,"threshold")
 local e={a=4,b=7,mask=9,y=4}
 assert(resolve_attack(1,{e})==0 and result=="partial","partial")
 assert(resolve_attack(11,{e})==0 and result=="extra","weak")
 assert(resolve_attack(9,{e})==1 and result=="hit","exact")
 trace("PASS")
end
function TIC()
 local ok,msg=pcall(run)
 if not ok then trace("FAIL "..tostring(msg)) end
 exit()
end
