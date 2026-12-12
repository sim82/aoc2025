import gleam/dict
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import simplifile

type Vec2 {
  Vec2(x: Int, y: Int)
}

type Node {
  At(name: String, v: Vec2)
  Between(name: String, a: String, b: String)
  From(name: String, src: String, offset: Vec2)
}

type NodeRes {
  AtRes(v: Vec2)
  BetweenRes(a: NodeRes, b: NodeRes)
  FromRes(srs: NodeRes, offset: Vec2)
}

fn parse_vec2(s: String) -> Result(Vec2, Nil) {
  let assert Ok(#(a, b)) = string.split_once(s, ",")
  let assert Ok(a) = a |> string.trim |> int.parse
  let assert Ok(b) = b |> string.trim |> int.parse
  Ok(Vec2(a, b))
}

fn parse_node(s: String) -> Result(Node, Nil) {
  let assert Ok(#(node, rest)) = string.split_once(s, "is")
  let node = string.trim(node)
  case rest |> string.trim {
    "at " <> at -> at |> parse_vec2 |> result.map(fn(at) { At(node, at) })
    "between " <> nodes -> {
      let assert Ok(#(a, b)) = string.split_once(nodes, "and")
      Ok(Between(node, a |> string.trim, b |> string.trim))
    }
    from -> {
      let assert Ok(#(offset, b)) = string.split_once(from, "from")
      let assert Ok(offset) = parse_vec2(offset)
      Ok(From(node, b |> string.trim, offset))
    }
  }
}

pub fn main() -> Nil {
  let assert Ok(f) = simplifile.read("input/26_07.txt")

  let _f =
    "
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
"
  let nodes =
    f
    |> string.trim
    |> string.split("\n")
    |> list.filter_map(parse_node)

  let _grouped =
    nodes
    |> list.group(fn(node) { node.name })
    |> dict.map_values(fn(_, v) { list.length(v) })
    |> echo

  let node_map =
    nodes
    |> list.map(fn(node) { #(node.name, node) })
    |> dict.from_list

  let shovel = resolve_node("SHOVEL", node_map)
  // |> echo
  shovel |> eval |> echo

  let _known =
    nodes
    |> list.filter_map(fn(node) {
      case node {
        At(name, v) -> Ok(#(name, v))
        _ -> Error(Nil)
      }
    })
    |> dict.from_list

  // let nodes =
  //   nodes
  //   |> list.filter(fn(node) {
  //     case node {
  //       At(_, _) -> True
  //       _ -> False
  //     }
  //   })

  enhance_until_x(dict.new(), nodes) |> echo

  Nil
}

fn enhance_until_x(known: dict.Dict(String, Vec2), nodes: List(Node)) -> Vec2 {
  let new_known = list.fold(nodes, known, enhance)

  let between =
    nodes
    |> list.filter(fn(node) {
      case node {
        Between(_, _, _) -> True
        _ -> False
      }
    })

  let new_known =
    between
    |> list.combination_pairs()
    |> list.fold(new_known, fn(acc, p) {
      case p {
        #(Between(n0, a0, b0), Between(n1, a1, b1))
          if { a0 == a1 && b0 == b1 } || { a0 == b1 && a1 == b0 }
        -> {
          case dict.get(acc, n0), dict.get(acc, n1) {
            Ok(v0), Error(_) -> dict.insert(acc, n1, v0)
            Error(_), Ok(v1) -> dict.insert(acc, n0, v1)
            _, _ -> acc
          }
        }
        _ -> acc
      }
    })

  let _ = echo dict.get(known, "SHOVEL")
  echo dict.size(known)
  echo dict.size(new_known)
  // echo known == new_known
  // let assert True = known != new_known
  case dict.get(known, "X") {
    Ok(v) -> v
    _ -> {
      enhance_until_x(new_known, nodes)
    }
  }
}

fn enhance(
  known: dict.Dict(String, Vec2),
  node: Node,
) -> dict.Dict(String, Vec2) {
  case node {
    At(name, v) -> dict.insert(known, name, v)
    Between(mid, a, b) -> {
      case dict.get(known, mid), dict.get(known, a), dict.get(known, b) {
        Error(Nil), Ok(a), Ok(b) ->
          dict.insert(known, mid, Vec2({ a.x + b.x } / 2, { a.y + b.y } / 2))
        Ok(mid), Ok(a), Error(Nil) -> {
          let dx = mid.x - a.x
          let dy = mid.y - a.y
          dict.insert(known, b, Vec2(mid.x + dx, mid.y + dy))
        }
        Ok(mid), Error(Nil), Ok(b) -> {
          let dx = mid.x - b.x
          let dy = mid.y - b.y
          dict.insert(known, a, Vec2(mid.x + dx, mid.y + dy))
        }
        _, _, _ -> known
      }
    }
    From(target, src, offset) -> {
      case dict.get(known, target), dict.get(known, src) {
        Ok(target), Error(Nil) ->
          dict.insert(
            known,
            src,
            Vec2(target.x - offset.x, target.y - offset.y),
          )
        Error(Nil), Ok(src) ->
          dict.insert(known, target, Vec2(src.x + offset.x, src.y + offset.y))
        _, _ -> known
      }
    }
  }
}

fn resolve_node(name: String, nodes: dict.Dict(String, Node)) -> NodeRes {
  let assert Ok(res) = dict.get(nodes, name)
  case res {
    At(_, v) -> AtRes(v)
    Between(_, a, b) -> {
      let a = resolve_node(a, nodes)
      let b = resolve_node(b, nodes)
      BetweenRes(a, b)
    }
    From(_, src, offset) -> {
      let src = resolve_node(src, nodes)
      FromRes(src, offset)
    }
  }
}

fn eval(node: NodeRes) -> Vec2 {
  case node {
    AtRes(v) -> v
    BetweenRes(a, b) -> {
      let a = eval(a)
      let b = eval(b)
      Vec2({ a.x + b.x } / 2, { a.y + b.y } / 2)
    }

    FromRes(src, offset) -> {
      let src = eval(src)
      Vec2(src.x + offset.x, src.y + offset.y)
    }
  }
}
