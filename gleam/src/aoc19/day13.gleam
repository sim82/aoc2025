import aoc19/intcode.{run_to_end_io}
import gleam/dict
import util/vec.{type Vec2, Vec2}

type Screen {
  Screen(canvas: dict.Dict(Vec2, Int), phase: Int, pos: Vec2)
}

pub fn main() -> Nil {
  let mem = intcode.read("19_13.txt")

  let screen = Screen(dict.new(), 0, Vec2(0, 0))

  let out =
    run_to_end_io(
      intcode.Peripherals(mem, screen, 0, 0),
      fn(screen) {
        //
        #(screen, 0)
      },
      fn(screen, v) {
        case screen.phase {
          0 -> #(Screen(..screen, phase: 1, pos: Vec2(v, 0)), True)

          1 -> #(
            Screen(..screen, phase: 2, pos: Vec2(..screen.pos, y: v)),
            True,
          )
          2 -> #(
            Screen(
              ..screen,
              canvas: dict.insert(screen.canvas, screen.pos, v),
              phase: 0,
            ),
            True,
          )
          _ -> panic as "unknown phase"
        }
      },
    )

  echo dict.size(out.ioacc.canvas)
  dict.filter(out.ioacc.canvas, fn(_, v) { v == 2 }) |> dict.size |> echo
  // int.range(-20, 20, Nil, fn(_, y) {
  //   let line =
  //     int.range(-40, 40, "", fn(s, x) {
  //       let cj = case dict.get(out.ioacc.canvas, Vec2(x, y)) {
  //         Ok(1) -> "#"
  //         _ -> " "
  //       }
  //       s <> cj
  //     })

  //   io.println(line)
  //   Nil
  // })
  Nil
}
