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
--------- router engine ---------
num_qubits=3
circuit_depth=3
shots=16
states={"000","001","010","011","100","101","110","111"}

-- centralized layout contract
--
-- coordinate rule:
-- top-level block.x/y + local element offset
layout={
  controller_left={
    anchor="bottom_left",
    player="p2",
    x=0,
    y=94,
    w=29,
    h=34,

    grid={
      x=5,
      y=1,
      cell_w=6,
      cell_h=6,
      col_pitch=8,
      row_pitch=8
    },

    -- mirror the depth-label side only; retain qubit order.
    depth_index={
      x=1,
      y=2,
      text_dy=0
    },

    qubit_index={
      x=5,
      y=25
    },

    qubit_selector={
      x=7,
      y=31,
      w=3,
      h=2,
      style="pixel_caret"
    }
  },

  -- player-two controller remains anchored to the bottom right.
  controller={
    anchor="bottom_right",
    player="p1",
    x=99,
    y=94,
    w=29,
    h=34,

    grid={
      x=1,
      y=1,
      cell_w=6,
      cell_h=6,
      col_pitch=8,
      row_pitch=8
    },

    depth_index={
      x=25,
      y=2,
      text_dy=0
    },

    qubit_index={
      x=1,
      y=25
    },

    qubit_selector={
      x=3,
      y=31,
      w=3,
      h=2,
      style="pixel_caret"
    }
  },

  key_map={
    x=29,
    y=94,
    w=70,
    h=34,
    color=6,
    action_color=13,

    items={
      {
        text="⬆️/e",action="run",
        x=2,y=2,label_x=19
      },
      {
        text="⬇️/d",action="clr",
        x=39,y=2,label_x=56
      },
      {
        text="❎",action="x",
        x=2,y=13,symbol_x=19,symbol_y=12
      },
      {
        text="🅾️",action="h",
        x=39,y=13,symbol_x=56,symbol_y=12
      },
      {
        text="❎⬅️/❎➡️",action="cx",
        x=2,y=26,control_x=46,target_x=54,symbol_y=25
      }
    }
  },

  operation_feedback={
    x=0,
    y=104,
    w=86,
    h=6
  },

  mission={
    x=0,
    y=78,
    w=86,
    h=26
  },

  -- full response canvas: x=0..127, y=0..93.
  response={
    x=0,
    y=0,
    w=128,
    h=94,

    legend={
      x=2,
      y=20,
      w=128,
      h=6,

      target={
        box_x=3,
        text_x=10
      },

      measured={
        box_x=53,
        text_x=60
      }
    },

    canvas={
      x=4,
      y=30,
      w=126,
      h=17,

      base_y=16,
      first_state_x=0,
      state_pitch=16
    },

    state_index={
      x=4,
      y=51,
      w=127,
      h=6,
      state_pitch=16
    }
  }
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


function capture_player_state()
  return {
    grid=grid,
    cursor_q=cursor_q,
    blocked_q=blocked_q,
    blocked_target=blocked_target,
    blocked_timer=blocked_timer,
    x_was_down=x_was_down,
    z_was_down=z_was_down,
    left_was_down=left_was_down,
    right_was_down=right_was_down,
    cx_control=cx_control,
    cx_target=cx_target,
    cx_moved=cx_moved,
    h_q=h_q
  }
end

function activate_player_state(index)
  local state=player_states[index]
  grid=state.grid
  cursor_q=state.cursor_q
  blocked_q=state.blocked_q
  blocked_target=state.blocked_target
  blocked_timer=state.blocked_timer
  x_was_down=state.x_was_down
  z_was_down=state.z_was_down
  left_was_down=state.left_was_down
  right_was_down=state.right_was_down
  cx_control=state.cx_control
  cx_target=state.cx_target
  cx_moved=state.cx_moved
  h_q=state.h_q
end

function save_player_state(index)
  player_states[index]=capture_player_state()
end

function reset_player_ui()
  grid=blank_grid()
  cursor_q=0
  blocked_q=-1
  blocked_target=-1
  blocked_timer=0
  x_was_down=false
  z_was_down=false
  left_was_down=false
  right_was_down=false
  cx_control=-1
  cx_target=-1
  cx_moved=false
  h_q=-1
end

function reset_player_states()
  player_states={}
  player_states[1]=capture_player_state()
  reset_player_ui()
  player_states[2]=capture_player_state()
  activate_player_state(1)
end

function append_gate(grid,q,gate)
  local d=find_gate_depth(grid,q,gate)
  if d>0 then grid[q+1][d]=gate end
  return d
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

function mark_blocked(q,target)
  blocked_q=q
  blocked_target=target
  blocked_timer=36

end

function try_add_gate(q,gate)
  local d=append_gate(grid,q,gate)

  if d>0 then
    blocked_timer=0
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
  for player_id=0,1 do
    for b=0,5 do
      if btn(b,player_id) then return false end
    end
  end
  return true
end

function begin_input_handoff()
  for index=1,2 do
    activate_player_state(index)
    cancel_controller_input()
    save_player_state(index)
  end
  activate_player_state(1)
  input_handoff=true
end

function update_input_handoff()
  for index=1,2 do
    activate_player_state(index)
    cancel_controller_input()
    save_player_state(index)
  end
  activate_player_state(1)
  if standard_buttons_up() then
    input_handoff=false
    for index=1,2 do
      activate_player_state(index)
      x_was_down=false
      z_was_down=false
      left_was_down=false
      right_was_down=false
      save_player_state(index)
    end
    activate_player_state(1)
  end
end

-- game-owned modal hook. extend this with dialogue or overlays.
function modal_confirm_pressed()
  return btnp(4)
end

function modal_input_active() return waiting or lesson_box end
-- game-owned hook for a future traditional/quantum mode switch.
function request_control_mode_switch()
end

function any_mode_chord_down()
  for player_id=0,1 do
    if btn(4,player_id) and btn(5,player_id) then
      return true
    end
  end
  return false
end

function update_mode_chord()
  if any_mode_chord_down() then
    mode_chord=true
    begin_input_handoff()
    input_handoff=false
  end

  if mode_chord then
    if standard_buttons_up() then
      mode_chord=false
      request_control_mode_switch()
      begin_input_handoff()
    end
  end
end

function active_input_owner()
  if game_complete then return "completion" end
  if modal_input_active() then return "modal" end
  if input_handoff then return "handoff" end
  if mode_chord or any_mode_chord_down() then
    return "mode_chord"
  end
  return "controller"
end

function _init()
 bake()
 start_round()
 waiting=true
 ready=false
 if academy_menu then academy_menu() end
end

function _update()
 activate_player_state(1)
 local owner=active_input_owner()

  if owner=="completion" or owner=="modal" then
    if academy_input and academy_input() then return end
    if not ready then
      ready=standard_buttons_up()
    elseif modal_confirm_pressed() or btnp(4,1) then
      if game_complete then start_round() end
      waiting=false
      begin_input_handoff()
    end
    return
  elseif owner=="handoff" then
    update_input_handoff()
    if tick>0 then settle() end
    return
  elseif owner=="mode_chord" then
    update_mode_chord()
    settle()
    return
  end

  for player_id=student or 0,student or 1 do
  local state_index=player_id+1
  activate_player_state(state_index)
  if (blocked_timer>0) blocked_timer-=1

  local x_down=btn(5,player_id)
  local z_down=btn(4,player_id)
  local left_down=btn(0,player_id)
  local right_down=btn(1,player_id)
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

  if btnp(2,player_id) and not x_down then
    -- Detach the submitted grid. Never clear a saved reference in place.
    local sent=grid
    grid=blank_grid()
    blocked_timer=0
    cancel_controller_input()
    local counts=run_grid(sent)
    if student then lesson_run(sent,counts) else claim(state_index,counts) end
  elseif btnp(3,player_id) and not x_down then
    clear_qubit_gates(grid,cursor_q)
    blocked_timer=0

  end

  x_was_down=x_down
  z_was_down=z_down
  left_was_down=left_down
  right_was_down=right_down
  save_player_state(state_index)
  end
  settle()
  activate_player_state(1)
end

-- 𝘳otated composer:
-- qubits are columns; d1 begins at the bottom and depth grows upward.
-- 𝘵he selected qubit column is highlighted because depth now fills
-- automatically, matching the original 𝘲ilin gate queue.
function draw_controller(controller,player_id)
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
    local label_color=visual_col%2==0 and 13 or 6

    if selected then
      label_color=10
    end

    if blocked then
      label_color=8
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
      pset(selector_x+1,selector_y,label_color)
      pset(selector_x,selector_y+1,label_color)
      pset(selector_x+2,selector_y+1,label_color)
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
      6
    )

    for visual_col=0,num_qubits-1 do
      local q=num_qubits-1-visual_col
      local x=grid_x+visual_col*grid_layout.col_pitch
      local gate=grid[q+1][d]
      local target=cx_target_of(gate)
      local incoming=cx_control_for(q,d)
      local is_control=(target>=0)
      local is_target=(incoming>=0)

      local symbol_color=1
      local cell_color=visual_col%2==0 and 13 or 6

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

        line(control_x+3,y+3,target_x+3,y+3,1)
        draw_control_dot(control_x,y,1)
        draw_target_plus(target_x,y,1)
      end
    end
  end

  if btn(5,player_id) and cx_moved and cx_target!=cx_control then
    local gate="c"..cx_target
    local d=find_gate_depth(grid,cx_control,gate)
    if d>0 then
      local preview_color=7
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

