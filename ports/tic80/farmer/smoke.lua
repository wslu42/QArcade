-- Native-only smoke cartridge. Keep test saves in memory.
local mem={}
function pmem(i,v) if v then mem[i]=v end return mem[i] or 0 end
local function seasonTest()
 math.randomseed(143)
 draw()
 for s=0,4 do
  option=s+1 init() focus("lesson") draw() focus("grid")
  assert(#addr==N and #gates==layers and #L==(s<2 and 8 or 0))
  local g=0
  for _,v in ipairs(weather) do if v>0 then g=g+1 end end
  assert(g==(s==4 and 10 or s==3 and 5 or 0))
  if s>=2 then
   for i,t in ipairs({1,3,4,1}) do L[i]=fresh(i-1,t) end
   if s>=3 then L[5]=fresh(4,2) end
  end
  for d=1,days do
   assert(day==d and not over)
   for r=1,2 do
    assert(run==r)
    if s==1 then assert(#L==8) end
    clear() gate(1,0,"H") gate(2,0,"C",1)
    if s==0 and r==2 then clear() end
    prob() draw() measure()
    local sum=0
    for i=0,N-1 do sum=sum+counts[i] end
    assert(sum==16)
    repeat tick=tick+1 progress()
     if frame==45 or frame==120 or frame==221 or frame==282 or frame==360 then draw() end
    until frame==0
   end
  end
  assert(over and pmem(10+s)==score)
  assert(score==19*(stats.spira+stats.helix)+11*stats.extra+6*(stats.links+stats.resonance)-stats.loss)
  assert(stats.runs==2*days)
  draw() tick=tick+110 draw() stats.report=true draw()
 end
 -- Two links on the same endpoints with a mature Helix.
 for _,s in ipairs({3,4}) do
  for _,ready in ipairs({true,false}) do
   option=s+1 init() focus("grid") weather[1]=4
   L={fresh(0,1),fresh(1,1),fresh(2,3)}
   L[3].e=19 L[3].age=ready and 4 or 0 advance(L[3])
   for r=1,2 do
    if r==2 then L[3].age=4 advance(L[3]) end
    addr[1],addr[2]=0,3
    for i=3,16 do addr[i]=i==3 and 1 or i==4 and 2 or i-1 end
    wire(0,3) measure()
    repeat tick=tick+1 progress()
     if frame==54 or frame==202 or frame==242 then draw() end
    until frame==0
   end
   assert(score==19+4+((s==4 and ready) and 6 or 0),"first Link only")
  end
 end
 option=2 init() L[1].e=16 L[1].age=2 advance(L[1])
 dusk() frame=79 payout() frame=113 payout()
 assert(score==19 and L[1].out)
 finish() assert(#L==8 and L[1].e==0 and L[1].age==0)
end

-- Replay input through the production polling path, including button releases.
local function pointerTest()
 local mx,my,ml,mr=-1,-1,false,false
 local keys={}
 function mouse() return mx,my,ml,false,mr end
 function btn(i) return keys[i] or false end
 function btnp(i) return btn(i) end
 local function step()
  tick=tick+1 input()
 end
 local function click(x,y,right)
  mx,my,ml,mr=x,y,not right,right or false
  step() ml=false mr=false step()
 end
 local function key(i)
  keys[i]=true step() keys[i]=false step()
 end
 local function runDay()
  for r=1,2 do
   click(200,128)
   assert(ui.scan>0 and frame==0,"scan before shots")
   local seen={}
   while ui.scan>0 do
    local d=(ui.scan-1)//6+1
    if not seen[d] then draw() seen[d]=true end
    step()
   end
   assert(seen[layers+1] and frame==1)
   while frame>0 do step() end
   while sub=="lesson" do
    draw() click(190,120)
   end
   if r==1 and day==1 then
    click(204,33) click(181,49) assert(not ui.seed)
    click(182,31)
   end
  end
 end
 menu=true guided=true option=1
 click(54,67) click(70,129)
 for s=0,4 do
  assert(stage==s and sub=="lesson" and not menu)
  draw() click(190,120)
  assert(sub=="grid")
  click(177,45) click(229,107)
  assert(gates[1][1].k=="H")
  click(210,45) click(229,97) click(201,97,true)
  assert(not ui.control and #gates[2]==0 and budget()==1)
  click(210,45) click(229,97) click(201,87)
  assert(ui.control==0 and #gates[2]==0)
  click(201,97)
  assert(gates[2][1].r==2 and P[5]>.49)
  click(210,45) click(229,87) click(229,107,true)
  assert(not ui.control and #gates[1]==1)
  click(215,97,true) assert(#gates[2]==0 and P[1]>.49)
  click(229,107,true) assert(#gates[1]==0 and budget()==0 and P[0]>.99)
  click(229,107,true) assert(#gates[1]==0)
  click(177,45) click(229,107)
  click(210,45) click(229,97) click(201,97)
  click(228,45) assert(ui.kb and not ui.tool)
  click(228,45) assert(not ui.kb)
  click(215,97,true)
  assert(#gates[2]==0 and #gates[1]==1)
  click(203,29) draw()
  if s<2 then
   click(185,46) assert(not ui.seed)
  else
   click(200,73)
   for i=0,5 do
    tick=ui.selectedAt+i*60 draw()
    assert(pix(199+7*(i%5),83)==clr[3])
   end
   click(28,39,true)
   assert(not ui.seed and #L==0 and sub=="place")
   click(28,39,true) assert(sub=="grid")
   click(203,29)
   click(200,73) click(28,39) click(28,39) click(68,39)
   assert(#L==2 and roe==courses[option].roe-4)
   click(68,39,true) click(191,121)
   if s==2 then assert(not ui.seed)
   else
    click(107,39) assert(at(3).t==2)
    click(222,30) click(107,39)
    mx=151 step() assert(sel==3 and ui.pin)
    click(201,129) assert(sub=="reclaim")
    click(186,62,true) assert(sub=="field" and not at(3).out)
    click(201,129) click(186,62) assert(at(3).out)
   end
  end
  click(182,31)
  for d=1,days do
   assert(day==d)
   runDay()

  end
  assert(over) draw()
  click(165,124) assert(stats.report) draw()
  click(40,124,true) assert(not stats.report)
  click(165,124) click(189,124)
 end
 assert(menu)
 click(74,54) click(42,67) click(72,129)
 assert(not guided and sub=="grid")
 click(158,18) assert(sub=="grid")
 click(158,18,true) assert(sub=="quit")
 click(158,18,true) assert(sub=="grid")
 click(203,29) click(181,30) click(158,18,true) assert(sub=="place")
 click(158,18,true) assert(sub=="grid")
 click(28,39,true) assert(sub=="grid")
 click(225,31) click(221,129) click(10,10,true) assert(sub=="field")
 click(10,10,true) assert(sub=="grid")
 click(225,31) click(221,129) assert(sub=="help") click(47,122) click(75,72)
 assert(menu)
 key(4) assert(menu and not ui.kb)
 click(182,111) assert(not ui.kb)
 keys[4]=true keys[5]=true step() step()
 keys[5]=false step() keys[4]=false step()
 assert(ui.kb and menu)
 key(4) key(4)
 assert(budget()==1)
 keys[5]=true step() key(2) keys[5]=false step()
 assert(gates[2][1].r==1)
 key(1) assert(#gates[1]==0 and #gates[2]==0)
 click(228,45) key(0) key(4)
 assert(ui.scan==0 and budget()==0 and not ui.kb)
 click(228,45) key(7) assert(sub=="help")
 key(4) key(0) assert(ui.scan>0 and ui.kb)
 while ui.scan>0 or frame>0 do step() end
 option=3 guided=false init() day=3 roe=0 finish()
 assert(over and not stats.report)
 key(4) assert(stats.report) draw()
 key(5) assert(not stats.report and over)
 key(4) key(4) assert(not over and day==1 and roe==8 and not guided)
 day=days finish()
 key(4) key(4) assert(menu)
 guided=true option=4 init() day=days finish()
 key(4) key(4) assert(stage==4 and sub=="lesson")
 guided=false option=4 init() roe=0 finish()
 click(122,125) click(203,124) assert(not over and day==1)
 day=days finish() click(30,125) assert(menu)
end


local function endTest()
 guided=true option=3 init() focus("grid")
 pmem(2,3) pmem(12,100)
 day=7 run=2 roe=0 score=138 weather[day]=0
 for i=1,2 do
  local o=fresh(i-1,1)
  o.e=16 o.age=2 advance(o) L[i]=o
 end
 pending={{0,1,value=6,born=tick}} links=pending
 frame=72
 repeat tick=tick+1 progress() until frame==0
 assert(over and day==7 and #L==0 and score==182 and pmem(12)==182 and pmem(2)==3)
 draw() ui.resultAction(false) draw() ui.resultAction(false)
 assert(not over and day==1 and option==3 and roe==8)
 roe=0 score=7 finish()
 assert(over and pmem(12)==182)
 init() finish() assert(not over and day==2)
 option=4 init() roe=0 L={fresh(0,2)} finish()
 assert(not over and day==2)
 L[1].out=true finish() assert(over)
 option=2 init()
 for _,o in ipairs(L) do o.out=true end
 assert(not seasonEnds()) finish() assert(not over and #L==8)
 option=3 init() day=days roe=0 finish()
 assert(over and pmem(2)==4)
end

local function demandTest()
 option=1 init() focus("grid")
 L[2].age=2
 L[3].e=16
 for _,t in ipairs({0,179,180,359,360}) do
  tick=t draw()
  for i=0,2 do
   local x,b=point(i)
   local power=i==1 or (i==0 and t%360<180)
   assert(pix(x-16,b-9)==(power and 6 or 11),"demand "..i.." tick "..t)
  end
 end
end

local function lessonTest()
 guided=true
 for s=0,4 do
  option=s+1 ui.start()
  assert(sub=="lesson" and tour.page==1)
  for j=1,3 do tour.page=j draw() end
  if s==3 then assert(weather[1]==3 and weather[2]==2) end
  if s==2 then L={fresh(7,4)} end
  if s==3 then L={fresh(7,2),fresh(6,3)} L[1].sent=16 end
  if s==4 then
   L={fresh(1,3),fresh(3,1),fresh(5,1)}
   day=5 L[1].age=4 L[1].e=19 advance(L[1])
  else run=2 end
  remap() tour.begin()
  assert(tour.page==2)
  if s==1 then
   assert(addr[4]==0 and addr[3]==5)
   day=2 run=1 remap() tour.begin()
   assert(addr[4]==1 and addr[3]==2)
  elseif s==2 then assert(addr[8]==1)
  elseif s==3 then assert(addr[7]==1)
  elseif s==4 then
   tour.nav(false)
   assert(tour.page==3 and addr[6]==0 and addr[4]==3)
   tour.nav(false) tour.begin() assert(sub=="grid")
  end
  local seen={}
  for _,id in ipairs(addr) do assert(not seen[id]) seen[id]=true end
  guided=false ui.start() assert(sub=="grid")
  run=2 tour.begin() assert(sub=="grid" and tour.done==0)
  guided=true
 end
end

-- Exercise the previous night's cached geometry through the next dusk.
local function shieldFade(test,capture)
 guided=false option=5 math.randomseed(42) ui.start()
 day=6 weather[6]=0 weather[7]=4
 local function add(i,t,e)
  local o=fresh(i,t) L[#L+1]=o o.e=e o.age=nights[t] advance(o)
 end
 if test~=2 then add(5,2,16) end
 if test==4 then add(7,2,16) end
 for _,i in ipairs({0,1,3,4,6,9,11,12,14}) do add(i,i%2==0 and 4 or 3,14) end
 dusk() midnight() frame=260 draw()
 local old=surface
 if capture then capture(0) end
 finish()
 if test==1 or test==4 then
  sel=5 ui.confirmReclaim() assert(at(5).out)
 else
  assert(ui.plant(test==2 and 5 or 7,2))
 end
 pin(at(0),0) measure()
 repeat progress() until frame==0
 local grow=test==2 and 5 or test==3 and 7
 if grow then
  pin(at(grow),0) pin(at(14),1) wire(0,1)
  for seed=1,100 do
   math.randomseed(seed) measure()
   if counts[grow]==8 then break end
   hb=hb+1
  end
  assert(counts[grow]==8)
 else pin(at(14),0) measure() end
 local cache
 while frame<282 do
  progress() tick=tick+1
  if frame>=73 and (capture or frame>=142 and frame<=164) then
   draw()
   if frame>=142 then
    if not cache then cache=surface end
    assert(surface~=old and surface==cache,"stale shield or rebuild during fade")
    for i=0,15 do
     local x,y=point(i)
     local a=test==3 and 4 or test==2 and 2 or 0
     local b=test==3 and 2 or test==4 and 4 or 0
     local v=math.max(near(i,5) and a or 0,near(i,7) and b or 0)
     local visible=v>0 or i==5 and a>0 or i==7 and b>0
     assert((surface.map[(y-8)*256+x] or false)==visible,"wrong shield footprint")
     if frame>=163 then assert(storm[i]==v) end
    end
   end
   if capture then capture(frame) end
  end
 end
end

-- A zero-Roe farm with two mature AXON can restart its PRIME supply.
local function recoveryTest()
 guided=false option=5 init() day=11 score=296 roe=0
 for _,i in ipairs({7,9}) do
  local o=fresh(i,2)
  o.e=16 o.age=3 advance(o) L[#L+1]=o
 end
 assert(not seasonEnds())
 for _,i in ipairs({7,9}) do sel=i ui.confirmReclaim() end
 assert(roe==2 and not ui.plant(7,4) and ui.plant(0,4))
 assert(roe==0 and not seasonEnds())
 finish()
 assert(not over and #L==1 and at(0).t==4 and score==296)
end

local function bestTest()
 mem={}
 for i=1,5 do
  option=i guided=true
  pmem(9+i,100+i)
  assert(pmem(bestSlot())==100+i)
  guided=false
  assert(pmem(bestSlot())==0)
  init() day=days score=10+i finish()
  assert(bestTick and pmem(14+i)==10+i) draw()
  init() day=days score=10+i finish()
  assert(not bestTick)
  guided=true init() day=days score=20 finish()
  assert(not bestTick and pmem(bestSlot())==100+i)
 end
 option=4 guided=false init() day=7 roe=0 score=182 finish()
 assert(over and bestTick and pmem(18)==182 and pmem(13)==104)
 guided=true init() day=days score=372 finish()
 assert(bestTick and pmem(13)==372 and pmem(18)==182)
 BOOT()
 for i=1,5 do
  option=i guided=true assert(pmem(bestSlot())==(i==4 and 372 or 100+i))
  guided=false assert(pmem(bestSlot())==(i==4 and 182 or 10+i))
 end
end

local function reportTest()
 option=5 guided=true init() day=days run=2 weather[day]=4
 local function plant(i,t,e,n)
  local o=fresh(i,t)
  o.e=e o.age=nights[t] o.n=n or 0 o.re=n==2
  advance(o) L[#L+1]=o
 end
 plant(5,2,16) plant(1,3,3) plant(4,1,9) plant(7,4,10)
 plant(0,3,19,2) plant(10,4,32,2)
 pending={{4,6,value=12},{4,6,value=6}}
 frame=72
 repeat progress() until frame==0
 assert(over and score==21 and stats.loss==8 and stats.resonance==1)
 assert(stats.saved==8 and stats.extra==1 and stats.bonus==1 and stats.roe==1)
 stats.report=true draw()
 init() assert(stats.saved==0 and stats.extra==0 and stats.bonus==0)
end

local function rankTest()
 for i,limits in ipairs({{114,133,152},{220,280,340},{210,280,370},{330,420,500},{650,850,1000}}) do
  for r,v in ipairs(limits) do
   local a,b=seasonRank(i,v-1)
   assert(a==r and b==v)
   a,b=seasonRank(i,v)
   assert(a==r+1 and b==limits[r+1])
  end
 end
 for _,mode in ipairs({false,true}) do
  option=4 guided=mode init()
  over=true day=3 score=372 stats.start=tick-160
  draw()
  assert(seasonRank(option,score)==2)
 end
end

local function audioTest()
 local original=sfx
 local count=0
 sfx=function(id,pitch,duration,ch,v)
  if id<0 then return end
  local n=theme[scoreBank[bgm.current].first+count]
  assert(id==n[2] and pitch==n[3] and ch==n[5] and v==n[6])
  assert(id<2 and v>=1 and v<=15 and ch>=0 and ch<=3)
  assert(duration>0 and pitch>=0 and pitch<96)
  count=count+1
 end
 for j,song in ipairs(scoreBank) do
  menu=j==2 guided=j~=1 stage=math.max(0,j-3) option=1
  sub="lesson"
  bgm.current=nil bgm.clocks={} count=0
  assert(song.frames==(j==1 and 9604 or 1715))
  for i=1,song.frames do
   if i==50 then sub="grid" elseif i==100 then sub="help" end
   bgm.step()
  end
  local after=theme[song.first+count]
  assert(count>0 and (not after or after[1]>=song.start+song.frames))
  assert(bgm.current==j and bgm.clocks[j].f==0 and bgm.clocks[j].i==song.first)
 end
 sfx=function() end
 menu=true option=1
 for i=1,75 do bgm.step() end
 assert(bgm.current==2)
 for _,opt in ipairs({2,3,4,5,1}) do
  option=opt
  for i=1,75 do bgm.step() end
  assert(bgm.current==opt+2)
 end
 menu=false guided=false
 for stageId=0,4 do
  stage=stageId
  for i=1,75 do bgm.step() end
  assert(bgm.current==1 and bgm.volume==30)
 end
 sfx=original
end

function TIC()
 local ok,msg=pcall(function() seasonTest() pointerTest() endTest() demandTest() lessonTest() for i=1,4 do shieldFade(i) end recoveryTest() bestTest() reportTest() rankTest() audioTest() end)
 trace(ok and "PASS_FARMER" or tostring(msg))
 exit()
end
