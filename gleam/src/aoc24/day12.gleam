import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import util/grid
import util/input
import util/vec.{type Vec2, neighbors4}

pub fn main() -> Nil {
  let f = input.read("24_12.txt")

  let fields = grid.parse(f)

  let cont = {
    use acc, head <- list.fold(dict.keys(fields), dict.new())
    collect_reachable(head, head, fields, acc)
  }
  let groups =
    cont
    |> dict.to_list
    |> list.group(fn(p) { p.1 })
    |> dict.map_values(fn(_, b) { b |> list.map(fn(x) { x.0 }) })
    |> dict.values
    |> echo

  {
    use group <- list.map(groups)

    let circumfence = calc_circumfence(group, fields)
    circumfence * list.length(group)
  }
  |> int.sum
  |> echo

  Nil
}

fn calc_circumfence(group: List(Vec2), fields: Dict(Vec2, String)) -> Int {
  group
  |> list.map(fn(f) {
    let assert Ok(t) = dict.get(fields, f)

    neighbors4(f)
    |> list.count(fn(n) { dict.get(fields, n) != Ok(t) })
  })
  |> int.sum
}

fn collect_reachable(
  start: Vec2,
  from,
  fields: Dict(Vec2, String),
  acc: Dict(Vec2, Vec2),
) {
  let assert Ok(me) = dict.get(fields, start)
  let acc = case dict.has_key(acc, start) {
    False -> dict.insert(acc, start, from)
    True -> acc
  }
  neighbors4(start)
  |> list.filter(fn(n) {
    case dict.get(fields, n) {
      Error(_) -> False
      Ok(c) -> c == me
    }
  })
  |> list.filter(fn(n) { !dict.has_key(acc, n) })
  |> list.fold(acc, fn(acc, n) {
    collect_reachable(n, from, fields, dict.insert(acc, n, from))
  })
}