function draw_circuits()
  activate_player_state(1)
  draw_controller(layout.controller,0)
  activate_player_state(2)
  draw_controller(layout.controller_left,1)
  activate_player_state(1)
end


function draw_key_hint()
  local key_map=layout.key_map
  local key_x=key_map.x
  local key_y=key_map.y
  local action_color=key_map.action_color

  for item in all(key_map.items) do
    print(item.text,key_x+item.x,key_y+item.y,key_map.color)

    if item.action=="x" then
      draw_target_plus(
        key_x+item.symbol_x,
        key_y+item.symbol_y,
        action_color
      )
    elseif item.action=="h" then
      draw_h_gate(
        key_x+item.symbol_x,
        key_y+item.symbol_y,
        action_color
      )
    elseif item.action=="cx" then
      local control_x=key_x+item.control_x
      local target_x=key_x+item.target_x
      local symbol_y=key_y+item.symbol_y
      line(
        control_x+3,symbol_y+3,
        target_x+3,symbol_y+3,
        action_color
      )
      draw_control_dot(control_x,symbol_y,action_color)
      draw_target_plus(target_x,symbol_y,action_color)
    else
      print(
        item.action,
        key_x+item.label_x,
        key_y+item.y,
        action_color
      )
    end
  end
end

-- quantum miner m1. addresses are binary, not screen positions.
columns=split("0,1,3,2")
function mx(a)
 return 16+32*columns[a%4+1]
