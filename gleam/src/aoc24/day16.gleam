import dijkstra
import gleam/dict.{type Dict}
import gleam/list
import gleam/set.{type Set}
import util/dir.{type Dir, East, rotate_ccw, rotate_cw, walk}
import util/grid
import util/input
import util/vec.{type Vec2}

type State {
  State(pos: Vec2, dir: Dir)
  End
}

pub fn main() -> Nil {
  let f = input.read("24_16_ex.txt")

  let fields = grid.cells(f)

  let walkable =
    fields
    |> list.filter_map(fn(f) {
      let #(pos, c) = f
      case c != "#" {
        True -> Ok(pos)
        False -> Error("")
      }
    })
    |> set.from_list

  let assert Ok(#(start, _)) = fields |> list.find(fn(f) { f.1 == "S" })
  let assert Ok(#(end, _)) = fields |> list.find(fn(f) { f.1 == "E" })

  let state = State(start, East)
  let shortest_path = dijkstra.dijkstra(next_states(_, end, walkable), state)
  let #(path, cost) = dijkstra.shortest_path(shortest_path, End)
  echo path
  echo cost

  let shortest_path_all =
    dijkstra.dijkstra_all(next_states(_, end, walkable), state)

  let #(paths, _cost) = dijkstra.shortest_paths(shortest_path_all, End)
  paths
  |> list.flat_map(fn(path) {
    path
    |> list.filter_map(fn(state) {
      case state {
        State(pos, _) -> Ok(pos)
        _ -> Error("")
      }
    })
  })
  |> set.from_list
  |> set.size
  |> echo
  Nil
}

fn next_states(state: State, end: Vec2, walkable: Set(Vec2)) -> Dict(State, Int) {
  case state {
    // State(end, _) -> dict.from_list([#(End, 0)])
    End -> dict.from_list([#(End, 0)])
    State(pos, dir) -> {
      case pos == end {
        True -> dict.from_list([#(End, 0)])
        False -> {
          let succ_rot =
            dict.from_list([
              #(State(pos, rotate_cw(dir)), 1000),
              #(State(pos, rotate_ccw(dir)), 1000),
            ])

          let next = walk(pos, dir)
          case set.contains(walkable, next) {
            True -> dict.insert(succ_rot, State(next, dir), 1)
            False -> succ_rot
          }
        }
      }
    }
  }
}
