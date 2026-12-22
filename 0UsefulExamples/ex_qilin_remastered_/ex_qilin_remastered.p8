--------- microqiskit ---------
-- math.p8
math = {}
math.pi = 3.14159
math.max = max
math.sqrt = sqrt
math.floor = flr
function math.random()
  return rnd(1)
end
function math.cos(theta)
  return cos(theta/(2*math.pi))
end
function math.sin(theta)
  return -sin(theta/(2*math.pi))
end
function math.randomseed(time)
end
os = {}
function os.time()
end
-------------------------------
------- microqiskit.lua -------
-- this code is part of qiskit.
-- copyright ibm 2020
math.randomseed(os.time())
function quantumcircuit ()

  local qc = {}

  local function set_registers (n,m)
    qc.num_qubits = n
    qc.num_clbits = m or 0
  end
  qc.set_registers = set_registers

  qc.data = {}

  function qc.initialize (ket)
    ket_copy = {}
    for j, amp in pairs(ket) do
      if type(amp)=="number" then
        ket_copy[j] = {amp, 0}
      else
        ket_copy[j] = {amp[0], amp[1]}
      end
    end
    qc.data = {{'init',ket_copy}}
  end

  function qc.add_circuit (qc2)
    qc.num_qubits = math.max(qc.num_qubits,qc2.num_qubits)
    qc.num_clbits = math.max(qc.num_clbits,qc2.num_clbits)
    for g, gate in pairs(qc2.data) do
      qc.data[#qc.data+1] = ( gate )
    end
  end

  function qc.x (q)
    qc.data[#qc.data+1] = ( {'x',q} )
  end

  function qc.rx (theta,q)
    qc.data[#qc.data+1] = ( {'rx',theta,q} )
  end

  function qc.h (q)
    qc.data[#qc.data+1] = ( {'h',q} )
  end

  function qc.cx (s,t)
    qc.data[#qc.data+1] = ( {'cx',s,t} )
  end

  function qc.measure (q,b)
    qc.data[#qc.data+1] = ( {'m',q,b} )
  end

  function qc.rz (theta,q)
    qc.h(q)
    qc.rx(theta,q)
    qc.h(q)
  end

  function qc.ry (theta,q)
    qc.rx(math.pi/2,q)
    qc.rz(theta,q)
    qc.rx(-math.pi/2,q)
  end

  function qc.z (q)
    qc.rz(math.pi,q)
  end

  function qc.y (q)
    qc.z(q)
    qc.x(q)
  end

  return qc

end
function simulate (qc, get, shots)

  if not shots then
    shots = 1024
  end

  function as_bits (num,bits)
    -- returns num converted to a bitstring of length bits
    -- adapted from https://stackoverflow.com/a/9080080/1225661
    local bitstring = {}
    for index = bits, 1, -1 do
        b = num - math.floor(num/2)*2
        num = math.floor((num - b) / 2)
        bitstring[index] = b
    end
    return bitstring
  end

  function get_out (j)
    raw_out = as_bits(j-1,qc.num_qubits)
    out = ""
    for b=0,qc.num_clbits-1 do
      if outputnum_clbitsap[b] then
        out = raw_out[qc.num_qubits-outputnum_clbitsap[b]]..out
      end
    end
    return out
  end


  ket = {}
  for j=1,2^qc.num_qubits do
    ket[j] = {0,0}
  end
  ket[1] = {1,0}

  outputnum_clbitsap = {}

  for g, gate in pairs(qc.data) do

    if gate[1]=='init' then

      for j, amp in pairs(gate[2]) do
          ket[j] = {amp[1], amp[2]}
      end

    elseif gate[1]=='m' then

      outputnum_clbitsap[gate[3]] = gate[2]

    elseif gate[1]=="x" or gate[1]=="rx" or gate[1]=="h" then

      j = gate[#gate]

      for i0=0,2^j-1 do
        for i1=0,2^(qc.num_qubits-j-1)-1 do
          b1=i0+2^(j+1)*i1 + 1
          b2=b1+2^j

          e = {{ket[b1][1],ket[b1][2]},{ket[b2][1],ket[b2][2]}}

          if gate[1]=="x" then
            ket[b1] = e[2]
            ket[b2] = e[1]
          elseif gate[1]=="rx" then
            theta = gate[2]
            ket[b1][1] = e[1][1]*math.cos(theta/2)+e[2][2]*math.sin(theta/2)
            ket[b1][2] = e[1][2]*math.cos(theta/2)-e[2][1]*math.sin(theta/2)
            ket[b2][1] = e[2][1]*math.cos(theta/2)+e[1][2]*math.sin(theta/2)
            ket[b2][2] = e[2][2]*math.cos(theta/2)-e[1][1]*math.sin(theta/2)
          elseif gate[1]=="h" then
            for k=1,2 do
              ket[b1][k] = (e[1][k] + e[2][k])/math.sqrt(2)
              ket[b2][k] = (e[1][k] - e[2][k])/math.sqrt(2)
            end
          end
        end
      end

    elseif gate[1]=="cx" then

      s = gate[2]
      t = gate[3]

      if s>t then
        h = s
        l = t
      else
        h = t
        l = s
      end

      for i0=0,2^l-1 do
        for i1=0,2^(h-l-1)-1 do
          for i2=0,2^(qc.num_qubits-h-1)-1 do
            b1 = i0 + 2^(l+1)*i1 + 2^(h+1)*i2 + 2^s + 1
            b2 = b1 + 2^t
            e = {{ket[b1][1],ket[b1][2]},{ket[b2][1],ket[b2][2]}}
            ket[b1] = e[2]
            ket[b2] = e[1]
          end
        end
      end
    end
  end

  if get=="statevector" then
    return ket
  else

    probs = {}
    for j,amp in pairs(ket) do
      probs[j] = amp[1]^2 + amp[2]^2
    end

    if get=="expected_counts" then

      c = {}
      for j,p in pairs(probs) do
        out = get_out(j)
        if c[out] then
          c[out] = c[out] + probs[j]*shots
        else
          if out then -- in case of pico8 weirdness
            c[out] = probs[j]*shots
          end
        end
      end
      return c

    else

      m = {}
      for s=1,shots do
        cumu = 0
        un = true
        r = math.random()
        for j,p in pairs(probs) do
          cumu = cumu + p
          if r<cumu and un then
            m[s] = get_out(j)
            un = false
          end
        end
      end

      if get=="memory" then
        return m

      elseif get=="counts" then
        c = {}
        for s=1,shots do
          if c[m[s]] then
            c[m[s]] = c[m[s]] + 1
          else
            if m[s] then -- in case of pico8 weirdness
              c[m[s]] = 1
            else
              if c["error"] then
                c["error"] = c["error"]+1
              else
                c["error"] = 1
              end
            end
          end
        end
        return c

      end
    end
  end
end
--------- 3qv survival ---------
num_qubits=3
circuit_depth=3
shots=16
states={"000","001","010","011","100","101","110","111"}

-- centralized layout contract
--
-- coordinate rule:
-- top-level block.x/y + local element offset
layout={
  controller={
    anchor="bottom_right",x=91,y=49,w=37,h=40,
    grid={x=1,y=1,cell_w=6,cell_h=6,col_pitch=8,row_pitch=8},
    depth_index={x=25,y=2,text_dy=0},
    qubit_index={x=1,y=25},
    qubit_selector={x=0,y=31,w=8,h=8,style="sprite",sprite_id=6}
  },
  key_map={
    x=84,y=90,w=44,h=29,color=7,
    items={
      {text="❎",x=0,y=2},
      {text="🅾️",x=23,y=2},
      {text="❎⬅️/➡️",x=0,y=12},
      {text="⬆️",x=0,y=22},
      {text="⬇️",x=23,y=22}
    },
    control_examples={
      color=6,
      x={x=9,y=1},h={x=32,y=1},
      cx={control_x=29,target_x=37,y=11},
      run={text="run",x=9,y=22},
      clear={text="clr",x=32,y=22}
    }
  },
  operation_feedback={x=84,y=42,w=44,h=6},
  mission={x=84,y=0,w=44,h=40},
  response={x=0,y=0,w=80,h=128}
}


function blank_grid()
  local grid={}
  for q=0,num_qubits-1 do
    grid[q+1]={}
    for d=1,circuit_depth do
      grid[q+1][d]="-"
    end
  end
  return grid
end

function blank_counts()
  local counts={}
  for s in all(states) do
    counts[s]=0
  end
  return counts
end

-- 𝘢 qubit is busy at a depth if it has its own gate or is
-- the target of a 𝘤𝘹 stored in another qubit's cell.
function qubit_busy(grid,q,d)
  if grid[q+1][d]!="-" then
    return true
  end

  for control=0,num_qubits-1 do
    local gate=grid[control+1][d]
    if sub(gate,1,1)=="c" then
      local target=tonum(sub(gate,2,2))
      local low=min(control,target)
      local high=max(control,target)
      if q>=low and q<=high then return true end
    end
  end

  return false
end

-- 𝘧ind the first legal time slice from 𝘥1 to the final depth.
-- 𝘹/𝘩 occupy one qubit. 𝘤𝘹 occupies both control and target.
-- 𝘳eturn 0 when no legal depth exists; never shift old gates.
function find_gate_depth(grid,q,gate)
  local target=-1

  if sub(gate,1,1)=="c" then
    target=tonum(sub(gate,2,2))
  end

  for d=1,circuit_depth do
    local free=not qubit_busy(grid,q,d)

    if target>=0 then
      local low=min(q,target)
      local high=max(q,target)
      for span_q=low,high do
        free=free and not qubit_busy(grid,span_q,d)
      end
    end

    if free then
      return d
    end
  end

  return 0
end

-- 𝘤lear every operation involving the selected qubit, whether it is
-- a single-qubit gate, 𝘤𝘹 control, or 𝘤𝘹 target.
function clear_qubit_gates(grid,q)
  for d=1,circuit_depth do
    grid[q+1][d]="-"

    for control=0,num_qubits-1 do
      local gate=grid[control+1][d]
      if (
        sub(gate,1,1)=="c" and
        tonum(sub(gate,2,2))==q
      ) then
        grid[control+1][d]="-"
      end
    end
  end
end

function compile_grid(grid)
  local qc=quantumcircuit()
  qc.set_registers(num_qubits,num_qubits)

  -- 𝘤ompile by circuit depth, not by qubit row.
  -- 𝘵his preserves the left-to-right circuit order shown to students.
  for d=1,circuit_depth do
    for q=num_qubits-1,0,-1 do
      local gate=grid[q+1][d]
      if gate=="x" then
        qc.x(q)
      elseif gate=="h" then
        qc.h(q)
      elseif sub(gate,1,1)=="c" then
        qc.cx(q,tonum(sub(gate,2,2)))
      end
    end
  end

  for q=0,num_qubits-1 do
    qc.measure(q,q)
  end
  return qc
end

function run_grid(grid)
  local measured=simulate(compile_grid(grid),"counts",shots)
  local counts=blank_counts()
  for state,count in pairs(measured) do
    if counts[state]~=nil then
      counts[state]=count
    end
  end
  return counts
end
function reset_controller()
  grid=blank_grid()
  counts=blank_counts()
  cursor_q=0
  fresh_q=-1
  fresh_d=0
  fresh_gate=""
  fresh_timer=0
  blocked_q=-1
  blocked_target=-1
  blocked_text=""
  blocked_timer=0
  x_was_down=false
  z_was_down=false
  left_was_down=false
  right_was_down=false
  cx_control=-1
  cx_target=-1
  cx_moved=false
  h_q=-1
  input_handoff=false
  mode_chord=false
end

function append_gate(grid,q,gate)
  local d=find_gate_depth(grid,q,gate)
  if d>0 then grid[q+1][d]=gate end
  return d
end

function gate_label(gate)
  if gate=="x" then
    return "x"
  elseif gate=="h" then
    return "h"
  elseif sub(gate,1,1)=="c" then
    return "cx"
  end
  return "-"
end

function cx_target_of(gate)
  if sub(gate,1,1)=="c" then
    return tonum(sub(gate,2,2))
  end
  return -1
end

function cx_control_for(q,d)
  for control=0,num_qubits-1 do
    local gate=grid[control+1][d]
    if (
      sub(gate,1,1)=="c" and
      cx_target_of(gate)==q
    ) then
      return control
    end
  end
  return -1
end

function draw_control_dot(x,y,color)
  circfill(x+3,y+3,2,color)
end

function draw_target_plus(x,y,color)
  circ(x+3,y+3,2,color)
  line(x+1,y+3,x+5,y+3,color)
  line(x+3,y+1,x+3,y+5,color)
end

function draw_h_gate(x,y,color)
  line(x+2,y+2,x+2,y+4,color)
  line(x+4,y+2,x+4,y+4,color)
  line(x+2,y+3,x+4,y+3,color)
end

function mark_fresh_gate(q,d,gate)
  fresh_q=q
  fresh_d=d
  fresh_gate=gate
  message_timer=0
  fresh_timer=42
  blocked_timer=0
end

function mark_blocked(q,target)
  blocked_q=q
  blocked_target=target
  message_timer=0
  blocked_timer=36
  fresh_timer=0

  blocked_text="q"..q.." full"
end

function try_add_gate(q,gate)
  local d=append_gate(grid,q,gate)

  if d>0 then
    mark_fresh_gate(q,d,gate)
    return true
  end

  mark_blocked(q,cx_target_of(gate))
  return false
end

function cancel_controller_input()
  cx_control=-1
  cx_target=-1
  cx_moved=false
  h_q=-1
end

function standard_buttons_up()
  for b=0,5 do
    if btn(b) then return false end
  end
  return true
end

function begin_input_handoff()
  cancel_controller_input()
  input_handoff=true
end

function update_input_handoff()
  cancel_controller_input()
  if standard_buttons_up() then
    input_handoff=false
    x_was_down=false
    z_was_down=false
    left_was_down=false
    right_was_down=false
  end
end

-- game-owned modal hook. extend this with dialogue or overlays.
function modal_confirm_pressed()
  return btnp(4)
end

function modal_input_active() return restart end
-- game-owned hook for a future traditional/quantum mode switch.
function request_control_mode_switch()
end

function update_mode_chord()
  if btn(4) and btn(5) then
    mode_chord=true
    cancel_controller_input()
  end

  if mode_chord then
    cancel_controller_input()
    if not btn(4) and not btn(5) then
      mode_chord=false
      request_control_mode_switch()
      begin_input_handoff()
    end
  end
end

function active_input_owner()

  if modal_input_active() then return "modal" end
  if input_handoff then return "handoff" end
  if mode_chord or (btn(4) and btn(5)) then
    return "mode_chord"
  end
  return "controller"
end

-- Bit 0 is 000 (rightmost), bit 7 is 111 (leftmost).
function attack_mask(result)
 local mask=0
 for i=1,8 do
  if (result[states[i]] or 0)>=4 then
   mask=mask+2^(i-1)
  end
 end
 return mask
end

-- One result per run. Every matching formation scores exactly once.
function resolve_attack(mask,enemies)
 local kills=0
 local partial,extra=false,false
 beam_top=2
 stops={}
 for e in all(enemies) do
  e.pulse=nil
  local common=band(mask,e.mask)
  if not e.dead and common!=0 then
   local y=6+flr(e.y)
   if common==mask and common==e.mask then
    e.dead=true
    -- Negative ages cover travel and three frames of contact flash.
    e.age=-3-flr((119-y)/36)

    beam_top=kills==0 and y or min(beam_top,y)
    kills+=1
   elseif common==e.mask then
    extra=true
   else
    -- Exactly one end of this pair was addressed.
    partial=true
    e.reverse=common==2^(7-e.b)
    local n=e.reverse and e.b or e.a

    stops[n]=min(stops[n] or 120,y)
    -- Begin the flash when the rising beam reaches this endpoint.
    e.pulse=24+flr((119-y)/36)
   end
  end
 end
 if kills>0 then
  result="hit"
 elseif mask==0 then
  result="no beam"
 elseif extra then
  result="extra"
 elseif partial then
  result="partial"
 else
  result="miss"
 end
 return kills
end





function fire_grid(enemies)
 counts=run_grid(grid)
 grid=blank_grid()
 laser_mask=attack_mask(counts)
 return resolve_attack(laser_mask,enemies)
end
-- original survival pools, indexed from the left (111)
families={"mixed","single","hada","bell","ghz","hada1","bell1","bell2","pair"}
pools={
 hada={"67","57","37"},
 bell={"17","27","47"},
 ghz={"07","16","25","34"},
 hada1={"01","02","04","23","45","13","46","15","26","67","57","37"},
 bell1={"03","05","06","47","27","17","12","14","24","56","35","35"},
 bell2={"03","05","06","47","27","17"}
}

function spawn()
 local kind=families[family]
 if kind=="mixed" then kind=rnd({"single","pair"}) end
 local a,b=flr(rnd(8))
 if pools[kind] then
  local pair=rnd(pools[kind])
  a=tonum(sub(pair,1,1))
  b=tonum(sub(pair,2,2))
 elseif kind=="pair" then
  b=(a+1+flr(rnd(7)))%8
  if b<a then a,b=b,a end
 end
 local e={a=a,b=b,y=0,dy=speed,mask=2^(7-a)}
 if b then e.mask=e.mask+2^(7-b) end
 add(enemies,e)
end

function start_survival()
 reset_controller()
 enemies={}
 stars={}
 for i=1,16 do
  add(stars,{x=2+rnd(76),y=2+rnd(124),d=1+rnd(2),c=5+flr(rnd(2))})
 end
 killed,missed,phase,elapsed=0,0,0,0
 laser_mask,beam=0,0
 speed=0.2
 message,message_timer="",0
 restart=false
 spawn()
end

-- Keep simulation and effect keys independent of player-facing labels.
function shot_label()
 return result=="extra" and "weak" or result=="no beam" and "no laser" or result
end

function measure_circuit()
 local hits=fire_grid(enemies)
 fresh_timer,blocked_timer,h_q=0,0,-1
 beam=0
 message,message_timer=shot_label(),30
 if laser_mask==0 then return end
 beam=7
 sfx(2,2)
 if hits>0 then
  killed=killed+min(32767-killed,hits)
  message="hit +"..hits
  if killed>best then
   best=killed
   dset(0,best)
  end
 end
end

function tick_world()
 phase=(phase+1)%60
 beam=max(0,beam-1)
 if message_timer>0 then
  message_timer=message_timer-1
  if message_timer==0 then message="" end
 end
 for st in all(stars) do
  st.y=st.y+st.d
  if st.y>=126 then st.y=2 st.x=2+rnd(76) end
 end
 speed=0.2
 for i=1,6 do
  local n=2^(i+3)
  if killed>n then speed=({0.25,0.3,0.4,0.5,0.6,0.7})[i] end
 end
 elapsed=elapsed+1
 if elapsed>=flr(30/speed) then
  elapsed=0
  spawn()
 end
 -- Keep the original 107px travel. Dead formations only animate.
 for i=#enemies,1,-1 do
  local e=enemies[i]
  if e.dead then
   e.age=e.age+1
   if e.age==0 then sfx(3,3) end
   if e.age>=12 then del(enemies,e) end
  else
   if e.pulse then
    e.pulse-=1
    if e.pulse==0 then e.pulse=nil end
   end
   e.y=e.y+e.dy
   if e.y>=107 then
    del(enemies,e)
    missed=missed+min(32767-missed,1)
    sfx(14,2)
   end
  end
 end
end

function _init()
 cartdata("qilin_remastered_3qv_m1")
 best=dget(0)
 family=1
 start_survival()
 music(2,20000)
 menuitem(1,"restart survival",function()
  restart=true
  cancel_controller_input()
 end)
 menuitem(2,"enemy: mixed",cycle_family)
end

function cycle_family()
 family=family%#families+1
 menuitem(2,"enemy: "..families[family],cycle_family)
 start_survival()
 begin_input_handoff()
end

-- Eight original 8px lanes, from 111 on the left to 000 on the right.
function lane(n)
 return 8+8*n
end

-- Extra states share the same faded palette and dropout on every lane.
function draw_attack()
 if beam==0 then return end
 local top=beam_top
 local step,length=36,127
 if result=="extra" then
  if beam==4 then return end
  -- Half of the old 88px reach, keeping the dropout midway.
  top=76
  step,length=18,64
  pal(8,0) pal(9,2) pal(10,2) pal(15,4)
 end
 for i=0,7 do
  if band(laser_mask,2^(7-i))>0 then
   local limit=result=="partial" and stops[i] or top
   clip(2,limit,76,120-limit)
   sspr(64,8,8,8,lane(i),120-(8-beam)*step,8,length)
  end
 end
 pal()
 clip(2,2,76,118)
end

function flash_enemy(sp,x,y,flip,color)
 pal(3,color) pal(11,color) pal(10,color) pal(9,color)
 spr(sp,x,y,1,1,flip)
 pal()
end

function draw_pulse(e)
 local l,r=lane(e.a),lane(e.b)
 local y=2+flr(e.y)
 local t=24-e.pulse
 if t<0 and result=="partial" then return end
 t=max(0,t)
 local dir=e.reverse and -1 or 1
 if t<3 or (t>=11 and t<=13) then
  local first=t<3
  local color=first and 7 or 10
  local right=first==e.reverse
  pal(3,color) pal(11,color) pal(10,color)
  spr(1,right and r or l,y,1,1,right)
  pal()
 end
 -- Scroll the orange/yellow stripe every frame towards the missing end.
 -- Include the short joint between adjacent sprites.
 local x0,x1=l+6,r+1
 clip(x0,y+3,x1-x0+1,3)
 local distance=min(t,24-t)
 local shift=(dir*distance*3)%10
 line(x0,y+5,x1,y+5,9)
 for x=x0+shift-10,x1,10 do
  line(x,y+5,x+4,y+5,10)
 end
 -- Narrow travelling core with a trailing glow, confined to the arm.
 if t>=2 then
  -- Reach the far end on frame 11, pause, then return by frame 22.
  local start=dir==1 and x0 or x1
  local x=start+dir*flr((x1-x0)*min(9,max(0,distance-2))/9)
  if t>12 then dir=-dir end
  local tail=min(8,2*(24-t))
  line(x-tail*dir,y+4,x,y+4,9)
  if t<23 then
   line(x-min(tail,5)*dir,y+4,x,y+4,10)
   line(x-3*dir,y+5,x,y+5,10)
  end
  if t<21 then line(x-2*dir,y+4,x,y+4,7) end
 end
 clip(2,2,76,118)
end





-- Only the three bars, without the grey strip baked into sprites 96-103.
function draw_glyph(value,x,y)
 sspr((7-value)*8+1,49,5,4,x+1,y)
end

function draw_survival()
 rectfill(0,0,79,127,6)
 rectfill(2,2,77,125,0)
 clip(2,2,76,124)
 for st in all(stars) do pset(st.x,st.y,st.c) end
 pal(14,4)
 pal(7,15)
 for i=0,7 do
  for y=8,104,16 do spr(80+i,lane(i),y) end
  draw_glyph(7-i,lane(i),120)
 end
 pal()
 clip(2,2,76,118)
 for e in all(enemies) do
  if not e.dead or e.age<0 then
   local x,y=lane(e.a),2+flr(e.y)
   if e.b then
    local r=lane(e.b)
    spr(1,x,y)
    spr(1,r,y,1,1,true)
    if r>x+8 then
     sspr(32,0,8,8,x+8,y,r-x-8,8,phase%4>=2)
    end
   else
    spr(2,x,y)
   end
  end
 end
 -- Combat resolves once on Up. The beam and bursts are visual only.
 draw_attack()
 for e in all(enemies) do
  if e.pulse and result!="hit" then draw_pulse(e) end
  if e.dead and e.age>=-3 and e.age<0 then
   local y=2+flr(e.y)
   flash_enemy(e.b and 1 or 2,lane(e.a),y,false,7)
   if e.b then flash_enemy(1,lane(e.b),y,true,7) end
  elseif e.dead and e.age>=0 then
   local sp=8+flr(e.age/2)
   local y=2+flr(e.y)
   spr(sp,lane(e.a),y)
   if e.b then spr(sp,lane(e.b),y) end
  end
 end
 clip()
end

function draw_mission()
 local x=layout.mission.x
 pal(8,2)
 spr(112,x+2,1,5,1)
 pal()
 for i=0,2 do
  local t=tostr(({killed,missed,best})[i+1])
  print(({"kill","miss","best"})[i+1],x+5,13+i*9,6)
  print(t,x+39+max(0,#t-4)*2-4*#t,13+i*9,7)
 end
end


function _update()
  if (fresh_timer>0) fresh_timer-=1
  if (blocked_timer>0) blocked_timer-=1

  local owner=active_input_owner()
  if owner=="modal" then
    if modal_confirm_pressed() or btnp(5) then
      if modal_confirm_pressed() then start_survival() end
      restart=false
      begin_input_handoff()
    end
    return
  end
  tick_world()
  if owner=="handoff" then
    update_input_handoff()
    return
  elseif owner=="mode_chord" then
    update_mode_chord()
    return
  end

  local x_down=btn(5)
  local z_down=btn(4)
  local left_down=btn(0)
  local right_down=btn(1)
  local x_pressed=x_down and not x_was_down
  local x_released=x_was_down and not x_down
  local z_pressed=z_down and not z_was_down
  local z_released=z_was_down and not z_down
  local left_pressed=left_down and not left_was_down
  local right_pressed=right_down and not right_was_down

  if x_pressed then
    h_q=-1
    cx_control=cursor_q
    cx_target=cursor_q
    cx_moved=false
  end
  if z_pressed and not x_down then h_q=cursor_q end

  if x_down then
    if left_pressed then
      cx_target=(cx_target+1)%num_qubits
      cx_moved=true
    elseif right_pressed then
      cx_target=(cx_target-1)%num_qubits
      cx_moved=true
    end
  else
    if left_pressed then
      cursor_q=mid(0,cursor_q+1,num_qubits-1)
    elseif right_pressed then
      cursor_q=mid(0,cursor_q-1,num_qubits-1)
    end
  end

  if x_released then
    if not cx_moved then
      try_add_gate(cx_control,"x")
    elseif cx_target!=cx_control then
      try_add_gate(cx_control,"c"..cx_target)
    else
      blocked_text="cx cancel"
      blocked_timer=30
    end

    cx_control=-1
    cx_target=-1
    cx_moved=false
  end

  if z_released then
    if h_q>=0 and not x_down then
      try_add_gate(h_q,"h")

    end
    h_q=-1
  end

  if btnp(2) and not x_down then
    measure_circuit()
  elseif btnp(3) and not x_down then
    clear_qubit_gates(grid,cursor_q)
    fresh_timer=0
    blocked_timer=0

  end

  x_was_down=x_down
  z_was_down=z_down
  left_was_down=left_down
  right_was_down=right_down
end

-- 𝘳otated composer:
-- qubits are columns; d1 begins at the bottom and depth grows upward.
-- 𝘵he selected qubit column is highlighted because depth now fills
-- automatically, matching the original 𝘲ilin gate queue.
function draw_circuit()
  local controller=layout.controller
  local grid_layout=controller.grid
  local depth_index=controller.depth_index
  local qubit_index=controller.qubit_index
  local qubit_selector=controller.qubit_selector

  local controller_x=controller.x
  local controller_y=controller.y
  local grid_x=controller_x+grid_layout.x
  local grid_y=controller_y+grid_layout.y

  -- qubit index + qubit selector
  for visual_col=0,num_qubits-1 do
    local q=num_qubits-1-visual_col
    local x=grid_x+visual_col*grid_layout.col_pitch
    local selected=(q==cursor_q)
    local blocked=(
      blocked_timer>0 and
      (q==blocked_q or q==blocked_target)
    )
    local label="q"..q
    local label_color=visual_col%2==0 and 2 or 4

    if selected then
      label_color=7
    end

    if blocked then
      label_color=15
    end

    print(
      label,
      controller_x+qubit_index.x+
        visual_col*grid_layout.col_pitch,
      controller_y+qubit_index.y,
      label_color
    )

    if selected then
      local selector_x=controller_x+qubit_selector.x+
        visual_col*grid_layout.col_pitch
      local selector_y=controller_y+qubit_selector.y
      spr(qubit_selector.sprite_id,selector_x,selector_y)
    end
  end

  -- controller grid + depth index
  local depth_index_x=controller_x+depth_index.x
  local depth_index_y=controller_y+depth_index.y

  for visual_row=0,circuit_depth-1 do
    local d=circuit_depth-visual_row
    local y=grid_y+visual_row*grid_layout.row_pitch

    print(
      d,
      depth_index_x,
      depth_index_y+
        visual_row*grid_layout.row_pitch+
        depth_index.text_dy,
      4
    )

    for visual_col=0,num_qubits-1 do
      local q=num_qubits-1-visual_col
      local x=grid_x+visual_col*grid_layout.col_pitch
      local gate=grid[q+1][d]
      local target=cx_target_of(gate)
      local incoming=cx_control_for(q,d)
      local is_control=(target>=0)
      local is_target=(incoming>=0)

      local symbol_color=7
      local cell_color=visual_col%2==0 and 2 or 4

      rectfill(
        x,
        y,
        x+grid_layout.cell_w,
        y+grid_layout.cell_h,
        cell_color
      )

      if is_control then
        draw_control_dot(x,y,symbol_color)
      elseif is_target then
        draw_target_plus(x,y,symbol_color)
      else
        if gate=="x" then
          draw_target_plus(x,y,symbol_color)
        elseif gate=="h" then
          draw_h_gate(x,y,symbol_color)
        end
      end

    end

    -- connect committed cnots across their reserved spans.
    for control=0,num_qubits-1 do
      local gate=grid[control+1][d]
      local target=cx_target_of(gate)

      if target>=0 then
        local control_x=grid_x+
          (num_qubits-1-control)*grid_layout.col_pitch
        local target_x=grid_x+
          (num_qubits-1-target)*grid_layout.col_pitch

        line(control_x+3,y+3,target_x+3,y+3,7)
        draw_control_dot(control_x,y,7)
        draw_target_plus(target_x,y,7)
      end
    end
  end

  if btn(5) and cx_moved and cx_target!=cx_control then
    local gate="c"..cx_target
    local d=find_gate_depth(grid,cx_control,gate)
    if d>0 then
      local preview_color=15
      local visual_row=circuit_depth-d
      local y=grid_y+visual_row*grid_layout.row_pitch
      local control_x=grid_x+
        (num_qubits-1-cx_control)*grid_layout.col_pitch
      local target_x=grid_x+
        (num_qubits-1-cx_target)*grid_layout.col_pitch
      line(control_x+3,y+3,target_x+3,y+3,preview_color)
      draw_control_dot(control_x,y,preview_color)
      draw_target_plus(target_x,y,preview_color)
    end
  end
end

function print_centered_in_region(text,x,y,w,color)
  local text_x=x+flr((w-#text*4)/2)
  if text_x<x then text_x=x end
  print(text,text_x,y,color)
end

function draw_key_hint()
  local key_map=layout.key_map

  local key_x=key_map.x
  local key_y=key_map.y

  for item in all(key_map.items) do
    print(
      item.text,
      key_x+item.x,
      key_y+item.y,
      key_map.color
    )
  end

  local examples=key_map.control_examples
  local color=examples.color
  draw_target_plus(key_x+examples.x.x,key_y+examples.x.y,color)
  draw_h_gate(key_x+examples.h.x,key_y+examples.h.y,color)

  print(
    examples.run.text,
    key_x+examples.run.x,
    key_y+examples.run.y,
    color
  )
  print(
    examples.clear.text,
    key_x+examples.clear.x,
    key_y+examples.clear.y,
    color
  )

  local cx=examples.cx
  line(
    key_x+cx.control_x+3,key_y+cx.y+3,
    key_x+cx.target_x+3,key_y+cx.y+3,color
  )
  draw_control_dot(key_x+cx.control_x,key_y+cx.y,color)
  draw_target_plus(key_x+cx.target_x,key_y+cx.y,color)
end

function draw_feedback()
  local text=""
  if btn(5) and cx_control>=0 then
    text="x q"..cx_control
    if cx_moved then
      text=cx_target==cx_control and "cx cancel" or "cx q"..cx_control..">q"..cx_target
    end
  elseif btn(4) and h_q>=0 then
    text="h q"..h_q
  elseif blocked_timer>0 then
    text=blocked_text
  elseif fresh_timer>0 then
    local target=cx_target_of(fresh_gate)
    text=gate_label(fresh_gate).." q"..fresh_q
    if target>=0 then text=text..">q"..target end
    text=text.." d"..fresh_d
  elseif message_timer>0 then
    text=message
  end
  if text!="" then
    local f=layout.operation_feedback
    print_centered_in_region(text,f.x,f.y,f.w,15)
  end
end

function _draw()
  cls(0)
  draw_survival()
  draw_mission()
  draw_key_hint()
  draw_feedback()
  draw_circuit()
  if restart then
    rectfill(3,48,76,70,0)
    rect(3,48,76,70,4)
    print("restart survival?",6,53,15)
    print("o yes    x cancel",6,62,15)
  end
end

__gfx__
11110000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1f7100000033330000333300000000000000000000333300008882000000000000000000000000000a09a090090a90a00909a0a00900a0a00000000000000000
17111000033bb333033bb3300000000000000000333bb33000888800000770000009090000909000009a79000097a90000900900000000000000000000000000
1117100033bbbbbb33bbbb3333333333bbbbbbbbbbbbbb330011110000676700009a70000007a90009a7a7a00a7a7a90090000a0000000a00000000000000000
001110003bbb9bbb3bba9bb333333333bbbbbbbbbbb9bbb300f11f00007676000007a900009a70000a7a7a9009a7a7a00a0000900a0000000000000000000000
000000005bb9abbb5bb9abb555555555a9a9a9a9bbba9bb50b311bb00006600000909000000909000097a900009a790000900900000000000000000000000000
0000000055ba9b5555ba9b55000000000000000055b9ab550fddddf0000000000000000000000000090a90a00a09a0900a0a90900a0a00900000000000000000
0000000005b00b5005b00b50000000000000000005b00b5000200400000000000000000000000000000000000000000000000000000000000000000000000000
666666666666666600000000666666660000000000000000f0000000000000000028820000000000888888880000000066660066000000000000000000000000
600000066000000600000000600000060000000000000000f7f0000000077000028a9820000000009a9a9a9a0000000060000006000000000000000000000000
6080080660c00006000000006808bb0600000000000000000f7f700000777600028fa82000000000a9a9a9a90000000000000006000000000000000000000000
6000800660ccc0060000000060800bb6bbbbbbbb0000000077f00000066767600289f820000000009a9a9a9a0000000000000006000000000000000000000000
6008000660c00c060000000060800bb6bbbbbbbb00000000f000000006767660028fa82000000000a9a9a9a90000000060000000000000000000000000000000
6080080660c00c06000000006808bb069a9a9a9a000000000000000000666700028af82000000000888888880000000060000000000000000000000000000000
6000000660000006000000006000000600000000000000000000000000066000028f982000000000000000000000000060000006000000000000000000000000
66666666666666660000000066666666000000000000000000000000000000000289f82000000000000000000000000066006666000000000000000000000000
60000000000000000000000666666666600000066666666666666666600000000000000666666666000000000000000000000006600000000000000000000000
60000000000000000000000600000000600000060000000060000000600000000000000600000006000000000000000000000000000000000000000000000000
60000000000000000000000600000000600000060000000060000000600000000000000600000006000000000000000000000000000000000000000000000000
60000000000000000000000600000000600000060000000060000000600000000000000600000006000000000000000000000000000000000000000000000000
60000000000000000000000600000000600000060000000060000000600000000000000600000006000000000000000000000000000000000000000000000000
60000000000000000000000600000000600000060000000060000000600000000000000600000006000000000000000000000000000000000000000000000000
60000000000000000000000600000000600000060000000060000000600000000000000600000006000000000000000000000000000000000000000000000000
60000000666666660000000600000000600000066666666660000000666666666666666600000006600000000000000600000000000000000000000000000000
66000000000000000000006666666666660000666666666666666666660000000000006666666666000000000000000000000000660000000000000000000000
66000000000000000000006666666666660000666666666666666666660000000000006666666666000000000000000000000000660000000000000000000000
66000000000000000000006600000000660000660000000066000000660000000000006600000066000000000000000000000000000000000000000000000000
66000000000000000000006600000000660000660000000066000000660000000000006600000066000000000000000000000000000000000000000000000000
66000000000000000000006600000000660000660000000066000000660000000000006600000066000000000000000000000000000000000000000000000000
66000000000000000000006600000000660000660000000066000000660000000000006600000066000000000000000000000000000000000000000000000000
66000000666666660000006600000000660000666666666666000000666666666666666600000066660000000000006600000066000000000000000000000000
66000000666666660000006600000000660000666666666666000000666666666666666600000066660000000000006600000066000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
02020200020200000200020002000000000202000002000000000200000000000000000000000000000000000000000000000000000000000000000000000000
02020200020200000200020002000000000202000002000000000200000000000000000000000000000000000000000000000000000000000000000000000000
02020200020205000205020002050500050202000502050005050200050505000000000000000000000000000000000000000000000000000000000000000000
02020200020205000205020002050500050202000502050005050200050505000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0e0e0e000e0e00000e000e000e000000000e0e00000e000000000e00000000000000000000000000000000000000000000000000000000000000000000000000
0e0e0e000e0e00000e000e000e000000000e0e00000e000000000e00000000000000000000000000000000000000000000000000000000000000000000000000
0e0e0e000e0e07000e070e000e070700070e0e00070e070007070e00070707000000000000000000000000000000000000000000000000000000000000000000
0e0e0e000e0e07000e070e000e070700070e0e00070e070007070e00070707000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
66666666666666666666666666666666666666666666666666666666666666660000000000000000000000000000000000000000000000000000000000000000
66666666666666666666666666666666666666666666666666666666666666660000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
08888400088884008840000008888400888008840000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
88408840008840008840000000884000888808840000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
88408840008840008840000000884000888888840000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
88488840008840008840000000884000884888840000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
88888400008840008840000000884000884088840000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
08848840088884008888884008888400884008840000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000011ddd0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000005d666dd000000000000000000000000004444440000000000000000000000000000000000000000000000000000000000000000000000000000
000000000501dd76667dd10000000000000000000012444222428200000000000000000000000000000000000000000000000000000000000000000000000000
000000000d66d5d66dd75d0000000000000000000d48456666624566510000000000000000000000000000000000000000000000000000000000000000000000
00000000005d6d7667d6dd750000000000000000de4856d511565d61d65000000000000000000000000000000000000000000000000000000000000000000000
000000000dd7d76d5d665115500000000000000de4826d67dd16456661d100000000000000000000000000000000000000000000000000000000000000000000
00000000dd6dd611156dddd110000000000000de82dd6d76d1d611d66dd500000000000000000000000000000000000000000000000000000000000000000000
000000d6d6dd6555d5d5667d00000000000000e88261d6d66661115225d100000000000000000000000000000000000000000000000000000000000000000000
0000000d66666dffffff15d6100000000000054822d51ddd511de444284200000000000000000000000000000000000000000000000000000000000000000000
0000d556d66ddffffffff5ddd100000000000222445511115ee42000001240000000000000000000000000000000000000000000000000000000000000000000
000005dd66566ffffffffedd56100000000002224112844ee4201111001122000000000000000000000000000000000000000000000000000000000000000000
000000d665efffffffffff5d500000000000002401122884251111d1110112000000000000000000000000000000000000000000000000000000000000000000
0000051ddd6ddd6fffddddfdd00000000000001015611015e411d554515220000000000000000000000000000000000000000000000000000000000000000000
000000d7dd1ddd1ff55dd551d1000000000000ddddd114511dd511df515500000000000000000000000000000000000000000000000000000000000000000000
000000dd515515d155d55515100000000001ddd115d15f5551511551510110000000000000000000000000000000000000000000000000000000000000000000
00000055eddf51ddf5d16e5e50000000000011111d10d5d505d14115401000000000000000000000000000000000000000000000000000000000000000000000
0000000d4d1efd5ffd56f5d450000000000001d15e41d57506dff51d505100000000000000000000000000000000000000000000000000000000000000000000
00000005edf555efffd55dd45000000000001d1164451f7d17fff1df501100000000000000000000000000000000000000000000000000000000000000000000
00000000d6effff44effffde00000000000011015f441ff66ffff6ff550000000000000000000000000000000000000000000000000000000000000000000000
000000001dffd67767766dd1000000000000000514ff4effffffefff100000000000000000000000000000000000000000000000000000000000000000000000
0000000005dd655dd55d6dd0000000000000000011114ffffefffff6000000000000000000000000000000000000000000000000000000000000000000000000
000000000d676dfffffd67600000000000000000011155fffffffff1000000000000000000000000000000000000000000000000000000000000000000000000
000000000167dfff7ff6d710000000000000000546666f5fffffff10000000000000000000000000000000000000000000000000000000000000000000000000
00000005e5dd67667677d655000000000000004d55555f555fffd114440000000000000000000000000000000000000000000000000000000000000000000000
0000004d511567777776d11540000000000000511155d444400001115df000000000000000000000000000000000000000000000000000000000000000000000
00000055e5211677767511de50000000000000051555d522545012215d5000000000000000000000000000000000000000000000000000000000000000000000
0000000115ed11d66d5111f100000000000000055511551442222441d40000000000000000000000000000000000000000000000000000000000000000000000
00000001d5eee221111221d100000000000051001445145124888815400000000000000000000000000000000000000000000000000000000000000000000000
00000111d512eeeeeee221f111000000000111d65144515a52284115111000000000000000000000000000000000000000000000000000000000000000000000
000111111d51224ee42215f11110000000051d555556661554882215155500000000000000000000000000000000000000000000000000000000000000000000
0011111111e1122222215e51111100000001455515d52d15552882145dd510000000000000000000000000000000000000000000000000000000000000000000
0011111111e521122211d11111111000000051110011110111022001011100000000000000000000000000000000000000000000000000000000000000000000
__label__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000555500000000000000000000000000005555000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000005533555000000000000000000000000555335500000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000055333333333333333333333333333333333333550000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000053332333333333333333333333333333333233350000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000013324333424242424242424242424242333423310000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000011342311000000000000000000000000113243110000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000001300310000000000000000000000000013003100000000000000000005555000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000055335500000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000553333550000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000533423350000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000133243310000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000113423110000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000013003100000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000002222222222222222222222220000022224000222240022400000022224002220022400002222222222222222222222220000000000000000
00000000000000002424242424242424242424240000224022400022400022400000002240002222022400002424242424242424242424240000000000000000
00000000000000004242424242424242424242420000224022400022400022400000002240002222222400004242424242424242424242420000000000000000
00000000000000002424242424242424242424240000224222400022400022400000002240002242222400002424242424242424242424240000000000000000
00000000000000004242424242424242424242420000222224000022400022400000002240002240222400004242424242424242424242420000000000000000
00000000000000002222222222222222222222220000022422400222240022222240022224002240022400002222222222222222222222220000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444422422244224222424244444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444244442442424242424244444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444222442442424224422244444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444442442442424242444244444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444224442442244242422244444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
000000000000000044444444f444444444444ff4fff4ff44ff44fff44ff4f4f44444444444444444444444444444444444444444444444440000000000000000
000000000000000044444444f7f444444444f444f4f4f4f4f4f4f4f4f4f4f4f44444444444444444444444444444444444444444444444440000000000000000
0000000000000000444444444f7f74444444fff4fff4f4f4f4f4ff44f4f44f444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444477f44444444444f4f4f4f4f4f4f4f4f4f4f4f4f44444444444444444444444444444444444444444444444440000000000000000
000000000000000044444444f44444444444ff44f4f4f4f4fff4fff4ff44f4f44444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444422424242224242422242424222422242444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444244424242424242442442424424424242444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444222424242244242442442424424422242444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444442424242424222442442224424424242444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444224442242424424422244244222424242224444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444111144444444444444444440000000000000000
000000000000000044444444444444444444444444444444444444444444444444444444444444444444444441f7144444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444171114444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444111714444444444444444440000000000000000
00000000000000004444242442242444224444442224444442242224444442222244444422244224444422242221112422242244444444440000000000000000
00000000000000004444242424242444242444444424444424242424444422444224444442442424444424242444244442442424444444440000000000000000
00000000000000004444222424242444242444444244444424242244444422424224444442442424444422442244244442442424444444440000000000000000
00000000000000004444242424242444242444442444444424242424444422444224444442442424444424242444242442442424444444440000000000000000
00000000000000004444242422442224222444442224444422442424444442222244444442442244444422242224222422242424444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000004444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444440000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000111111110000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000100000010000000000000000000000000000000000555500000000000000000000555500000000000000000000000000
00000000000000000000000000000000120233010000000000000000000000000000000005533555000000000000000055533550000000000000000000000000
00000000000000000000000000000000102003310000000000000000000000000000000055333333333333333333333333333355000000000000000000000000
00000000000000000000000000000000102003310000000000000000000000000000000053332333333333333333333333323335000000000000000000000000
00000000000000000000000000000000120233010000000000000000000000000000000013324333424242424242424233342331000000000000000000000000
00000000000000000000000000000000100000010000000000000000000000000000000011342311000000000000000011324311000000000000000000000000
00000000000000000000000000000000111111110000000000000000000000000000000001300310000000000000000001300310000000000000000000000000
00000000000000001111111111111111111111110000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000001000000110000001100000010000000000000000000000000000000004024020040240200000000000000000000000000000000000000000
0000000000000000102002011202330110300001000000000000000000000000000000000024d2000024d2000000000000000000000000000000000000000000
000000000000000010002001102003311033300100000000000000000000000000000000024d4d40024d4d400000000000000000000000000000000000000000
00000000000000001002000110200331103003010000000000000000000000000000000004d4d42004d4d4200000000000000000000000000000000000000000
000000000000000010200201120233011030030100000000000000000000000000000000002d4200002d42000000000000000000000000000000000000000000
00000000000000001000000110000001100000010000000000000000000000000000000002042040020420400000000000000000000000000000000000000000
00000000000000001111111111111111111111110000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000002222000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000002222000000000002020200020200000200020002000000000202000002000000000200000000000000000000000000
00000000000000000000000000000000001111000000000002020200020200000200020002000000000202000002000000000200000000000000000000000000
0000000000000000000000000000000000f11f000000000002020200020201000201020002010100010202000102010001010200010101000000000000000000
00000000000000000000000000000000035113300000000002020200020201000201020002010100010202000102010001010200010101000000000000000000
000000000000000000000000000000000fddddf00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000002004000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000

__gff__
0002020101020002000000000000000000000000010000020000000000000000010101010101010101010101010100000101010101010101010101010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__map__
3633333333363333333333333333390000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
300f000000305051525354555657320000000000000000000000151515150000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
300f000000300000000000000000320000000000000000001500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
300f000000305051525354555657320000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
300f000000300000000000000000320000001c000000000000000000151c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3000000000305051525354555657320000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3021212100300000000000000000320000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3024002400305051525354555657320000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3024002400300000000000000000320000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3024002400305051525354555657320000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3023232300300000000000000000320000001500000000000000000015150000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3000000000305051525354555657320000001c000000000000000000001c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3000000000300000000000000000320000000000150000151515151500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3000000000305051525354555657320000151515150000001515151500000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3000000000300000000000000000320000000015151515151515151515150000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3731313131376061626364656667380000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__sfx__
010c00201872018720180201802018520185201802018020185201852018520185201802018020180201802018720187201802018020185201852018020180201872018720185201852018020180201872018720
00180000144100f410124100f4101441012410144100f410144100f410124100f4101441012410144100f410144100f410124100f4101441012410144100f410144100f410124100f4101441012410144100f410
000400001826018250184401843018220184100470004700037000370002700017000070000700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000400002d6201f6301865015650116500e6400b620096200761005610046100261000610006100460001600006000b6000960007600066000560005600056000460004600036000360002600016000060000600
000c00200f1100f1100f1100f1100f1100f1100f1100f1100c1100c1100c1100c1100c1100c1100c1100c11013110131101311013110131101311013110131101111011110111101111011110111101111011110
010c00200c7200c7200c7200c72013720137201372013720117201172011720117200c7200c7200c7200c7200c7200c7200c7200c72013720137201372013720117201172011720117200c7200c7200c7200c720
010c0000160101601016010160101601016010160101601011010110101101011010110101101011010110100c0100c0100c0100c0100c0100c0100c0100c0101301013010130101301013010130101301013010
011000202d7201502021720150202d720150202172015020247200c720180200c020247200c720180200c020287201c0201072028020287201c720107201c7202d0201502021020150202d720157202172015720
011000001702017020170201702017020170201702017020100201002010020100201002010020100201002012020120201202012020120201202012020120201702017020170201702017020170201702017020
011000001c7401c7401c0401c7401c7401c0401c7401c740130401374013740130401374013740130401374017740177401704017740177401704017740177401c7401c0401c7401c7401c7401c0401c7401c740
01100000150201c7301a5401c010157201c5301a0401c710155201c5301a0401c510150201c7301a5401c010157201c5301a0401c720155101c7301a5401c020150101c5301a0401c720155101c0301a7401c520
011000000f25400000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00010000006000060000600006002c00027000220001f0001c00018000160001400012000100000f0000d0000c000090000800000600006000060000600006000060000600006000060000000000000000000000
010c00002b7342e000290000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
01020000000000000000000122501425017250192501c2501f25021250212501e2501825013250372000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000003160000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__music__
03 00040541
03 41404446
03 0708490a
