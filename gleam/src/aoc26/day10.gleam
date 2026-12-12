import dijkstra
import gleam/dict
import gleam/int
import gleam/list
import gleam/set
import gleam/string
import util/grid
import util/input
import util/vec.{type Vec2, neighbor, neighbors4}

type State {
  State(starts: List(Vec2), done: List(Vec2))
  End
  // End(positions: List(Vec2))
}

pub fn main() -> Nil {
  let _f = input.read("26_10.txt")
  let f =
    "
###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################
  "
  let f = f |> string.trim

  let fields = f |> string.split("\n\n") |> echo

  fields |> list.map(solve_field) |> list.fold(1, int.multiply) |> echo
  fields |> list.map(solve_broadcast) |> list.fold(1, int.multiply) |> echo
  Nil
}

fn solve_field(f: String) -> Int {
  let tiles = grid.cells(f)

  let walkable =
    tiles
    |> list.filter_map(fn(f) {
      let #(pos, c) = f
      case c != "#" {
        True -> Ok(pos)
        False -> Error("")
      }
    })
    |> set.from_list

  let starts =
    tiles
    |> list.filter_map(fn(f) {
      case f.1 == "@" {
        True -> Ok(f.0)
        False -> Error(Nil)
      }
    })
  let ends =
    tiles
    |> list.filter_map(fn(f) {
      case f.1 == "S" {
        True -> Ok(f.0)
        False -> Error(Nil)
      }
    })
    |> set.from_list

  let state = State(starts: starts, done: [])
  let shortest_path =
    dijkstra.dijkstra(
      fn(last: State) {
        case last {
          State(starts, done) -> {
            case starts {
              [] -> [#(End, 0)] |> dict.from_list
              [cur, ..rest] -> {
                case set.contains(ends, cur) {
                  True -> dict.from_list([#(State(rest, [cur, ..done]), 0)])
                  False ->
                    neighbors4(cur)
                    |> list.filter(fn(n) { set.contains(walkable, n) })
                    |> list.map(fn(n) { #(State([n, ..rest], done), 1) })
                    |> dict.from_list
                }
              }
            }
          }
          End -> [#(End, 0)] |> dict.from_list
        }
      },
      state,
    )
  let #(path, cost) = dijkstra.shortest_path(shortest_path, End)
  list.map(path, fn(n) { echo n })
  echo cost

  cost
}

fn solve_broadcast(f: String) -> Int {
  let tiles = grid.cells(f)

  let walkable =
    tiles
    |> list.filter_map(fn(f) {
      let #(pos, c) = f
      case c != "#" {
        True -> Ok(pos)
        False -> Error("")
      }
    })
    |> set.from_list

  let starts =
    tiles
    |> list.filter_map(fn(f) {
      case f.1 == "@" {
        True -> Ok(f.0)
        False -> Error(Nil)
      }
    })
  let ends =
    tiles
    |> list.filter_map(fn(f) {
      case f.1 == "S" {
        True -> Ok(f.0)
        False -> Error(Nil)
      }
    })
    |> set.from_list

  let state = State(starts: starts, done: [])
  let shortest_path =
    dijkstra.dijkstra(
      fn(last: State) {
        case last {
          State(starts, _done) -> {
            case set.from_list(starts) == ends {
              True -> [#(End, 0)] |> dict.from_list
              False -> {
                [0, 1, 2, 3]
                |> list.map(fn(nd) {
                  starts
                  |> list.map(fn(s) {
                    let n = neighbor(s, nd)
                    case set.contains(walkable, n) {
                      True -> n
                      _ -> s
                    }
                  })
                })
                |> list.filter(fn(next) { next != starts })
                |> list.map(fn(next) { #(State(next, []), 1) })
                |> dict.from_list
              }
            }
          }
          End -> [#(End, 0)] |> dict.from_list
        }
      },
      state,
    )
  let #(path, cost) = dijkstra.shortest_path(shortest_path, End)
  list.map(path, fn(n) { echo n })
  echo cost

  cost
}
