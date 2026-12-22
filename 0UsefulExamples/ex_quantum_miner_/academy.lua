-- Pilot Academy. Link with dialogue and tutorial.
-- chapter | title | value | first | second | recipe | pages | debrief
local script=[[1|read the rock|1|0|-1|-|i'm pilot. see three tall bars? each tall bar reads 1. here all three say 111.;now find three short bars. they read 000. left to right, the bits are q2 q1 q0.;an empty circuit gives 000. run takes 16 shots. each shot gives one address.|all 16 landed at 000. 4 or more at a site makes it a hit. run empties your grid.
2|flip a bit|1|1|-1|x|compare 000 and 001. only the right bar changed. x flips one bit.;your right column is q0. tap ❎ and let go. see the gate in layer 1, then run.|x on q0 gave 001. each shot hit the same blue gem. one point.
2|change lanes|1|2|-1|y|i added x on q0. ⬇️ clears q0. move left to q1. flip the middle bit.|010. the middle bar is tall. gates stack upward. run clears all three columns.
3|one ruby|2|1|-1|x|four rubies. aim for 001 again. can you take just that one with a single flip?|one ruby is worth 1. in a duel the other three stay in play.
4|split the shots|2|0|1|h|x always gave 001. tap 🅾️ to put h on q0. this is the hadamard gate.;h prepares a superposition. look for 000 and 001. one address per shot.|both counts met 4. one point per ruby. two points total, no bonus.
4|sample again|2|0|1|h|rebuild h on q0. will the same gates give exactly the same counts?|counts can change or repeat. an even 8 and 8 is optional.
4|switch partners|2|0|2|j|choose any two reds one bit apart. try 000 and 010. which bar changes now?|h on q1 split the middle bit. rubies have no fixed partner.
4|blue limit|1|0|1|h|two blue gems. try h on q0. see what happens when both reach four shots.|both lit up, but blue needs a single hit. two blues earn zero. try x0 alone.
5|learn cx|1|3|-1|xa|first use x on q0. cx flips its target only if its control is 1.;hold ❎ on q0. tap ⬅️ once for q1. let go of ❎. now q0 controls q1.|001 became 011. both bits are 1. this cx alone did not entangle them.
5|one end|4|0|3|-|orange bell gems pay 4 together. run empty to hit just the 000 end.|one end alone pays zero. a link means hit both in one run.
5|bell pair|4|0|3|ha|replace x with h on q0. use the same cx from q0 to q1.;q1 flips on the 1 branch. predict the two addresses before you run.|h then cx entangled q0 and q1. both ends earned 4. counts do not prove the state.
6|ghz|6|0|7|hab|rebuild bell with h on q0 and cx to q1. keep q0 as the control.;add cx to q2. hold ❎ and tap ⬅️ twice, releasing ⬅️ each time. release ❎.;now q2 flips on the same branch. look at 111 below. can you hit both ends?|three qubits share a ghz state. 000 and 111 earned 6. now fly solo.
6|trial 1 of 3|1|5|-1|*|no hints. mine the blue gem below. read all three bars.|101. the outer two bits changed.
6|trial 2 of 3|2|1|3|*|take 001 and 011 in one run among four rubies.|only the middle bit varies. two rubies, two points.
6|trial 3 of 3|4|0|6|*|a new bell link. the top end is 000.;the lower end is 110. link both in one run for 4.|academy complete! read the bars, plan your gates, then run. ready to duel?]]
local reason,box,talk
local course,choice,task,stats,points,page,pages,delay,prior,split_now
local recipes={x={0,"x"},y={1,"x"},h={0,"h"},j={1,"h"},a={0,"c1"},b={0,"c2"}}

local function home()
 student=nil
 course=nil
 choice=false
 lesson_box=false
 menuitem(2)
 start_round()
 waiting=true
 ready=false
end

function academy_menu()
 menuitem(1,"main menu",home)
end

