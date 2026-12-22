-- Fixed PICO-8 font. Wrap once, reveal by offset, draw without reading input.
function qa_say(s,text,passive)
 -- A registered @digit occupies one reveal step and one 8px cell.
 if s.icon then
  local out,i="",1
  while i<=#text do
   local ch=sub(text,i,i)
   local k=ord(text,i+1)
   if ch=="@" and k and k>=48 and k<=57 then
    ch=chr(k-32)
    i+=1
   end
   out..=ch
   i+=1
  end
  text=out
 end
 local w=s.w-4-(s.size and s.size+4 or 0)
 local rows=(s.h-2)\8
 assert(w>=16 and rows>0 and #text>0)
 local pages,lines={},{}
 local i=1
 while i<=#text do
  local j,space,limit=i,nil,w
  if not passive and #lines==rows-1 then limit-=8 end
  while j<=#text do
   local ch=sub(text,j,j)
   if ch==" " then space=j end
   limit-=(ord(ch)>=128 or s.icon and ord(ch)<26) and 8 or 4
   if limit<0 then break end
   j+=1
  end
  if space and limit<0 then j=space end
  add(lines,sub(text,i,j-1))
  i=j
  while sub(text,i,i)==" " do i+=1 end
  if #lines==rows or i>#text then
   add(pages,lines)
   lines={}
  end
 end
 assert(not passive or #pages==1)
 return {s=s,p=pages,row=1,col=0,wait=0,ready=passive,passive=passive}
end

-- confirm is a fresh edge supplied by the owner. true once per finished queue.
function qa_read(d,confirm)
 if d.passive or not d.p[1] then return end
 local line,s=d.p[1][d.row],d.s
 if confirm then
  if d.ready then
   deli(d.p,1)
   if s.nextfx then sfx(s.nextfx) end
   d.row,d.col,d.wait,d.ready=1,0,0,false
   return not d.p[1]
  end
  d.ready=true
 elseif d.wait>0 then
  d.wait-=1
 elseif d.col<#line then
  d.col+=1
  local ch=sub(line,d.col,d.col)
  if ch=="." then d.wait=5 end
  if ch!=" " and s.voice then sfx(s.voice) end
 elseif d.row==#d.p[1] then
  d.ready=true
 else
  d.row+=1
  d.col=0
 end
end

function qa_box(d)
 local s,lines=d.s,d.p[1]
 if not lines then return end
 local x,y,n=s.x+2,s.y+3,s.size
 local r,b=s.x+s.w-1,s.y+s.h-1
 rectfill(s.x,s.y,r,b,s.bg)
 rect(s.x,s.y,r,b,s.edge)
 -- Optional paired portraits sit above the box. Passive prompts stay clear.
 if s.faces and not d.passive then
  for i,id in ipairs(s.faces) do
   local on=i==(s.speaker or 1)
   local a=s.x+(i-1)*s.offset
   local top=s.y-(on and 36 or 35)
   rectfill(a,top,a+35,s.y-1,s.bg)
   rect(a,top,a+35,s.y,on and s.lit or s.dim)
   if not on then pal(split(s.shade)) end
   spr(id,a+2,top+2,4,4)
   pal()
   if on then line(a+1,s.y,a+34,s.y,s.bg) end
  end
 end
 if n then
  spr(s.face,s.right and r-n-1 or x,s.y+(s.h-n)\2,n/8,n/8)
  if s.right then r-=n+4 else x+=n+4 end
 end
 for i=1,d.ready and #lines or d.row do
  local row=not d.ready and i==d.row and sub(lines[i],1,d.col) or lines[i]
  if s.icon then
   local px=x
   for j=1,#row do
    local k=ord(row,j)
    if k>=16 and k<26 then
     s.icon(k-16,px,y)
     px+=8
    else
     px=print(sub(row,j,j),px,y,s.ink)
    end
   end
  else
   print(row,x,y,s.ink)
  end
  y+=8
 end
 if d.ready and not d.passive then
  print("🅾️",r-9,b-8,s.ink)
 end
end
