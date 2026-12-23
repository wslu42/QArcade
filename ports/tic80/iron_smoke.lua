local function check_iron()
 start_round()
 waiting=false
 local checked=0
 for a=0,6 do
  for b=a+1,7 do
   local k=distance(a,b)*2
   if k>=4 then
    ores={}
    for _,h in ipairs({a,b}) do
     ores[h]={kind=k,id=k//2+1,flip=h==b,until_tick=9999}
    end
    local path=route(a,b)
    assert(#path>40 and abs(path[1][1]-mx(a))<=6,"link start")
    assert(abs(path[#path][1]-mx(b))<=7,"link end")
    local function sample(t)
     tick=t
     field()
     local digest=0
     for _,v in ipairs(path) do
      digest=(digest*17+pix(X+v[1],Y+v[2]))%65521
     end
     return digest
    end
    assert(sample(1)~=sample(10),"motion")
    checked=checked+1
   end
  end
 end
 assert(checked==16,"coverage")
 for p=1,2 do
  for mode=1,6 do
   start_round()
   waiting=false
   ores={}
   local k=({1,2,4,6,0,0})[mode]
   local b=({0,1,3,7,2,3})[mode]
   local id=({0,2,3,4,0,0})[mode]
   local c=blank_counts()
   ores[0]={kind=k==0 and 1 or k,id=id,until_tick=9999}
   c["000"]=16
   if k==0 then
    for i=1,b+1 do c[states[i]]=4 end
    c["000"]=16-b*4
   elseif b>0 then
    ores[b]={kind=k,id=k==2 and 5 or id,flip=k>=4,until_tick=9999}
    c["000"]=8 c[states[b+1]]=8
   end
   claim(p,c)
   assert(totals[p]==k,"score")
   local ghost
   for t=0,43 do
    if t%2==0 then settle() end
    field()
    draw_iron(t%2)
    if t==0 then assert((rocks[0]~=nil)==(k>0),"break") end
    if k==0 or t==0 then
     local patch=""
     for y=11,26 do for x=16,31 do
      patch=patch..string.format("%x",pix(X+x,Y+y))
     end end
     if k==0 and t<42 then
      ghost=ghost or patch
      assert(ghost==patch,"ghost moved")
     elseif k>0 then assert(patch:find(p==1 and "c" or "e"),"team") end
    end
   end
   assert(not next(rocks) and not next(swings),"cleanup")
  end
 end
 start_round()
 local c=blank_counts()
 c["000"]=16
 ores={[0]={kind=1,id=0,until_tick=9999}}
 claim(1,c) claim(2,c) settle()
 assert(totals[1]==1 and totals[2]==1 and #pending==1,"shared hit")
 claim(1,c) settle()
 assert(#swings==3 and totals[1]==1,"rapid resubmission")
 _draw()
 start_round()
 assert(not next(rocks) and not next(swings),"replay")
end
