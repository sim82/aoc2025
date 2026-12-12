import gleam/int
import gleam/list
import gleam/result
import gleam/string
import simplifile

type Pred {
  None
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
      None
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
  let f = f |> string.trim
  let lines = f |> string.split("\n")
  let ops = lines |> list.map(fn(line) { string.drop_start(line, 6) })

  let ops =
    ops
    |> list.map(fn(op) {
      case string.split_once(op, "if") {
        Ok(#(op, pred)) -> OpPred(parse_op(op), parse_pred(pred))
        Error(_) -> OpPred(parse_op(op), None)
      }
    })
    |> echo

  let start = 2026
  eval(ops, start)
  |> echo

  int.range(-1_000_000, 1_000_000, 0, fn(acc, i) {
    case eval(ops, i) == 2026 {
      True -> acc + 1
      False -> acc
    }
  })
  |> echo
  // let lexer =
  //   lexer.simple([
  //     lexer.int(Num),
  //     lexer.token("acc", Acc),
  //     lexer.token("=", Equals),
  //     lexer.token("+", Plus),
  //     lexer.token("-", Minus),
  //     lexer.token("if", If),
  //     lexer.token(">", Gt),
  //     lexer.token("<", Lt),
  //     lexer.whitespace(Nil) |> lexer.ignore,
  //   ])

  // lexer.run(f, lexer) |> echo

  // let line_parser =
  //   nibble.do(
  //     nibble.sequence([
  //       nibble.token(Acc),
  //       nibble.token(Equals),
  //       nibble.one_of([
  //         nibble.sequence([
  //           nibble.token(Acc),
  //           nibble.token(Plus),
  //         ]),
  //         nubble.sqeuence([
  //           nibble.token(Num),
  //           nibble.token(Minus),
  //           nibble.token(Acc),
  //         ]),
  //       ]),
  //     ]),
  //   )
  Nil
}

fn eval(ops: List(OpPred), start: Int) -> Int {
  ops
  |> list.fold(start, fn(acc, op) {
    let exec = case op.pred {
      None -> True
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