end
function my(a)
 return a<4 and 36 or 77
end
function distance(a,b)
 return split("0,1,1,2,1,2,2,3")[bxor(a,b)+1]
end

-- Enumerate candidates so a full or fragmented board never spins.
function place(kind,dist,neighbor)
 local options={}
 for a=0,7 do
  if not ores[a] then
   if dist==0 then add(options,{a}) end
   for b=a+1,7 do
    local ok=not neighbor or distance(a,neighbor)==1 or distance(b,neighbor)==1
    if ok and not ores[b] and distance(a,b)==dist then
     add(options,{a,b})
    end
   end
  end
 end
 if #options==0 then return false end
 local pair=rnd(options)
 for j,a in ipairs(pair) do
  local id=kind==1 and flr(rnd(2)) or kind==2 and j*3-1 or kind/2+1
  ores[a]={kind=kind,id=id,flip=j==2 and kind>=4,
   until_tick=tick+(kind>=4 and 1080 or 720)}
 end
 return true
end

function populate(limit)
 local n,r,rare=0,0,0
 for a,m in pairs(ores) do
  n+=1
  if m.kind==2 then r+=1 end
  rare=max(rare,m.kind)
 end
 local tier=tick>=3600 and 6 or tick>=1800 and 4 or 0
 if tier>rare then
  if n+2<=limit and place(tier,tier/2) then
   n+=2
  else
   limit=min(limit,3)
  end
 end
 if n+2<=limit and r<3 and place(2,1) then n+=2 end
 while n<limit do
  place(1,0)
  n+=1
 end
end

function start_round()
 reset_player_ui()
 reset_player_states()
 mode_chord=false
 input_handoff=false
 game_complete=false
 tick=0
 pending={}
 ores={}
 totals={0,0}
 flashes={}
 falling={}
 claims={}
 place(2,1)
 -- Guarantee at least one cross-pair H opportunity at the start.
 local neighbor
 for a in pairs(ores) do neighbor=a end
 place(2,1,neighbor)
 populate(5)
