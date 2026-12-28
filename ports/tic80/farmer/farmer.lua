-- title: Quantum Farmer - Field Academy
-- author: QDAV
-- script: lua
-- saveid: qdav-farmer-academy
local palette="09132611243b20395616748800000099999983fff17049afba83ffff80baae5937ffaa47ffe88c64ecadfffffff6ffff"
local gr={0,1,3,2}
local names={"SPIRA","AXON","HELIX","PRIME"}
local clr={14,8,11,6}
local cost={1,1,2,2}
local lvl={{4,8,12,16},{4,8,12,16},{4,8,12,19},{4,8,12,32}}
local day,score,roe,L,gates,deck,weather,archive,counts,P,mode,sub,first,kind,sel,cq,cl,ctrl,frame,flip,over,detail
local tick,menu,option=0,true,1
local courses={
 {id="0",name="FIRST LIGHT",days=4,roe=0,h=1,x=2},
 {id="1",name="BELL LINK",days=8,roe=0,h=2,x=1},
 {id="2",name="ROE CYCLE",days=12,roe=8,h=2,x=2},
 {id="3",name="STORM FRONT",days=16,roe=12,h=2,x=2},
 {id="4",name="COHERENCE",days=32,roe=14,h=2,x=2}
}
-- Guided mode advances from the chosen course. Free play returns to the title.
local guided,stage,days,Q,N,layers=true,0,4,3,8,4
local function fresh(i,t)
 return {a=i,t=t,s=0,e=0,n=0,age=0}
end
local function pop(x)
 local n=0
 while x>0 do n=n+(x&1) x=x>>1 end
 return n
end
local function bin(i)
 local s=""
 for j=Q-1,0,-1 do s=s..((i>>j)&1) end
 return s
end
local function xy(i)return gr[(i&3)+1],gr[(i>>2)+1] end
local function pos(i)local x,y=xy(i) return 21+41*x,43+26*y end
local function near(a,b)
 local x,y=xy(a) local u,v=xy(b)
 return math.abs(x-u)+math.abs(y-v)==1
end
local function at(i)
 for _,o in ipairs(L) do if o.a==i or o.b==i then return o end end
end
local function shuffle(t)
 for i=#t,2,-1 do local j=math.random(i) t[i],t[j]=t[j],t[i] end
 return t
