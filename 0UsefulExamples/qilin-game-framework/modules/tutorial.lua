-- Host delivers events. The director never polls buttons or runs a simulation.
function qa_begin(steps)
 return {steps=steps,i=1,state="intro",tries=0}
end

function qa_event(t,event,value)
 local s=t.state
 local lesson=t.steps[t.i]
 if s=="complete" or s=="exit" then return end
 if event=="exit" then
  t.state="exit"
 elseif event=="restart" then
  t.state,t.tries,t.saved,t.result="intro",0,nil,nil
 elseif event=="dialogue_complete" then
  if s=="intro" then t.state="focus"
  elseif s=="feedback" then
   if t.result=="pass" then
    t.i+=1
    t.tries,t.saved,t.result=0,nil,nil
    t.state=t.steps[t.i] and "intro" or "complete"
   else
    t.state="retry"
   end
  end
 elseif event=="ready" and (s=="focus" or s=="retry") then
  t.state="practice"
  t.last,t.value=nil,nil
 elseif s=="practice" then
  t.last,t.value=event,value
  if event=="circuit_run" then
   t.saved=value
   t.state="resolve"
   t.result=nil
  elseif lesson.observe then
   lesson.observe(t,event,value)
  end
 elseif s=="resolve" then
  if event=="measurement_ready" and not t.result then
   t.result=lesson.check(t.saved,value)
  elseif event=="effect_complete" and t.result then
   if t.result=="fail" then t.tries+=1 end
   t.state="feedback"
   if t.result=="sample" then return "sample_retry" end
   return t.result=="pass" and "objective_complete" or "objective_failed"
  end
 end
end

-- A flashing bracket and pointer for any host-supplied cell, lane or group.
function qa_focus(x,y,w,h,phase,c)
 if phase%24<18 then
  rect(x,y,x+w-1,y+h-1,c)
  local m=x+w\2
  line(m-1,y-3,m+1,y-3,c)
  pset(m,y-2,c)
 end
end
