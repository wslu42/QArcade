-- Append only to a disposable native test cart.
local step=TIC
local function check()
 local pad={}
 _G.btn=function(k) return pad[k] or false end
 _G.btnp=_G.btn
 local function frame(...)
  pad={}
  for _,k in ipairs({...}) do pad[k]=true end
  step()
  step()
 end
 frame()
 assert(waiting,"start")
 frame(4)
 frame()
 frame()
 assert(not waiting and not input_handoff,"handoff")
 frame(5,12)
 frame()
 assert(player_states[1].grid[1][1]=="x","P1 X")
 assert(player_states[2].grid[1][1]=="h","P2 H")
 frame(0,9)
 assert(player_states[1].grid[1][1]=="-","run clears")
 assert(player_states[2].grid[1][1]=="-","down clears")
 frame()
 frame(4)
 frame()
 frame(5,2)
 frame()
 assert(player_states[1].grid[1][2]=="c1","CX")
 for n=0,3 do
  local g=blank_grid()
  g[1][1]=n==0 and "x" or "h"
  if n>=2 then g[1][2]="c1" end
  if n==3 then g[1][3]="c2" end
  local expected=simulate(compile_grid(g),"expected_counts",16)
  local other=({1,1,3,7})[n+1]
  for i,s in ipairs(states) do
   local v=i==other+1 and (n==0 and 16 or 8) or i==1 and n>0 and 8 or 0
   assert(abs((expected[s] or 0)-v)<0.00001,"expected "..n.." "..s)
  end
  for j=1,32 do
   local counts=run_grid(g)
   assert(counts["000"]+counts[states[other+1]]==16,"sample")
   if n==0 then assert(counts["001"]==16,"X") end
  end
 end
 local p=""
 for i=0,47 do p=p..string.format("%02x",peek(0x3fc0+i)) end
 assert(p=="0000001d2b537e2553008751ab52365f574fc2c3c7fff1e8ff004dffa300ffec2700e43629adff83769cff77a8ffccaa","palette")
 trace("palette "..p)
 for y=0,135 do
  local row=""
  for x=0,239 do
   local c=pix(x,y)
   if x<56 or x>=184 or y<4 or y>=132 then assert(c==0,"border") end
   row=row..string.format("%x",c)
  end
  trace("row "..row)
 end
 assert(award({})==0,"empty")
 for _,pair in ipairs({{2,1},{4,3},{6,7}}) do
  local k,b=pair[1],pair[2]
  ores={[0]={kind=k},[b]={kind=k}}
  assert(award({0,b})==k,"pair scoring")
 end
 ores={}
 tick=5399
 frame()
 assert(game_complete,"time")
 frame()
 frame(4)
 frame()
 assert(not game_complete and tick==0,"replay")
 trace("PASS")
end
function TIC()
 local ok,msg=pcall(check)
 if not ok then trace("FAIL "..tostring(msg)) end
 exit()
end
