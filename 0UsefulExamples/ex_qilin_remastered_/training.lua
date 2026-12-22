-- requires dialogue tutorial
-- Campaign rows: id, title, left lane, right lane, circuit, prompt, briefing, expected effect.
local init_game,play_game,draw_game=_init,_update,_draw
local fire,place,erase=measure_circuit,try_add_gate,clear_qubit_gates
local menu,free,choice=false,false,1
local welcome,coach,box,lesson,held
local style={x=0,y=90,w=128,h=28,faces={128,132},offset=44,lit=15,dim=5,shade="1,2,5,2,5,1,5,2,5,10,5,12,5,5,13",bg=0,edge=6,ink=7,voice=11,nextfx=12}

local course=[[2|first run|7||---------|press ⬆️ to run. watch the boxed glyph.|build a circuit in the composer. run it empty to fire one laser at the core above the three short bars.
3|x gate|6||x--------|tap ❎ on q0. press ⬆️. watch the right bar.|your quantum register has three qubits. an x gate flips q0. look at the boxed glyph. only its right bar is tall.
4|navigate|3||------x--|⬇️ clears q0. tap ⬅️ twice to q2. tap ❎ then ⬆️.|one column per qubit. layers grow upward. each slot holds a gate. clear my x and aim for the glyph with a tall left bar.
5|measure|7||---------|press ⬆️. watch the count above the box.|one shot runs and measures once. the classical register holds the outcome. its bits form a glyph. count how often all three bits are low.
6|hadamard|6|7|h--------|tap 🅾️ for h on q0. press ⬆️. watch both boxes.|try a hadamard gate on q0. compare the two boxed glyphs. how often will each appear in 16 shots?
7|sampling|6|7|h--------|press ⬆️ to repeat h on q0.|same circuit, 16 more shots. will the counts change? each lane needs four to fire.
8|superpose|6||x--------|tap ❎ on q0. press ⬆️.|h prepared a superposition. each shot gives one outcome. in the computational basis high reads 1 and low reads 0. the boxed glyph has two short bars and one tall bar. it reads 001. compare x and h. start with x.
8|superpose|6|7|h--------|tap 🅾️ on q0. press ⬆️.|x always gave 001. now try h. either 000 or 001 can occur on each shot. counts alone cannot prove coherence.
9|cnot|4||xc1-------|tap ❎. hold ❎, tap ⬅️, release ❎. press ⬆️.|controlled not flips the target if its control is high. flip q0 then use it to control q1. aim for 011. no entanglement yet.
10|bell state|4|7|hc1-------|tap 🅾️. hold ❎, tap ⬅️, release ❎. press ⬆️.|use h instead of x before the same cnot. this prepares a bell state. q0 and q1 are entangled. hit 000 and 011 together.
11|ghz state|0|7|hc1---c2---|tap ⬅️ to q1. hold ❎, tap ⬅️, release ❎. press ⬆️.|keep the bell circuit. add cnot from q1 to q2 in layer three for a greenberger-horne-zeilinger state. all three share this ghz state. aim for 000 (three short bars) and 111 (three tall bars).
12|partial|4|7|---------|press ⬆️ alone. watch the pulse return.|a link joins cores into a cluster. it means hit both at once. it does not prove entanglement. try hitting one end.|partial
12|sync|4|7|*|hit 000 and 011 in one run.|the link absorbed the laser. now hit both cores in the same run. remember the bell circuit.
13|weak|7||h--------|tap 🅾️ then ⬆️. watch the lasers.|try h on q0 against just one core at 000.|extra
13|exact|7||---------|press ⬆️ alone to hit 000.|an extra laser spreads the power too thin. use the empty circuit for an exact match.
14|trial 1/3|5||*||three clusters. no hints. take your time.
14|trial 2/3|3|7|*
14|trial 3/3|1|7|*]]
local id,previous
local function validate(g,r)
 if lesson[5]=="*" then return r=="hit" and "pass" or "fail" end
 local code=""
 for row in all(g) do
  for gate in all(row) do code..=gate end
 end
 if code!=lesson[5] then return "fail" end
 if id>=5 and id<=8 or r==(lesson[8] or "hit") then return "pass" end
 return "sample"
end

-- The guided Bell prefix reserves earlier layers for the GHZ extension.
local depth=find_gate_depth
function find_gate_depth(g,q,k)
 if coach and not free and id==11 and q==1 and k=="c2" and g[1][2]=="c1" then
  return (qubit_busy(g,1,3) or qubit_busy(g,2,3)) and 0 or 3
 end
 return depth(g,q,k)
end

-- A modal consumes fresh presses. Practice uses the original controller.
local function speak(text,passive)
 box=qa_say(style,text,passive)
 held=btn(4)
