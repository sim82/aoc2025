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
  State(starts: List(Vec2), done: List(Vec2))
  End
  // End(positions: List(Vec2))
}

fn walk(pos: Vec2, dir: Dir) -> Vec2 {
  case dir {
    East -> Vec2(pos.x + 1, pos.y)
    North -> Vec2(pos.x, pos.y - 1)
    South -> Vec2(pos.x, pos.y + 1)
    West -> Vec2(pos.x - 1, pos.y)
  }
}

fn neighbors(v: Vec2) -> List(Vec2) {
  [
    Vec2(v.x - 1, v.y),
    Vec2(v.x + 1, v.y),
    Vec2(v.x, v.y - 1),
    Vec2(v.x, v.y + 1),
  ]
}

fn neighbor(v: Vec2, n: Int) -> Vec2 {
  case n {
    0 -> Vec2(v.x - 1, v.y)
    1 -> Vec2(v.x + 1, v.y)
    2 -> Vec2(v.x, v.y - 1)
    _ -> Vec2(v.x, v.y + 1)
  }
}

pub fn main() -> Nil {
  let assert Ok(f) = simplifile.read("../input/26_10.txt")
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
  let tiles =
    {
      use line, y <- list.index_map(string.split(f, "\n"))
      use c, x <- list.index_map(string.to_graphemes(string.trim(line)))
      #(Vec2(x, y), c)
    }
    |> list.flatten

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
                    neighbors(cur)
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
  let tiles =
    {
      use line, y <- list.index_map(string.split(f, "\n"))
      use c, x <- list.index_map(string.to_graphemes(string.trim(line)))
      #(Vec2(x, y), c)
    }
    |> list.flatten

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
