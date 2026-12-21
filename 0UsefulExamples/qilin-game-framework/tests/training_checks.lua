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
 local function advance()
  for i=1,12 do
   if not coach or coach.state=="practice" then return end
   tap(16)
  end
 end
 printh("start","results.txt",true)
 boot()
 frame(0)

 check(menu,"title")
 local initial=dget(0)
-- palette
 local function logo(x,y,k)
  for u=0,39 do
   for v=0,7 do
    local c=sget(u,56+v)
    if c!=0 and pget(x+k*u,y+k*v)!=(c==8 and 2 or c) then return false end
   end
  end
  return true
 end
 check(logo(44,24,1),"menu palette")
 tap(16)
 frame(0)
 check(logo(86,1,1),"training palette")
-- controls
 tap(16)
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

 frame(16,40)
 check(coach.state=="intro" and not welcome,"held confirm")
 frame(0)
 advance()
 check(grid[1][1]=="-","handoff")
 frame(0,250)
 check(#enemies==1 and enemies[1].y==26,"freeze")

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
 tap(32)
 tap(4)
 frame(0,31)
 check(coach.state=="feedback" and coach.result=="fail","wrong")
 advance()
-- campaign
 tap(16)
 advance()
 for i=1,12 do
  check(coach.i==i and coach.state=="practice","step "..i)
  check(#qa_say(style,lesson[6],true).p==1,"prompt "..i)
  if i>=10 then check(not box,"no prompts") end
  if i==2 then tap(32)
  elseif i==3 then tap(8) tap(1) tap(1) tap(32)
  elseif i==4 or i==8 then tap(16)
  elseif i==5 or i==7 or i==12 then
   if i==12 then tap(1) end
   tap(16)

   frame(32) frame(33) frame(0)
   check(grid[cursor_q+1][2]=="c"..(cursor_q+1),"cnot")
  elseif i==10 then tap(1) tap(32)
  elseif i==11 then tap(1) tap(1) tap(16) end
  if i==2 then
   local real=run_grid
   run_grid=function() return blank_counts() end
   tap(4)
   run_grid=real
   frame(0,31)
   check(coach.result=="sample" and coach.tries==0,"sample distinct")
   advance()
   check(grid[1][1]=="x","grid restored")
  end
  for j=1,8 do
   tap(4)
   if i==6 then check(result=="partial" and enemies[1].pulse>0,"partial") end
   frame(0,20)
   check(coach.state=="resolve","wait for effect")
   frame(0,11)
   if coach.result!="sample" then break end
   advance()
  end
  if i==8 then check(result=="extra","extra") end
  check(coach.i==i+1 or i==12 and coach.result=="pass","passed "..i)
  advance()
 end
 check(killed==0 and missed==0 and best==initial and dget(0)==initial,"isolate")
 check(not coach,"exit")
 frame(0,5)
 check(enemies[1].y>0,"motion restored")
-- modes
 training_start()
 advance()
 tap(32)
 qa_event(coach,"restart")
 intro()
 check(coach.i==1 and grid[1][1]=="-","restart step")
 leave()
 check(not coach and input_handoff and not restart,"abort")
 home()
 frame(0)
 tap(4)
 check(choice==3,"wrap up")
 tap(4)
 check(choice==2,"practice selected")
 tap(16)
 check(not input_handoff and grid[1][1]=="-","practice handoff")
 frame(0,200)
 check(free and not box and enemies[1].y==26,"practice")

 tap(4)
 frame(0,35)
 check(coach.state=="practice" and killed==0 and dget(0)==initial,"free run")
 home()
 frame(0)
 tap(8)
 tap(16)
 frame(0,5)
 check(not coach and not menu and enemies[1].y>0,"survival")
 check(logo(86,1,1),"survival palette")
-- finish
 log("done")
end
