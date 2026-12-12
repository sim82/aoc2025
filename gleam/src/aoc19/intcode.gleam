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

pub fn run_to_end(mem: dict.Dict(Int, Int), ip: Int) -> dict.Dict(Int, Int) {
  run_to_end_io(mem, ip, fn() { panic as "IO read not implemented." }, fn(_) {
    panic as "IO write not implemented."
  })
}

pub fn run_to_end_io(
  mem: dict.Dict(Int, Int),
  ip: Int,
  ioread: fn() -> Int,
  iowrite: fn(Int) -> Nil,
) -> dict.Dict(Int, Int) {
  case run_io(mem, ip, ioread, iowrite) {
    #(new_ip, mem) if new_ip == ip -> mem
    #(new_ip, mem) -> run_to_end_io(mem, new_ip, ioread, iowrite)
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
  mem: dict.Dict(Int, Int),
  ip: Int,
  ioread: fn() -> Int,
  iowrite: fn(Int) -> Nil,
) -> #(Int, dict.Dict(Int, Int)) {
  let opcode = mem_read(mem, ip)
  let assert Ok(op) = int.modulo(opcode, 100)
  let addrmode = opcode / 100
  let assert Ok(mode_1) = int.modulo(addrmode, 10)
  let addrmode = addrmode / 10
  let assert Ok(mode_2) = int.modulo(addrmode, 10)
  let addrmode = addrmode / 10
  let assert Ok(mode_3) = int.modulo(addrmode, 10)

  case op {
    1 -> {
      let da = mem_read(mem, ip + 3)
      let op1 = param_read(mem, ip + 1, mode_1)
      let op2 = param_read(mem, ip + 2, mode_2)

      #(ip + 4, mem_write(mem, da, op1 + op2))
    }
    2 -> {
      let da = mem_read(mem, ip + 3)
      let op1 = param_read(mem, ip + 1, mode_1)
      let op2 = param_read(mem, ip + 2, mode_2)
      #(ip + 4, mem_write(mem, da, op1 * op2))
    }
    3 -> {
      let ia = mem_read(mem, ip + 1)
      #(ip + 2, mem_write(mem, ia, ioread()))
    }
    4 -> {
      let o = param_read(mem, ip + 1, mode_1)
      iowrite(o)
      #(ip + 2, mem)
    }
    5 -> {
      let o = param_read(mem, ip + 1, mode_1)
      let ta = param_read(mem, ip + 2, mode_2)

      case o {
        0 -> #(ip + 3, mem)
        _ -> #(ta, mem)
      }
    }
    6 -> {
      let o = param_read(mem, ip + 1, mode_1)
      let ta = param_read(mem, ip + 2, mode_2)

      case o {
        0 -> #(ta, mem)
        _ -> #(ip + 3, mem)
      }
    }
    7 -> {
      let op1 = param_read(mem, ip + 1, mode_1)
      let op2 = param_read(mem, ip + 2, mode_2)
      let da = mem_read(mem, ip + 3)
      let o = case op1 < op2 {
        True -> 1
        False -> 0
      }

      #(ip + 4, mem_write(mem, da, o))
    }
    8 -> {
      let op1 = param_read(mem, ip + 1, mode_1)
      let op2 = param_read(mem, ip + 2, mode_2)
      let da = mem_read(mem, ip + 3)
      let o = case op1 == op2 {
        True -> 1
        False -> 0
      }
      #(ip + 4, mem_write(mem, da, o))
    }
    99 -> #(ip, mem)
    inst -> panic as { "Invalid instruction. " <> int.to_string(inst) }
  }
}
