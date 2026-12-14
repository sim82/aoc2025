import aoc19/intcode.{run_to_end_io}
import gleam/dict
import gleam/int
import gleam/io
import gleam/result
import util/dir.{type Dir}
import util/vec.{type Vec2, Vec2}

type Turtle {
  Turtle(canvas: dict.Dict(Vec2, Int), dir: Dir, pos: Vec2, phase: Bool)
}

pub fn main() -> Nil {
  let mem = intcode.read("19_11.txt")

  let turtle =
    Turtle([#(Vec2(0, 0), 1)] |> dict.from_list, dir.North, Vec2(0, 0), False)

  let out =
    run_to_end_io(
      intcode.Peripherals(mem, turtle, 0, 0),
      fn(turtle) {
        #(turtle, dict.get(turtle.canvas, turtle.pos) |> result.unwrap(0))
      },
      fn(turtle, v) {
        // let step = ioacc.0
        case turtle.phase {
          False -> {
            #(
              Turtle(
                dict.insert(turtle.canvas, turtle.pos, v),
                turtle.dir,
                turtle.pos,
                True,
              ),
              True,
            )
          }
          True -> {
            let dir = case v {
              0 -> dir.rotate_ccw(turtle.dir)
              _ -> dir.rotate_cw(turtle.dir)
            }
            let pos = dir.walk(turtle.pos, dir)

            #(Turtle(turtle.canvas, dir, pos, False), True)
          }
        }
      },
    )

  echo dict.size(out.ioacc.canvas)
  echo out.ioacc.canvas

  int.range(-20, 20, Nil, fn(_, y) {
    let line =
      int.range(-40, 40, "", fn(s, x) {
        let cj = case dict.get(out.ioacc.canvas, Vec2(x, y)) {
          Ok(1) -> "#"
          _ -> " "
        }
        s <> cj
      })

    io.println(line)
    Nil
  })
  Nil
}
