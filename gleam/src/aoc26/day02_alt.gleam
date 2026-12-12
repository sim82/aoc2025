import gleam/dict
import gleam/list
import gleam/result
import gleam/string
import simplifile

const base_pattern = ["r", "o", "y", "g", "b", "v"]

const back_pattern = ["r", "v", "b", "g", "y", "o"]

pub fn main() -> Nil {
  let assert Ok(f) = simplifile.read("input/26_02.txt")

  let input =
    f
    |> string.trim
    |> string.to_graphemes

  echo walk_pattern(input)

  let counts =
    input
    |> list.group(fn(x) { x })
    |> dict.map_values(fn(_, v) { list.length(v) })

  let long =
    back_pattern
    |> list.flat_map(fn(p) {
      list.repeat(p, dict.get(counts, p) |> result.unwrap(0))
    })

  echo walk_pattern(long)

  Nil
}

// Instead of walking a cycled yielder one step at a time, sum the cyclic
// distance from each input character to the next: starting on the first
// "r" (position 0), the position after `total` steps is `total % n`, and
// each character always costs at least one step, so landing on the current
// position itself takes a full lap of n steps.
fn walk_pattern(input: List(String)) -> Int {
  let positions =
    base_pattern
    |> list.index_map(fn(c, i) { #(c, i) })
    |> dict.from_list

  let n = list.length(base_pattern)

  input
  |> list.fold(0, fn(total, c) {
    let assert Ok(target) = dict.get(positions, c)
    let d = target - total % n
    total + case d > 0 {
      True -> d
      False -> d + n
    }
  })
}
