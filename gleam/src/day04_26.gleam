import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import simplifile

pub fn main() -> Nil {
  let assert Ok(f) = simplifile.read("input/26_04.txt")

  // let line = "o??v???y"

  let _f =
    "rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
"

  let _f =
    "rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r
"
  let input =
    f
    |> string.trim
    |> string.split(on: "\n")

  let res =
    input
    |> list.map(fn(line) { count_line(line) })

  echo int.sum(res)

  let input_merged = f |> string.trim |> string.replace("\n", "")
  let res2 = count_line(input_merged)
  echo res2
  // echo do_find(0, cmap)
  Nil
}

fn count_line(line: String) -> Int {
  let cmap =
    line
    |> string.to_graphemes
    |> list.index_map(fn(c, i) { #(i, c) })
    |> list.filter(fn(c) { c.1 != "?" })
  do_find(1, cmap)
}

fn do_find(i: Int, cmap: List(#(Int, String))) -> Int {
  let mod_set =
    cmap
    |> list.map(fn(c) { #(c.0 % i, c.1) })
    |> set.from_list

  let grouped =
    mod_set
    |> set.to_list
    |> list.group(fn(c) { c.1 })
    |> dict.map_values(fn(_k, v) {
      v |> list.map(fn(c) { c.0 }) |> set.from_list
    })
    |> dict.to_list

  // echo grouped

  let clash =
    grouped
    |> list.combination_pairs()
    |> list.any(fn(p) { !set.is_disjoint(p.0.1, p.1.1) })

  // echo i
  // echo mod_set
  // let clash =
  //   mod_set
  //   |> list.combination_pairs
  //   |> list.any(fn(p) { p.0.0 == p.1.0 && p.0.1 != p.1.1 })

  let found = !clash
  case found {
    False -> do_find(i + 1, cmap)
    True -> i
  }
}
