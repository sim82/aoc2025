import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/set
import gleam/string
import yog/pathfinding/a_star
import yog/pathfinding/dijkstra
import yog/traversal
import util/grid
import util/input
import util/vec.{type Vec2, neighbor, neighbors4}

type State {
  State(starts: List(Vec2), done: List(Vec2))
  // End(positions: List(Vec2))
}

pub fn main() -> Nil {
  let f = input.read("26_10.txt")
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
  let cost =
    dijkstra.implicit_dijkstra(
      successors_with_cost: fn(last: State) {
        case last.starts {
          [] -> []
          [cur, ..rest] -> {
            case set.contains(ends, cur) {
              True -> [#(State(rest, [cur, ..last.done]), 0)]
              False ->
                neighbors4(cur)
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
  let _start_set = starts |> set.from_list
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
          neighbors4(state.0)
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
