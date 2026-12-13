import aoc19/intcode.{run_to_end_io}

pub fn main() -> Nil {
  let mem = intcode.read("19_09.txt")

  let out =
    run_to_end_io(
      intcode.Peripherals(mem, [1], [], 0, 0),
      fn(iacc) {
        case iacc {
          [head, ..tail] -> #(tail, head)
          [] -> panic as "eof"
        }
      },
      fn(oacc, v) { #([v, ..oacc], True) },
    )
  echo out.oacc
  let out =
    run_to_end_io(
      intcode.Peripherals(mem, [2], [], 0, 0),
      fn(iacc) {
        case iacc {
          [head, ..tail] -> #(tail, head)
          [] -> panic as "eof"
        }
      },
      fn(oacc, v) { #([v, ..oacc], True) },
    )
  echo out.oacc
  Nil
}