local function setup()
 task=course.steps[course.i]
 stats=nil
 delay=0
 page=1
 pages=split(task[7],";",false)
 talk()
 reset_player_ui()
 reset_player_states()
 if course.i==3 then player_states[student+1].grid[1][1]="x" end
 ores={}
 local k=task[3]
 for i=4,5 do
  local a=task[i]
  if a>=0 then
   ores[a]={kind=k,id=k==1 and i-4 or k==2 and (i==4 and 2 or 5) or k==4 and 3 or 4,
    flip=k>=4 and i==5,until_tick=9999}
  end
 end
 if k==2 then
  for a=0,3 do
   if not ores[a] then ores[a]={kind=2,id=a%2==0 and 2 or 5,until_tick=9999} end
  end
 end
 lesson_box=true
 ready=false
end

local function restart()
 qa_event(course,"restart")
 setup()
end

-- Match each prescribed gate and layer. Trials accept equivalent solutions.
local function next_gate(g)
 local code=task[6]
 for q=0,2 do
  for d,k in ipairs(g[q+1]) do
   local a=recipes[sub(code,d,d)]
   if k!="-" and (not a or q!=a[1] or k!=a[2]) then
    return q,"clear",d
   end
  end
 end
 for d=1,#code do
  local a=recipes[sub(code,d,d)]
  if a then
   local q,k=a[1],a[2]
   if g[q+1][d]!=k then
    return q,k,d
   end
  end
 end

end

local function grade(g,c)
 local hits={}
 local i=course.i
 for j,s in ipairs(states) do
  if c[s]>=4 then add(hits,j-1) end
 end
 points=award(hits)
 reason=#hits==0 and "no address reached 4." or #hits>2 and "too many hits." or task[3]>=4 and #hits==1 and "only one end hit." or nil
 if task[6]!="*" and next_gate(g) then return "fail" end
 if i==10 then return "pass" end
 local ok=#hits==(task[5]<0 and 1 or 2) and hits[1]==task[4] and hits[2]==(task[5]>=0 and task[5] or nil)
 if ok then return "pass" end
 if task[6]=="*" then
  local e=simulate(compile_grid(g),"expected_counts",16)
  for j,s in ipairs(states) do
   local target=j-1==task[4] or j-1==task[5]
   if abs((e[s] or 0)-(target and (task[5]<0 and 16 or 8) or 0))>0.1 then return "fail" end
  end
 end
 return "sample"
end

function lesson_run(sent,c)
 qa_event(course,"circuit_run",sent)
 stats=c
 qa_event(course,"measurement_ready",stats)
 delay=45
 lesson_box=true
 ready=false
 sfx(course.result=="pass" and 2 or 0)
end

function academy_input()
 if student and delay>0 then
  delay-=1
  if delay==0 then qa_event(course,"effect_complete") talk() end
  return true
 end
 if not ready then return false end
 if any_mode_chord_down() then ready=false return true end
 if game_complete then return false end
 if waiting then
  for p=0,1 do
   if btnp(2,p) or btnp(3,p) then choice=not choice return true end
   if choice and btnp(4,p) then
    waiting=false
    student=p
    local steps={}
    for line in all(split(script,"\n",false)) do
     local l=split(line,"|",false)
     for j=3,5 do l[j]=tonum(l[j]) end
     l.check=grade
     add(steps,l)
    end
    course=qa_begin(steps)
    menuitem(2,"retry step",restart)
    setup()
    return true
   end
  end
  return false
 end
 local confirm=btnp(4,student)
 if confirm then ready=false end
 -- Two reveal ticks, at most one confirmation per frame.
 if not qa_read(box,confirm) then
  if not confirm then qa_read(box,false) end
  return true
 end
 if not stats and page<#pages then page+=1 talk() return true end
 if stats and course.i==5 and course.result=="pass" then prior=stats["000"].." + "..stats["001"] end
 qa_event(course,"dialogue_complete")
 local state=course.state
 if state=="complete" then home()
 elseif state=="intro" then setup()
 else
  if state=="retry" then setup() end
  qa_event(course,"ready")
  lesson_box=false
  begin_input_handoff()
 end
 return true
end

local function panel(x,y,u,v)
 rectfill(x,y,u,v,0)
 rect(x,y,u,v,5)