end

function award(hits)
 local a,b=hits[1],hits[2]
 if #hits>2 or not ores[a] then return 0 end
 local k=ores[a].kind
 if not b then return k<4 and 1 or 0 end
 if k==1 or not ores[b] or ores[b].kind!=k then return 0 end
 -- Rubies have no partner id. Any current one-bit pair qualifies.
 return distance(a,b)==k/2 and k or 0
end

function measure_hits(p,counts)
 local hits={}
 for i,s in ipairs(states) do
  if counts[s]>=4 then add(hits,i-1) end
 end
 local points=award(hits)
 flashes[p]={hits=hits,points=points,stop=tick+21,counts=counts}
 return hits,points
end

function claim(p,counts)
 local hits,points=measure_hits(p,counts)
 sfx(split("0,1,2,0,3,0,4")[points+1],p-1)
 if points>0 then
  totals[p]+=points
  for a in all(hits) do claims[a]=true end
 end
end

function settle()
 if student then return end
 tick+=1
 for a=0,7 do
  local m=ores[a]
  if falling[a] and falling[a].until_tick<=tick then falling[a]=nil end
  if m and (claims[a] or m.until_tick<=tick) then
   -- Score once now. Keep a visual copy through impact and breakup.
   if claims[a] then
    falling[a]=m
    m.until_tick=tick+19
   end
   ores[a]=nil
   add(pending,tick+30)
  end
 end
 claims={}
 if tick>=5400 then
  sfx(5,2)
  game_complete=true
  ready=false
  begin_input_handoff()
 elseif pending[1] and tick>=pending[1] then
  while pending[1] and tick>=pending[1] do deli(pending,1) end
  populate(5-#pending)
 end
end


-- Cache the static cave once. Restore gameplay randomness after baking.
function bake()
 local seed=rnd(30000)
 edge={}
 clip(0,11,128,83)
 srand(197)
 rectfill(0,11,127,93,0)
 for x=0,127 do
  local d=max(0,11-min(x,127-x))+2*sin(x/13)
  line(x,51,x,53+d+2*sin(x/33),1)
  line(x,93,x,91-d,1)
 end
 for i=1,44 do
  local x=rnd(128)
  local h=rnd(5)+max(0,11-abs(x-35)*.65)
  for j=0,h do
   local w=flr((h-j)*.36)
   line(x-w,11+j,x+w,11+j,1)
  end
 end
 for x in all({0,127}) do
  for y=11,94,6 do
   circfill(x,y,4+rnd(6),1)
   circfill(x,y,2+rnd(4),2)
  end
 end
 for i=1,65 do pset(rnd(128),11+rnd(80),i%4==0 and 5 or 1) end
 for row=0,1 do
  local y=36+row*41
  for i=1,40 do rnd() end
  for x=0,127 do
   local t=y+flr(sin(x/31+.3*row)*1.6+sin(x/13)*1.3+rnd(1.5))
   local d=y+6+flr(2*sin(x/23+row*.5)+rnd(2))
   line(x,t,x,d+1,0)
   line(x,t,x,d-1,5)
   line(x,t,x,t+1,13)
   edge[y*128+x]=t
   local glow=abs(x-80)<13 or abs(x-16-32*row)<13
   if glow then rnd(1) end

   if rnd(1)<.55 then pset(x,t+2+rnd(3),1) end
   if x%17==6 then
    line(x,t,x+3,t+3,0)
    line(x+3,t+3,x,t+6,0)
   end
  end
  for i=0,3 do
   local b=columns[i+1]+row*4
   for j=0,2 do
    local u=11+i*32+j*4
    local on=band(b,2^(2-j))>0
    local v=y+(on and 13 or 9)
    local ink=on and 6 or 13
    rectfill(u,y+6,u+2,v,ink)
    pset(u+1,v+1,ink)
   end
  end
 end
 clip()
 memcpy(0x4300,0x62c0,5312)
 srand(seed)
end

-- Map rows 0..7 store paired x/y paths (same row, then 32/64/96px).
-- Column zero holds length. X is mirrored, Y is relative to the bed +32.
-- Row 8 stores a biased wave. Rows 9..12 are opposing light pulses.
-- Rows 13..16 turn the wave on vertical runs.
function strand(a,b,g)
 local x,y=mx(a),my(a)
 local u=mx(b)-x
 local r=y==my(b) and 0 or abs(u)\16
 for i=1,mget(0,r) do
  local h,v=x+sgn(u)*mget(i,r),y+mget(i,r+1)-32
  local p=(i-flow)%24
  local d=mget(p,8)-2
  local j=d*mget(i,13+r/2)
  d-=j
  pset(h+j,v-d,mget((i+flow)%24,g and 10 or 9))
  pset(h-j,v+d,mget(p,g and 12 or 11))
  if g then
   pset(h,v,(p-flow)%24<4 and 7 or 10)
   if i%5==0 then pset(h+sin(i/8)*4,v+sin(i/8)*5-(flow+i)%16/4,10) end
  end
 end
end

function field()
 memcpy(0x62c0,0x4300,5312)
 flow=flr(time()*16)
 local first={}
 for a=0,7 do
  local m=ores[a] or falling[a]
  if m then
   local x,y=mx(a),my(a)
   -- Flash on impact. Stagger the slice descent below the rock edge.
   local ttl=m.until_tick-tick
   if falling[a] and ttl>=9 and ttl<=10 then
    for c=1,15 do pal(c,7) end
   end
   local col=split("12,8,0,9,0,10")[m.kind]
   local sx,sy=m.id%5*24,m.id\5*24
   local g=m.kind==6
   if m.kind>=4 then
    if first[m.kind] then strand(first[m.kind],a,g) end
    first[m.kind]=a
   end
   -- Ordinary 22px, Bell 24px, GHZ 24px. Keep the base at y.
   local size=m.kind<4 and 22 or 24
   local half=size/2
   for i=0,size-1 do
    local d=i-half
    local u=x+d
    local t=edge[y*128+u]
    local tx=sx+(m.flip and size-1-i or i)*24\size
    local top=y-half-10
    if falling[a] then top=min(t-1,top+max(0,9-ttl)*(3+u%3)) end
    clip(u,top,1,t-top)
    sspr(tx,sy,1,24,u,top,1,size)
    clip()
    if m.kind>=4 and not falling[a] then
     local z=(flow-tx%24\2)%44
     if z<20 and sget(tx,z)>0 then pset(u,top+z,7) end
     if g and i%5==0 then pset(u,y-12-(flow+i)%13,10) end
    end
    local ink=sget(tx,sy+22)
    if ink>0 and t>y then line(u,y,u,t-1,ink) end
    if abs(d)<=half/2 and ink>0 and u%4!=0 then pset(u,t,col) end
   end
   pal()
   if not falling[a] and ttl<180 and tick%16<8 then
    line(x-5,y+15,x+5,y+15,9)
   end
  end
 end
end

function hud()
 local left=180-tick\30
 print(left\60 ..":"..sub("0"..(left%60),-2),56,3,7)
 for p=1,2 do
  local col=10+2*p
  print("p"..p.." "..sub("00"..totals[p],-3),p==1 and 102 or 3,3,col)
  local f=flashes[p]
  if f and f.stop>=tick and not game_complete then
   print(f.points>0 and "+"..f.points or "miss",p==1 and 80 or 31,3,col)
   local n=#f.hits
   -- Reserve green for team metal. HADA highlights stay pink on both teams.
   pal(3,col)
   local k=max(0,20+tick-f.stop)\3
   local shift=split("0,0,2,6,5,3,1")[k+1]
   for a in all(f.hits) do
    local x,y=mx(a),my(a)-25
    local other=flashes[1]
    if n<3 and p==2 and other and other.stop>=tick and other.counts[states[a+1]]>=4 then x-=6 y+=7 end
    if n>2 then
     spr(238,x,y,2,2)
    else
     -- BASE, HADA (including Bell), GHZ for complementary addresses.
     local id=n==1 and 96 or distance(f.hits[1],f.hits[2])==3 and 224 or 192
     spr(id+2*k,x-shift,y+shift,2,2)
    end
   end
   pal()
  end
 end
end

function _draw()
 cls()
 field()
 hud()
 draw_circuits()
 draw_key_hint()
 if academy_draw and academy_draw() then return end
 if waiting or game_complete then
  rectfill(15,32,112,66,0)
  rect(15,32,112,66,5)
  local s="quantum miner"
  if game_complete then
   s=totals[1]==totals[2] and "draw" or totals[1]>totals[2] and "p1 wins" or "p2 wins"
  end
  print(s,64-2*#s,37,7)
  print("x 1",19,47,12)
  print("h 1/2",35,47,8)
  print("bell 4",59,47,9)
  print("ghz 6",87,47,10)
  print(game_complete and "🅾️ replay" or "🅾️ start",46,57,11)
 end
end

__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000070000000000000000000
000000000000000000000000000000000000000000000000000000000000000000000000000000000000a00000000000000000000007a9000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000a94000000000000000000007aa9900000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000a94000000000000000000007aaa900000000000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000a99940000000000000000007aaaa990000000000000000
000000000000000000000000000000000000000000000000000000000000000000000000000000000a99994400000000000000007aaaaa999000000000000000
0000000000000000000000000000000000000000000000000000000000000000e000000000000000a99999444000000000000007aaaaaa999900000000000000
000000000000000000000000000000000000000000000000000000000000000e8200000000000000a99999444000000000000007aaaaaa999900000000000000
00000000000000000000000000000000000000000000000000000000000000e8800000000000000a99999994440000000000007aaaaaaaa99990000000000000
0000000000000000000000000000000000000000000000000000000000000e88820000000000000a9999994444000000000007aaaaaaaaa99999000000000000
000000000700000000000000000000000000000000000000000000000000e888822000000000000a9999994444000a0000007aaaaaaaaaa99999900000000000
000000007cc000000000000000000000000007000000000000000000000e88888822000000000009999999444400a94000007aaaaaaaaaa99999900000000000
000000007cc00000700000000000000000007cc0000000000000000000e8888882200000000a000999999944440a99000007aaaaaaaaaaa99999990000000000
00000007cccc0007cc000000000000000007cccc0000000000000e000e88888882220000000a94099999994444a99940000aaaaaaaaaaa999999990000000000
00000007cccc007ccc000000000000000007ccccc00000000000e8200888888822220000000a99099999994444a99440000aaaaaaaaaaa999999990000000000
00000007ccc1007cccc0000000000000007cccccc000000000000e88088888882222000000a999499999994444a99440000aaaaaaaaaaa999999990000000000
00000071ccc107cccc1000000000000007ccccccc10000000000e888888888822220e00000a994499999994444994400000aaaaaaaaaaa999999990000000000
000007c1ccc17ccccc100000000000c7c7ccccccc1c00000000088828888888222e82000000999499999994444994400000aaaaaaaaaaa999999990000000000
00000cc1ccc17ccccc1000000000007cc1cccccc1c100000000088828888888222e88000000999499999994444994400000aaaaaaaaaaa999999990000000000
00000cc1cc17ccc1cc1000000000007cc1cccccc1c70000000008882888888822e888200000999499999994444994400000aaaaaaaaaaa999999990000000000
00000cc1cc7cccc1cc100000000007ccc1ccccc1c7cc0000000008888888882228882200000999499999994444944000000aaaaaaaaaaa999999990000000000
00000cc1ccccccc1cc10000000000ccc1cccccc1cccc0000000008888888882288822000000099999999994444944000000aaaaaaaaaaa999999990000000000
000001c1cccccc11c1100000000001cc1ccccc11ccc10000000008888888882288822000000099999999994444944000000aaaaaaaaaaa999999990000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000e000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000e8200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000e88820000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000e8882000000000e000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000e888882000000e8200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000e88888822000e888200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000e88888222000e888200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000088888822200e8888220000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000088888822200e8882220000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000888888222e088882220000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000088888822e8288822200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00008888882e88828822200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000888888e88828822200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000008888e8888828822200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000888888888228222000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000888888888228222000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000888888888228222000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000011111000000000000111000000011000000000000000111000000000000000011100000000000000000000000000000000000000
0000000111110000000000116766d110000000011d76100000165100000000000001766100000000000000176610000000000000111110000000000000000000
00000116766d11100000016d3333766100000116336651000016650000000000001d665100000000000011d6651000000000001167d761000000000000000000
000016d333337661000017dd31d36651000017333315100000176500000000000013355100000000000163355100000000001163333665100000000000000000
00017dd31d336651000176d13331551000017d31d310000001d33111111111100163311000000000001733331000000000017d331d3151000000000000000000
00176d513331551000176d1d666100000016dd333610000001633363333333610173dd6110000000001631d36100000000176d13331100000000000000000000
0176d51d66610000016d5101d33100000016d51d663100000163d36333333361016313633111000001dd33366110000000176d51666100000000000000000000
01d55101d331000017510001d331000001765101d33310000173136ddddddd6101d3336d333311610176d11d33311000016d5101d33100000000000000000000
17510001d33100001610001d3310000001d510001d333100016331d111111110001dd11dd33336610176d511d3333110017510001d3310000000000000000000
16100001d33100001100001d331000000165100001d33310001dd5100000000000176d5111ddd610016d510011d33661016100001d3310000000000000000000
11000001d33100000000001d3310000001710000001d33610016dd510000000000176d5100111100017510000011d6610110000001d331000000000000000000
00000001d3310000000001d331000000016100000001d661000176d5000000000016d5100000000001651000000011100000000001d331000000000000000000
00000001d3310000000001d331000000011000000000111000001765100000000017651000000000001610000000000000000000001666100000000000000000
00000001d3310000000001666100000000000000000000000000017d510000000001651000000000001110000000000000000000000111000000000000000000
00000001666100000000001110000000000000000000000000000011761000000000161000000000000000000000000000000000000000000000000000000000
00000000111000000000000000000000000000000000000000000000111000000000011000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000004444440000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000012444222428200000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000d48456666624566510000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000de4856d511565d61d65000000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000de4826d67dd16456661d100000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000de82dd6d76d1d611d66dd500000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000e88261d6d66661115225d100000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000000054822d51ddd511de444284200000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000222445511115ee42000001240000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000002224112844ee4201111001122000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000000002401122884251111d1110112000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000000001015611015e411d554515220000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000ddddd114511dd511df515500000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000001ddd115d15f5551511551510110000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000011111d10d5d505d14115401000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000001d15e41d57506dff51d505100000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000001d1164451f7d17fff1df501100000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000011015f441ff66ffff6ff550000000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000514ff4effffffefff100000000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000011114ffffefffff6000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000011155fffffffff1000000000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000000000546666f5fffffff10000000000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000000004d55555f555fffd114440000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000511155d444400001115df000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000051555d522545012215d5000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000055511551442222441d40000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000051001445145124888815400000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000111d65144515a52284115111000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000051d555556661554882215155500000000000000000000000000000000000000000000000000000000000000000000
000000000000000000000000000000000001455515d52d15552882145dd510000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000051110011110111022001011100000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000011111000000000000111000000011000000000000000111000000000000000011100000000000000000000000000000000000000
0000000111110000000000116766d110000000011d76100000165100000000000001766100000000000000176610000000000000111110000000000000000000
00000116766d11100000016d3333766100000116336651000016650000000000001d665100000000000011d6651000000000001167d761000000000000000000
000016d333337661000017dd31d36651000017333315100000176500000000000013355100000000000163355100000000001163333665100000000000000000
00017dd31d33665100017e813331551000017d31d310000001d33111111111100163311000000000001733331000000000017d331d3151000000000000000000
0017e85133315510001e881d66610000001e8d333610000001633363333333610173dd6110000000001631d3610000000017e813331100000000000000000000
01e8851d6661000001885101d33100000018851d663100000163d36333333361016313633111000001dd333661100000001e8851666100000000000000000000
01855101d33100001e510001d331000001e85101d33310000173136ddddddd6101d3336d33331161017e811d3331100001885101d33100000000000000000000
1e510001d33100001810001d33100000018510001d333100016331d111111110001dd11dd333366101e88511d333311001e510001d3310000000000000000000
18100001d33100001100001d331000000185100001d33310001dd510000000000017e85111ddd6100188510011d33661018100001d3310000000000000000000
11000001d33100000000001d3310000001e10000001d33610016d85100000000001e88510011110001e510000011d6610110000001d331000000000000000000
00000001d3310000000001d331000000018100000001d66100017e8500000000001885100000000001851000000011100000000001d331000000000000000000
00000001d3310000000001d33100000001100000000011100000178510000000001e851000000000001810000000000000000000001666100000000000000000
00000001d331000000000166610000000000000000000000000001e8510000000001851000000000001110000000000000000000000111000000000000000000
00000001666100000000001110000000000000000000000000000011e81000000000181000000000000000000000000000000000000000000000000000000000
00000000111000000000000000000000000000000000000000000000111000000000011000000000000000000000000000000000000000000000000000000000
00000000000000000000000011111000000000000111000000011000000000000000111000000000000000011100000000000000000000000000000000000000
0000000111110000000000116766d110000000011d76100000165100000000000001766100000000000000176610000000000000111110000000000000000000
00000116766d11100000016d3333766100000116336651000016650000000000001d665100000000000011d6651000000000001167d76100000000dd0d000000
000016d333337661000017dd31d3665100001733331510000017650000000000001335510000000000016335510000000000116333366510000000d0000d0000
00017dd31d33665100017a913331551000017d31d310000001d33111111111100163311000000000001733331000000000017d331d31510000000000d0000000
0017a95133315510001aa91d66610000001a9d333610000001633363333333610173dd6110000000001631d3610000000017a913331100000000000000000000
01aa951d6661000001995101d3310000001a951d663100000163d36333333361016313633111000001dd333661100000001aa9516661000000d0000000000000
01955101d33100001a510001d331000001a95101d33310000173136ddddddd6101d3336d33331161017a911d3331100001995101d3310000000000000d000000
1a510001d33100001910001d33100000019510001d333100016331d111111110001dd11dd333366101aa9511d333311001a510001d3310000000000000000000
19100001d33100001100001d331000000195100001d33310001dd510000000000017a95111ddd6100199510011d33661019100001d33100000000000d0000000
11000001d33100000000001d3310000001a10000001d33610016d95100000000001aa9510011110001a510000011d6610110000001d331000000000000d00000
00000001d3310000000001d331000000019100000001d66100017a9500000000001995100000000001951000000011100000000001d331000000000000000000
00000001d3310000000001d3310000000110000000001110000017a510000000001a95100000000000191000000000000000000000166610000000000d000000
00000001d331000000000166610000000000000000000000000001a9510000000001951000000000001110000000000000000000000111000000000000000000
00000001666100000000001110000000000000000000000000000011a910000000001910000000000000000000000000000000000000000000000000d0000000
00000000111000000000000000000000000000000000000000000000111000000000011000000000000000000000000000000000000000000000000000000000
__map__
3705060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f202122232425262728292a2b2c2d2e2f303132333435363738393a3b000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3716141311100f0e0e0d0c0c0b0b0b0b0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0b0b0b0b0c0c0d0e0e0f1011131416000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3105060708090a0b0c0d0e0f101010101010101010101010101010101010101010101010101010101112131415161718191a000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
311516171718191a1b1c1c1d1e1f202122232425262728292a2b2c2d2e2f303132333435363738393a3a3b3c3c3d3d3e3f3f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
4805060708090a0b0c0d0e0f101010101010101010101010101112131415161718191a1b1c1d1e1f202122232425262728292a2b2c2d2e2f303030303030303132333435363738393a00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
481516171718191a1b1c1c1d1e1f202122232425262728292a2b2c2d2e2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f303132333435363738393a3b3b3c3c3d3d3e3e3f3f00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
6805060708090a0b0c0d0e0f101010101010101010101010101112131415161718191a1b1c1d1e1f202122232425262728292a2b2c2d2e2f303132333435363738393a3b3c3d3e3f404142434445464748494a4b4c4d4e4f505050505050505152535455565758595a0000000000000000000000000000000000000000000000
681516171718191a1b1c1c1d1e1f202122232425262728292a2b2c2d2e2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f303132333435363738393a3b3b3c3c3d3d3e3e3f3f0000000000000000000000000000000000000000000000
0201010100000000000101010203030304040404040303030000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0a0a0a0a04040404040404040404040404040404040404040000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0707070709090909090909090909090909090909090909090000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0707070909090909090909090909090909090909090909090000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0707070a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0a0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000001010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000001010101010101010101010000000000000000000000000000000000000000000000000000000000000000000101010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000001010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000010101010100000000000000000000000000000000000000000000000000000000000000000000
__sfx__
00040000160340110340000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000400002403402b0340000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000400002403402b03403003400000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000400002403402803402b034034034000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000400002403402b0340300340340340370340000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000400002b03402803402403401f0340240340000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
