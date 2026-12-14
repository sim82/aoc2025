import aoc19/intcode.{run_to_end_io}

pub fn main() -> Nil {
  let mem = intcode.read("19_09.txt")

  let ioacc = #([1], [])
  let out =
    run_to_end_io(
      intcode.Peripherals(mem, ioacc, 0, 0),
      fn(_iacc) {
        case ioacc {
          #([head, ..tail], o) -> #(#(tail, o), head)
          #([], _) -> panic as "eof"
        }
      },
      fn(ioacc, v) { #(#(ioacc.0, [v, ..ioacc.1]), True) },
    )
  echo out.ioacc.1
  let ioacc = #([2], [])
  let out =
    run_to_end_io(
      intcode.Peripherals(mem, ioacc, 0, 0),
      fn(ioacc) {
        case ioacc {
          #([head, ..tail], o) -> #(#(tail, o), head)
          #([], _) -> panic as "eof"
        }
      },
      fn(ioacc, v) { #(#(ioacc.0, [v, ..ioacc.1]), True) },
    )
  echo out.ioacc.0
  Nil
}
