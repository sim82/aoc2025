import dijkstra
import gleam/dict.{type Dict}
import gleam/function
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/result
import gleam/set.{type Set}
import gleam/string
import simplifile

type Vec2 {
  Vec2(x: Int, y: Int)
}

type Dir {
  East
  South
  West
  North
}

fn rotate_cw(dir: Dir) -> Dir {
  case dir {
    East -> South
    North -> East
    South -> West
    West -> North
  }
}

fn rotate_ccw(dir: Dir) -> Dir {
  case dir {
    East -> North
    North -> West
    South -> East
    West -> South
  }
}

type State {
  State(pos: Vec2, dir: Dir)
  End
}

fn walk(pos: Vec2, dir: Dir) {
  case dir {
    East -> Vec2(pos.x + 1, pos.y)
    North -> Vec2(pos.x, pos.y - 1)
    South -> Vec2(pos.x, pos.y + 1)
    West -> Vec2(pos.x - 1, pos.y)
  }
}

pub fn main() -> Nil {
  let assert Ok(f) = simplifile.read("../input/24_16_ex.txt")
  let f = f |> string.trim

  let fields =
    {
      use line, y <- list.index_map(string.split(f, "\n"))
      use c, x <- list.index_map(string.to_graphemes(string.trim(line)))
      #(Vec2(x, y), c)
    }
    |> list.flatten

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

  let #(paths, cost) = dijkstra.shortest_paths(shortest_path_all, End)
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
