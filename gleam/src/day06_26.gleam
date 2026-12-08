import dijkstra
import gleam/dict
import gleam/float
import gleam/int
import gleam/list
import gleam/pair
import gleam/result
import gleam/set
import gleam/string
import simplifile

pub fn main() -> Nil {
  let assert Ok(f) = simplifile.read("input/26_06.txt")

  let _f =
    "7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3"
  let edges =
    f
    |> string.trim
    |> string.split("\n")
    |> list.flat_map(fn(line) {
      let assert Ok(#(n, l)) = string.split_once(line, "-")
      let assert Ok(n) = int.parse(n)
      string.split(l, ",")
      |> list.filter_map(int.parse)
      |> list.flat_map(fn(m) { [#(n, m), #(m, n)] })
    })
  echo list.length(edges)

  let nodes = edges |> list.map(fn(e) { e.0 }) |> list.unique
  echo list.length(nodes)

  let assert Ok(edge_length) = int.square_root(list.length(nodes))
  assert float.absolute_value(float.floor(edge_length) -. edge_length)
    <. 0.00001
  let edge_length = float.truncate
  let adj =
    edges
    |> list.group(fn(edge) { edge.0 })
    |> dict.map_values(fn(_, e) { e |> list.map(fn(e) { e.1 }) })
  echo adj
  let corners =
    adj |> dict.filter(fn(k, v) { list.length(v) == 2 }) |> dict.keys
  echo corners

  let corner_paths =
    corners
    |> list.map(fn(corner) {
      dijkstra.dijkstra(
        fn(node) {
          let assert Ok(edges) = dict.get(adj, node)

          edges |> list.map(fn(n) { #(n, 1) }) |> dict.from_list
        },
        corner,
      )
    })

  let node_paths =
    nodes
    |> list.map(fn(n) {
      #(
        n,
        corner_paths
          |> list.map(fn(p) { dijkstra.shortest_path(p, n) })
          |> list.map(fn(p) { list.length(p.0) })
          |> set.from_list
          |> set.size,
      )
    })

  node_paths |> list.map(fn(p) { echo p })
  node_paths |> list.filter(fn(p) { p.1 == 1 }) |> echo

  let assert [c0, c1, c2, c3] = corners
  let assert [p0, p1, p2, p3] = corner_paths

  let edge = dijkstra.shortest_path(p0, c2).0 |> echo
  let closed = edge |> set.from_list

  edge
  |> list.map(fn(n) {
    let assert Ok(ns) = dict.get(adj, n) |> result.map(set.from_list)
    set.difference(ns, closed) |> echo
  })
  next_edge(adj, edge, closed).0 |> echo

  all_edges(adj, edge, closed) |> echo
  Nil
}

fn all_edges(
  adj: dict.Dict(a, List(a)),
  edge: List(a),
  closed: set.Set(a),
) -> List(List(a)) {
  let #(edge_next, closed_next) = next_edge(adj, edge, closed)
  case edge_next {
    [] -> [edge]
    _ -> [edge, ..all_edges(adj, edge_next, closed_next)]
  }
}

fn next_edge(
  adj: dict.Dict(a, List(a)),
  edge: List(a),
  closed: set.Set(a),
) -> #(List(a), set.Set(a)) {
  edge
  |> list.fold(#([], closed), fn(acc, n) {
    let #(out, closed) = acc
    let assert Ok(ns) = dict.get(adj, n) |> result.map(set.from_list)
    case set.difference(ns, closed) |> set.to_list {
      [] -> #(out, closed)
      [n] -> #(list.append(out, [n]), set.insert(closed, n))
      a -> a |> echo |> todo
    }
    // let assert [n] = set.difference(ns, closed) |> set.to_list
    // #(list.append(out, [n]), set.insert(closed, n))
  })
}
