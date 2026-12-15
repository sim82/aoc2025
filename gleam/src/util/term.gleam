import etch/command
import etch/erlang/tty
import etch/stdout
import etch/terminal
import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import util/vec.{type Vec2, Vec2}

pub fn term_init() -> Nil {
  let assert Ok(_) = tty.enter_raw()

  stdout.execute([
    // enter alternate screeen to not affect main buffer.
    command.EnterAlternateScreen,
    command.Clear(terminal.All),
    command.HideCursor,
    command.DisableLineWrap,
  ])
  Nil
}

pub fn term_reset() -> Nil {
  stdout.execute([command.LeaveAlternateScreen])
  Nil
}

pub fn draw_tiles(
  tiles: dict.Dict(Vec2, Int),
  char_map: dict.Dict(Int, String),
) {
  let #(columns, rows) = tty.window_size() |> result.unwrap(#(2, 2))

  let min =
    tiles |> dict.keys |> list.fold(Vec2(1_000_000, 100_000), vec.vec2_min)

  let xmin = min.x
  let ymin = min.y
  let q =
    int.range(ymin, ymin + rows, [command.Clear(terminal.All)], fn(acc, y) {
      int.range(xmin, xmin + columns, acc, fn(acc, x) {
        let c =
          dict.get(tiles, Vec2(x, y))
          |> result.map(fn(t) { dict.get(char_map, t) })
          |> result.flatten
          |> result.unwrap(" ")
        [command.Print(c), command.MoveTo(x - xmin, y - ymin), ..acc]
      })
    })
  stdout.execute(q |> list.reverse)
}

pub fn draw_string_tiles(tiles: dict.Dict(Vec2, String)) {
  let #(columns, rows) = tty.window_size() |> result.unwrap(#(2, 2))

  let min =
    tiles |> dict.keys |> list.fold(Vec2(1_000_000, 100_000), vec.vec2_min)

  let xmin = min.x
  let ymin = min.y
  let q =
    int.range(ymin, ymin + rows, [command.Clear(terminal.All)], fn(acc, y) {
      int.range(xmin, xmin + columns, acc, fn(acc, x) {
        let c = dict.get(tiles, Vec2(x, y)) |> result.unwrap(" ")
        [command.Print(c), command.MoveTo(x - xmin, y - ymin), ..acc]
      })
    })
  stdout.execute(q |> list.reverse)
}
