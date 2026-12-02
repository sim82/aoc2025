import gleam/dict
import gleam/function
import gleam/int
import gleam/list
import gleam/order
import gleam/pair
import gleam/result
import gleam/string
import gleam/yielder
import simplifile

const base_pattern: List(String) = ["r", "o", "y", "g", "b", "v"]

pub fn main() -> Nil {
  let assert Ok(f) = simplifile.read("input/26_02.txt")

  let input =
    f
    |> string.trim
    |> string.to_graphemes

  // let input = "vrvbvg" |> string.to_graphemes

  echo input
  echo walk_pattern(input)

  let counts =
    input
    |> list.group(function.identity)
    |> dict.map_values(fn(_, v) { v |> list.length })

  echo counts

  let back_battern = ["r", "v", "b", "g", "y", "o"]
  let long =
    back_battern
    |> list.flat_map(fn(p) {
      // case dict.get(counts, p) {
      //   Ok(c) -> list.repeat(p, c)
      //   Error(_) -> []
      // }
      list.repeat(p, dict.get(counts, p) |> result.unwrap(0))
    })

  echo walk_pattern(long)

  Nil
}

fn walk_pattern(input: List(String)) -> Result(Int, Nil) {
  let pattern =
    base_pattern
    |> yielder.from_list
    |> yielder.cycle
    |> yielder.index

  let end =
    input
    |> list.fold(pattern, fn(p, n) {
      p
      |> yielder.drop(1)
      |> yielder.drop_while(fn(pn) { pn.0 != n })
    })

  yielder.first(end) |> result.map(fn(x) { x.1 })
}
