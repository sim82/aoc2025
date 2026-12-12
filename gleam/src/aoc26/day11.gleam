import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/set
import gleam/string
import nibble
import nibble/lexer
import simplifile
import yog/pathfinding/a_star
import yog/pathfinding/dijkstra
import yog/traversal

type Pred {
  Pass
  Lt(n: Int)
  Gt(n: Int)
}

type Op {
  Add(Int)
  Sub(Int)
}

type OpPred {
  OpPred(op: Op, pred: Pred)
}

fn parse_op(s: String) -> Op {
  let token = s |> string.trim |> string.split(" ")
  case token {
    ["acc", "+", n] -> Add(n |> int.parse |> result.unwrap(0))
    [n, "-", "acc"] -> Sub(n |> int.parse |> result.unwrap(0))
    l -> {
      echo l
      Add(0)
    }
  }
}

fn parse_pred(s: String) -> Pred {
  let token = s |> string.trim |> string.split(" ")
  case token {
    ["acc", "<", n] -> Lt(n |> int.parse |> result.unwrap(0))
    ["acc", ">", n] -> Gt(n |> int.parse |> result.unwrap(0))
    l -> {
      echo l
      Pass
    }
  }
}

pub fn main() -> Nil {
  let assert Ok(f) = simplifile.read("../input/26_11.txt")
  let _f =
    "
acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359
  "

  // [2026..2026]
  // [2385..2385]
  // 
  // [2384..2384] + [2385..2385] = [2384..2385]
  // [2385..2386] -
  // [2384..2385]
  // [2380..2381], [2384..2385]
  // c [2379, 2380]-, [2383,2384]
  // [2380..2381], [2384..2385], [2383, 2385]
  // [2380..2381], [2383..2385]
  // c [2392..2393], [2388, 2390]
  // 

  let _f =
    "
acc = 4053 - acc if acc > 2026
acc = acc + 2 if acc < 2025
acc = acc + 1 if acc < 2026
"

  // [2026, 2026]
  // [2025, 2025] + [2026,2026] = [2025, 2026]
  // [2023, 2024] + [2025, 2026] = [2023, 2026]
  // [2026, 2030] + [2023, 2026]

  // -inf..459 == 460..507
  // 412..507
  // 1126..1173
  //
  // 2026..2026
  // 2385..2385
  // 2384..2385
  // 
  // 2385
  // 2384, 2385
  // 2381, 2382, 2384, 2385
  let f = f |> string.trim
  let lines = f |> string.split("\n")
  let ops = lines |> list.map(fn(line) { string.drop_start(line, 6) })

  let ops =
    ops
    |> list.map(fn(op) {
      case string.split_once(op, "if") {
        Ok(#(op, pred)) -> OpPred(parse_op(op), parse_pred(pred))
        Error(_) -> OpPred(parse_op(op), Pass)
      }
    })
    |> echo

  let start = 2026
  eval(ops, start)
  |> echo

  let start = [Range(2026, 2026)]

  let ops_rev = ops |> list.reverse
  ops_rev
  |> list.fold(start, fn(acc, op) {
    let ranges = acc |> list.flat_map(fn(range) { apply(op, range) })
    merge_ranges(ranges)
  })
  |> list.map(range_length)
  |> int.sum
  |> echo
  Nil
}

fn merge_ranges(ranges: List(Range)) -> List(Range) {
  let sorted =
    ranges |> list.sort(fn(r0, r1) { int.compare(r0.start, r1.start) })

  sorted
  |> list.fold([], fn(acc, range) {
    case acc {
      [head, ..tail] ->
        case range_merge(head, range) {
          Some(range) -> [range, ..tail]
          None -> [range, head, ..tail]
        }
      [] -> [range]
    }
  })
}

fn eval(ops: List(OpPred), start: Int) -> Int {
  ops
  |> list.fold(start, fn(acc, op) {
    let exec = case op.pred {
      Pass -> True
      Lt(n) -> acc < n
      Gt(n) -> acc > n
    }
    case exec {
      False -> acc
      True -> {
        case op.op {
          Add(n) -> acc + n
          Sub(n) -> n - acc
        }
      }
    }
  })
}

fn range_length(range: Range) -> Int {
  1 + range.end - range.start
}

// range starts must be sorted!
fn range_merge(r1: Range, r2: Range) -> Option(Range) {
  case r1.end >= r2.start - 1 {
    True -> Some(Range(r1.start, r2.end))
    False -> None
  }
}

type Range {
  Range(start: Int, end: Int)
}

// split range into parts that pass / don't pass the predicate
fn range_op(range: Range, pred: Pred) -> #(Option(Range), Option(Range)) {
  case pred {
    Pass -> #(Some(range), None)
    Lt(n) ->
      case range.start < n, range.end < n {
        True, True -> #(Some(range), None)
        False, False -> #(None, Some(range))
        True, False -> #(
          Some(Range(range.start, n - 1)),
          Some(Range(n, range.end)),
        )
        _, _ -> todo
      }

    Gt(n) ->
      case range.start > n, range.end > n {
        True, True -> #(Some(range), None)
        False, False -> #(None, Some(range))
        False, True -> #(
          Some(Range(n + 1, range.end)),
          Some(Range(range.start, n)),
        )
        _, _ -> todo
      }
  }
}

fn apply(op: OpPred, range: Range) -> List(Range) {
  // reverse apply op to generate 'previous ranage'
  let prev_range = case op.op {
    Add(n) -> Range(start: range.start - n, end: range.end - n)
    Sub(n) -> Range(start: n - range.end, end: n - range.start)
  }

  // still amazed that this works...
  // the part of the previous range that passes 
  let #(prev_pass, _prev_deny) = range_op(prev_range, op.pred)
  // the part of the output range that didn't pass the predicate also goes through
  let #(_pass, deny) = range_op(range, op.pred)
  [prev_pass, deny] |> option.values
}
