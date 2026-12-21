-- requires dialogue tutorial
-- Qilin M2.2 acceptance cartridge. All overrides are local to this build.
local init_game,play_game,draw_game=_init,_update,_draw
local fire,place,erase=measure_circuit,try_add_gate,clear_qubit_gates
local coach,box,lesson,held
local style={x=0,y=90,w=128,h=28,face=75,size=24,bg=0,edge=6,ink=7,voice=11,nextfx=12}

local function validate(g,r)
 for q=1,3 do
  for d=1,3 do
   local want=q==1 and lesson.gates[d] or "-"
   if g[q][d]!=want then return "fail" end
  end
 end
 return r.shot=="hit" and "pass" or "sample"
end

-- A modal consumes fresh presses. Practice uses the original controller.
local function speak(text,passive)
 box=qa_say(style,text,passive)
 held=btn(4)
end

local function prepare()
 reset_controller()
 lesson=coach.steps[coach.i]
 enemies={{a=lesson.a,b=lesson.b,mask=lesson.mask,y=26,dy=0}}
 beam,message_timer,elapsed=0,0,0
 message=""
end

local function intro()
 prepare()
 speak(lesson.intro)
end

local function leave()
 qa_event(coach,"exit")
 coach,box,lesson=nil,nil,nil
 start_survival()
 begin_input_handoff()
 menuitem(1,"restart survival",function() restart=true cancel_controller_input() end)
 menuitem(2,"enemy: "..families[family],cycle_family)
 menuitem(3,"try training",training_start)
end

function training_start()
 restart=false
 coach=qa_begin({
  {name="flip bit",a=6,mask=2,gates={"x"},check=validate,
   intro="welcome to qdav. i'm daedalus. flip the last bit to hit 001.",
   hint="tap ❎ on q0 to flip it. press ⬆️ to fire."},
  {name="bell pair",a=4,b=7,mask=9,gates={"h","c1"},check=validate,
   intro="link 000 and 011. first use h on q0. then link q0 to q1 with cnot.",
   hint="tap 🅾️ on q0 for h. hold ❎, tap ⬅️, release ❎. press ⬆️ to fire."}
 })
 menuitem(1,"retry step",function() qa_event(coach,"restart") intro() end)
 menuitem(2,"exit training",leave)
 menuitem(3)
 intro()
end

function _init()
 init_game()
 training_start()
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
 qa_event(coach,"measurement_ready",{shot=result,counts=counts})
 fresh_timer,blocked_timer=0,0
 message,message_timer=result=="hit" and "hit +1" or result,30
 if laser_mask!=0 then beam=7 sfx(2,2) end
end

function _update()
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
   qa_event(coach,"effect_complete")
   local msg="match the target bits."
   if coach.result=="pass" then
    msg=coach.i==1 and "direct hit! now try a linked pair." or "both ends hit! training complete. next: survival."
   elseif coach.result=="sample" then
    msg="correct circuit. sample again with ⬆️."
   elseif coach.tries>=3 then msg=lesson.hint
   elseif coach.tries==2 then msg="start at q0 on the right."
   elseif result=="partial" then msg="the link absorbed it. hit both ends at once."
   elseif result=="extra" then msg="extra lanes weaken the shot. match exactly."
   elseif result=="no beam" then msg="no lane reached four counts. try fewer gates."
   elseif result=="hit" then msg="hit! now use the requested gates." end
   speak(msg)
  end
  return
 end
 local advance=modal_confirm_pressed() and not held
 held=btn(4)
 if qa_read(box,advance) then
  qa_event(coach,"dialogue_complete")
  if coach.state=="complete" then leave()
  elseif coach.state=="intro" then intro()
  else
   local retry=coach.state=="retry" and coach.result=="sample"
   prepare()
   if retry then grid=coach.saved end
   speak(retry and "same circuit. press ⬆️ to sample again." or lesson.hint,true)
   qa_event(coach,"ready")
   begin_input_handoff()
  end
 end
end

function _draw()
 if not coach then return draw_game() end
 cls()
 draw_survival()
 pal(8,2)
 spr(112,86,1,5,1)
 pal()
 print("lesson 0"..coach.i,88,13,15)
 print(lesson.name,88,22,7)
 print("step  "..coach.i.."/2",88,31,6)
 draw_feedback()
 draw_circuit()
 if coach.state=="practice" then
  local d=grid[1][1]=="h" and coach.i==2 and 2 or 1
  if coach.tries>=2 and cursor_q!=0 then qa_focus(107,73,9,8,phase,7) end
  if grid[1][d]=="-" then
   qa_focus(107,73-d*8,9,9,phase,15)
  end
  for i=0,7 do
   if band(lesson.mask,2^(7-i))>0 then qa_focus(lane(i),119,8,8,phase,15) end
  end
 end
 qa_box(box)
end
