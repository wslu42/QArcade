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
  assert(over and pmem(10+s)==score) draw()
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

function TIC()
 local ok,msg=pcall(seasonTest)
 trace(ok and "PASS_FARMER" or tostring(msg))
 exit()
end
