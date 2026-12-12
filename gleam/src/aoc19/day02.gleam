import aoc19/intcode.{mem_read, mem_write, run_to_end}
import gleam/int
import gleam/list

pub fn main() -> Nil {
  let mem = intcode.read("19_02.txt")
  let mem = mem |> mem_write(1, 12) |> mem_write(2, 2)
  let mem1 = run_to_end(mem, 0) |> echo
  echo mem_read(mem1, 0)

  let res2 =
    int.range(0, 100, [], fn(acc, noun) {
      let mem = mem |> mem_write(1, noun)
      int.range(0, 100, acc, fn(acc, verb) {
        let mem = mem |> mem_write(2, verb)
        let mem = run_to_end(mem, 0)
        [#(noun, verb, mem_read(mem, 0)), ..acc]
      })
    })

  let assert Ok(rt) = res2 |> list.find(fn(t) { t.2 == 19_690_720 }) |> echo
  echo rt.0 * 100 + rt.1

  Nil
}
