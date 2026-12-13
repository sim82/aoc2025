import aoc19/intcode.{Peripherals, run_to_end_io}

pub fn main() -> Nil {
  let mem = intcode.read("19_05.txt")
  let _mem1 =
    run_to_end_io(
      Peripherals(mem, Nil, Nil, 0, 0),
      fn(_) { #(Nil, 1) },
      fn(_, o) {
        echo o
        #(Nil, True)
      },
    )

  let _mem2 =
    run_to_end_io(
      Peripherals(mem, Nil, Nil, 0, 0),
      fn(_) { #(Nil, 5) },
      fn(_, o) {
        echo o
        #(Nil, True)
      },
    )

  Nil
}
