-- Disposable native TIC test. Keep the production input handler intact.
local step=TIC
local function verify4()
 local pad={}
 _G.btn=function(k) return pad[k] or false end
 _G.btnp=_G.btn
 local function frame(...)
  pad={}
  for _,i in ipairs({...}) do pad[i]=true end
  step() step()
 end
 frame()
 assert(waiting and #states==16 and #player_states[2].grid[4]==4,"startup")
 frame(4) frame() frame()
 assert(not waiting and not input_handoff,"start")
 frame(4,13) frame()
 for target=1,3 do
  for j=1,target do frame(5,2) frame(5) end
  frame()
 end
 local g=player_states[1].grid
 assert(g[1][1]=="h" and g[1][4]=="c3" and player_states[2].grid[1][1]=="x","two pads")
 local e=simulate(compile_grid(g),"expected_counts",16)
 assert(abs(e["0000"]-8)<.001 and abs(e["1111"]-8)<.001,"GHZ4 pad")
 frame(0,9) frame()
 assert(player_states[1].grid[1][4]=="-" and player_states[2].grid[1][1]=="-","clear")
 local pass={0,0,0,0,0}
 for a=0,15 do
  for b=a,15 do
   local g=blank_grid()
   local mask=a~b
   local c=-1
   local k=0
   for q=0,3 do
    if mask&(1<<q)~=0 then c=q k=k+1 end
    if a&(1<<q)~=0 then assert(append_gate(g,q,"x")==1) end
   end
   local ok=true
   if c>=0 then
    assert(append_gate(g,c,"h")==1)
    for q=0,3 do
     if q~=c and mask&(1<<q)~=0 and append_gate(g,c,"c"..q)==0 then ok=false end
    end
   end
   if ok then
    local counts=simulate(compile_grid(g),"expected_counts",16)
    local sampled=run_grid(g)
    assert(math.abs(counts[states[a+1]]-(a==b and 16 or 8))<.001)
    if a~=b then assert(math.abs(counts[states[b+1]]-8)<.001) end
    assert(sampled[states[a+1]]+(a~=b and sampled[states[b+1]] or 0)==16)
    pass[k+1]=pass[k+1]+1
   end
  end
 end

 assert(table.concat(pass,",")=="16,32,48,32,8","pair coverage")
 for k=4,8,2 do
  for j=1,48 do
   ores={}
   local old=previous[k]
   assert(place4(k) and previous[k]~=old,"rotation")
   local a,b=previous[k]//16,previous[k]%16
   assert(award4({a,b})==k and award4({a})==0,"pair scoring")
   local path=route(a,b)
   for _,v in ipairs(path) do
    assert(v[1]>=0 and v[1]<240 and v[2]>=11 and v[2]<94,"route")
   end
  end
  local last=previous[k]
  for a=0,15 do
   if ores[a] then ores[a]=nil else plant(a,1,false) end
  end
  assert(place4(k) and previous[k]==last,"fallback")
 end
 start_round()
 ores={}
 plant(0,8,false) plant(15,8,true)
 assert(not discovered,"secret")
 for i=1,26 do frame() end
 local c=blank_counts()
 c["0000"],c["1111"]=8,8
 claim(1,c) claim(2,c)
 assert(discovered,"reveal")
 frame()
 assert(totals[1]==8 and totals[2]==8 and #pending==2 and rocks[15],"shared")
 for i=1,22 do frame() end
 assert(not next(rocks) and not next(swings),"cleanup")
 for _,t in ipairs({1799,1800,2700,3600}) do
  start_round()
  tick=t-1
  for a in pairs(ores) do claims[a]=true end
  settle()
  local delay=t<1800 and 30 or t<3600 and 45 or 60
  assert(pending[1]==tick+delay,"delay")
  for i=1,delay-1 do settle() end
  assert(not next(ores),"early refill")
  settle()
  local n=0
  for a in pairs(ores) do n=n+1 end
  assert(n==(tick>=3600 and 7 or 9) and previous[tier4()],"tier")
 end
 for seed=1,12 do
  srand(seed)
  start_round()
  local seen={}
  for t=1,5399 do
   if t%120==0 then
    local best=0
    for _,m in pairs(ores) do best=max(best,m.kind) end
    for a,m in pairs(ores) do
     if m.kind==best then
      claims[a]=true
      if best<4 then break end
     end
    end
   end
   settle()
   if t%30==0 then
    local count=0
    for a,m in pairs(ores) do seen[m.kind]=true count=count+1 end
    assert(count<=9,"overflow")
   end
  end
  assert(seen[4] and seen[6] and seen[8],"full round")
 end
 frame()
 assert(game_complete,"timer")
 frame() frame(12) frame()
 assert(not game_complete and tick==0 and not next(previous),"restart")
 trace("PASS 4Q")
end
function TIC()
 local ok,err=pcall(verify4)
 if not ok then trace("FAIL "..tostring(err)) end
 exit()
end
