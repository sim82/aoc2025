import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import simplifile
import util/input

pub fn read(filename: String) -> dict.Dict(Int, Int) {
  let f = input.read(filename)
  let assert Ok(input) =
    f
    |> string.trim
    |> string.split(",")
    |> list.map(int.parse)
    |> result.all
    |> echo

  input
  |> list.index_map(fn(inst, i) { #(i, inst) })
  |> dict.from_list
}

pub fn read_aux(filename: String) -> dict.Dict(Int, Int) {
  let assert Ok(f) = simplifile.read(filename)
  let assert Ok(input) =
    f
    |> string.trim
    |> string.split(",")
    |> list.map(int.parse)
    |> result.all
    |> echo

  input
  |> list.index_map(fn(inst, i) { #(i, inst) })
  |> dict.from_list
}

pub fn example(code: String) -> dict.Dict(Int, Int) {
  let assert Ok(input) =
    code
    |> string.trim
    |> string.split(",")
    |> list.map(int.parse)
    |> result.all
    |> echo

  input
  |> list.index_map(fn(inst, i) { #(i, inst) })
  |> dict.from_list
}

pub fn run_to_end(mem: dict.Dict(Int, Int), ip: Int) -> dict.Dict(Int, Int) {
  run_to_end_io(
    Peripherals(mem, Nil, ip, 0),
    fn(_) { panic as "IO read not implemented." },
    fn(_, _) { panic as "IO write not implemented." },
  ).mem
}

pub type Peripherals(io) {
  Peripherals(mem: dict.Dict(Int, Int), ioacc: io, ip: Int, rb: Int)
}

pub fn run_to_end_io(
  peripherals: Peripherals(io),
  ioread: fn(io) -> #(io, Int),
  iowrite: fn(io, Int) -> #(io, Bool),
) -> Peripherals(io) {
  case run_io(peripherals, ioread, iowrite) {
    #(peripherals, cont) if !cont -> peripherals
    #(peripherals, _) -> run_to_end_io(peripherals, ioread, iowrite)
  }
}

pub fn mem_read(mem: dict.Dict(Int, Int), ptr: Int) -> Int {
  case dict.get(mem, ptr) {
    Ok(n) -> n
    Error(_) -> 0
    // Error(_) -> panic as { "Segmentation fault. " <> int.to_string(ptr) }
  }
}

pub fn mem_write(
  mem: dict.Dict(Int, Int),
  ptr: Int,
  i: Int,
) -> dict.Dict(Int, Int) {
  dict.insert(mem, ptr, i)
}

fn param_read(periperials: Peripherals(_), ptr, mode) -> Int {
  let mem = periperials.mem
  case mode {
    0 -> {
      let oa = mem_read(mem, ptr)
      mem_read(mem, oa)
    }
    1 -> mem_read(mem, ptr)
    2 -> {
      let oa = mem_read(mem, ptr) + periperials.rb
      mem_read(mem, oa)
    }
    _ -> panic as { "Unknown parameter mode. " <> int.to_string(mode) }
  }
}

fn param_write(
  periperals: Peripherals(_),
  ptr,
  mode,
  i,
) -> dict.Dict(Int, Int) {
  let mem = periperals.mem
  case mode {
    0 -> {
      let oa = mem_read(mem, ptr)
      mem_write(mem, oa, i)
    }
    2 -> {
      let oa = mem_read(mem, ptr) + periperals.rb
      mem_write(mem, oa, i)
    }
    _ -> panic as { "Unknown parameter mode. " <> int.to_string(mode) }
  }
}

pub fn run_io(
  peripherals: Peripherals(io),
  ioread: fn(io) -> #(io, Int),
  iowrite: fn(io, Int) -> #(io, Bool),
) -> #(Peripherals(io), Bool) {
  let mem = peripherals.mem
  let ioacc = peripherals.ioacc
  let ip = peripherals.ip
  let rb = peripherals.rb
  let opcode = mem_read(mem, ip)
  let assert Ok(op) = int.modulo(opcode, 100)
  let addrmode = opcode / 100
  let assert Ok(mode_1) = int.modulo(addrmode, 10)
  let addrmode = addrmode / 10
  let assert Ok(mode_2) = int.modulo(addrmode, 10)
  let addrmode = addrmode / 10
  let assert Ok(mode_3) = int.modulo(addrmode, 10)

  case op {
    // add
    1 -> {
      let op1 = param_read(peripherals, ip + 1, mode_1)
      let op2 = param_read(peripherals, ip + 2, mode_2)

      #(
        Peripherals(
          param_write(peripherals, ip + 3, mode_3, op1 + op2),
          ioacc,
          ip + 4,
          rb,
        ),
        True,
      )
    }
    // mul
    2 -> {
      let op1 = param_read(peripherals, ip + 1, mode_1)
      let op2 = param_read(peripherals, ip + 2, mode_2)
      #(
        Peripherals(
          param_write(peripherals, ip + 3, mode_3, op1 * op2),
          ioacc,
          ip + 4,
          rb,
        ),
        True,
      )
    }
    // read
    3 -> {
      let #(ioacc, v) = ioread(ioacc)

      #(
        Peripherals(
          param_write(peripherals, ip + 1, mode_1, v),
          ioacc,
          ip + 2,
          rb,
        ),
        True,
      )
    }
    // write
    4 -> {
      let o = param_read(peripherals, ip + 1, mode_1)
      let #(ioacc, cont) = iowrite(ioacc, o)
      #(Peripherals(mem, ioacc, ip + 2, rb), cont)
    }
    // jmp if true
    5 -> {
      let o = param_read(peripherals, ip + 1, mode_1)
      let ta = param_read(peripherals, ip + 2, mode_2)

      case o {
        0 -> #(Peripherals(mem, ioacc, ip + 3, rb), True)
        _ -> #(Peripherals(mem, ioacc, ta, rb), True)
      }
    }
    // jmp if false
    6 -> {
      let o = param_read(peripherals, ip + 1, mode_1)
      let ta = param_read(peripherals, ip + 2, mode_2)

      case o {
        0 -> #(Peripherals(mem, ioacc, ta, rb), True)
        _ -> #(Peripherals(mem, ioacc, ip + 3, rb), True)
      }
    }
    // lt
    7 -> {
      let op1 = param_read(peripherals, ip + 1, mode_1)
      let op2 = param_read(peripherals, ip + 2, mode_2)
      // let da = mem_read(mem, ip + 3)
      let o = case op1 < op2 {
        True -> 1
        False -> 0
      }

      #(
        Peripherals(
          param_write(peripherals, ip + 3, mode_3, o),
          ioacc,
          ip + 4,
          rb,
        ),
        True,
      )
    }
    // eq
    8 -> {
      let op1 = param_read(peripherals, ip + 1, mode_1)
      let op2 = param_read(peripherals, ip + 2, mode_2)
      // let da = mem_read(mem, ip + 3)
      let o = case op1 == op2 {
        True -> 1
        False -> 0
      }
      #(
        Peripherals(
          param_write(peripherals, ip + 3, mode_3, o),
          ioacc,
          ip + 4,
          rb,
        ),
        True,
      )
    }
    9 -> {
      let op1 = param_read(peripherals, ip + 1, mode_1)
      #(Peripherals(mem, ioacc, ip + 2, rb + op1), True)
    }
    // halt
    99 -> #(Peripherals(mem, ioacc, ip, rb), False)
    inst -> panic as { "Invalid instruction. " <> int.to_string(inst) }
  }
}

pub fn is_halt(peripherials: Peripherals(_)) -> Bool {
  let opcode = mem_read(peripherials.mem, peripherials.ip)

  int.modulo(opcode, 100) == Ok(99)
}
