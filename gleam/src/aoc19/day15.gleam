import aoc19/intcode.{run_to_end_io}
import gleam/dict
import gleam/int
import gleam/list
import util/dir
import util/term
import util/vec.{Vec2}
import yog/traversal

pub fn main() -> Nil {
  let mem = intcode.read("19_15.txt")

  let _ = term.term_init
  let map =
    traversal.implicit_fold(
      from: #(Vec2(0, 0), intcode.Peripherals(mem, [], 0, 0), False),
      using: traversal.BreadthFirst,
      initial: dict.new(),
      successors_of: fn(pos: #(vec.Vec2, intcode.Peripherals(List(Int)), Bool)) -> List(
        #(vec.Vec2, intcode.Peripherals(List(Int)), Bool),
      ) {
        let #(pos, mem, _) = pos
        [dir.North, dir.South, dir.West, dir.East]
        |> list.filter_map(fn(dir) {
          let #(succ, final, out) = try_step(mem, dir)
          case succ {
            True -> Ok(#(dir.walk(pos, dir), out, final))
            False -> Error(Nil)
          }
        })
      },
      with: fn(
        acc: dict.Dict(vec.Vec2, #(Bool, Int)),
        pos: #(vec.Vec2, intcode.Peripherals(List(Int)), Bool),
        meta: traversal.WalkMetadata(
          #(vec.Vec2, intcode.Peripherals(List(Int)), Bool),
        ),
      ) -> #(traversal.WalkControl, dict.Dict(vec.Vec2, #(Bool, Int))) {
        let #(pos, _mem, final) = pos

        draw_map(acc)
        case final {
          True -> #(
            traversal.Continue,
            dict.insert(acc, pos, #(final, meta.depth)),
          )
          False -> #(
            traversal.Continue,
            dict.insert(acc, pos, #(final, meta.depth)),
          )
        }
      },
    )

  draw_map(map)
  let _ = term.term_reset
  let _ = dict.values(map) |> list.find(fn(v) { v.0 }) |> echo
  let _ =
    dict.values(map)
    |> list.map(fn(v) { v.1 })
    |> list.fold(0, int.max)
    |> echo
  let assert [goal] = map |> dict.filter(fn(_, v) { v.0 }) |> dict.keys

  traversal.implicit_fold(
    goal,
    traversal.BreadthFirst,
    0,
    successors_of: fn(pos) {
      vec.neighbors4(pos) |> list.filter(fn(pos) { dict.has_key(map, pos) })
    },
    with: fn(acc, _pos, meta) {
      #(traversal.Continue, int.max(acc, meta.depth))
    },
  )
  |> echo
  Nil
}

fn draw_map(acc: dict.Dict(vec.Vec2, #(Bool, Int))) {
  term.draw_tiles(
    acc
      |> dict.map_values(fn(k, v) {
        case v.0 {
          True -> 1
          False ->
            case k {
              Vec2(0, 0) -> 2
              _ -> 0
            }
        }
      }),
    [#(0, "#"), #(1, "X"), #(2, "S")] |> dict.from_list,
  )
  Nil
}

fn try_step(
  mem: intcode.Peripherals(List(Int)),
  dir: dir.Dir,
) -> #(Bool, Bool, intcode.Peripherals(List(Int))) {
  let droid_dir = case dir {
    dir.East -> 4
    dir.South -> 2
    dir.West -> 3
    dir.North -> 1
  }

  let out =
    run_to_end_io(mem, fn(acc) { #(acc, droid_dir) }, fn(_, v) { #([v], False) })

  case out.ioacc {
    [0] -> #(False, False, out)
    [1] -> #(True, False, out)
    [2] -> #(True, True, out)
    _ -> panic as "illegal status"
  }
}
