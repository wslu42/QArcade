-- requires dialogue tutorial
-- Campaign rows: id, title, left lane, right lane, circuit, prompt, briefing, expected effect.
local init_game,play_game,draw_game=_init,_update,_draw
local fire,place,erase=measure_circuit,try_add_gate,clear_qubit_gates
local menu,free,choice=false,false,1
local welcome,coach,box,lesson,held
local style={x=0,y=90,w=128,h=28,face=75,size=24,bg=0,edge=6,ink=7,voice=11,nextfx=12}

-- Game-owned icon palette. The dialogue module knows no lane order.
style.icon=function(value,x,y)
 if value<8 then
  pal(14,4)
  pal(7,15)
  draw_glyph(value,x,y+1)
  pal()
 end
end

local course=[[1|first run|7||---------|press ⬆️ to run the empty circuit.|each glyph has three bits. @0 has three low bits.
2|flip bit|6||x--------|tap ❎ on q0. press ⬆️ to hit @1.|x flips q0. see the right bit go from low @0 to high @1.
3|clear|3||------x--|⬇️ clears q0. tap ⬅️ twice to q2. tap ❎ then ⬆️.|oops! clear my stray x. use q2 to hit @4.
4|two lanes|6|7|h--------|tap 🅾️ on q0 for h. press ⬆️ to fire.|try h. watch the counts above @0 and @1.
5|bell pair|4|7|hc1-------|tap 🅾️. hold ❎, tap ⬅️, release ❎. press ⬆️.|after h, cnot flips q1 if q0 is high. aim for @0 and @3.
6|absorb|4|7|---------|press ⬆️ alone. watch the pulse return.|what if you hit only one end of the link?|partial
6|sync|4|7|hc1-------|tap 🅾️. hold ❎, tap ⬅️, release ❎. press ⬆️.|the link absorbed it. hit both ends at once!
7|weak|7||h--------|tap 🅾️ then ⬆️. watch the lasers.|try h against @0. too many lasers weaken the attack.|extra
7|exact|7||---------|run the empty circuit with ⬆️.|the composer is clear. aim only at @0.
8|test 1/3|5||---x-----|tap ⬅️ then ❎ then ⬆️.|three targets. take your time. first, hit @2.
8|test 2/3|3|7|------h--|tap ⬅️ twice then 🅾️ then ⬆️.
8|test 3/3|1|7|---hc2----|tap ⬅️ then 🅾️. hold ❎, tap ⬅️, release ❎. press ⬆️.]]
local function validate(g,r)
 local code=""
 for row in all(g) do
  for gate in all(row) do code..=gate end
 end
 if lesson[1]==8 and r=="hit" then return "pass" end
 if code!=lesson[5] then return "fail" end
 return r==(lesson[8] or "hit") and "pass" or "sample"
end

-- A modal consumes fresh presses. Practice uses the original controller.
local function speak(text,passive)
 box=qa_say(style,text,passive)
 held=btn(4)
end

local function prepare()
 reset_controller()
 beam,message_timer,message=0,0,""
 lesson=coach.steps[coach.i]
 if free then
  enemies={}
  spawn()
  enemies[1].y,enemies[1].dy=26,0
  box=nil
  return
 end
 local a,b=lesson[3],lesson[4]
 if b=="" then b=nil end
 lesson.mask=2^(7-a)+(b and 2^(7-b) or 0)
 enemies={{a=a,b=b,mask=lesson.mask,y=26,dy=0}}
 if lesson[1]==3 then grid[1][1]="x" end
end

local function intro(first)
 welcome=first
 prepare()
 if welcome then speak("welcome to qdav. i'm daedalus. let's calibrate qilin.")
 elseif lesson[7] then speak(lesson[7])
 else
  box=nil
  qa_event(coach,"dialogue_complete")
  qa_event(coach,"ready")
  begin_input_handoff()
 end
end

local function leave()
 if coach then qa_event(coach,"exit") end
 free=false
 coach,box,lesson=nil,nil,nil
 start_survival()
 begin_input_handoff()
 menuitem(1,"restart survival",function() restart=true cancel_controller_input() end)
 menuitem(2,"enemy: "..families[family],cycle_family)
end

local function practice()
 prepare()
 coach.state="practice"
 begin_input_handoff()
end

function training_start(sandbox)
 free=sandbox
 start_survival()
 local steps={}
 for line in all(split(course,"\n")) do
  local l=split(line,"|")
  l.check=validate
  add(steps,l)
 end
 coach=qa_begin(steps)
 if free then
  menuitem(1,"new target",practice)
  menuitem(2,"survival",leave)
  practice()
  return
 end
 menuitem(1,"retry step",function() qa_event(coach,"restart") intro() end)
 menuitem(2,"exit training",leave)
 intro(true)
end

local function home()
 menu=true
 held=true
 menuitem(1)
 menuitem(2)
end

function _init()
 init_game()
 menuitem(3,"main menu",home)
 home()
end

function try_add_gate(q,g)
 local ok=place(q,g)
 if coach then qa_event(coach,ok and "gate_added" or "gate_rejected",{q,g}) end
 return ok
end

function clear_qubit_gates(g,q)
 erase(g,q)
 if coach then qa_event(coach,"qubit_cleared",q) end
end

function measure_circuit()
 if not coach then return fire() end
 qa_event(coach,"circuit_run",grid)
 fire_grid(enemies)
 if not free then qa_event(coach,"measurement_ready",result) end
 fresh_timer,blocked_timer=0,0
 message,message_timer=shot_label(),30
 if laser_mask!=0 then beam=7 sfx(2,2) end
