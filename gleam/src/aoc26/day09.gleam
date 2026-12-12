import gleam/dict
import gleam/list
import gleam/string
import util/input

pub fn main() -> Nil {
  let _f = input.read("26_09.txt")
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

  let _open =
    input
    |> dict.filter(fn(_, v) { v == "." })
    |> dict.keys
    |> echo
  Nil
}
