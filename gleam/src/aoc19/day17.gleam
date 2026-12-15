import aoc19/intcode.{run_to_end_io}
import gleam/dict
import gleam/erlang/process
import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import util/dir
import util/term
import util/vec.{type Vec2, Vec2}
import yog/traversal

type Screen {
  Screen(map: dict.Dict(Vec2, String), pos: Vec2)
}

type RawTrace {
  Rot
  Move
}

type MidTrace {
  RotateCw(n: Int)
  Forward(n: Int)
}

type Trace {
  L
  R
  F(Int)
}

pub fn main() -> Nil {
  let mem = intcode.read("19_17.txt")

  let screen = Screen(dict.new(), Vec2(0, 0))
  let out =
    intcode.run_to_end_io(
      intcode.Peripherals(mem, screen, 0, 0),
      fn(screen) { #(screen, 0) },
      fn(screen, v) {
        case v {
          10 -> #(Screen(..screen, pos: Vec2(0, screen.pos.y + 1)), True)
          _ -> {
            let assert Ok(c) = string.utf_codepoint(v)
            let v = string.from_utf_codepoints([c])
            let map = dict.insert(screen.map, screen.pos, v)
            let pos = Vec2(..screen.pos, x: screen.pos.x + 1)
            #(Screen(map, pos), True)
          }
        }
      },
    )

  let _ = term.term_init
  term.draw_string_tiles(out.ioacc.map)
  let _ = term.term_reset

  let map = out.ioacc.map

  let assert [droid] =
    map
    |> dict.filter(fn(_k, v) {
      case v {
        "^" | "v" | ">" | "<" -> True
        _ -> False
      }
    })
    |> dict.to_list

  let droid_pos = droid.0
  let droid_dir = case droid.1 {
    "^" -> dir.North
    "v" -> dir.South
    ">" -> dir.East
    "<" -> dir.West
    _ -> panic as "unknown dir"
  }
  echo droid_pos as "pos"
  echo droid_dir as "dir"
  let scaffolding =
    map
    |> dict.filter(fn(_k, v) { v == "#" })
    |> dict.keys
    |> set.from_list
    // droid also sits on scaffold
    |> set.insert(droid_pos)

  let intersections =
    scaffolding
    |> set.filter(fn(pos) {
      vec.neighbors4(pos)
      |> list.all(fn(n) { dict.get(map, n) == Ok("#") })
    })
    |> set.to_list

  intersections
  |> list.map(fn(pos) { pos.x * pos.y })
  |> int.sum
  |> echo

  let intersections = set.from_list(intersections)

  let assert [end] =
    scaffolding
    |> set.filter(fn(pos) {
      pos != droid_pos
      && vec.neighbors4(pos)
      |> list.count(fn(n) { set.contains(scaffolding, n) })
      == 1
    })
    |> set.to_list
    |> echo

  let raw_trace =
    trace_forward(
      scaffolding,
      droid_pos,
      droid_dir,
      set.new(),
      end,
      intersections,
    )

  let trace =
    raw_trace
    |> list.reverse
    |> list.fold([], fn(acc, t) {
      case acc {
        [] -> {
          case t {
            Rot -> [RotateCw(1)]
            Move -> [Forward(1)]
          }
        }
        [head, ..tail] ->
          case head, t {
            RotateCw(n), Rot -> [RotateCw(n + 1), ..tail]
            RotateCw(n), Move -> [Forward(1), RotateCw(n), ..tail]
            Forward(n), Move -> [Forward(n + 1), ..tail]
            Forward(n), Rot -> [RotateCw(1), Forward(n), ..tail]
          }
      }
    })
    |> echo
    |> list.map(fn(t) {
      case t {
        RotateCw(1) -> R
        RotateCw(3) -> L
        Forward(n) -> F(n)
        _ -> panic as "unhandled trace"
      }
    })
    |> echo

  Nil
}

fn trace_forward(
  scaffolding: set.Set(Vec2),
  pos: Vec2,
  dir: dir.Dir,
  closed: set.Set(Vec2),
  end: Vec2,
  intersections: set.Set(Vec2),
) -> List(RawTrace) {
  // echo pos
  // process.sleep(200)
  case pos == end {
    True -> []
    False -> {
      let next = dir.walk(pos, dir)
      case
        set.contains(scaffolding, next)
        && { !set.contains(closed, next) || set.contains(intersections, next) }
      {
        True -> [
          Move,
          ..trace_forward(
            scaffolding,
            next,
            dir,
            set.insert(closed, pos),
            end,
            intersections,
          )
        ]
        False -> [
          Rot,
          ..trace_forward(
            scaffolding,
            pos,
            dir.rotate_cw(dir),
            closed,
            end,
            intersections,
          )
        ]
      }
    }
  }
}
