import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string
import simplifile

type Op {
  Append(n: Int)
  Mul(m: Int)
  Div(d: Int)
  Replace(s: String, t: String)
  ToOct
  Bksp
}

pub fn main() -> Nil {
  let ops = [Append(9), Mul(9), Div(2), Replace("1", "9"), ToOct, Bksp]
  let ops = [
    // [*9] [bksp] [oct] [/2] [9] [0->1] [*7] [5] [1->9]
    Mul(9),
    Bksp,
    ToOct,
    Div(2),
    Append(9),
    Replace("0", "1"),
    Mul(7),
    Append(5),
    Replace("1", "9"),
  ]
  [1, 2, 3]
  |> list.flat_map(fn(l) { ops |> cartesian_power(l) })
  |> list.map(apply_ops)
  |> set.from_list
  |> set.to_list
  |> list.filter(fn(x) { x <= 9999 })
  |> echo
  |> int.sum
  |> echo

  cartesian_fold_until(ops, [0] |> set.from_list)
  |> set.to_list
  |> int.sum
  |> echo
  Nil
}

fn apply_ops(l: List(Op)) -> Int {
  l |> list.fold(0, fn(acc, v) { apply_op(acc, v) })
}

fn apply_op(acc: Int, v: Op) -> Int {
  case v {
    Append(n) -> acc * 10 + n
    Mul(m) -> acc * m
    Div(d) -> acc / d
    Replace(s, t) ->
      acc
      |> int.to_string
      |> string.replace(s, t)
      |> int.parse
      |> result.unwrap(666)
    ToOct -> acc |> int.to_base8 |> int.parse |> result.unwrap(667)
    Bksp -> acc / 10
  }
}

fn cartesian_power(l: List(a), n: Int) {
  case n {
    _ if n <= 0 -> [[]]
    _ -> {
      let rest = cartesian_power(l, n - 1)
      list.flat_map(l, fn(y) { list.map(rest, fn(resty) { [y, ..resty] }) })
    }
  }
}

fn cartesian_fold_until(ops: List(Op), s: Set(Int)) -> Set(Int) {
  let ns =
    list.flat_map(ops, fn(op) {
      set.to_list(s)
      |> list.map(fn(n) { apply_op(n, op) })
      |> list.filter(fn(x) { x <= 9999 })
    })
    |> set.from_list

  case ns == s {
    True -> s
    False -> cartesian_fold_until(ops, ns)
  }
  // case ns {
  //   [] -> []
  //   _ -> list.flat_map(ns, fn(m) { cartesian_fold_until(ops, m) })
  // }
}