end
local function guide(pulse)
 local st=player_states[student+1]
 if task[6]=="*" then
  print("solo",103,2,10)
  return
 end
 local q,k,d=next_gate(st.grid)
 local msg="⬆️ run"
 local ctrl=student==0 and layout.controller or layout.controller_left
 local cells=ctrl.grid
 if q then
  local x=ctrl.x+cells.x+(num_qubits-1-q)*cells.col_pitch
  local y=ctrl.y+cells.y+(circuit_depth-d)*cells.row_pitch
  rect(x-1,y-1,x+cells.cell_w+1,y+cells.cell_h+1,pulse%24<16 and 11 or 7)
  if st.cursor_q!=q then
   msg=(st.cursor_q<q and "⬅️" or "➡️").." to q"..q
  elseif k=="clear" then msg="⬇️ clear q"..q
  elseif k=="h" then msg="tap 🅾️ for h"
  elseif k=="x" then msg="tap ❎ for x"
  elseif st.cx_control<0 then msg="hold ❎"
  elseif st.cx_target==tonum(sub(k,2)) then msg="release ❎"
  else msg="hold ❎ + ⬅️" end
 end
 panel(1,54,62,91)
 print("q"..st.cursor_q.." selected",5,59,6)
 print(msg,5,69,11)
 print(k=="clear" and "reset lane" or "⬇️ clear",5,81,7)
end

local function debrief()
 if course.result=="sample" then return "right circuit! one count fell below 4. run cleared it. rebuild and retry." end
 if course.result=="fail" then
  if reason then return reason.." check the bars and try a new circuit." end
  if task[3]>=4 and points==0 then return "need both ends in one run. check the control and target. rebuild from zero." end
  if course.i==1 then return "leave all slots empty. press up without a gate." end
  if task[3]==1 then return "blue needs just one hit. check the tall bars and rebuild." end
  return "check the changed bit. x flips it. h splits the shots. build again."
 end
 if course.i==6 then return "before "..prior.." now    "..split_now.." counts may differ or stay the same." end
 return task[8]
end

talk=function()
 local i=course.i
 local top=task[4]>=4 or (task[5]>=4 and page==#pages) or (i==1 and page==1)
 if stats then
  local a,b=task[4],task[5]
  split_now=stats[states[a+1]]..(b<0 and "" or " + "..stats[states[b+1]])
 end
 box=qa_say({x=0,y=top and 13 or 55,w=128,h=36,face=132,size=32,bg=0,edge=5,
  ink=stats and course.result!="pass" and 9 or 7},stats and debrief() or pages[page])
end

function academy_draw()
 if waiting then
  panel(14,19,113,78)
  print("quantum miner",38,25,10)
  print("3 min duel",44,37,choice and 6 or 11)
  print("academy",44,48,choice and 11 or 6)
  print("▶",33,choice and 48 or 37,11)
  print("⬆️⬇️ pick  🅾️ start",26,64,7)
  return true
 end
 if not student then return false end
 rectfill(0,0,127,10,0)
 local i=course.i
 local pulse=flr(time()*30)
 local trial=task[6]=="*"
 print("p"..(student+1).." "..task[1].."/6 "..task[2],2,2,student==0 and 12 or 14)
 if not trial and (not stats or delay>0) then
  for j=4,5 do
   local a=task[j]
   if i==1 and page==1 then a=7 end
   if a>=0 then qa_focus(mx(a)-8,my(a)+5,17,11,0,pulse%24<16 and 10 or 7) end
  end
 end
 if not lesson_box then
  guide(pulse)
 elseif delay>0 then
  print("counts",102,2,6)
  for a=0,7 do
   local n=stats[states[a+1]]
   if n>0 then
    local x,v=mx(a),my(a)
    rectfill(x-5,v-6,x+5,v+1,0)
    print(n,x-(n>9 and 4 or 2),v-5,n>=4 and 11 or 8)
   end
  end
 else
  local tag=page<#pages and "next" or "try"
  if stats then
   local pass=course.result=="pass"
   tag=pass and (i==15 and "end" or "next") or "retry"
   local a,b=task[4],task[5]
   rectfill(0,0,127,10,0)
   print(states[a+1].."="..stats[states[a+1]]..(b<0 and "" or " "..states[b+1].."="..stats[states[b+1]]),2,2,7)
   print(pass and "+"..points or "0",66,2,box.s.ink)
  end
  qa_box(box)
  if box.ready then
   print("🅾️",118,box.s.y+27,11)
   print("🅾️ "..(#box.p>1 and "next" or tag),94,2,11)
  else print("🅾️ show",94,2,6) end
 end
 return true
end