end

local function prepare()
 coach.peek=nil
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
 id=lesson[1]
 local a,b=lesson[3],lesson[4]
 if b=="" then b=nil end
 lesson.mask=2^(7-a)+(b and 2^(7-b) or 0)
 enemies={{a=a,b=b,mask=lesson.mask,y=10,dy=0}}
 if id==4 then grid[1][1]="x" end
 if id==7 or id==11 then grid[1][1]="h" end
 if id==11 then grid[1][2]="c1" end
end

local function ready()
 qa_event(coach,"ready")
 begin_input_handoff()
end

local function intro(first)
 welcome=first
 prepare()
 if welcome then
  enemies={}
  speak("welcome, pilot. i'm daedalus, your mentor in the quantum davinci program, qdav. meet your quantum defense system: quantum interference laser integrated network, or qilin.")
 elseif lesson[7] then speak(lesson[7])
 else
  box=nil
  qa_event(coach,"dialogue_complete")
  ready()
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
 box=nil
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
   local sampling=id>=5 and id<=7
   if sampling then
    coach.peek=(coach.peek or 46)-1
    if coach.peek>0 then return end
    coach.peek=nil
   end
   qa_event(coach,"effect_complete")
   local msg="check the gates and try again."
   if coach.result=="pass" then
    if coach.i==#coach.steps then
     id=15
     msg="calibration complete, pilot. press 🅾️ to start your mission."
    elseif sampling then
     local pair="left "..counts[states[2]]..", right "..counts[states[1]]
     msg=id==5 and "all low: "..counts[states[1]]..". the fire threshold is four shots per lane." or
      id==6 and "counts: "..pair.." out of 16." or
      "before: "..previous..". now: "..pair..". counts may change or stay the same."
     previous=pair
    else
     qa_event(coach,"dialogue_complete")
     intro()
     return
    end
   elseif coach.result=="sample" then msg="correct circuit. counts vary. try the same circuit again."
   elseif result=="partial" then msg="the link absorbed it. hit both ends at once."
   elseif result=="extra" then msg="too many lasers. match the cluster exactly."
   elseif result=="no beam" then msg="no lane got four shots. try fewer gates."
   elseif result=="miss" then msg="no overlap. check the glyphs." end
   speak(msg)
  end
  return
 end
 local advance=modal_confirm_pressed() and not held
 held=btn(4)
 if qa_read(box,advance) then
  if welcome then
   if welcome==true then
    welcome=1
    speak("look at the fireline. each glyph has three bits. tall means high. short means low. the box marks three tall bars.")
   elseif welcome==1 then
    welcome=2
    speak("now look at the box on the right. three short bars mean all three bits are low. press 🅾️ when ready.")
   else intro() end
   return
  end
  qa_event(coach,"dialogue_complete")
  if coach.state=="complete" then leave()
  elseif coach.state=="intro" then intro()
  else
   local retry=coach.state=="retry" and coach.result=="sample"
   prepare()
   if retry then grid=coach.saved end
   if id==14 then box=nil
   else speak(retry and "same circuit. press ⬆️ to sample again." or lesson[6],true) end
   ready()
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
  local n=welcome and (welcome==true and 0 or 1) or id
  print("lesson "..(n<10 and "0" or "")..n,88,13,15)
  print(n==0 and "welcome" or n==1 and "glyph" or n==15 and "ready" or lesson[2],88,22,7)
  if n>1 and n<15 then print("step "..coach.i.."/"..#coach.steps,88,31,6) end
  -- During speech and editing, outline exactly the referenced lanes.
  if box and n>0 and n<14 then
   local mask=welcome==1 and 128 or welcome==2 and 1 or lesson.mask
   local color=({10,6,7,6})[1+phase\15]
   for i=0,7 do
    if band(mask,2^(7-i))>0 then rect(lane(i)-1,118,lane(i)+7,125,color) end
   end
  end
 end
 draw_feedback()
 draw_circuit()
 if coach.state=="practice" and box then
  local k=lesson[5]
  if k!="*" and k!="---------" then
   local q=id==4 and 2 or id==11 and 1 or 0
   local row=grid[q+1]
   local h=id==11 and 3 or row[1]=="-" and 1 or sub(k,2,2)=="c" and 2
   if h and row[h]=="-" then qa_focus(107-q*8,73-h*8,9,9,phase,15) end
  end
 end
 if coach.peek then
  for i,s in ipairs(states) do
   local n=counts[s]
   if n>0 then print(n,lane(8-i)+(n<10 and 2 or 0),111,6) end
  end
 elseif box then qa_box(box) else draw_key_hint() end
end
