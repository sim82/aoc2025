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
  let assert Ok(f) = simplifile.read("input/26_05.txt")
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
  let ops =
    f |> string.trim |> string.split(" ") |> list.filter_map(parse_op) |> echo

  ops
  |> cartesian_power_upto(3)
  |> list.map(apply_ops)
  |> list.unique
  |> echo
  |> int.sum
  |> echo

  cartesian_fold_until(ops, [0] |> set.from_list)
  |> set.to_list
  |> int.sum
  |> echo

  // [0, 1] |> cartesian_power2(2) |> echo
  Nil
}

fn parse_op(s: String) -> Result(Op, Nil) {
  let s = s |> string.remove_prefix("[") |> string.remove_suffix("]")
  // let is_replace = string.contains(s, "->")
  case string.split_once(s, "->") {
    Ok(#(l, r)) -> Ok(Replace(l, r))
    Error(_) ->
      case s {
        "*" <> m -> int.parse(m) |> result.map(Mul)
        "/" <> d -> int.parse(d) |> result.map(Div)
        "bksp" -> Ok(Bksp)
        "oct" -> Ok(ToOct)
        _ -> int.parse(s) |> result.map(Append)
        // _ if is_replace -> 
      }
  }
}

fn apply_ops(l: List(Op)) -> Int {
  l |> list.fold(0, apply_op)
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

fn cartesian_power(l: List(a), n: Int) -> List(List(a)) {
  case n {
    _ if n <= 0 -> [[]]
    _ -> {
      let rest = cartesian_power(l, n - 1)
      list.flat_map(l, fn(y) { list.map(rest, fn(resty) { [y, ..resty] }) })
    }
  }
}

fn cartesian_power_upto(l: List(a), n: Int) -> List(List(a)) {
  case n {
    _ if n <= 0 -> [[]]
    _ -> {
      let rest = cartesian_power(l, n - 1)
      list.append(
        rest,
        list.flat_map(l, fn(y) { list.map(rest, fn(resty) { [y, ..resty] }) }),
      )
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
