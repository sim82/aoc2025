import aoc19/intcode.{run_to_end_io}
import etch/command
import etch/erlang/tty
import etch/stdout
import etch/terminal
import gleam/dict
import gleam/int
import gleam/list
import gleam/order
import gleam/result
import util/term
import util/vec.{type Vec2, Vec2}

type Screen {
  Screen(canvas: dict.Dict(Vec2, Int), phase: Int, pos: Vec2)
}

type ArcadeScreen {
  ArcadeScreen(canvas: dict.Dict(Vec2, Int), phase: Int, pos: Vec2, score: Int)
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

  // part 2
  let _ = term.term_init
  let mem = dict.insert(mem, 0, 2)
  let screen = ArcadeScreen(dict.new(), 0, Vec2(0, 0), 0)

  let out =
    run_to_end_io(
      intcode.Peripherals(mem, screen, 0, 0),
      fn(screen) {
        //
        draw_screen(screen)
        let assert Ok(#(ball, _)) =
          screen.canvas |> dict.to_list() |> list.find(fn(kv) { kv.1 == 4 })
        let assert Ok(#(paddle, _)) =
          screen.canvas |> dict.to_list() |> list.find(fn(kv) { kv.1 == 3 })

        let command = case int.compare(paddle.x, ball.x) {
          order.Lt -> 1
          order.Eq -> 0
          order.Gt -> -1
        }
        #(screen, command)
      },
      fn(screen, v) {
        case screen.phase {
          0 if v != -1 -> #(
            ArcadeScreen(..screen, phase: 1, pos: Vec2(v, 0)),
            True,
          )
          1 -> #(
            ArcadeScreen(..screen, phase: 2, pos: Vec2(..screen.pos, y: v)),
            True,
          )
          2 -> #(
            ArcadeScreen(
              ..screen,
              canvas: dict.insert(screen.canvas, screen.pos, v),
              phase: 0,
            ),
            True,
          )
          0 if v == -1 -> #(ArcadeScreen(..screen, phase: 3), True)
          3 -> #(ArcadeScreen(..screen, phase: 4), True)
          4 -> #(ArcadeScreen(..screen, score: v, phase: 0), True)
          _ -> panic as "unknown phase"
        }
      },
    )

  // stdout.execute([command.LeaveAlternateScreen, command.Clear(terminal.All)])
  let _ = term.term_reset()
  echo out.ioacc.score
  Nil
}

fn draw_screen(screen: ArcadeScreen) {
  term.draw_tiles(
    screen.canvas,
    [#(0, " "), #(1, "#"), #(2, "O"), #(3, "="), #(4, "o")] |> dict.from_list,
  )
  let q = [
    command.Print("score: " <> int.to_string(screen.score)),
    command.MoveTo(40, 0),
  ]
  stdout.execute(q |> list.reverse)
  // process.sleep(16)
}
