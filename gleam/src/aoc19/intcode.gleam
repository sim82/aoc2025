import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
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
    Peripherals(mem, Nil, Nil, ip),
    fn(_) { panic as "IO read not implemented." },
    fn(_, _) { panic as "IO write not implemented." },
  ).mem
}

pub type Peripherals(i, o) {
  Peripherals(mem: dict.Dict(Int, Int), iacc: i, oacc: o, ip: Int)
}

pub fn run_to_end_io(
  peripherals: Peripherals(i, o),
  ioread: fn(i) -> #(i, Int),
  iowrite: fn(o, Int) -> #(o, Bool),
) -> Peripherals(i, o) {
  case run_io(peripherals, ioread, iowrite) {
    #(peripherals, cont) if !cont -> peripherals
    #(peripherals, _) -> run_to_end_io(peripherals, ioread, iowrite)
  }
}

pub fn mem_read(mem: dict.Dict(Int, Int), ptr: Int) -> Int {
  case dict.get(mem, ptr) {
    Ok(n) -> n
    Error(_) -> panic as { "Segmentation fault. " <> int.to_string(ptr) }
  }
}

pub fn mem_write(
  mem: dict.Dict(Int, Int),
  ptr: Int,
  i: Int,
) -> dict.Dict(Int, Int) {
  case dict.has_key(mem, ptr) {
    False ->
      io.print("warning: write address out of range: " <> int.to_string(ptr))
    True -> {
      Nil
    }
  }
  dict.insert(mem, ptr, i)
}

fn param_read(mem, ptr, mode) -> Int {
  case mode {
    0 -> {
      let oa = mem_read(mem, ptr)
      mem_read(mem, oa)
    }
    1 -> mem_read(mem, ptr)
    _ -> panic as { "Unknown parameter mode. " <> int.to_string(mode) }
  }
}

pub fn run_io(
  peripherals: Peripherals(i, o),
  ioread: fn(i) -> #(i, Int),
  iowrite: fn(o, Int) -> #(o, Bool),
) -> #(Peripherals(i, o), Bool) {
  let mem = peripherals.mem
  let iacc = peripherals.iacc
  let oacc = peripherals.oacc
  let ip = peripherals.ip
  let opcode = mem_read(mem, ip)
  let assert Ok(op) = int.modulo(opcode, 100)
  let addrmode = opcode / 100
  let assert Ok(mode_1) = int.modulo(addrmode, 10)
  let addrmode = addrmode / 10
  let assert Ok(mode_2) = int.modulo(addrmode, 10)
  let addrmode = addrmode / 10
  let assert Ok(_mode_3) = int.modulo(addrmode, 10)

  case op {
    // add
    1 -> {
      let da = mem_read(mem, ip + 3)
      let op1 = param_read(mem, ip + 1, mode_1)
      let op2 = param_read(mem, ip + 2, mode_2)

      #(Peripherals(mem_write(mem, da, op1 + op2), iacc, oacc, ip + 4), True)
    }
    // mul
    2 -> {
      let da = mem_read(mem, ip + 3)
      let op1 = param_read(mem, ip + 1, mode_1)
      let op2 = param_read(mem, ip + 2, mode_2)
      #(Peripherals(mem_write(mem, da, op1 * op2), iacc, oacc, ip + 4), True)
    }
    // read
    3 -> {
      let ia = mem_read(mem, ip + 1)
      let #(iacc, v) = ioread(iacc)
      #(Peripherals(mem_write(mem, ia, v), iacc, oacc, ip + 2), True)
    }
    // write
    4 -> {
      let o = param_read(mem, ip + 1, mode_1)
      let #(oacc, cont) = iowrite(oacc, o)
      #(Peripherals(mem, iacc, oacc, ip + 2), cont)
    }
    // jmp if true
    5 -> {
      let o = param_read(mem, ip + 1, mode_1)
      let ta = param_read(mem, ip + 2, mode_2)

      case o {
        0 -> #(Peripherals(mem, iacc, oacc, ip + 3), True)
        _ -> #(Peripherals(mem, iacc, oacc, ta), True)
      }
    }
    // jmp if false
    6 -> {
      let o = param_read(mem, ip + 1, mode_1)
      let ta = param_read(mem, ip + 2, mode_2)

      case o {
        0 -> #(Peripherals(mem, iacc, oacc, ta), True)
        _ -> #(Peripherals(mem, iacc, oacc, ip + 3), True)
      }
    }
    // lt
    7 -> {
      let op1 = param_read(mem, ip + 1, mode_1)
      let op2 = param_read(mem, ip + 2, mode_2)
      let da = mem_read(mem, ip + 3)
      let o = case op1 < op2 {
        True -> 1
        False -> 0
      }

      #(Peripherals(mem_write(mem, da, o), iacc, oacc, ip + 4), True)
    }
    // eq
    8 -> {
      let op1 = param_read(mem, ip + 1, mode_1)
      let op2 = param_read(mem, ip + 2, mode_2)
      let da = mem_read(mem, ip + 3)
      let o = case op1 == op2 {
        True -> 1
        False -> 0
      }
      #(Peripherals(mem_write(mem, da, o), iacc, oacc, ip + 4), True)
    }
    // halt
    99 -> #(Peripherals(mem, iacc, oacc, ip), False)
    inst -> panic as { "Invalid instruction. " <> int.to_string(inst) }
  }
}

pub fn is_halt(peripherials: Peripherals(_, _)) -> Bool {
  let opcode = mem_read(peripherials.mem, peripherials.ip)

  int.modulo(opcode, 100) == Ok(99)
}
