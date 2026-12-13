import aoc19/intcode.{run_to_end_io}
import gleam/dict
import gleam/int
import gleam/io
import gleam/result
import gleam/set
import util/dir
import util/vec

pub fn main() -> Nil {
  let mem = intcode.read("19_11.txt")

  let canvas = set.new()
  let canvas = [vec.Vec2(0, 0)] |> set.from_list
  let acc = #(False, canvas, dir.North, vec.Vec2(0, 0))

  let out =
    run_to_end_io(
      intcode.Peripherals(mem, acc, 0, 0),
      fn(ioacc) {
        let canvas = ioacc.1
        let pos = ioacc.3
        let c = case set.contains(canvas, pos) {
          True -> 1
          False -> 0
        }
        #(ioacc, c)
      },
      fn(ioacc, v) {
        let step = ioacc.0
        case step {
          False -> {
            let canvas = ioacc.1
            let dir = ioacc.2
            let pos = ioacc.3
            let color = case v {
              0 -> set.delete(canvas, pos)
              _ -> set.insert(canvas, pos)
            }

            #(#(True, color, dir, pos), True)
          }
          True -> {
            let canvas = ioacc.1
            let dir = ioacc.2
            let pos = ioacc.3

            let dir = case v {
              0 -> dir.rotate_ccw(dir)
              _ -> dir.rotate_cw(dir)
            }
            let pos = dir.walk(pos, dir)
            #(#(False, canvas, dir, pos), True)
          }
        }
      },
    )

  echo set.size(out.ioacc.1)
  echo out.ioacc.1

  int.range(0, 10, Nil, fn(_, y) {
    let line =
      int.range(0, 40, "", fn(s, x) {
        let cj = case set.contains(out.ioacc.1, vec.Vec2(x, y)) {
          True -> "#"
          False -> " "
        }
        s <> cj
      })

    io.println(line)
    Nil
  })
  Nil
}
