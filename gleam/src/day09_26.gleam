import gleam/bool
import gleam/dict
import gleam/int
import gleam/list
import gleam/order
import gleam/result
import gleam/set
import gleam/string
import simplifile

type Vec2 {
  Vec2(x: Int, y: Int)
}

pub fn main() -> Nil {
  let assert Ok(f) = simplifile.read("input/26_09.txt")
  let f =
    "
...#..
......
F...F.
L..7..
......
...#..
  "
  let input =
    f
    |> string.trim
    |> string.split("\n")
    |> list.index_fold([], fn(acc, line, y) {
      line
      |> string.to_graphemes
      |> list.index_fold(acc, fn(inner_acc, char, x) {
        [#(#(x, y), char), ..inner_acc]
        // case char {
        //   "@" -> [#(x, y), ..inner_acc]
        //   _ -> inner_acc
        // }
      })
    })
    |> dict.from_list
    |> echo

  let open =
    input
    |> dict.filter(fn(_, v) { v == "." })
    |> dict.keys
    |> echo
  Nil
}

fn plugs_from(fields: dict.Dict(Vec2, List(Int)), v: Vec2) -> set.Set(Int) {
  let plugs = plugs |> dict.from_list
  ns
  |> list.flat_map(fn(d) {
    let n = vec2_add(v, d)
    dict.get(fields, n) |> result.unwrap([])
  })
  |> set.from_list
}

fn vec2_add(a: Vec2, b: Vec2) -> Vec2 {
  Vec2(a.x + b.x, a.y + b.y)
}

const ns: List(Vec2) = [
  Vec2(-1, 0),
  Vec2(1, 0),
  Vec2(0, -1),
  Vec2(0, 1),
]

const plugs: List(#(String, List(Int))) = [
  #("#", []),
  #("F", [1, 3]),
  #("L", [1, 2]),
  #("J", [0, 2]),
  #("7", [0, 3]),
]

const closed: List(#(String, List(Int))) = [
  #("#", [0, 1, 2, 3]),
  #("J", [1, 3]),
  #("7", [1, 2]),
  #("F", [0, 2]),
  #("L", [0, 3]),
]
