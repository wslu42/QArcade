-- Quantum Miner: untimed circuit lab. Link with --tutorial.
local course,choice,task,stats,points
local lessons={
 {"read the rock","three bars = q2 q1 q0\ntall: 1. short: 0.\nempty grid gives 000.","000","empty grid",1,0},
 {"sapphire","x flips one bit.\nq0 is on the right.\nblue: mine one only.","001","tap ❎ on q0",1,1},
 {"single ruby","left selects q1.\nflip it to mine 010.\none ruby = 1 point.","010","left to q1\ntap ❎",2,2},
 {"ruby split","h splits one bit.\nany two reds one bit\napart can score 1+1.","000 + 010","left to q1\ntap 🅾️",2,0,2},
 {"bell link","tap 🅾️ on q0. hold ❎,\ntap left to q1, then\nrelease x for cx.","000 + 011","🅾️ on q0\ncx 0>1",4,0,3},
 {"ghz link","build bell again.\nfrom q0 hold ❎, tap\nleft twice. release.","000 + 111","🅾️ on q0\ncx 0>1\ncx 0>2",6,0,7}
}

local tips={
 "short = 0. tall = 1.",
 "x0 changes 000 to 001.",
 "one ruby is worth 1 point.",
 "h1 splits 000 and 010.",
 "cx copies q0 into q1 here.",
 "q0 now controls q1 and q2."
}

local function home()
 student=nil
 course=nil
 choice=false
 lesson_box=false
 start_round()
 waiting=true
 ready=false
end

function academy_menu()
 menuitem(1,"main menu",home)
end

local function show_step()
 task=lessons[course.i]
 stats=nil
 reset_player_ui()
 reset_player_states()
 ores={}
 local k=task[5]
 for i=6,#task do
  ores[task[i]]={kind=k,id=k==1 and 0 or k==2 and (i==6 and 2 or 5) or k==4 and 3 or 4,
   flip=k>=4 and i==7,until_tick=9999}
 end
 if k==2 then
  for a=0,3 do
   if not ores[a] then ores[a]={kind=2,id=a%2==0 and 2 or 5,until_tick=9999} end
  end
 end
 lesson_box=true
 ready=false
end

local function grade(g,c)
 local expected=simulate(compile_grid(g),"expected_counts",16)
 local n=task[7] and 8 or 16
 local valid=true
 local hits={}
 for i,key in ipairs(states) do
  local target=i-1==task[6] or i-1==task[7]
  if abs((expected[key] or 0)-(target and n or 0))>0.1 then valid=false end
  if c[key]>=4 then add(hits,i-1) end
 end
 points=award(hits)
 if not valid then return "fail" end
 return points==(task[7] and task[5] or 1) and "pass" or "sample"
end

function lesson_run()
 qa_event(course,"circuit_run",grid)
 stats=run_grid(grid)
 qa_event(course,"measurement_ready",stats)
 qa_event(course,"effect_complete")
 lesson_box=true
 ready=false
 sfx(course.result=="pass" and 2 or 0)
end

function academy_input()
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
    for l in all(lessons) do add(steps,{check=grade}) end
    course=qa_begin(steps)
    show_step()
    return true
   end
  end
  return false
 end
 if btn(5,student) then ready=false return true end
 if not btnp(4,student) then return true end
 qa_event(course,"dialogue_complete")
 local state=course.state
 if state=="complete" then home()
 elseif state=="intro" then show_step()
 else
  if course.result=="fail" then reset_player_ui() reset_player_states() end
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
 print("p"..(student+1).." lab "..course.i.."/6",2,2,student==0 and 12 or 14)
 print(task[3],88,2,7)
 if lesson_box then
  panel(0,11,127,92)
  spr(132,4,16,4,4)
  print("pilot",10,51,12)
  print(task[1],39,17,10)
  if not stats then
   print(task[2],39,28,7)
   print("16 shots. need 4+ per target.",6,64,6)
   print("🅾️ try   ⬆️ run   ⬇️ clear",8,78,11)
  else
   local ok=course.result=="pass"
   local msg=ok and "mined! +"..points or course.result=="sample" and "good grid. run again" or "check your gates"
   print(msg,39,28,ok and 11 or 9)
   for i=6,#task do
    local key=states[task[i]+1]
    print(key.."  "..stats[key].."/16",39,39+(i-6)*8,7)
   end
   print(ok and (course.i==6 and "🅾️ finish" or "🅾️ next lesson") or "🅾️ retry",7,76,11)
   if ok then print(tips[course.i],7,63,6)
   else print(task[4],64,62,6) end
  end
 else
  panel(0,53,62,92)
  print(task[4],3,58,7)
  print("⬆️ run ⬇️ clr",3,84,6)
  for i=6,#task do
   local a=task[i]
   qa_focus(mx(a)-8,my(a)+5,17,11,flr(time()*30),10)
  end
 end
 return true
end
