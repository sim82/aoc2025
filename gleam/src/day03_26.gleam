import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import simplifile

pub fn main() -> Nil {
  let f =
    "
    ......
    ..#...
    ###...
    ##.#..
    ###...
    ......
  "
  let _f =
    "......
..#...
....#.
.#....
...#..
......
  "
  let _f =
    "#.###
.##.#
##.##
.#.#.
.##.#"

  let f =
    "
#######
#######
#######
#######
#######
#######
#######"

  let _ =
    "
######
######
######
######
######
######"

  let _ =
    "
#####
#####
#####
#####
#####"

  let _f =
    "..#..
.....
#...#
.....
..#.."

  let _f =
    "....#..
.......
#......
.......
......#
.......
..#...."

  let _f =
    "#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
"
  //   let f =
  //     "..#....
  // ....#..
  // .#....#
  // ...#...
  // #....#.
  // ..#....
  // ....#..
  //   "
  //   let f =
  //     "....#..
  // .......
  // #......
  // .......
  // ......#
  // .......
  // ..#...."
  let assert Ok(f) = simplifile.read("input/26_03.txt")
  let input =
    f
    |> string.trim
    |> string.split(on: "\n")
    |> list.index_map(fn(line, y) {
      line
      |> string.to_graphemes
      |> list.index_map(fn(c, x) { #(c, x, y) })
      |> list.filter_map(fn(c) {
        case c {
          #("#", x, y) -> Ok(#(x, y))
          #(_, _, _) -> Error("")
        }
      })
    })
    |> list.flatten
    |> set.from_list

  echo set.to_list(input)
  echo set.size(input)

  let by_y =
    input
    |> set.to_list
    |> list.group(fn(v) { v.1 })
    |> dict.map_values(fn(_, v) {
      list.sort(v, fn(a, b) { int.compare(a.0, b.0) })
    })
  // echo by_y

  let squares =
    by_y
    |> dict.values
    |> list.flat_map(fn(y_list) {
      y_list
      |> list.combination_pairs()
      |> list.filter_map(fn(pair) {
        let edge_length = pair.1.0 - pair.0.0
        let lower_y = pair.0.1 + edge_length
        assert edge_length > 0
        case set.contains(input, #(pair.0.0, lower_y)) {
          False -> Error(Nil)
          True ->
            case set.contains(input, #(pair.1.0, lower_y)) {
              False -> Error(Nil)
              True -> Ok(pair.0)
            }
        }
      })
    })
  // echo squares
  // echo list.length(squares)

  let comb =
    input
    |> set.to_list
    |> list.combination_pairs

  echo list.length(comb)

  let cand_edges =
    comb
    |> list.map(fn(p) {
      case p.0.0 < p.1.0 {
        True -> p
        False -> #(p.1, p.0)
      }
    })
    |> list.filter(fn(p) {
      let p0 = p.0
      let p1 = p.1
      p0.0 < p1.0 && p0.1 <= p1.1
    })
    |> set.from_list
  // echo cand_edges
  echo set.size(cand_edges)
  // echo cand_edges

  let rot_squares =
    cand_edges
    |> set.to_list
    |> list.filter(fn(pair) {
      let p0 = pair.0
      let p1 = pair.1

      let dx = p1.0 - p0.0
      let dy = p1.1 - p0.1

      set.contains(cand_edges, #(
        #(p0.0 - dy, p0.1 + dx),
        #(p1.0 - dy, p1.1 + dx),
      ))
    })

  // echo rot_squares
  echo list.length(rot_squares)
  Nil
}
