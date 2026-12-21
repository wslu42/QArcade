local boot,step,draw=_init,_update,_draw
_update=nil
_draw=nil
function _init()
 local b,p=0,0
 btn=function(i) return band(b,2^i)>0 end
 btnp=function(i) return btn(i) and band(p,2^i)==0 end
 local function frame(v,n)
  for i=1,n or 1 do
   p,b=b,v
   step()
  end
  draw()
 end
 local function tap(v) frame(v) frame(0) end
 local function log(s) printh(s,"results.txt") end
 local function check(ok,s) log((ok and "ok " or "FAIL ")..s) end
 local function snap(name)
  local buf=""
  for y=0,127 do
   for x=0,127 do
    local c=1+pget(x,y)
    buf..=sub("0123456789abcdef",c,c)
   end
   buf..="\n"
  end
  printh(buf,name..".txt",true)
 end
 local function advance()
  for i=1,12 do
   if not coach or coach.state=="practice" then return end
   tap(16)
  end
 end
 printh("start","results.txt",true)
 boot()
 local initial=dget(0)
 local d=qa_say({x=1,y=1,w=32,h=12,bg=0,edge=6,ink=7},"abc❎ de")
 check(#d.p==2 and d.p[1][1]=="abc❎","pixel wrap")
 qa_box(d)
 qa_read(d,true)
 check(not qa_read(d,true),"queue")
 qa_read(d,true)
 check(qa_read(d,true) and not qa_read(d,true),"complete once")
 local text=qa_say(style,"a.b")
 qa_read(text,false)
 qa_read(text,false)
 check(text.wait==5,"period")
 local right=qa_say({x=0,y=90,w=128,h=28,size=24,face=75,right=true,ink=7,bg=0,edge=6},"test")
 qa_read(right,true)
 qa_box(right)
 check(pget(102,92)!=0 and pget(0,90)==6,"right portrait")
 frame(0,100)
 check(coach.state=="intro","intro")
 snap("intro")
 frame(16,40)
 check(coach.state=="practice" and input_handoff,"held confirm")
 frame(0)
 advance()
 check(grid[1][1]=="-","handoff")
 frame(0,250)
 check(#enemies==1 and enemies[1].y==26,"freeze")
 snap("first")
 check(box.passive and not qa_read(box,true),"passive prompt")
 local test=qa_begin({{check=function() return "sample" end}})
 qa_event(test,"dialogue_complete")
 qa_event(test,"ready")
 qa_event(test,"circuit_run",{})
 qa_event(test,"measurement_ready",{})
 check(qa_event(test,"effect_complete")=="sample_retry" and test.tries==0,"sample event")
 check(not qa_event(test,"effect_complete"),"no duplicate event")
 tap(1)
 check(coach.last=="cursor_changed","cursor")
 tap(2)
 frame(32) frame(48) frame(0) frame(0)
 check(grid[1][1]=="-","chord neutral")
 for i=1,4 do tap(32) end
 check(coach.last=="gate_rejected","reject full")
 tap(8)
 check(coach.last=="qubit_cleared" and grid[1][1]=="-","clear")
 tap(4)
 frame(0,31)
 check(coach.state=="feedback" and coach.result=="fail","wrong")
 advance()
 tap(32)
 check(grid[1][1]=="x","x")
 tap(4)
 frame(0,31)
 check(coach.result=="pass","pass")
 advance()
 check(coach.i==2 and not coach.saved,"second")
 check(#box.p==1,"hint fits")
 tap(4)
 check(result=="partial" and enemies[1].pulse>0,"partial")
 frame(0,20)
 check(coach.state=="resolve","wait for pulse")
 frame(0,10)
 check(coach.state=="feedback" and not enemies[1].pulse,"pulse complete")
 advance()
 tap(16)
 snap("bell")
 frame(32) frame(33) frame(0)
 check(grid[1][2]=="c1","cnot")
 tap(4)
 frame(0,31)
 for j=1,8 do
  if coach.result!="sample" then break end
  advance()
  tap(4)
  frame(0,31)
 end
 check(coach.result=="pass" and killed==0 and missed==0 and best==initial and dget(0)==initial,"isolate")
 advance()
 check(not coach,"exit")
 frame(0,5)
 check(enemies[1].y>0,"motion restored")
 training_start()
 advance()
 tap(32)
 local real=run_grid
 -- Test-only fixture exercises the sampling retry branch.
 run_grid=function() return blank_counts() end
 tap(4)
 run_grid=real
 frame(0,31)
 check(coach.result=="sample" and coach.tries==0,"sample distinct")
 advance()
 check(grid[1][1]=="x","grid restored")
 qa_event(coach,"restart")
 intro()
 check(coach.i==1 and grid[1][1]=="-","restart step")
 leave()
 check(not coach and input_handoff and not restart,"abort")
 log("done")
end
