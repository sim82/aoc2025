import gleam/dict.{type Dict}
import gleam/list
import gleam/string
import util/vec.{type Vec2}

pub fn cells(f: String) -> List(#(Vec2, String)) {
  f
  |> string.trim
  |> string.split("\n")
  |> list.index_map(fn(line, y) {
    use c, x <- list.index_map(string.to_graphemes(string.trim(line)))
    #(vec.Vec2(x, y), c)
  })
  |> list.flatten
}

pub fn parse(f: String) -> Dict(Vec2, String) {
  cells(f) |> dict.from_list
}