end
local function clear() gates={} for d=1,layers do gates[d]={} end ctrl=nil end
local function gate(l,q,k,r)
 local row=gates[l]
 for i=#row,1,-1 do local t=row[i]
  if t.q==q or t.r==q or r and (t.q==r or t.r==r) then table.remove(row,i) end
 end
 if k then row[#row+1]={q=q,k=k,r=r} end
end
local function wire(a,b)
 clear()
 local c,n=nil,2
 for j=0,Q-1 do
  if b and ((a~b)>>j)&1==1 then
   if not c then c=j gate(1,j,"H") else gate(n,c,"C",j) n=n+1 end
  end
  if (a>>j)&1==1 then gate(layers,j,"X") end
 end
end
local function prob()
 local A={}
 for i=0,N-1 do A[i]=i==0 and 1 or 0 end
 for _,row in ipairs(gates) do
  for _,g in ipairs(row) do
   local bit=1<<g.q
   if g.k=="C" then bit=1<<g.r end
   for i=0,N-1 do
    if i&bit==0 then local j=i|bit
     if g.k=="H" then A[i],A[j]=(A[i]+A[j])/math.sqrt(2),(A[i]-A[j])/math.sqrt(2)
     elseif g.k=="X" or (i>>g.q)&1==1 then A[i],A[j]=A[j],A[i] end
    end
   end
  end
 end
 P={}
 for i=0,N-1 do P[i]=A[i]^2 end
end
local addr,run,hb,xb,links,phase,notice,oldAddr
local bell,pending,surface
local nights={2,3,4,4}
local paidP,paidR,ship,focusPod
local function remap()
 addr={} for i=1,N do addr[i]=i-1 end shuffle(addr)
 clear() prob() counts={} bell=nil
end
local function dawn()
 pending={} run,hb,xb,links,frame,sub,detail=1,courses[stage+1].h,courses[stage+1].x,{},0,"field",""
 focusPod=nil ship={} paidP=0 paidR=0 remap()
end
local function climate()
 weather={}
 for i=1,days do weather[i]=0 end
 if stage<3 then return end
 local sizes=shuffle(stage==3 and {2,3} or {2,2,3,3})
 local wind=shuffle(stage==3 and {2,2,3,3,4} or {2,2,2,2,2,3,3,3,4,4})
 local gaps={}
 for i=0,days-#wind do gaps[i+1]=i end
 shuffle(gaps)
 if guided and stage==3 then
  sizes={2,3} wind={3,2,table.unpack(shuffle({2,3,4}))}
  gaps={0,math.random(1,days-5)}
 end
 local cuts={}
 for i=1,#sizes do cuts[i]=gaps[i] end
 table.sort(cuts)
 local used=0
 for i,size in ipairs(sizes) do
  for j=1,size do used=used+1 weather[cuts[i]+used]=wind[used] end
 end
end
-- Guided demonstrations swap addresses only at a fresh run boundary.
local focus
local tour={}
local function pin(o,id)
 for j,v in ipairs(addr) do
  if v==id then addr[j],addr[o.a+1]=addr[o.a+1],id return end
 end
end
function tour.begin()
 if not guided then return end
 local n=2*(day-1)+run
 if stage<4 and n>3 or stage==4 and tour.done==3 then return end
 local a,b,prime,axon,helix,ready
 for _,o in ipairs(L) do
  if not o.out then
   if o.t==1 then b=a a=o
   elseif o.t==2 and (not axon or o.sent==16) then axon=o
   elseif o.t==3 and o.age>=4 then helix=o ready=ready or o.s==4
   elseif o.t==4 and (not prime or o.sent==16) then prime=o end
  end
 end
 if stage==1 and n>1 then
  pin(a,n==2 and 0 or 1) pin(b,n==2 and 5 or 2)
 elseif stage==2 and n==2 and prime then pin(prime,1)
 elseif stage==3 and n==2 and axon then
  for _,o in ipairs(L) do
   if o.t==3 and near(o.a,axon.a) then pin(o,1) break end
  end
 elseif stage==4 and n>1 then
  if tour.done==1 and helix then
   n=2
   -- Show both steps before play when resonance is already possible.
   tour.next=ready and b and #pending==0 and hb>0
   if tour.next then pin(a,0) pin(b,3) end
  elseif tour.done==2 and ready and b and #pending==0 and hb>0 then
   n=3 pin(a,0) pin(b,3)
  else return end
 end
 tour.done=n tour.page=n cq=0 focus("lesson")
end
local stats
local function init()
 stats={spira=0,helix=0,extra=0,roe=0,bonus=0,links=0,resonance=0,loss=0,
        saved=0,peak=0,used=0,runs=0,planted=0}
 tour.done,tour.page,tour.next=0,1,false
 surface=nil
 stage=option-1
 local c=courses[option]
 days=c.days
 Q=stage<2 and 3 or 4
 N=1<<Q layers=Q+1
 day,score,roe,L,sel,kind,cq,cl,menu,over,mode=1,0,c.roe,{},0,1,0,1,false,false,1
 if stage<2 then
  for i=0,7 do L[i+1]=fresh(i,stage==0 and 1 or i<4 and 1 or 3) end
 end
 climate() dawn()
end

-- Only Helix and Prime can convert a post-harvest drop into a third payout.
local function canRebloom(o)
 return o.t==3 or o.t==4
end
local function hasRebloom(o)
 return canRebloom(o) and o.re
end
local function advance(o)
 local old=o.s

 local k=lvl[o.t]
 o.s=o.e<4 and 0 or o.e<8 and 1 or o.e<12 and 2 or (o.e>=k[4] and o.age==nights[o.t]) and 4 or 3
 if o.s==4 and old<4 then
 if old<3 or (o.bud or 0)>tick then o.flash=tick+24 end
 if canRebloom(o) and o.drop and o.n==1 and not o.re then
  o.drop=nil o.re=true o.spark=tick
 end
 elseif o.s==3 and old<3 then o.bud=tick+24 end
end
local function remaining(o) return nights[o.t]-o.age end
local function left(o) return (o.t==1 and 1 or hasRebloom(o) and 3 or 2)-o.n end

local function shield(i)
 local n=0
 for _,o in ipairs(L) do if o.t==2 and not o.out and o.s>=2 and near(o.a,i) then n=math.max(n,o.s) end end
 return n
end
local function budget()
 local h,x=0,0
 for _,row in ipairs(gates) do for _,g in ipairs(row) do
 if g.k=="H" then h=h+1 elseif g.k=="X" then x=x+1 end
 end end
 return h,x
end
local guidePage

local function reward(o)
 if o.out or o.s~=4 or o.t==2 or left(o)<=0 then return 0 end
 if o.t==4 then return o.n==2 and 1 or 4 end
 return o.n==2 and 11 or 19
end
local function forecast()
 local p,r=0,0
 for _,o in ipairs(L) do if o.t==4 then r=r+reward(o) else p=p+reward(o) end end
 return p,r
end
local targets,net,storm
local function measure()
 local h,x=budget()
 if h>hb or x>xb then detail="GATE LIMIT" return end
 stats.runs=stats.runs+1
 hb=hb-h xb=xb-x
 prob() counts={} targets={} net=0
 for i=0,N-1 do counts[i]=0 if P[addr[i+1]]>1e-7 then targets[#targets+1]=i end end
 for j=1,16 do
 local r=math.random()
 for i=0,N-1 do r=r-P[addr[i+1]] if r<0 or i==N-1 then counts[i]=counts[i]+1 break end end
 end
 for _,o in ipairs(L) do
 o.before=o.e o.sent=o.out and 0 or counts[o.a] net=net+o.sent
 stats.used=stats.used+math.min(o.sent,math.max(0,lvl[o.t][4]-o.e))
 end
 frame=1
end
local function inject()
 if stage>0 and frame==13 and #targets==2 then
 local a,b=targets[1],targets[2] local u,v=at(a),at(b)
 if u and v and not u.out and not v.out and u.t==1 and v.t==1 and u.sent*v.sent>0 and pop(addr[a+1]~addr[b+1])>=2 then
 bell={a,b,born=tick,value=6} pending[#pending+1]=bell
 for k=#links,1,-1 do if links[k][1]==a and links[k][2]==b then table.remove(links,k) end end
 links[#links+1]=bell
 end end
 if frame>=19 and frame<=49 then
 for _,o in ipairs(L) do if o.sent>0 then
 o.e=o.before+o.sent*(frame-18)//31 advance(o)
 end end end
 -- Resolve the first successful Link after its counts reach the field.
 if frame==49 and stage==4 and bell and pending[1]==bell then
  for _,o in ipairs(L) do
   if o.t==3 and o.s==4 and not o.out then
    bell.value=12 bell.source=o.a break
   end
  end
 end
end

local function dusk()
 -- Rebuild the shield before its fade-in, after both deliveries and Reclaim.
 surface=nil
 paidP,paidR,ship=0,0,{}
 local active=0
 for _,o in ipairs(L) do
 if not o.out and o.e>0 then active=active+1 end
 local v=reward(o)
 if v>0 then
 local f={o=o,v=v,extra=o.n==2}
 ship[#ship+1]=f
 if left(o)==1 or not focusPod then focusPod=o.a end
 end end
 stats.peak=math.max(stats.peak,active)
 for i,f in ipairs(ship) do f.start=79+(i-1)*40//math.max(1,#ship-1) end
end
local function payout()
 for _,f in ipairs(ship) do local o=f.o
 if frame==f.start then
 o.n=o.n+1 o.last=tick
 if left(o)==0 then o.out=true o.endAt=tick end
 elseif frame==f.start+34 then
 if o.t==4 then
  roe=roe+f.v paidR=paidR+f.v stats.roe=stats.roe+f.v
  if f.extra then stats.bonus=stats.bonus+f.v end
 else
  score=score+f.v paidP=paidP+f.v
  local k=o.t==1 and "spira" or f.extra and "extra" or "helix"
  stats[k]=stats[k]+1
 end
 end
 end
end
local function interference(pair)
 return math.max(0,weather[day]-math.min(shield(pair[1]),shield(pair[2])))
end
local function nightLoss(o,w,s)
 if o.out or o.e<=0 or o.t==2 then return 0 end
 local residual=math.max(0,w-s)
 if o.t==1 then return residual>=3 and 1 or 0 end
 return math.min(o.e,residual)
end
local function midnight()
 for j,p in ipairs(pending) do
 p.loss=interference(p)
 stats.links=stats.links+1
 stats.loss=stats.loss+p.loss
 if p.value==12 then stats.resonance=stats.resonance+1 end
 p.start=180+(j-1)*29 p.paid=0
 end
 storm={}
 for i=0,N-1 do storm[i]=shield(i) end
 for _,o in ipairs(L) do
 o.loss=nightLoss(o,weather[day],storm[o.a])
 stats.saved=stats.saved+nightLoss(o,weather[day],0)-o.loss
 end
end
local function night()
 for _,o in ipairs(L) do if not o.out then
 local old=o.s
 o.e=o.e-o.loss
 if o.t>=3 and o.loss>0 and o.e==0 then o.out=true o.collapse=true
 else
 o.age=math.min(nights[o.t],o.age+1)
 advance(o)
 if canRebloom(o) and old==4 and o.s<4 and o.n==1 and not o.re then o.drop=true end
 end
 end end
end
local function rising()
 if menu or over or day>=days then return 0 end
 return math.max(0,math.min(1,(frame-307)/96))
end
-- Decide before animating the next dawn. Reset pods will be removed,
-- except in Stage 1 where they are automatically replanted.
local function seasonEnds()
 if day==days then return true end
 if roe~=0 then return false end
 for _,o in ipairs(L) do
  if not o.out or stage==1 then return false end
 end
 return true
end
-- Keep the legacy save ID and all five existing records in Guided Tour.
local function bestSlot()
 return (guided and 10 or 15)+option-1
end
local bestTick
local function finish()
 links={} pending={} bell=nil
 for i=#L,1,-1 do
  local o=L[i]
  if o.out then
   if stage==1 then L[i]=fresh(o.a,o.t) else table.remove(L,i) end
  end
 end
 frame=0
 if seasonEnds() then
  over=true stats.start=tick
  local slot=bestSlot()
  bestTick=nil
  if score>pmem(slot) then
   pmem(slot,score)
   bestTick=tick
  end
  if guided and day==days then pmem(2,math.max(pmem(2),math.min(5,option+1))) end
  return
 end
 day=day+1 dawn()
end
local function progress()
 frame=frame+1
 if frame>163 then
 for _,p in ipairs(pending) do
 if frame==p.start+69+3*p.paid and p.paid<p.value-p.loss then
 score=score+1 p.paid=p.paid+1
 end end end
 if frame<73 then inject()
 elseif frame==73 and run==1 then run=2 remap() frame=0 focus("grid") tour.begin()
 elseif frame==73 then dusk()
 elseif frame<163 then payout()
 elseif frame==163 then midnight()
 elseif frame==225 then night()
 elseif frame==403 or (frame==307 and seasonEnds()) then finish() if not over then focus("grid") tour.begin() end end
end

local function txt(s,x,y,c)print(s,x,y,c or 15,true,1,true)end
local function panel(x,y,w,h,c)rect(x,y,w,h,c)end
local function move()
 local dx,dy=0,0
 if btnp(2,18,5) then dx=-1 elseif btnp(3,18,5) then dx=1 end
 if btnp(0,18,5) then dy=-1 elseif btnp(1,18,5) then dy=1 end
 return dx,dy
end
local target,moved,hq,lock,blocked,untilTick
-- Mouse and gamepad share the circuit, selected pod and modal actions.
local ui={x=-1,y=-1,scan=0,order={1,3,4,2},kb=false,tools={"H","X","CX","KB"}}
focus=function(s)
 if s=="quit" then ui.quitFrom=sub end
 ui.cancel()
 if s=="help" then guidePage=stage*3+1 end
 sub=s target=nil moved=false hq=nil lock=true detail="" blocked=nil
end
local function depthFor(q,r)
 local lo,hi=math.min(q,r or q),math.max(q,r or q)
 for d,row in ipairs(gates) do
 local ok=true
 for _,g in ipairs(row) do
 if math.max(g.q,g.r or g.q)>=lo and math.min(g.q,g.r or g.q)<=hi then ok=false break end
 end
 if ok then return d end
 end
end
local function warn(s)
 blocked=s untilTick=tick+55
end
local function append(q,k,r)
 local d=depthFor(q,r)
 local h,x=budget()
 if not d then warn("DEPTH FULL")
 elseif k=="H" and h>=hb or k=="X" and x>=xb then warn("GATE LIMIT")
 else gate(d,q,k,r) prob() blocked=nil end
end
function ui.hot(x,y,w,h)
 return ui.x>=x and ui.x<x+w and ui.y>=y and ui.y<y+h
end
function ui.button(x,y,w,h,s,b,c)
 rect(x,y,w,h,b)
 txt(s,x+(w-#s*4)//2+1,y+(h-5)//2,c)
 if ui.pointer and ui.hot(x,y,w,h) then line(x,y+h-1,x+w-1,y+h-1,15) end
end
function ui.cancel()
 ui.pin=nil ui.tool=nil ui.control=nil ui.seed=nil ui.layer=nil
end
function ui.tab()
 return sub=="place" and 2 or sub=="field" and 3 or 1
end
function ui.pod()
 if not ui.hot(2,30,164,N//4*26) then return end
 return 4*gr[(ui.y-30)//26+1]+gr[(ui.x-2)//41+1]
end
local gridBottom=112 -- last input row, above the qubit labels
function ui.cell()
 if not ui.hot(181+(4-Q)*14,gridBottom+1-layers*10,Q*14,10*layers) then return end
 return 3-(ui.x-181)//14,1+(gridBottom-ui.y)//10
end
function ui.scanStart()
 local h,x=budget()
 if h>hb or x>xb then warn("GATE LIMIT") return end
 ui.cancel() target=nil hq=nil blocked=nil
 ui.scan=1
end
function ui.owner(d,q)
 for j,g in ipairs(gates[d]) do
  if q>=math.min(g.q,g.r or g.q) and q<=math.max(g.q,g.r or g.q) then return j end
 end
end
function ui.place(q,d)
 local t=ui.tool
 if not t then cq=q return end
 local j=ui.owner(d,q)
 if t==4 then
  if not j then warn("EMPTY CELL") return end
  table.remove(gates[d],j)
 else
  if j then warn("OCCUPIED") return end
  local h,x=budget()
  if t==1 and h>=hb or t==2 and x>=xb then warn("GATE LIMIT") return end
  if t==3 then
   local u=ui.control
   if not u then ui.control=q ui.layer=d blocked=nil return end
   if d~=ui.layer then warn("SAME LAYER") return end
   if u==q then warn("OTHER QUBIT") return end
   for r=math.min(u,q),math.max(u,q) do
    if ui.owner(d,r) then warn("WIRE BLOCKED") return end
   end
   gate(d,u,"C",q)
  else gate(d,q,ui.tools[t]) end
 end
 prob() ui.cancel() blocked=nil
end
function ui.plant(i,t)
 if stage<2 or run~=1 or (t==2 and stage<3) or at(i) then return false end
 if roe<cost[t] then warn("NEED ROE") return false end
 stats.planted=stats.planted+1
 L[#L+1]=fresh(i,t) roe=roe-cost[t] blocked=nil
 return true
end
function ui.start()
 init() focus("grid") ui.previous=nil tour.begin()
end
function ui.continueSeason()
 if day<days then ui.start()
 elseif guided and option<5 then option=option+1 ui.start()
 else menu=true end
end
function ui.resultAction(back)
 if back then
  if stats.report then stats.report=false else menu=true end
 elseif stats.report then ui.continueSeason()
 else stats.report=true end
end
function ui.confirmReclaim()
 local o=at(sel)
 if run==1 and o and o.t==2 and not o.out then
  if o.s==4 then roe=roe+1 end
  o.out=true
 end
 focus("field")
end
function tour.nav(back)
 if back then
  if tour.page==1 then menu=true else tour.page=tour.page-1 end
 elseif tour.page<tour.done then tour.page=tour.page+1
 elseif tour.next then
  tour.next=false tour.done=3 tour.page=3
 else focus("grid") end
end
function ui.click(left,right,changed)
 local hot=ui.hot
 if left and not menu and not over and sub=="grid" and hot(221,40,17,13) then
  ui.kb=not ui.kb
  ui.cancel() target=nil hq=nil blocked=nil lock=true
  return
 end
 if menu then
  if left then
   if hot(6,48,155,14) then guided=not guided
   elseif hot(6,64,155,60) then option=1+(ui.y-64)//12
   elseif hot(6,124,155,12) then ui.start() end
  end
  return
 end
 if over then
  if right or left and hot(6,117,stats.report and 76 or 64,14) then ui.resultAction(true)
  elseif left and hot(stats.report and 155 or 74,117,stats.report and 79 or 160,14) then ui.resultAction(false) end
  return
 end
 if sub=="lesson" then
  if right or left and hot(5,117,54,14) then tour.nav(true)
  elseif left and hot(181,117,54,14) then tour.nav(false) end
  return
 end
 if sub=="help" then
  if right then focus("field")
  elseif left and hot(157,115,70,15) then focus("grid")
  elseif left and hot(11,115,65,15) then
   focus("quit")
  elseif sub=="help" and left and hot(77,115,79,15) then
   guidePage=(guidePage-1+(ui.x<116 and -1 or 1))%(3*option)+1
  end
  return
 end
 if sub=="quit" then
  if right then focus(ui.quitFrom or "grid")
  elseif left and hot(121,66,77,15) then focus("grid")
  elseif left and hot(42,66,77,15) then menu=true end
  return
 end
 if sub=="reclaim" then
  if right or left and hot(204,57,35,19) then focus("field")
  elseif left and hot(170,57,33,19) then ui.confirmReclaim() end
  return
 end
 if sub=="seed" then
  if right then focus("place")
  elseif left and hot(170,21,68,40) then
   local t=1+(ui.y-21)//10
   if (stage>=3 or t~=2) and ui.plant(sel,t) then focus("place") end
  end
  return
 end
 if right then
  if sub=="field" or sub=="place" and not ui.seed then ui.previous=sub focus("grid") return end
  if sub=="grid" and not ui.pod() and not hot(168,39,72,97) then
   local prev=ui.previous
   ui.previous=nil
   focus(prev or "quit")
   return
  end
  if ui.tab()==1 and not ui.tool then
   local q,d=ui.cell()
   if q and ui.owner(d,q) then ui.tool=4 ui.place(q,d) return end
  end
  ui.cancel() blocked=nil target=nil hq=nil return
 end
 local i=ui.pod()
 if i and changed and not ui.pin then sel=i end
 if not left then return end
 if hot(168,26,72,12) then
  if ui.x<192 and sub~="grid" then ui.previous=sub end
  focus(({"grid","place","field"})[1+(ui.x-168)//24]) return
 end
 local tab=ui.tab()
 if i then
  if tab==3 then ui.pin=not ui.pin or sel~=i end
  sel=i
  if tab==2 and ui.seed then
   if at(i) then warn("OCCUPIED")
   elseif ui.plant(i,ui.seed) and roe<cost[ui.seed] then ui.cancel() end
  end
  return
 end
 if tab==1 then
  if hot(170,40,68,13) then
   local t=1+(ui.x-170)//17
   local old=ui.tool
   ui.cancel() blocked=nil
   if t<4 and t~=old then ui.tool=t end
  elseif hot(170,122,69,14) then
   if ui.tool then ui.cancel() blocked=nil else ui.scanStart() end
  else
   local q,d=ui.cell()
   if q then ui.place(q,d) end
  end
 elseif tab==2 then
  if ui.seed then
   if hot(170,40,68,13) then ui.cancel() blocked=nil end
  elseif hot(170,40,68,96) then
   local t=ui.order[1+(ui.y-40)//24]
   if stage<2 or run~=1 then warn(stage<2 and "PREPLANTED" or "DAWN ONLY")
   elseif stage==2 and t==2 then warn("STAGE 3")
   else ui.seed=t ui.selectedAt=tick blocked=nil end
  end
 elseif hot(209,123,28,12) then focus("help")
 elseif hot(171,123,36,12) then
  local o=at(sel)
  if o and not o.out and o.t==2 and run==1 then focus("reclaim")
  elseif not o and stage>=2 and run==1 then focus("place")
  end
 end
end
function ui.poll()
 local x,y,l,m,r=mouse()
 local left,right=l and not ui.l,r and not ui.r
 local changed=x~=ui.x or y~=ui.y
 ui.x,ui.y,ui.l,ui.r=x,y,l,r
 if ui.scan>0 then
  ui.previous=nil ui.scan=ui.scan+1
  if ui.scan>layers*6+4 then
   ui.scan=0 measure() sub="field"
  end
  return true
 end
 if not menu and not over and frame>0 then progress() return true end
 if ui.kb and not left and not right then
 for i=0,7 do
  if btn(i) or target or hq then
   if ui.pointer then ui.cancel() end
   ui.pointer=false return false
  end
 end
 end
 if left or right or changed then
  ui.pointer=true ui.click(left,right,changed)
  return left or right
 end
 return false
end

local function compose()
 local z,x=btn(4),btn(5)
 if z and x then focus("grid") return end
 if btnp(6) then focus("field") return end
 if not x and not z and btnp(7) then
 if run==1 and stage>=2 then focus("place") else focus("help") end return end
 if x and not target then target=cq moved=false hq=nil end
 if z and not hq then hq=cq end
 local step=btnp(2) and 1 or btnp(3) and -1 or 0
 if target then
 if x then
 if step~=0 then target=(target+step)%Q moved=true end
 else
 if not moved then append(cq,"X") elseif target~=cq then append(cq,"C",target) else warn("CX CANCEL") end
 target=nil end
 else
 cq=math.max(0,math.min(Q-1,cq+step))
 end
 if hq and not z then if not x then append(hq,"H") end hq=nil end
 if not x and not z and btnp(0) then
 ui.scanStart()
 elseif not x and btnp(1) then
 for d=1,layers do gate(d,cq,nil) end
 prob() blocked=nil
 end
end
local function input()
 if menu and btn(4) and btn(5) then
  ui.kb=true ui.chord=true ui.pointer=false
 end
 if ui.chord then
  if not btn(4) and not btn(5) then ui.chord=nil end
  return
 end
 if ui.poll() or not ui.kb then return end
 local dx,dy=move()
 local a,b,x,y=btnp(4),btnp(5),btnp(6),btnp(7)
 if menu then
  if dy~=0 then option=(option-1+dy)%5+1 end
  if dx~=0 then guided=not guided end
  if a then ui.start() end
  return
 end
 if over then
  if a or b then ui.resultAction(b) end
  return
 end

 if lock and frame==0 then
 for k=0,7 do if btn(k) then return end end
 lock=false
 end

 if sub=="grid" then compose() return end
 if sub=="lesson" then
  if a or b then tour.nav(b) end
  return
 end
 if sub=="help" then
  guidePage=(guidePage-1+dx+dy)%(3*option)+1
  if b then focus("quit") elseif a or x or y then focus("grid") end
  return
 end
 if sub=="quit" then
  if a then menu=true elseif b then focus("grid") end
  return
 end
 if sub=="reclaim" then
 if b then focus("field") elseif a then ui.confirmReclaim() end return end
 if sub=="seed" then
 repeat kind=(kind-1+dx+dy)%4+1 until stage~=2 or kind~=2
 if b then focus("place") elseif x or y then focus("grid") elseif a and roe>=cost[kind] then
 ui.plant(sel,kind) focus("place")
 end return end
 local i,j=xy(sel)
 sel=4*gr[(j+dy)%(N//4)+1]+gr[(i+dx)%4+1]
 local o=at(sel)
 if b or x then focus("grid")
 elseif y then if sub=="place" then focus("grid") else focus("help") end
 elseif a then
 if not o and run==1 and stage>=2 then focus("seed")
 elseif o and o.t==2 and run==1 and not o.out then focus("reclaim")
 elseif o and sub=="field" and not o.out then local old=gates wire(addr[sel+1]) local _,xs=budget() if xs>xb then gates=old end prob() focus("grid") if xs>xb then warn("X LIMIT") end
 else detail=o and "OCCUPIED" or "ONLY AT DAWN" end
 end
end
local function flower(t,s,x,y)
 local n=(t-1)*6+s
 if s==4 and (tick//20)%2==1 then n=n+1 end
 spr((n//5)*48+(n%5)*3,x-12,y-12,1,1,0,0,3,3)
end
local function sky(k)
 local nightTime=k==4
 local u=menu and 0 or (run-1+math.min(frame,72)/72)*0.5
 clip(0,9,168,22)

 if not menu and run==2 then
  local f=math.min(222,frame<=72 and frame*96/72 or 96+(frame-72)*126/91)
  u=.5+f*(1/192-f*(.000012-.000000011*f))
 end
 if over and not menu then u=1.5 end
 local zt=math.max(0,math.min(1,(u-.98)/.205))
 local dawnT=rising()
 if dawnT>0 then
  zt=1-dawnT
  u=-.19*(1-dawnT*dawnT)
 end
 local w=menu and 0 or (weather[day] or 0)
 if zt>0 then
 local dusk={2,3,11,12}
 for y=0,21 do
  local v=zt*44-y
  local ink=dusk[1+y//6]
  if v>20 then ink=0 elseif v>14 then ink=1 elseif v>7 then ink=2
  elseif v>1 and y>=6 then ink=7 elseif v>-6 and y>=12 then ink=9 end
  if dawnT>0 then
   local h=44*dawnT+y
   local dawnInk=({3,8,9,11})[1+y//6]
   ink=h<22 and 0 or h<27 and 1 or h<32 and 2 or h<37 and 7 or h<40 and 8 or dawnInk
  end
  rect(0,y+9,168,1,ink)
 end
 for j=1,8 do if zt>.55+j*.05 then pix(j*47%167,10+j*7%16,5) end end
 for x=0,167 do
 local t=tick/(83-w*12)
 local a=math.sin(x/19+t)+.36*math.sin(x/8-t*.7)
 local y=math.floor(16+a*(1.2+w*.65))
 local p=math.min(1,(zt-.38)*2.8-.60*x/168+.06*math.sin(x/32))
 if p>.08 and y<9+zt*44-12 then
 local r=math.floor((1+w*1.45)*math.min(1,p)*(.78+.22*math.sin(x/9+t)))
 line(x,y-r,x,y+1,2)
 if p>.28 then line(x,y-r//2,x,y,3) end
 if w>=2 and p>.55 then pix(x,y,13) end
 if w>=3 and p>.72 then pix(x,y-1,6) end
 if w==4 and p>.85 then pix(x,y+1,13) if x%3==0 then line(x,y-r,x,y-3,3) end end
 end end
 elseif not nightTime then
 for y=0,21 do
 local z=u<.5 and 1-u*2 or 2*u-1
 local cc=u<.5 and {3,8,9,11} or {2,3,11,12}
 rect(0,9+y,168,1,z>(21-y)/22 and cc[1+y//6] or ({3,3,6,15})[1+y//6])
 end
 end
 if u<1.18 and (dawnT==0 or dawnT>.28) then
 local x=156-145*u+29*math.sin(math.pi*u) local y=17+1*math.sin(u*math.pi)
 if dawnT>0 then x=156+68*(1-dawnT) end
 local function ring(a)
 for j=a,a+47 do
 local t=j*math.pi/48 local d=24*math.cos(t) local b=y+4*math.sin(t)-d*.26
 pix(x+d,b,15) pix(x+d,b+1,6)
 end end
 ring(48) circ(x,y,10,2) circ(x-1,y,9,7)
 for j=-7,6,5 do line(x-6,y+j+3,x+5,y+j,8) end
 ring(0)
 local sx=2+163*u local sy=25+u-11*math.sin(math.pi*u)
 circ(sx,sy,7,11) circ(sx,sy,6,12) circ(sx,sy,4,15)
 end
 for i,x in ipairs({24,86,139}) do
 local y=({23,25,24})[i]
 tri(x-10,y,x+9,y,x-2,y+7,1)
 line(x-8,y,x+7,y,zt>.64 and 2 or zt>.36 and 7 or 8)
 rect(x-4,y-2,5,2,2) line(x-6,y+3,x-2,y+6,zt>.78 and 6 or 3)
 end
 clip()
end

local function showMenu()
 cls(0) sky(1)
 rect(168,0,72,136,1)
 txt("Q D A V    /    F I E L D   L A B",14,2,6)
 print("QUANTUM FARMER",17,35,15,true,2,true)
 local c=courses[option]
 ui.button(6,48,155,13,guided and "<  GUIDED TOUR  >" or "<  FREE PLAY  >",2,12)
 for j,v in ipairs(courses) do
  local y=55+j*12
  rect(6,y-3,155,11,option==j and 3 or ui.pointer and ui.hot(6,y-3,155,12) and 2 or 1)
  txt(v.id,11,y,option==j and 12 or 5)
  txt(v.name,32,y,option==j and 15 or 6)
  txt(v.days.." DAYS",127,y,15)
 end
 ui.button(6,124,155,12,"Z   START   >",6,0)
 txt("STAGE "..c.id,178,8,6)
 flower(1,4,186,33)
 if option>=2 then flower(3,4,219,33) end
 if option>=3 then flower(4,4,186,58) end
 if option>=4 then flower(2,4,219,58) end
 txt(option<3 and "3Q  4 LAYERS" or "4Q  5 LAYERS",175,74,15)
 txt("H"..c.h.."  X"..c.x.."  "..c.roe.."R",175,86,6)
 txt("BEST "..pmem(bestSlot()),175,101,12)
 txt(ui.kb and "KB ON" or "Z+X ENABLE KB",175,109,ui.kb and 6 or 5)
 txt(guided and "NEXT STAGE" or "SINGLE STAGE",175,118,5)
end

local label=txt

local stages={"SEED","SPROUT","BRANCH","BLOOM","MATURE"}
local function glyph(id,x,y,c)
 for k=0,Q-1 do local on=(id>>(Q-1-k))&1==1 rect(x+2*k,y+(on and 0 or 2),1,on and 3 or 1,c) end
end
local function point(i)
 local x,y=xy(i) return 22+41*x,51+26*y
end
local function nightfx()
 local w=weather[day]
 clip(0,31,168,105)
 if not surface then
 surface={map={},ink={}}
 local map=surface.map

 local tiles={}
 for _,a in ipairs(L) do if a.t==2 and not a.out and a.s>=2 then
  local x,y=xy(a.a)
  for j=0,3 do for i=0,3 do
   if math.abs(i-x)+math.abs(j-y)<=1 then tiles[16*j+i]=true end
  end end
 end end
 for j=0,3 do for i=0,3 do
  local k=16*j+i
  for dy=0,25 do for dx=0,40 do
   local sx=dx<20 and -1 or 1 local sy=dy<13 and -16 or 16
   local a,b=math.min(dx,40-dx),math.min(dy,25-dy)
   local fill=tiles[k]
   if fill and not tiles[k+sx] and not tiles[k+sy] then
    fill=math.max(0,11.5-a)^2+math.max(0,11.5-b)^2<=144
   elseif not fill and tiles[k+sx] and tiles[k+sy] and tiles[k+sx+sy] then
    fill=a<7 and b<7 and (6.5-a)^2+(6.5-b)^2>49
   end
   if fill then map[(31+j*26+dy)*256+2+i*41+dx]=true end
  end end
 end end
 for y=31,135 do for x=0,167 do
 local j=y*256+x
 if map[j] then
 if not (map[j-1] and map[j+1] and map[j-256] and map[j+256]) then
 surface.ink[#surface.ink+1]=j+((x+y)%7==0 and 11 or 8)*65536
 elseif (x+3*y)%8==0 or (y%26<11 and (x+3*y)%8==4) then surface.ink[#surface.ink+1]=j+7*65536 end
 end end end end
 for _,v in ipairs(surface.ink) do if (frame>=163 or ((v%256)*7+((v>>8)%256)*13)%21<frame-142) and (frame<=353 or day==days or ((v%256)*7+((v>>8)%256)*13)%32<400-frame) then
 local x,y,c=v%256,(v>>8)%256,v>>16
 pix(x,y,c==7 and (x+3*y)%16==4 and 2 or c) end end
 if frame<163 then clip() return end
 for k=1,math.floor(w*10*math.min(1,math.max(0,1-(rising()-.25)*5))) do
 local age=(frame+17*k)%43
 local x=(k*67-age)%168 local y=(k*37+age*2)%131+16
 local j=x+y*256
 if surface.map[j] then
 for d=0,8 do if not surface.map[j+(d+1)*(1-512)] then
 local u,v=x+d,y-2*d
 if d<3 then
  circ(u,v,2,11) circ(u,v,1,12) pix(u,v,15)
  line(u-3,v,u+3,v,12) pix(u,v,15)
 else
  local r=2+(d-3)//2
  circb(u,v,r,11)
  if d<6 then circb(u,v,r-1,12) pix(u,v,12) end
 end
 for m=-6,6 do for h=-6,6 do
  local z=u+m+(v+h)*256
  if m*m+h*h<=(8-d)^2 and surface.map[z] and not (surface.map[z+1] and surface.map[z-1] and surface.map[z+256] and surface.map[z-256]) then pix(u+m,v+h,d<3 and 12 or 11) end
 end end
 break end end
 else line(x+1,y-3,x,y,13) pix(x,y,6) end end
 clip()
end

local function bolt(x,y)
 for _,v in ipairs({2,5,6,8,9,10,11,13,14}) do pix(x+v%4,y+v//4,6) end
 pix(x+1,y+4,6)
end
local function star(x,y,c) pix(x-1,y-1,c) pix(x+1,y-1,c) pix(x+1,y+1,c) pix(x-1,y+1,c)
 line(x-2,y,x+2,y,c) line(x,y-2,x,y+2,c) pix(x,y,15)
end
local function gem(x,y,c)
 for k=-2,2 do local w=2-math.abs(k) line(x-w,y,x,y+k,c) pix(x+w,y+k,c) pix(x-w,y+k,c) end
 pix(x,y,15)
end
local function pip(x,y,extra,c)
 if extra then line(x-2,y,x+2,y,c) line(x,y-2,x,y+2,c) pix(x,y,15) else rect(x-1,y-1,3,3,c) pix(x,y,15) end
end
local function token(x,y,c)
 local special=c==9 or c==8
 if special and (tick//24)%2==1 then
 for _,j in ipairs({-1,1}) do pix(x+j,y-1,c) pix(x+j,y+1,c) end
 else line(x-1,y,x+1,y,c) line(x,y-1,x,y+1,c) end
 pix(x,y,c==13 and 0 or 15)
end
local function bellEnds(pair)
 local x,y=point(pair[1]) local a,b=point(pair[2])
 local dx,dy=a-x,b-y
 return x+4,y-9,dx,dy,math.sqrt(dx*dx+dy*dy)
end
-- Quantum Miner Flow helix: two counter-travelling highlights.
local function drawBell(pair)
 local x,y,dx,dy,len=bellEnds(pair)
 local t=(tick-pair.born)/2
 local steps=math.ceil(len)
 local span=math.min(1,(tick-pair.born+1)/12,(day==days and 1 or (371-frame)/26)) if span<=0 then return end
 local function strand(sign)
 local px,py
 for i=0,steps do
 local z=i/steps local m=i-steps//2
 local d=math.floor(1.65*math.sin(m*.32-t*math.pi/12)+.5)*sign
 local u=math.floor(x+dx*z-d*dy/len+.5)
 local v=math.floor(y+dy*z+d*dx/len+.5)
 if px and math.abs(2*z-1)>=1-span then
 local phase=(m-sign*t)%24
 local c=phase<3 and 15 or phase<5 and 14 or sign<0 and 5 or 14
 line(px,py,u,v,c)
 if pair.value==12 and sign<0 then line(px,py,u,v,phase<4 and 12 or 11) end
 end
 px,py=u,v
 end end
 strand(-1) strand(1)
end
local function bellPhotons()
 if frame<163 or over then return end
 for _,p in ipairs(pending) do
 local f=frame-p.start
 if f>=0 and f<104 then
 local x,y,dx,dy,len=bellEnds(p)
 for i=0,p.value-1 do
 local slot=i%6
 local z=.5+(slot-2.5)*math.min(10,math.max(4,(len-16)/5))/len
 local offset=p.value==12 and (i<6 and -2 or 2) or 0
 local a,b=x+dx*z-offset*dy/len,y+dy*z+offset*dx/len
 if i>=6 and f<24 and p.source then
  local sx,sy=point(p.source)
  local t=math.max(0,(f-i)/(24-i))
  a,b=a*t+(sx+4)*(1-t),b*t+(sy-10)*(1-t)
 end
 local hit=f-(p.value==12 and 26 or 17)-(p.value-1-i)*4

 local u=(f-38-i*3)/31
 if f>=i and i>=p.value-p.loss and hit>=0 then
 if hit<4 then star(a,b,hit<2 and 6 or 11)
 elseif hit<10 then
 local r=hit//2
 pix(a+r,b-r,5) pix(a-r,b+r,5) pix(a+r,b+r,11)
 end
 elseif f>=i and u<1 then
 if i>=p.value-p.loss and hit>=-12 then
 local h=-hit
 line(a+h,b-2*h,a+h+2,b-2*h-4,13) pix(a+h,b-2*h,6)
 end
 local function path(v)
 v=math.max(0,v)
 return math.floor(a+(65-a)*v+math.sin(v*math.pi)*(i-2.5)*2+.5),math.floor(b+(4-b)*v*v+.5)
 end
 if u>0 then for j=3,1,-1 do local X,Y=path(u-j/31) pix(X,Y,j==1 and 11 or 5) end end
 local X,Y=path(u)
 rect(X-1,Y-1,3,3,0) token(X,Y,12)
 end end end end
end

function ui.circuit()
 local depth=ui.scan>0 and (ui.scan-1)//6+1 or 0
 local h,x=budget()
 for i,s in ipairs(ui.tools) do
  local chosen=ui.tool==i or i==4 and ui.kb
  ui.button(171+(i-1)*17,41,15,11,s,chosen and 6 or 2,chosen and 0 or 15)
 end
 txt("H "..h.."/"..hb,171,55,6) txt("X "..x.."/"..xb,216,55,8)
 local function col(q) return 229-q*14 end
 local function cx(q,r,y,c)
  local u,v=col(q),col(r)
  line(u,y,v,y,c) circ(u,y,2,c) circb(v,y,3,c) line(v,y-3,v,y+3,c)
  line(v-3,y,v+3,y,c)
 end
 for q=0,Q-1 do txt("Q"..q,col(q)-3,114,not ui.pointer and cq==q and 12 or 15) end
 line(171,gridBottom+3-layers*10,171,gridBottom-4,3)
 for d=1,layers do
  local y=gridBottom+5-d*10
  local c=d==math.max(1,depth) and 12 or d<depth and 6 or 3
  line(169,y,171,y-2,c) line(171,y-2,173,y,c)
  if c==12 then line(171,y-1,171,y+3,c) end
  txt(d,176,y-2,c==3 and 5 or c)
  for q=0,Q-1 do
   rect(col(q)-6,y-4,13,9,d==depth and 3 or 2)
   pix(col(q),y,3)
  end
  for _,g in ipairs(gates[d]) do
   if g.r then cx(g.q,g.r,y,6)
   else ui.button(col(g.q)-6,y-4,13,9,g.k,g.k=="H" and 6 or 8,0) end
  end
  if d==depth then rectb(col(Q-1)-7,y-5,Q*14+1,11,12) end
 end
 if depth==0 then line(col(Q-1)-6,gridBottom,235,gridBottom,12) end
 if not ui.pointer and depth==0 then
  local u=col(cq)
  line(u-2,122,u,120,12) line(u,120,u+2,122,12)
  if target and target~=cq then
   local d=depthFor(cq,target)
   if d then cx(cq,target,gridBottom+5-10*d,12) end
  end
 end
 local q,d=ui.cell()
 if ui.control then circ(col(ui.control),gridBottom+5-ui.layer*10,2,12) end
 if q and ui.tool then
  local y=gridBottom+5-10*d
  local legal=ui.tool==4 and ui.owner(d,q) or ui.tool~=4 and not ui.owner(d,q)
  if ui.control then
   legal=d==ui.layer and q~=ui.control
   for r=math.min(q,ui.control),math.max(q,ui.control) do
    if ui.owner(d,r) then legal=false end
   end
   if legal then cx(ui.control,q,y,6) end
  elseif legal and ui.tool~=4 then txt(ui.tool==3 and "C" or ui.tools[ui.tool],col(q)-1,y-2,6) end
  rectb(col(q)-6,y-4,13,9,legal and 6 or 9)
 end
 local msg="RUN "..run.."  16 SHOTS"
 if ui.tool then msg=ui.control and "TARGET / CANCEL" or "RMB CANCEL"
 elseif depth>layers then msg="MEASURE 16"
 elseif depth>0 then msg="LAYER "..depth.." / "..layers end
 ui.button(171,123,66,12,msg,depth>0 and 6 or 12,0)
end
local function stat(y,k,v,c)
 v=tostring(v) txt(k,171,y,15) txt(v,237-4*#v,y,c)
end
-- Cache compact growth strips from the cartridge sprites. Keep thin stems
-- visible by skipping transparent pixels when reducing each 24px tile.
local mini={}
function ui.growth(t,y)
 for s=0,4 do
  local n=(t-1)*6+s
  if s==4 and tick//20%2==1 then n=n+1 end
  if not mini[n] then
   local tile=n//5*48+n%5*3
   local dots={}
   for j=0,23 do for i=0,23 do
    local c=peek4(0x8000+64*(tile+i//8+16*(j//8))+(j%8)*8+i%8)
    if c~=1 then dots[(j//2)*12+i//2]=c end
   end end
   mini[n]=dots
  end
  for k,c in pairs(mini[n]) do pix(172+13*s+k%12,y+k//12,c) end
 end
end
function ui.plantList()
 local t=ui.seed
 if not t then
  for j,k in ipairs(ui.order) do
   local y=40+(j-1)*24
   local avail=stage>=2 and run==1 and (stage>=3 or k~=2)
   local hover=ui.pointer and ui.hot(170,y,68,23)
   rect(170,y,68,23,hover and 3 or 2)
   if stage>=3 or stage==2 and k~=2 or stage==1 and (k==1 or k==3) or k==1 then
    ui.growth(k,y+9) txt(names[k],173,y+2,clr[k])
    txt(avail and cost[k].." ROE" or stage<2 and "PRESET" or "DAWN",212,y+2,avail and (roe>=cost[k] and 15 or 9) or 5)
   else txt("LOCKED",193,y+9,5) end
  end
  return
 end
 ui.button(171,41,66,11,"< ALL SPECIES",2,15)
 local s=(tick-ui.selectedAt)//60%5
 txt(names[t],172,55,clr[t]) txt(cost[t].." ROE",214,55,13)
 flower(t,s,183,75)
 txt(stages[s+1],199,65,15)
 txt((lvl[t][s] or 0).." POWER",199,74,6)
 for k=0,4 do rect(199+7*k,83,5,2,k==s and clr[t] or 2) end
 line(172,89,235,89,2)
 txt("MATURE",172,93,15) txt(lvl[t][4].."P",207,93,6) txt(nights[t].."N",228,93,11)
 stat(102,t==4 and "ROE" or t==2 and "SHIELD" or "PHOTON",({"19x1","2/3/4","19x2","4x2"})[t],clr[t])
 local free=N-#L
 txt(free.." OPEN PODS",182,113,13)
 ui.button(171,123,66,12,roe<cost[t] and "NEED ROE" or free==0 and "FIELD FULL" or "PICK EMPTY POD",clr[t],0)
end
function ui.info(o)
 local act=nil
 if ui.pin then txt("*",232,43,12) end
 if o and not o.out then
  local t=o.t
  flower(t,o.s,184,51) txt(names[t],201,44,clr[t]) txt(stages[o.s+1],201,54,15)
  line(171,64,236,64,2)
  stat(68,"POWER",o.e.."/"..lvl[t][4],6) stat(77,"AGE",o.age.."/"..nights[t],11)
  if t==2 then
   stat(86,"SHIELD",o.s>=2 and o.s or 0,8)
   stat(95,"REFUND",o.s==4 and "1 ROE" or "0 ROE",13)
   if run==1 then act="RECLAIM" end
  else
   stat(86,t==4 and "PAYOUT" or "HARVEST",o.n.."/"..(left(o)+o.n),15)
   local value=t==4 and (o.n==2 and 1 or 4) or o.n==2 and 11 or 19
   stat(95,t==4 and "NEXT ROE" or "NEXT", "+"..value,t==4 and 13 or 12)
  end
  local w,s=weather[day],shield(sel)
  stat(104,"STORM",w==0 and "0" or "-"..w,11) stat(113,t==2 and "IMMUNE" or "SHIELD",t==2 and "YES" or "+"..s,8)
  if t~=2 then
   local loss=nightLoss(o,w,s)
   txt("LOSS "..(loss==0 and "0" or "-"..loss),172,126,loss==0 and 13 or 9)
  end
 else
  txt(o and "FREE AT DAWN" or "EMPTY POD",177,65,15)
  if not o and stage>=2 and run==1 then act="PLANT" end
 end
 if act then ui.button(171,123,36,12,act,8,0) end
 ui.button(209,123,28,12,"GUIDE",2,6)
end
function ui.panel()
 rect(168,0,72,136,1)
 local pp,rr=forecast()
 txt("DUSK",170,2,15) token(192,4,12) txt("+"..pp,197,2,12) token(220,4,13) txt("+"..rr,225,2,13)
 for j=0,4 do local v=weather[day+j]
  if v then rect(171+13*j,10,11,3,({[0]=2,[2]=8,[3]=11,[4]=9})[v]) end
 end
 local o=at(sel)
 txt(bin(addr[sel+1]),170,17,15)
 if o and not o.out then
  local need=math.max(0,lvl[o.t][4]-o.e)
  txt(names[o.t],189,17,clr[o.t])
  txt("+"..need.."P",211,17,6) txt(remaining(o).."N",231,17,11)
 else txt(o and "RESET" or "EMPTY",190,17,5) if not o then txt("OPEN",222,17,13) end end
 local tab=ui.tab()
 for j,s in ipairs({"CIRC","PLANT","INFO"}) do
  ui.button(168+(j-1)*24,26,23,12,s,tab==j and ({6,13,8})[j] or 2,tab==j and 0 or 15)
 end
 if tab==1 then ui.circuit() elseif tab==2 then ui.plantList() else ui.info(o) end
 if blocked and tick<untilTick then ui.button(170,15,69,9,blocked,0,9) end
end

local function sidebar(i)
 local o=at(i) local id=addr[i+1]
 local p,r=forecast()
 local settling=frame>=73 and frame<163 and not over
 if settling then
  p,r=0,0
  for _,f in ipairs(ship) do if f.o.t==4 then r=r+f.v else p=p+f.v end end
 elseif frame>=163 or over then p,r=paidP,paidR end
 rect(169,0,71,136,1)
 label((frame>=163 or over) and "PAID" or "DUSK",172,3,settling and 15 or 5)
 token(194,5,12) label("+"..p,198,3,12) token(219,5,13) label("+"..r,223,3,13)
 for k=0,4 do local v=weather[day+k] if v then rect(173+k*13,11,11,2,({[0]=2,[2]=8,[3]=11,[4]=9})[v]) end end
 glyph(id,173,18,6) label(bin(id).." "..(o and names[o.t] or "EMPTY"),185,17,15)
 local showing
 if settling then for _,f in ipairs(ship) do if f.o==o and frame>=f.start and frame<f.start+34 then showing=f end end end
 if showing then
 local pr=o.t==4
 label("HARVEST",173,27,5)
 token(175,39,pr and 13 or 12)
 label("+"..showing.v..(pr and " ROE" or " PHOTON"),181,37,pr and 13 or 12)
 label(o.out and "LAST HARVEST" or left(o).." LEFT",173,50,15)
 elseif o and not o.out then
 bolt(173,26) label(o.e.."/"..lvl[o.t][4].." POWER",181,26,o.e<lvl[o.t][4] and 6 or 5)
 label("AGE  "..o.age.."/"..nights[o.t].." NIGHTS",173,34,remaining(o)>0 and 11 or 5)
 if o.s==4 and o.t~=2 then
 local v=reward(o) local prime=o.t==4
 token(175,45,prime and 13 or 12) label(v..(prime and " ROE" or " PHOTON"),181,43,prime and 13 or 12)
 label(left(o)==1 and (frame>=73 and o.last and tick-o.last<300 and "1 LEFT" or "LAST HARVEST") or "2 LEFT",173,52,12)
 else
 label(stages[o.s+1],173,43)
 if o.t==2 and o.s>=2 then label("SHIELD "..o.s,173,52,8)

 else local need=math.max(0,lvl[o.t][4]-o.e) label(need>0 and need.." PWR LEFT" or remaining(o).." NIGHTS LEFT",173,52,need>0 and 6 or 11) end
 end
 elseif o then label(o.collapse and "COLLAPSE" or frame<163 and o.endAt and "HARVESTED" or "RESET",173,28,9) label("FREE AT DAWN",173,41)
 elseif over then label("EMPTY POD",173,28,12)
 else label(run==1 and stage>=2 and "S PLANT" or "EMPTY POD",173,28,12) label("UP RUN  DOWN CLR",172,39) label("Z H  X TAP/HOLD",172,50,6) end
 rect(172,60,65,1,2)
 if over then label("DAY "..day.." DONE",173,65,6) elseif rising()>.55 then label("NEXT DAWN",173,65,6) elseif frame>=163 then label(weather[day]==0 and "CLEAR NIGHT" or "STORM -"..weather[day],173,65,8) if #pending>0 then
 local p=pending[frame>=255 and #pending or 1]
 label("LINK "..p.value.."-"..p.loss.." = "..(p.value-p.loss),173,74,12)
 else label(frame<225 and "SHIELD CHECK" or seasonEnds() and "SEASON END" or "NEXT DAWN",173,74) end
 elseif frame>=73 then label(o and o.out and "RESET TONIGHT" or "AUTO HARVEST",173,65,12) label("+"..paidP.." P",173,74,12) label("+"..paidR.." R",209,74,13)
 elseif frame>0 and bell then
 label(bell.value==12 and "LINK x2" or "SPIRA LINK",173,65,15) token(175,76,12) label("NIGHT +"..(bell.value-interference(bell)),181,74,12)
 elseif frame>0 then local re=0 for _,a in ipairs(L) do if a.spark and tick-a.spark<76 then re=re+1 end end label(re>0 and "REBLOOM x"..re or "DELIVERED",173,65,re>0 and 11 or 6) label(net.."/16 POWER",173,74)
 end
 for d=1,layers do
  for q=0,Q-1 do rect(224-12*q,129-9*d,11,8,2) end
  for _,g in ipairs(gates[d]) do
   local x,y=229-g.q*12,133-9*d
   if g.r then line(x,y,229-g.r*12,y,6) circ(x,y,1,6) circb(229-g.r*12,y,3,6)
   else txt(g.k,x-1,y-2,6) end
  end
 end
end
local dim=false

local fadeInk={
 {[15]=5,[14]=5,[5]=2},
 {[15]=8,[9]=7,[8]=7,[7]=2},
 {[15]=11,[12]=10,[11]=10,[10]=2,[9]=10},
 {[15]=3,[14]=3,[13]=3,[6]=3,[3]=2,[8]=7,[9]=7}
}
local function drain(o,x,b)
 local f=frame-163
 if f<42 or f>=126 or not o.loss or o.loss<=0 then return end
 local a=math.min(1,(f-41)/10,(126-f)/36)*math.min(1,.4+o.loss*.15)
 local n=(o.t-1)*6+((o.flash or 0)>tick and 3 or o.s)
 if o.s==4 and (tick//20)%2==1 then n=n+1 end
 local tile=(n//5)*48+(n%5)*3
 for j=1,20 do for i=0,23 do
 local c=peek4(0x8000+64*(tile+i//8+16*(j//8))+(j%8)*8+i%8)
 local m=fadeInk[o.t][c]
 if c~=1 and m and (i*17+j*7+i*j*3)%37<a*37 then pix(x-8+i,b-21+j,m) end
 end end
 for k=0,math.min(4,o.loss+1)-1 do
 local t=(f-42-k*3)/24
 if t>=0 and t<1 then
 local sign=k%2==0 and -1 or 1
 local px=x+4+sign*(2+2*(k//2)+t*7)
 local py=b-8-k%3-9*t
 local col=({5,8,11,13})[o.t]
 if t<.58 then pix(px-sign,py+1,col) end
 pix(px,py,t<.15 and 15 or t<.76 and col or 5)
 end end
end
local function fieldArt()
 local d=math.min(1,math.max(0,(frame-128)/35),math.max(0,(.84-rising())/.55))
 dim=d>.56
 rect(0,31,168,105,1)
 for x=2,165,41 do line(x,31,x,135,0) end
 for b=51,129,26 do rect(0,b+3,168,1,2) end
 if d>0 then
  for y=31,135 do
   if y-31<105*d then
    rect(0,y,168,1,(y-54)%26==0 and 1 or 0)
    for x=2,165,41 do pix(x,y,1) end
   end
  end
 end
 for _,pair in ipairs(links) do drawBell(pair) end
 for i=0,N-1 do
 local x,b=point(i) local o=at(i)
 if o then
 if o.out and (frame>=163 or not o.endAt) then
 local h=o.endAt and math.min(1,(frame-163)/25) or 1 if rising()>.68 then h=h+(rising()-.68)*3 end
 if h<1.8 then for j=-2,2 do if math.abs(j)<=2-(h-1)*3 then line(x+4,b-3,x+4+j*2,b-3-math.max(0,1-h)*(8-math.abs(j)*2),5) end end end
 else
 clip(x-19,b-20,39,20) flower(o.t,(o.flash or 0)>tick and 3 or o.s,x+4,b-9) drain(o,x,b) clip()
 if o.spark and tick-o.spark<58 then
 for k=0,9 do local a=k*.628+tick*.03 local r=4+(tick-o.spark)*.17
 pix(x+4+r*math.cos(a),b-10+r*.68*math.sin(a),k%2==0 and (o.t==3 and 9 or 8) or 15) end end
 end end end
end
local function readouts()
 local bg=dim and 0 or 1 local inspect=frame==0 and sub~="grid"
 local main=inspect and sel or frame>=73 and focusPod or nil
 if frame>=73 and frame<163 then
 for _,f in ipairs(ship) do if frame>=f.start and frame<f.start+34 then main=f.o.a end end
 end
 for i=0,N-1 do
 local x,b=point(i) local l=x-18 local y=b-20 local id=addr[i+1] local o=at(i)
 local hit=not over and frame<73 and P[id]>1e-7
 if hit and not main then main=i end
 local top=y+(b==51 and 2 or 0)
 if hit then
  rect(l-1,top,Q*2+1,5,12) glyph(id,l,top+1,0)
 else
  rect(l-1,top,Q*2+1,5,bg) glyph(id,l,top+1,rising()>.94 and 1 or rising()>.86 and 3 or dim and 5 or 15)
 end
 if o and o.out and (frame>=163 or not o.endAt) then
 if rising()<.79 then rect(x-11,b-13,23,7,bg) label(o.collapse and "LOST" or "RESET",x-10,b-12,rising()>.68 and 2 or 5) end
 elseif o then
 local m=lvl[o.t][4] local en=o.e local n=remaining(o)
 if frame>=209 and frame<225 and o.loss>0 then en=en-math.floor(o.loss*(frame-208)/17) end
 local ready=o.s==4 and en>=m
 local q=math.floor(o.age/nights[o.t]*m+.5)
 rect(l,b,m,1,3) rect(l,b,math.min(m,en),1,6)
 rect(l,b-1,m,1,2) rect(l,b-1,q,1,11)
 if ready then
 local u=(tick//4+i*3)%(m+10)
 for j=0,3 do if u-j>=0 and u-j<m then pix(l+u-j,b,15) pix(l+u-j,b-1,j==0 and 15 or 12) end end
 end
 rect(l,b+1,m,1,0)
 for k=1,3 do pix(l+4*k-1,b+1,15) end
 if ready and o.t~=2 then
 local count=left(o) local col=o.t==4 and 13 or 12
 if count>0 then
 if b==51 then y=y+2 end
 rect(l,y+5,o.t==4 and 10 or 13,7,bg)
 for j=1,count do
 local special=hasRebloom(o) and j==count
 local yy=y+6+(j-1)*4 local tx=l+2
 if special and o.spark and tick-o.spark<48 then
 local d=(tick-o.spark)/48
 tx=tx+(1-d)*20 yy=yy-6*math.sin(math.pi*d)
 end
 if o.last then yy=yy+math.max(0,4-(tick-o.last)//3) end
 token(tx,yy,special and (o.t==4 and 8 or 9) or col)
 end
 label(reward(o),l+5,y+6,col)
 else label("END",l,b-9,5) end
 else
 rect(l,b-9,13,5,bg)
 if ready then label("S4",l,b-9,8)
 -- All pods share a 3 second phase at 60 Hz. A sole unmet need stays visible.
 elseif en<m and (n==0 or tick%360<180) then bolt(l,b-9) label(m-en,l+5,b-9,dim and 5 or 6)
 else circ(l+2,b-7,2,11) circ(l+3,b-8,1,bg) label(n,l+6,b-9,11) end
 end end
 if hit and not inspect then
 if frame==0 then local pct=math.floor(P[id]*100+.5).."%" rect(x+18-4*#pct,b-17,4*#pct+2,7,0) label(pct,x+19-4*#pct,b-16,12)
 elseif counts[i]>0 then local live=o and not o.out local str=(live and "+" or "-")..counts[i] rect(x+18-4*#str,b-13,4*#str+2,7,0) label(str,x+19-4*#str,b-12,live and 15 or 11) end end
 if frame>=209 and o and o.loss>0 then rect(x+10,b-15,10,7,0) label("-"..o.loss,x+11,b-14,9) end

 local on=not over and frame>0 and frame<73 and counts[i]>0
 local col=on and (o and not o.out and 6 or 11) or dim and 1 or 2
 local px=x+17 local py=b-1
 local function wire(z) return b-4+math.max(0,math.min(3,z-10)) end
 for z=7,15 do
  local yy=wire(z)
  if on then pix(x+z,yy-1,0) pix(x+z,yy+1,0) end
  pix(x+z,yy,col)
 end
 if on then
  rect(px-3,py-3,7,7,0)
  rectb(px-2,py-2,5,5,col)
  pix(px-3,py,col)
  if on then
   rect(px-1,py-1,3,3,col) pix(px,py,15)
   local z=14-(frame//2)%8
   pix(x+z,wire(z),15) pix(x+z,wire(z)-1,col)
  end
 else
  rect(px-2,py-2,5,5,bg) rectb(px-1,py-1,3,3,2) pix(px-2,py,2)
 end
 if inspect and ui.seed and not o and roe>=cost[ui.seed] then
  if i==ui.pod() then
   rectb(x-19,y,39,23,clr[ui.seed]) flower(ui.seed,0,x,b-13)
  else line(x-2,b-9,x+2,b-9,3) line(x,b-11,x,b-7,3) end
 elseif inspect and not ui.pointer and i==sel then
  tri(x+13,b-19,x+17,b-19,x+15,b-16,12)
 end
 end
 return main or sel
end
local function moon(x,y)
 circ(x+2,y+2,2,11) circ(x+3,y+1,1,1)
end
local function help()
 local lesson=sub=="lesson"
 local st=lesson and stage or (guidePage-1)//3
 local i=lesson and tour.page or (guidePage-1)%3+1
 local accent=({{6,8,6},{6,12,8},{13,6,12},{11,8,13},{13,11,12}})[st+1][i]
 cls(0)
 local copy
 local function mid(x,y,s,c) txt(s,x-#s*2,y,c) end
 local function tag(x,y,s,c) rect(x,y,#s*4+6,9,c) txt(s,x+3,y+2,0) end
 local function arr(x,y)
  line(x-5,y,x+4,y,3) line(x+1,y-3,x+4,y,6) line(x+1,y+3,x+4,y,6)
 end
 rect(0,0,240,15,1)
 if st==0 then
 tag(5,3,"0-"..({"A","B","C"})[i],accent)
 txt(({"EMPTY CIRCUIT","X GATE","H GATE"})[i],29,5,15)
 txt("4 DAYS   2 RUNS/DAY   H1 X2",127,5,6)
 mid(120,19,({"Send all 16 shots to pod 000.","Flip Q0 to send all 16 shots to 001.","Give each shot two possible destinations."})[i],accent)
 rect(5,29,230,39,1)
 for d=1,4 do
  local y=31+(4-d)*7
  txt(d,10,y+1,d==1 and 12 or 5)
  for q=0,2 do
   local x=18+(2-q)*12
   local active=q==0 and d==1 and i>1
   rect(x,y,11,6,active and accent or 2)
   if active then txt(i==2 and "X" or "H",x+4,y+1,0) else pix(x+5,y+3,3) end
   if d==1 then txt("Q"..q,x+2,61,q==0 and i>1 and 12 or 15) end
  end
 end
 line(18,59,52,59,12)
 arr(62,48)
 local function address(x,y,a,p)
  rect(x,y,32,11,12)
  for k=0,2 do
   local bit=(a>>(2-k))&1
   rect(x+3+k*4,y+7-4*bit,2,2+4*bit,0)
  end
  txt(a==0 and "000" or "001",x+17,y+3,0)
  txt(p,x+36,y+3,12)
 end
 if i<3 then
  address(74,43,i-1,"100%")
  arr(137,48)
  flower(1,3,157,48)
  bolt(174,45)
  txt("+16 POWER",182,45,6)
 else
  address(74,33,0,"50%") address(74,53,1,"50%")
  arr(137,48)
  mid(186,32,"EXAMPLE RUN",15)
  bolt(153,42) txt("+9",160,42,6) rect(174,43,45,3,2) rect(174,43,27,3,6)
  bolt(153,55) txt("+7",160,55,6) rect(174,56,45,3,2) rect(174,56,21,3,6)
 end
 copy={
 {"Short bar = 0. Tall bar = 1. Each hit adds 1 Power.","SPIRA needs 16 Power and 2 nights to score 19 at dusk.","Leave CIRC empty. Click RUN. Find pod 000.","Leave the grid empty. Press UP to run."},
 {"Start empty. Q0 is the rightmost bit: 000 > 001.","Each run clears the grid and shuffles pod addresses.","Click X, then Q0 in row 1 (bottom). Click RUN.","Left/right to Q0. Tap X. Press UP."},
 {"H on Q0 gives 000 and 001 equal odds on every shot.","Only these two pods can get Power. Counts can vary.","Click H, then Q0 in row 1 (bottom). Click RUN.","Left/right to Q0. Tap Z for H. Press UP."}}
 elseif st==1 then
 tag(5,3,"1-"..({"A","B","C"})[i],accent)
 txt(({"CX GATE","BELL LINK","AFTER THE SHUFFLE"})[i],29,5,15)
 txt("8 DAYS   2 RUNS/DAY   H2 X1",127,5,6)
 mid(120,19,({"Let Q0 control Q1. Watch which bits change.","Link two SPIRA for 6 extra photons at night.","After the shuffle, use X to retarget the pair."})[i],accent)
 rect(5,29,230,39,1)
 local target=i==2 and 2 or 1
 local function col(q) return 47-q*12 end
 for d=1,4 do
  local y=31+(4-d)*7
  txt(d,10,y+1,d==(i==3 and 3 or 2) and 12 or 5)
  for q=0,2 do
   local x=col(q)-5
   local g=q==0 and (d==1 and "H" or i==3 and d==3 and "X")
   rect(x,y,11,6,g and (d==1 and 6 or 8) or 2)
   if g then txt(g,x+4,y+1,0) else pix(x+5,y+3,3) end
   if d==1 then txt("Q"..q,x+2,61,(q==0 or q==target) and 12 or 15) end
  end
 end
 local x=col(target)
 line(x,48,47,48,6) circ(47,48,2,6) circb(x,48,3,6) line(x,45,x,51,6) line(x-3,48,x+3,48,6)
 line(18,59,52,59,12)
 arr(62,48)
 local function address(x,y,a)
  rect(x,y,32,11,12)
  for k=0,2 do
   local bit=(a>>(2-k))&1
   rect(x+3+k*4,y+7-4*bit,2,2+4*bit,0)
   txt(bit,x+17+k*4,y+3,0)
  end
 end
 if i==1 then
  mid(89,33,"AFTER H",6) mid(153,33,"AFTER CX",6)
  for r=0,1 do
   local y=41+13*r
   address(73,y,r) arr(120,y+5) address(137,y,3*r)
   txt("50%",175,y+3,15)
  end
  txt("Q1 STAYS",195,44,15) txt("Q1 FLIPS",195,57,6)
 else
  local a,b=0,5
  if i==3 then a,b=1,2 end
  if i==2 then
   address(74,34,a) address(74,52,b)
   bolt(110,37) txt("9",116,37,6) bolt(110,55) txt("7",116,55,6)
   arr(132,48)
   for j=0,40 do
    local d=math.floor(1.6*math.sin(j*.45)+.5)
    pix(151+j,46+d,15) pix(151+j,46-d,5)
   end
   flower(1,3,150,44) flower(1,3,192,44)
   mid(171,58,"SPIRA PAIR",15)
   star(208,43,12) txt("+6",215,41,12) txt("NIGHT",205,53,12)
  else
   mid(91,33,"BEFORE X",15) mid(156,33,"AFTER X",8)
   for r=0,1 do
    local y=41+13*r
    address(75,y,3*r) arr(123,y+5) address(140,y,3*r~1)
    txt("50%",178,y+3,15)
   end
   flower(1,2,209,42) flower(1,2,222,54)
  end
 end
 copy={
 {"H on Q0 gives 000 or 001. Add CX in row 2.","CX flips Q1 only when Q0 is 1. Try it on any pods.","H on Q0 row 1. CX: Q0 then Q1 in row 2. RUN.","Q0: Z. Hold X, tap left, release X. UP runs."},
 {"Target only two SPIRA differing in at least 2 bits.","Both must get Power. Example: 000 and 101 split 9/7.","H on Q0 row 1. CX: Q0 then Q2 in row 2. RUN.","Q0: Z. Hold X, tap left twice, release X. UP."},
 {"Find two SPIRA again. Example: 001 and 010.","Check both gold glyphs land on SPIRA before RUN.","H on Q0. CX Q0 to Q1. X on Q0 in row 3. RUN.","Q0: Z. Hold X, left, release. Tap X. UP."}}
 elseif st==2 then
 tag(5,3,"2-"..({"A","B","C"})[i],accent)
 txt(({"SPEND ROE","GROW PRIME","PLAN YOUR FARM"})[i],33,5,15)
 txt("12 DAYS   2 RUNS/DAY   H2 X2",123,5,6)
 mid(120,19,({"Plant your first PRIME in pod 0000 at dawn.","Feed PRIME to earn Roe for more plants.","How would you spend 2 Roe to score photons?"})[i],accent)
 rect(5,29,230,39,1)
 if i==1 then
  mid(28,36,"START",15) gem(14,52,13) txt("8 ROE",21,50,13)
  arr(53,48)
  flower(4,4,77,48) txt("PRIME",93,36,6) gem(96,52,13) txt("-2 ROE",102,50,13)
  arr(127,48)
  rect(139,33,36,30,0) rectb(139,33,36,30,6)
  rect(142,36,30,8,12)
  for a=0,3 do rect(144+3*a,40,2,2,0) end
  txt("0000",156,38,0)
  flower(4,0,157,50)
  arr(184,48)
  mid(212,36,"LEFT",15) gem(199,52,13) txt("6 ROE",206,50,13)
 elseif i==2 then
  bolt(12,37) txt("32 POWER",20,37,6)
  circ(14,54,2,11) circ(15,53,1,1) txt("4 NIGHTS",20,52,11)
  arr(63,48)
  flower(4,4,83,47)
  arr(104,48)
  mid(132,36,"MATURE",15) gem(118,52,13) txt("+4 ROE",125,50,13)
  arr(159,48)
  mid(186,36,"NEXT DUSK",15) gem(172,52,13) txt("+4 ROE",179,50,13)
  line(211,34,211,62,2) star(223,39,12) mid(223,50,"0",12)
 else
  flower(1,4,21,45) flower(1,4,47,45)
  for a=26,41 do
   local v=math.floor(math.sin(a*.6)*1.4+.5)
   pix(a,44+v,15) pix(a,44-v,5)
  end
  mid(34,59,"2 SPIRA",15)
  bolt(59,35) txt("16",65,35,6) moon(76,35) txt("2",83,35,11) txt("EACH",91,35,15)
  star(64,47,12) txt("19 + 19",71,45,12)
  star(64,58,12) txt("+6 / LINK",71,56,12)
  line(120,32,120,64,3) tag(113,44,"OR",15)
  flower(3,4,143,45) mid(143,59,"1 HELIX",11)
  bolt(164,35) txt("19",170,35,6) moon(183,35) txt("4",190,35,11)
  star(167,47,12) txt("19 + 19",174,45,12)
  txt("TWO DUSKS",163,56,15)
 end
 copy={
 {"Plant only at dawn. Roe pays for each new plant.","Run an empty circuit to send 16 Power to 0000.","PLANT > PRIME > pod 0000. CIRC > RUN.","S. Find 0000. Z. Pick PRIME. Z. X then UP."},
 {"Check PRIME's new address. Gold marks possible hits.","Once mature, PRIME pays 4 Roe at two dusks in a row.","INFO > PRIME. CIRC > X on Q0 for 0001 > RUN.","A to inspect. X returns. Set gates. UP runs."},
 {"SPIRA costs 1 each. HELIX costs 2. Link for a bonus.","Replant at dawn. Empty field + 0 Roe ends the season.","PLANT > species > empty pod. CIRC to return.","S > empty pod > Z > species > Z. X returns."}}
 elseif st==3 then
 tag(5,3,"3-"..({"A","B","C"})[i],accent)
 txt(({"FORECAST","AXON SHIELD","RECLAIM"})[i],37,5,15)
 txt("16 DAYS   2 RUNS/DAY   H2 X2",123,5,6)
 mid(120,19,({"Read the next five nights before you plant.","Shield a HELIX from tonight's storm.","Check the refund before you remove AXON."})[i],accent)
 rect(5,29,230,39,1)
 if i==1 then
  txt("TONIGHT",10,33,12)
  line(41,35,89,35,3) line(87,33,89,35,6) line(87,37,89,35,6)
  for j,w in ipairs(lesson and weather or {3,2,0,0,4}) do
   if j>5 then break end
   local x=12+(j-1)*16
   local col=({[0]=2,[2]=8,[3]=11,[4]=9})[w]
   rect(x,43,13,5,col)
   txt(w,x+5,53,w==0 and 15 or col)
  end
  rectb(10,41,17,20,12)
  line(97,33,97,63,2)
  flower(2,3,118,45) mid(118,59,"AXON",8)
  flower(3,3,147,45) mid(147,59,"HELIX",11)
  rect(102,32,30,1,7) rect(134,32,28,1,7)
  txt("AXON",174,34,8) gem(199,36,13) txt("1",205,34,13)
  txt("HELIX",174,44,11) gem(199,46,13) txt("2",205,44,13)
  txt("SIDE BY SIDE",174,56,15)
 elseif i==2 then
  for x=-1,1 do for y=-1,1 do
   local u,v=32+x*14,48+y*12
   rect(u-6,v-5,13,11,(x==0 or y==0) and 7 or 2)
   if x*y==0 and x+y~=0 and x~=1 then rectb(u-3,v-3,7,7,8) end
  end end
  clip(0,0,1,1) ui.growth(2,38) ui.growth(3,38) clip()
  for k,col in pairs(mini[9]) do pix(27+k%12,41+k//12,col) end
  for k,col in pairs(mini[15]) do pix(41+k%12,41+k//12,col) end
  line(57,33,57,63,2)
  txt("AXON",64,33,8) txt("NEEDS",98,33,15) txt("SHIELD",138,33,8)
  for j,st in ipairs({"BRANCH","BLOOM","MATURE"}) do
    local y=34+j*8
    txt(st,64,y,15) bolt(98,y) txt(({8,12,16})[j],104,y,6)
    if j==3 then moon(116,y) txt("3",123,y,11) end
    txt("+"..(j+1),146,y,8)
  end
  line(167,33,167,63,2)
  txt("HELIX",175,33,11)
  txt("STORM",175,42,15) txt("-3",219,42,11)
  txt("SHIELD",175,50,15) txt("+3",219,50,8)
  txt("LOSS",175,58,13) txt("0",223,58,13)
 else
  flower(2,3,22,47)
  txt("BLOOM",38,34,8)
  bolt(38,44) txt("16",44,44,6) moon(57,44) txt("1/3",64,44,11)
  gem(40,58,13) txt("+0 ROE",47,56,15)
  arr(88,48)
  flower(2,4,108,47)
  txt("MATURE",124,34,8)
  bolt(124,44) txt("16",130,44,6) moon(143,44) txt("3/3",150,44,11)
  gem(126,58,13) txt("+1 ROE",133,56,13)
  line(171,33,171,63,2)
  mid(203,34,"RECLAIM AXON?",15)
  ui.button(176,46,25,14,"YES",2,15)
  ui.button(203,46,28,14,"BACK",6,0)
 end
 copy={
 {"Left = tonight. Dark = clear. Colors show strength.","AXON at 0000. HELIX next to it. Run with no gates.","PLANT > AXON > 0000. Add HELIX. CIRC > RUN.","S > pod > Z > species > Z. Repeat. X then UP."},
 {"AXON protects up, down, left and right only.","Bloom blocks 3. Check LOSS, then power HELIX.","INFO > HELIX. CIRC > X on Q0 for 0001 > RUN.","A > arrows to HELIX. X returns. Set gates. UP."},
 {"Reclaim at dawn. Shield ends now. Replant next dawn.","Only mature AXON refunds Roe. Cancel to keep it.","INFO > click AXON > RECLAIM > BACK > CIRC.","A > arrows to AXON > Z. X cancels. X returns."}}
 elseif st==4 then
 tag(5,3,"4-"..({"A","B","C"})[i],accent)
 txt(({"MIXED FARM","RESONANCE","DOUBLE PAYOUT"})[i],33,5,15)
 txt("32 DAYS   2 RUNS/DAY   H2 X2",123,5,6)
 mid(120,19,({"Grow HELIX and PRIME. Save room for two SPIRA.","Mature a HELIX before your first link today.","Link two SPIRA while HELIX is mature."})[i],accent)
 rect(5,29,230,39,1)
 local function link(x,x2,y)
  for a=x+4,x2-4 do
   local v=math.floor(math.sin((a-x)*.49)*1.5+.5)
   pix(a,y+v,15) pix(a,y-v,5)
  end
 end
 if i==1 then
  mid(23,36,"START",15) gem(14,52,13) txt("14",21,50,13)
  arr(43,48)
  flower(3,4,65,44) mid(65,59,"HELIX",11)
  gem(80,42,13) txt("2",85,40,13)
  line(94,34,94,62,2)
  flower(4,4,110,44) mid(110,59,"PRIME",6)
  gem(125,42,13) txt("2",130,40,13)
  line(139,34,139,62,2)
  flower(1,3,151,44) flower(1,3,171,44)
  mid(161,59,"2 SPIRA",15)
  gem(184,42,13) txt("2",189,40,13)
  arr(200,48) mid(220,36,"LEFT",15) gem(214,52,13) txt("8",221,50,13)
 elseif i==2 then
  flower(3,3,20,48)
  txt("BLOOM",37,34,11)
  bolt(37,44) txt("16/19",44,44,6)
  moon(37,55) txt("4/4",44,55,11)
  arr(79,48) bolt(90,46) txt("+3",96,46,6)
  arr(114,48)
  flower(3,4,135,48)
  txt("MATURE",152,34,11)
  bolt(152,44) txt("19/19",159,44,6)
  moon(152,55) txt("4/4",159,55,11)
  line(185,34,185,62,2)
  mid(210,35,"FIRST LINK",15)
  star(194,49,12) txt("6 > 12",201,47,12)
  mid(210,58,"READY",13)
 else
  flower(3,4,21,44) mid(21,59,"MATURE",11)
  txt("+",39,43,15)
  flower(1,3,57,44) flower(1,3,106,44)
  link(57,106,43)
  mid(81,34,"SPIRA",15)
  mid(81,58,"FIRST LINK",12)
  arr(123,48)
  txt("BASE",137,34,15) txt("BONUS",137,45,11) txt("TOTAL",137,56,12)
  star(165,36,12) txt("6",172,34,15)
  star(165,47,12) txt("+6",172,45,11)
  star(165,58,12) txt("12",172,56,12)
  line(186,34,186,62,2)
  mid(210,35,"2ND LINK",15)
  star(202,48,12) txt("6",211,46,12)
  mid(210,57,"BASE ONLY",5)
 end
 copy={
 {"PRIME pays Roe. A mature HELIX boosts a SPIRA link.","Try this mix for 6 Roe. Have two SPIRA on day 5.","PLANT > species > pod. CIRC > feed HELIX.","S > pod > Z > species > Z. Repeat. X exits."},
 {"HELIX needs 19 Power and 4 nights to mature.","Link too soon and you miss the bonus for today.","INFO > HELIX. CIRC > aim at HELIX > RUN.","A > arrows to HELIX. X returns. Set gates. UP."},
 {"Aim only at two SPIRA differing in 2+ bits. Hit both.","Totals shown before storm damage at night.","H Q0. CX Q0 to Q1. Check 0000 + 0011. RUN.","Q0: Z. Hold X, left, release. UP runs."}}
 end
 local b=copy[i]
 txt(b[1],9,72,15) txt(b[2],9,81,15)
 rect(5,90,230,23,1)
 tag(8,92,"MOUSE",6) tag(8,102,"KEYS ",8)
 txt(b[3],38,94,15) txt(b[4],38,104,15)
 if lesson then
  ui.button(5,117,54,14,i==1 and "X TITLE" or "X PREV",2,15)
  mid(120,121,(st==4 and {"DAY 1  /  DAWN","AFTER 4 NIGHTS","HELIX MATURE"} or {"DAY 1  /  RUN 1","DAY 1  /  RUN 2","DAY 2  /  RUN 1"})[i],6)
  ui.button(181,117,54,14,(i<tour.done or tour.next) and "Z NEXT >" or "Z TRY >",accent,0)
 else
  ui.button(11,115,65,14,"X EXIT",2,15)
  ui.button(78,115,37,14,"< PREV",2,6)
  ui.button(117,115,37,14,"NEXT >",2,6)
  ui.button(157,115,70,14,"Z BACK",6,0)
 end
end
-- Inclusive B, A, S cutoffs for each course, shared across modes.
local cutoffs={{114,133,152},{220,280,340},{210,280,370},{330,420,500},{650,850,1000}}
local function seasonRank(j,total)
 local limits=cutoffs[j]
 local r=1
 while limits[r] and total>=limits[r] do r=r+1 end
 return r,limits[r]
end

local function medal(x,y,r,t,col)
 local glyph=({{15,16,16,16,16,16,15},{30,17,17,30,17,17,30},
               {14,17,17,31,17,17,17},{15,16,16,14,1,1,30}})[r]
 for dy=-14,14 do
  local w=math.min(12,30-math.abs(dy)*2)
  line(x-w,y+dy,x+w,y+dy,col)
  if math.abs(dy)<13 then
   line(x-w+1,y+dy,x+w-1,y+dy,1)
   pix(x-w+1,y+dy,3)
  end
 end
 for row,bits in ipairs(glyph) do
  for k=0,4 do
   if bits&(16>>k)~=0 then
    rect(x-5+2*k,y-9+2*row,2,2,math.abs(t-9-row-k)<2 and 15 or col)
   end
  end
 end
 if t<28 then
  for k=0,5 do
   local a=k*math.pi/3
   local d=14+t*.23
   local u,v=x+d*math.cos(a),y+d*math.sin(a)
   if t<14 then star(u,v,col) else pix(u,v,col) end
  end
 end
end

function ui.season()
 local j=option
 local c=courses[j]
 local early=day<days
 local action=early and "RETRY" or guided and j<5 and "STAGE "..courses[j+1].id.." >" or "TITLE"
 local function mid(x,y,s,col) txt(s,x-#s*2,y,col) end
 cls(0)
 rect(0,0,240,14,1)
 txt(stats.report and "FARM REPORT" or "SEASON RESULT",6,5,15)
 mid(120,5,c.id.."  "..c.name,6)
 txt("DAY "..day.."/"..days,199,5,15)
 if stats.report then
 local a,b,e=stats.spira,stats.helix,stats.extra
 local l,r,loss=stats.links,stats.resonance,stats.loss
 txt("PHOTON SOURCES",7,19,15)
 star(205,21,12) txt(score,230-4*#tostring(score),19,12)
 local rows=(stage==0 and 1 or 3)+(stage==4 and 1 or 0)+(e>0 and 1 or 0)
 local pos=0
 local function row(name,num,rate,ink)
  local n=num*rate
  local y=28+pos*(stage==0 and 16 or 50)//rows
  pos=pos+1
  local h=28+pos*(stage==0 and 16 or 50)//rows-y-1
  rect(6,y,228,h,1)
  local yy=y+(h-5)//2
  txt(name,9,yy,ink) txt(num.." x "..rate,79,yy,15)
  rect(113,yy,89,4,2) rect(113,yy,math.floor(89*n/math.max(1,score+loss)+.5),4,ink)
  txt(n,230-#tostring(n)*4,yy,12)
 end
 row("SPIRA",a,19,15)
 if stage==0 then
  for k=1,8 do
   local x=k*28-6
   if k<=a then flower(1,4,x,58) else rectb(x-9,48,19,20,2) end
   rect(x-8,71,16,1,k<=a and 6 or 2)
  end
  mid(120,79,a.." OF 8 SPIRA HARVESTED",6)
 else
  row("HELIX",b,19,11)
  if e>0 then row("HELIX REBLOOM",e,11,9) end
  row("BELL LINK",l,6,8)
  if stage==4 then row("HELIX RESONANCE",r,6,12) end
  if stage>=3 then
   txt("LINK STORM LOSS",9,80,9) txt("-"..loss,79,80,9)
   local z=l*6+r*6
   txt("LINK NET",117,80,15)
   local net=z.." - "..loss.." = "..(z-loss)
   txt(net,230-#net*4,80,12)
  elseif stage==2 then
   gem(11,81,13) txt("PRIME",18,79,13) txt((stats.roe//4).." x 4 ROE",79,79,15)
   txt("PLANTED",156,79,15) txt(stats.planted,219,79,13)
  else
   txt("LINKED RUNS",9,79,8)
   for k=1,stats.runs do rect(79+(k-1)*7,79,5,5,k<=l and 8 or 2) end
   txt(l.." / "..stats.runs,201,79,15)
  end
 end
 line(6,88,233,88,2)
 local efficiency=math.floor(100*stats.used/math.max(1,16*stats.runs)+.5).."%"
 local vals={a+b+e,stage<2 and stats.runs or stats.roe,stage>=3 and stats.saved or efficiency,stats.peak.." / "..N}
 for k,n in ipairs({"HARVEST",stage<2 and "RUNS" or "ROE GAIN",stage>=3 and "SHIELD SAVED" or "POWER EFF.","PEAK ACTIVE"}) do
  local x=32+(k-1)*58
  mid(x,92,n,k==3 and stage>=3 and 8 or 15)
  if k==1 then star(x-10,103,12) elseif k==2 and stage>=2 then gem(x-10,103,13) elseif k==3 then bolt(x-12,101) end
  mid(x+2,101,tostring(vals[k]),({12,13,6,15})[k])
 end
 if stats.bonus>0 then mid(90,109,"REBLOOM +"..stats.bonus,8) end
 ui.button(6,117,76,14,"X  RESULT",2,15)
 mid(120,121,"2 / 2",15)
 ui.button(155,117,79,14,"Z  "..action,6,0)
 return
 end
 local f=tick-stats.start
 local function platform(x,y,w)
  for j=0,10 do
   local a=w-j*2
   line(x-a,y+j,x+a,y+j,j==0 and 3 or j<3 and 2 or 1)
   if j>4 then pix(x-a,y+j,3) end
  end
  line(x-w+3,y,x+w-3,y,6)
  line(x-4,y+10,x+4,y+10,3)
  pix(x,y+11,6)
 end

  for j=1,52 do
   local x=j*71%240 local y=15+(j*17+j*j*5)%67
   if math.abs(x-120)>48 then pix(x,y,(j*9+f)%80<9 and 15 or 2) end
  end
  for x=0,239 do
   local y=math.floor(28+5*math.sin(x/18+f/43)+2*math.cos(x/7-f/35))
   if x<72 or x>=168 then
    for d=-9,6 do
     local edge=math.abs(x-120)-48
     if (d>-4 or x%3==0) and (edge>14 or (x*7+d*3)%15<edge) then pix(x,y+d,(d==0 and 6 or d==-1 and 13 or math.abs(d)<3 and 3 or math.abs(d)<5 and 2 or 1)) end
    end
   end
  end
  for _,x in ipairs({35,204}) do
   platform(x,79,29)
   line(x-15,80,x+15,80,7)
  end
  flower(1,4,22,66) flower(stage>=1 and 3 or 1,4,48,66)
  flower(stage>=2 and 4 or 1,4,191,66) flower(stage>=3 and 2 or stage>=1 and 3 or 1,4,217,66)
  for k,x in ipairs({22,48,191,217}) do
   local t=(f+11*k)%54
   local y=46-t*.38
   local u=x+math.sin(t*.12+k)*3
   if t<20 then star(u,y,12) elseif t<42 then token(u,y,12) else pix(u,y,11) end
   if f>8 and f<93 then
    local p=(f+8*k)%32/32
    local xx=x+(120-x)*p
    local yy=57-20*math.sin(p*3.14)-9*p
    if math.abs(xx-120)>31 then token(xx,yy,12) end
   end
  end
  mid(120,22,early and "SEASON ENDED" or "SEASON COMPLETE",early and 11 or 13)
  local u=math.min(1,math.max(0,(f-10)/79))
  local sc=tostring(score-math.ceil(score*(1-u)^2))
  local r,target=seasonRank(j,score)
  local col=({5,13,8,12})[r]
  local slide=math.max(0,math.min(1,(f-89)/14))
  local xx=math.floor(122-8*#sc-17*slide)
  print(sc,xx,40,3,true,4,true)
  print(sc,xx,38,f>=89 and f<96 and 15 or 12,true,4,true)
  if f<89 then
   star(xx-10,47,12) star(xx+16*#sc+6,47,12)
  else
   medal(155,math.floor(47-8*(1-slide)^2),r,f-89,col)
  end
  mid(120,65,"COHERENT PHOTON",12)
  if f>=94 then
  if bestTick then
  for h=0,1 do
   for k=0,10 do
    local t=f-94-k%3*3
    if t>=0 and t<48 then
     local x=120+(2*h-1)*(43+t*(.4+(k%4)*.25))
     local y=86-t*(k*.18)+.025*t*t
     if y<98 and y>38 then
      if k%4==0 and t<25 then star(x,y,12) else pix(x,y,t<26 and 12 or 11) end
     end
    end
   end
  end
  end
  rect(79,74,82,10,bestTick and f<104 and 12 or 2)
  mid(120,77,(bestTick and "NEW BEST   " or "BEST   ")..pmem(bestSlot()),bestTick and f<104 and 0 or 15)
  if f>=110 then
   if target then
    local nextGrade=({"B","A","S"})[r]
    mid(120,89,"NEXT "..nextGrade.." "..target.."   +"..(target-score),15)
   else
    mid(120,89,"MAX RANK",12)
    star(96,91,12) star(144,91,12)
   end
  end
  end
  line(6,99,233,99,2)
  txt(guided and "GUIDED TOUR" or "FREE PLAY",7,106,6)
  mid(120,106,"1 / 2",15)
  local hint=early and "NO ROE / EMPTY FIELD" or "NEXT  "..action
  txt(hint,234-#hint*4,106,15)
  ui.button(6,117,64,14,"X  TITLE",2,15)
  ui.button(74,117,160,14,"Z  FARM REPORT  >",12,0)

end

local function draw()
 if menu then showMenu() return end
 if over then ui.season() return end
 cls(0)
 local dark=frame>=163 or over
 sky(dark and 4 or 1)
 fieldArt()
 if frame>=142 or dark then nightfx() end
 local main=readouts()
 label("DAY "..day.."/"..days,2,2) label(dark and "NIGHT" or frame>=73 and "DUSK" or frame==0 and (run==1 and "DAWN" or "NOON") or run==1 and "AM" or "PM",41,2,9)
 star(65,4,12) label("PHOTON "..score,70,2,12) gem(135,4,13) label("ROE "..roe,140,2,13)
 if frame>=73 and frame<163 then
 for _,f in ipairs(ship) do
 local u=(frame-f.start)/34
 if u>=0 and u<1 then
 local x,b=point(f.o.a) x=x-16 local y=b-14 local prime=f.o.t==4 local d=prime and 135 or 65
 local c=f.extra and (prime and 8 or 9) or (prime and 13 or 12)
 for i=3,0,-1 do local z=math.max(0,u-.025*i) local xx=x+(d-x)*z+12*math.sin(z*math.pi) local yy=y+(4-y)*z
 if f.extra and i>0 then pix(xx+((i+tick//4)%3-1)*2,yy+i,i==3 and 5 or c) end
 if i==0 then token(xx,yy,c) else pix(xx,yy,i==3 and 5 or c) end end
 end end end
 bellPhotons()
 if Q==3 and not over then
  rect(0,83,168,53,0)
  label(stage==0 and "SPIRA   16 POWER + 2 NIGHTS = 19" or "HELIX   19 POWER + 4 NIGHTS = 19 x2",6,88,12)
  label(stage==0 and "TALL 1   SHORT 0    Q2 Q1 Q0" or "H + CX   LINK TWO SPIRA FOR +6",6,98,15)
  label("ORANGE AGE    CYAN POWER",6,108,6)
  label(ui.pointer and "CLICK GATE THEN CELL   INFO GUIDE" or "UP RUN   A FIELD   S GUIDE",6,119,15)
 end
 if frame==0 and not over then ui.panel() else sidebar(main) end

 if sub=="seed" then
 rect(169,13,71,69,1)
 label("CHOOSE SEED",173,15,6)
 for j=1,4 do if stage~=2 or j~=2 then label((j==kind and ">" or " ")..names[j].." "..cost[j].."R",171,14+10*j,j==kind and 12 or clr[j]) end end
 label(lvl[kind][4].."PWR "..nights[kind].."N",173,64)
 label(roe<cost[kind] and "NEED ROE" or ({"19 PHOTON x1","SHIELD 2/3/4","19 PHOTON x2","4 ROE x2"})[kind],173,74,roe<cost[kind] and 10 or 6)
 elseif sub=="reclaim" then
 rect(169,14,71,68,1) label("RECLAIM AXON?",172,23,12) label(at(sel).s==4 and "+1 ROE" or "NO REFUND",173,37,6) ui.button(170,57,33,17,"Z YES",12,0) ui.button(204,57,35,17,"X BACK",2,15)
 elseif sub=="help" or sub=="lesson" then help()
 elseif sub=="quit" then
  rect(38,49,164,35,0) rectb(38,49,164,35,9)
  label("END THIS SEASON?",85,56,15) ui.button(42,66,77,15,"Z TITLE",9,0) ui.button(121,66,77,15,"X RESUME",2,15)
 end

end

-- INCLUDE SCORE
-- The tracker advances once per TIC. SFX voices are shared across cues.
local bgm={volume=0, clocks={}, current=nil}
function bgm.step()
 local wanted=guided and stage+3 or 1
 if menu then
  if bgm.option and option~=bgm.option then bgm.preview=true end
  bgm.option=option
  wanted=bgm.preview and option+2 or 2
 else
  bgm.option=nil bgm.preview=false
 end
 if wanted~=bgm.target then bgm.target=wanted bgm.wait=12 end
 if not bgm.current then bgm.current=wanted end
 if wanted==bgm.current or bgm.wait>0 then
  bgm.wait=math.max(0,bgm.wait-1)
  bgm.volume=math.min(30,bgm.volume+1)
 else
  bgm.volume=math.max(0,bgm.volume-1)
  if bgm.volume==0 then
   for ch=0,3 do sfx(-1,0,0,ch) end
   bgm.current=wanted
  end
 end
 -- TIC-80 has already synthesized this frame's voice registers.
 -- Scale both stereo nibbles before the mixer latches them.
 if bgm.volume<30 then
  for ch=0,3 do
   local addr=0x14000+ch
   local v=((peek(addr)&15)*bgm.volume+15)//30
   poke(addr,v*17)
  end
 end
 local song=scoreBank[bgm.current]
 local clock=bgm.clocks[bgm.current]
 if not clock then clock={f=0,i=song.first} bgm.clocks[bgm.current]=clock end
 while theme[clock.i] and theme[clock.i][1]==song.start+clock.f do
  local n=theme[clock.i]
  sfx(n[2],n[3],math.min(n[4],song.frames-clock.f),n[5],n[6])
  clock.i=clock.i+1
 end
 clock.f=clock.f+1
 if clock.f==song.frames then clock.f=0 clock.i=song.first end
end

function BOOT()
 for i=0,47 do poke(0x3fc0+i,tonumber(palette:sub(2*i+1,2*i+2),16)) end
 option=math.max(1,math.min(5,pmem(2))) math.randomseed(tstamp())
end
function TIC()
 tick=tick+1 input() bgm.step() draw()
 if ui.pointer and (menu or over or frame==0) then
  local x,y=ui.x,ui.y
  tri(x,y,x,y+6,x+5,y+5,4)
  tri(x,y,x,y+4,x+4,y+4,15)
  line(x+2,y+4,x+4,y+7,15)
 end
end