end

function _update()
 if menu then
  for st in all(stars) do st.y=(st.y+st.d)%128 end
  if btnp(2) then choice=(choice+1)%3+1 end
  if btnp(3) then choice=choice%3+1 end
  if not held and modal_confirm_pressed() then
   menu=false
   if choice==3 then leave() else training_start(choice==2) end
  end
  held=btn(4)
  return
 end
 if not coach then return play_game() end
 -- Preserve the effect clock but keep the automatic spawn timer at zero.
 elapsed=0
 local state=coach.state
 if state=="practice" then
  local q=cursor_q
  play_game()
  if q!=cursor_q then qa_event(coach,"cursor_changed",cursor_q) end
  return
 end
 tick_world()
 if state=="resolve" then
  local e=enemies[1]
  if message_timer==0 and (not e or not (e.pulse or e.dead)) then
   if free then
    if not e then practice()
    else coach.state="practice" begin_input_handoff() end
    return
   end
   -- Preview the Academy sampling cue only in the guided H exercise.
   if lesson[1]==4 then
    coach.peek=(coach.peek or 46)-1
    if coach.peek>0 then return end
    coach.peek=nil
   end
   qa_event(coach,"effect_complete")
   local msg="match the glyphs."
   if coach.result=="pass" then
    if coach.i==#coach.steps then
     msg="four shots out of 16 fire a laser. happy shooting!"
    else
     qa_event(coach,"dialogue_complete")
     intro()
     return
    end
   elseif coach.result=="sample" then
    msg="correct circuit. sample again with ⬆️."
   elseif coach.tries>=3 then msg=lesson[6]
   elseif coach.tries==2 then msg="read bits from right to left: q0, q1, q2."
   elseif result=="partial" then msg="the link absorbed it. hit both ends at once."
   elseif result=="extra" then msg="too many lasers. match the cluster exactly."
   elseif result=="no beam" then msg="no lane got four shots. try fewer gates."
   elseif result=="miss" then msg="no overlap. check the glyphs."
   elseif result=="hit" then msg="hit! now use the requested gates." end
   speak(msg)
  end
  return
 end
 local advance=modal_confirm_pressed() and not held
 held=btn(4)
 if qa_read(box,advance) then
  if welcome then intro() return end
  qa_event(coach,"dialogue_complete")
  if coach.state=="complete" then leave()
  elseif coach.state=="intro" then intro()
  else
   local retry=coach.state=="retry" and coach.result=="sample"
   prepare()
   if retry then grid=coach.saved end
   if lesson[1]==8 and coach.tries<2 and not retry then box=nil
   else speak(retry and "same circuit. press ⬆️ to sample again." or lesson[6],true) end
   qa_event(coach,"ready")
   begin_input_handoff()
  end
 end
end

function _draw()
 if menu then
  cls()
  for st in all(stars) do pset(st.x*1.6,st.y,st.c) end
  -- Original Qilin menu palette and tile positions (sprite,x,y).
  pal({1,2,5,4,1,1,13,2,2,4,3,3})
  rectfill(16,32,111,92,4)
  spr(112,44,24,5,1)
  spr(80,48,112,8,1)
  for tile in all(split("1,48,8|4,56,8|4,64,8|4,72,8|5,80,8|2,104,14|1,72,96|4,80,96|4,88,96|5,96,96|10,72,104|10,80,104|19,32,96|16,16,104|19,24,104|17,32,104|6,32,112|26,16,25|26,24,25|26,32,25|26,88,25|26,96,25|26,104,25","|")) do
   local t=split(tile)
   spr(t[1],t[2],t[3])
  end
  pal()
  for i,v in ipairs({"training","practice","survival"}) do
   print(v,i==choice and 36 or 32,32+10*i,i==choice and 15 or 2)
  end
  spr(22,24,32+10*choice)
  print("press 🅾️ to begin",30,76,2)
  print("best "..best,44,85,2)
  return
 end
 if not coach then return draw_game() end
 cls()
 draw_survival()
 pal(8,2)
 spr(112,86,1,5,1)
 pal()
 if free then print("practice",88,13,15)
 else
  local done=coach.result=="pass" and coach.state=="feedback"
  print("lesson 0"..(welcome and 0 or done and 9 or lesson[1]),88,13,15)
  print(welcome and "welcome" or done and "ready" or lesson[2],88,22,7)
  print("step "..coach.i.."/12",88,31,6)
 end
 draw_feedback()
 draw_circuit()
 if coach.state=="practice" and box then
  for j=1,9 do
   if sub(lesson[5],j,j)!="-" then
    local q=flr((j-1)/3)
    local d=grid[q+1][1]=="h" and sub(lesson[5],j+1,j+1)=="c" and 2 or 1
    if grid[q+1][d]=="-" then qa_focus(107-q*8,73-d*8,9,9,phase,15) end
    break
   end
  end
  for i=0,7 do
   if phase%24<18 and band(lesson.mask,2^(7-i))>0 then rect(lane(i)-1,118,lane(i)+7,125,15) end
  end
 end
 if coach.peek then
  for i,s in ipairs(states) do
   local n=counts[s]
   if n>0 then print(n,lane(8-i)+(n<10 and 2 or 0),111,6) end
  end
 elseif box then qa_box(box) else draw_key_hint() end
end
