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
import yog/pathfinding/a_star
import yog/pathfinding/dijkstra
import yog/traversal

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
  let _f =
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
  let cost =
    dijkstra.implicit_dijkstra(
      successors_with_cost: fn(last: State) {
        case last.starts {
          [] -> []
          [cur, ..rest] -> {
            case set.contains(ends, cur) {
              True -> [#(State(rest, [cur, ..last.done]), 0)]
              False ->
                neighbors(cur)
                |> list.filter(fn(n) { set.contains(walkable, n) })
                |> list.map(fn(n) { #(State([n, ..rest], last.done), 1) })
            }
          }
        }
      },
      is_goal: fn(s) { list.is_empty(s.starts) },
      with_zero: 0,
      with_add: int.add,
      with_compare: int.compare,
      from: state,
    )
  // let #(path, cost) = dijkstra.shortest_path(shortest_path, End)
  // list.map(path, fn(n) { echo n })
  echo cost

  cost |> option.unwrap(0)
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
  let start_set = starts |> set.from_list
  let ends =
    tiles
    |> list.filter_map(fn(f) {
      case f.1 == "S" {
        True -> Ok(f.0)
        False -> Error(Nil)
      }
    })

  let heuristic =
    ends
    |> list.map(fn(end) {
      traversal.implicit_fold_by(
        from: #(end, 0),
        using: traversal.BreadthFirst,
        initial: dict.new(),
        successors_of: fn(state) {
          neighbors(state.0)
          |> list.filter(fn(n) { set.contains(walkable, n) })
          |> list.map(fn(pos) { #(pos, state.1 + 1) })
        },
        visited_by: fn(state) { state.0 },
        with: fn(acc, state, _meta) {
          //
          // case set.contains(start_set, state.0) {
          // True -> #(traversal.Halt, dict.insert(acc, state.0, state.1))
          // False ->
          #(traversal.Continue, dict.insert(acc, state.0, state.1))
          // }
        },
      )
    })
    |> echo
    |> list.fold(dict.new(), fn(acc, d) { dict.merge(acc, d) })

  let ends =
    ends
    |> set.from_list

  let state = State(starts: starts, done: [])
  let cost =
    a_star.implicit_a_star(
      // dijkstra.implicit_dijkstra(
      successors_with_cost: fn(last: State) {
        [0, 1, 2, 3]
        |> list.map(fn(nd) {
          last.starts
          |> list.map(fn(s) {
            let n = neighbor(s, nd)
            case set.contains(walkable, n) {
              True -> n
              _ -> s
            }
          })
        })
        // |> list.filter(fn(next) { next != starts })
        |> list.map(fn(next) { #(State(next, []), 1) })
      },
      is_goal: fn(state) { set.from_list(state.starts) == ends },
      with_zero: 0,
      with_add: int.add,
      with_compare: int.compare,
      with_heuristic: fn(state) {
        state.starts
        |> list.map(fn(pos) {
          let assert Ok(hd) = dict.get(heuristic, pos)
          hd
        })
        |> list.fold(0, int.max)
      },
      from: state,
    )
  echo cost

  cost |> option.unwrap(0)
}
