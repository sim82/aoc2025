import aoc19/intcode
import argv
import gleam/dict
import gleam/int
import gleam/io

pub fn main() -> Nil {
  case argv.load().arguments {
    ["disassemble", filename] -> disassemble(filename)
    _ -> panic as "unhandled args"
  }
  Nil
}

fn disassemble(filename: String) -> Nil {
  let assert code = intcode.read_aux(filename)

  print_ops(code, 0, True)
}

fn print_ops(code: dict.Dict(Int, Int), ip: Int, stop_on_halt: Bool) -> Nil {
  case dict.has_key(code, ip) {
    True -> {
      let next_ip = op(code, ip)
      case stop_on_halt, dict.get(code, next_ip) {
        True, Ok(99) -> {
          io.println("<stop on first halt>")
        }
        _, _ -> print_ops(code, next_ip, stop_on_halt)
      }
    }
    False -> Nil
  }
}

fn format_mode(code: dict.Dict(Int, Int), mode: Int, ptr: Int) -> String {
  case mode {
    0 -> {
      let assert Ok(addr) = dict.get(code, ptr)
      int.to_string(addr)
    }
    1 -> {
      let assert Ok(v) = dict.get(code, ptr)
      "#" <> int.to_string(v)
    }
    2 -> {
      let assert Ok(addr) = dict.get(code, ptr)
      "@" <> int.to_string(addr)
    }
    _ -> panic as "Unknown parameter mode"
  }
}

fn op(code: dict.Dict(Int, Int), ip: Int) -> Int {
  let assert Ok(opcode) = dict.get(code, ip)
  let assert Ok(op) = int.modulo(opcode, 100)
  let addrmode = opcode / 100
  let assert Ok(mode_1) = int.modulo(addrmode, 10)
  let addrmode = addrmode / 10
  let assert Ok(mode_2) = int.modulo(addrmode, 10)
  let addrmode = addrmode / 10
  let assert Ok(mode_3) = int.modulo(addrmode, 10)

  io.print(int.to_string(ip) <> ":\t")
  let size = case op {
    1 -> {
      io.println("add" <> format_params3(code, ip, mode_1, mode_2, mode_3))
      4
    }
    2 -> {
      io.println("mul" <> format_params3(code, ip, mode_1, mode_2, mode_3))
      4
    }
    3 -> {
      io.println("read" <> format_params1(code, ip, mode_1))
      2
    }
    4 -> {
      io.println("write" <> format_params1(code, ip, mode_1))
      2
    }
    5 -> {
      io.println("jmp if true" <> format_params2(code, ip, mode_1, mode_2))
      3
    }
    6 -> {
      io.println("jmp if false" <> format_params2(code, ip, mode_1, mode_2))
      3
    }
    7 -> {
      io.println("lt" <> format_params3(code, ip, mode_1, mode_2, mode_3))
      4
    }
    8 -> {
      io.println("eq" <> format_params3(code, ip, mode_1, mode_2, mode_3))
      4
    }
    9 -> {
      io.println("modify rb" <> format_params1(code, ip, mode_1))
      2
    }
    99 -> {
      io.println("halt")
      1
    }
    x -> {
      io.println("unknown: " <> int.to_string(x))
      1
    }
  }
  ip + size
}

fn format_params3(
  code: dict.Dict(Int, Int),
  ip: Int,
  mode_1: Int,
  mode_2: Int,
  mode_3: Int,
) -> String {
  " "
  <> format_mode(code, mode_1, ip + 1)
  <> ", "
  <> format_mode(code, mode_2, ip + 2)
  <> ", "
  <> format_mode(code, mode_3, ip + 3)
}

fn format_params2(
  code: dict.Dict(Int, Int),
  ip: Int,
  mode_1: Int,
  mode_2: Int,
) -> String {
  " "
  <> format_mode(code, mode_1, ip + 1)
  <> ", "
  <> format_mode(code, mode_2, ip + 2)
}

fn format_params1(code: dict.Dict(Int, Int), ip: Int, mode_1: Int) -> String {
  " " <> format_mode(code, mode_1, ip + 1)
}
