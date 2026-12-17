import aoc19/intcode
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/pair
import gleam/result
import gleam/set
import gleam/string
import util/dir
import util/term
import util/vec.{type Vec2, Vec2}

type Screen {
  Screen(map: dict.Dict(Vec2, String), pos: Vec2)
}

type RawTrace {
  RotateCw(n: Int)
  Forward(n: Int)
}

type Trace {
  L
  R
  F(Int)
}

type Seg {
  Seg(Trace, Trace)
}

pub fn main() -> Nil {
  let mem = intcode.read("19_17.txt")

  let screen = Screen(dict.new(), Vec2(0, 0))
  let out =
    intcode.run_to_end_io(
      intcode.Peripherals(mem, screen, 0, 0),
      fn(screen) { #(screen, 0) },
      fn(screen, v) {
        case v {
          10 -> #(Screen(..screen, pos: Vec2(0, screen.pos.y + 1)), True)
          _ -> {
            let assert Ok(c) = string.utf_codepoint(v)
            let v = string.from_utf_codepoints([c])
            let map = dict.insert(screen.map, screen.pos, v)
            let pos = Vec2(..screen.pos, x: screen.pos.x + 1)
            #(Screen(map, pos), True)
          }
        }
      },
    )

  let _ = term.term_init
  term.draw_string_tiles(out.ioacc.map)
  let _ = term.term_reset

  let map = out.ioacc.map

  let assert [droid] =
    map
    |> dict.filter(fn(_k, v) {
      case v {
        "^" | "v" | ">" | "<" -> True
        _ -> False
      }
    })
    |> dict.to_list

  let droid_pos = droid.0
  let droid_dir = case droid.1 {
    "^" -> dir.North
    "v" -> dir.South
    ">" -> dir.East
    "<" -> dir.West
    _ -> panic as "unknown dir"
  }
  echo droid_pos as "pos"
  echo droid_dir as "dir"
  let scaffolding =
    map
    |> dict.filter(fn(_k, v) { v == "#" })
    |> dict.keys
    |> set.from_list
    // droid also sits on scaffold
    |> set.insert(droid_pos)

  let intersections =
    scaffolding
    |> set.filter(fn(pos) {
      vec.neighbors4(pos)
      |> list.all(fn(n) { dict.get(map, n) == Ok("#") })
    })
    |> set.to_list

  intersections
  |> list.map(fn(pos) { pos.x * pos.y })
  |> int.sum
  |> echo

  let intersections = set.from_list(intersections)

  let assert [end] =
    scaffolding
    |> set.filter(fn(pos) {
      pos != droid_pos
      && vec.neighbors4(pos)
      |> list.count(fn(n) { set.contains(scaffolding, n) })
      == 1
    })
    |> set.to_list
    |> echo

  let raw_trace =
    trace_forward(
      scaffolding,
      droid_pos,
      droid_dir,
      set.new(),
      end,
      intersections,
    )

  let trace =
    raw_trace
    |> list.reverse
    // compress runs 
    |> list.fold([], fn(acc, t) {
      case acc {
        [] -> [t]
        [head, ..tail] ->
          case head, t {
            RotateCw(n), RotateCw(m) -> [RotateCw(n + m), ..tail]
            RotateCw(n), Forward(m) -> [Forward(m), RotateCw(n), ..tail]
            Forward(n), Forward(m) -> [Forward(n + m), ..tail]
            Forward(n), RotateCw(m) -> [RotateCw(m), Forward(n), ..tail]
          }
      }
    })
    |> echo
    // covert to L R F
    |> list.map(fn(t) {
      case t {
        RotateCw(1) -> R
        RotateCw(3) -> L
        Forward(n) -> F(n)
        _ -> panic as "unhandled trace"
      }
    })

  trace_to_string(trace)
  |> echo

  let pair_trace =
    trace
    |> list.sized_chunk(2)
    |> list.map(fn(p) {
      let assert [a, b] = p
      Seg(a, b)
    })
    |> echo

  let assert Some(substrings) = coverage([], pair_trace, 3) |> echo

  let substrings =
    substrings.words
    |> list.map(fn(substring) {
      substring
      |> list.flat_map(fn(seg) {
        let Seg(a, b) = seg
        [a, b]
      })
    })
    |> echo

  substrings |> list.map(trace_to_string) |> echo
  // coverage([], "abcabc" |> string.to_graphemes, 3) |> echo
  let assert Ok(matches) = match_substrings(trace, substrings) |> echo

  let mem = dict.insert(mem, 0, 2)
  let program =
    list.fold(matches, "", fn(acc, m) {
      let c = case m {
        0 -> "A"
        1 -> "B"
        2 -> "C"
        _ -> panic
      }
      acc <> c <> ","
    })
    |> string.remove_suffix(",")
    <> "\n"

  let program =
    substrings
    |> list.fold(program, fn(acc, substring) {
      substring
      |> list.fold(acc, fn(acc, s) {
        let c = case s {
          R -> "R"
          L -> "L"
          F(n) -> int.to_string(n)
        }
        acc <> c <> ","
      })
      |> string.remove_suffix(",")
      <> "\n"
    })
  echo program

  let program = program <> "n\n"
  let out =
    intcode.run_to_end_io(
      intcode.Peripherals(mem, #(program, 0), 0, 0),
      fn(acc) {
        let #(program, out) = acc
        case string.pop_grapheme(program) {
          Ok(#(front, rest)) -> #(
            #(rest, out),
            codepoint(front) |> result.unwrap(0),
          )
          Error(_) -> panic
        }
      },
      fn(acc, v) {
        // echo v
        #(#(acc.0, v), True)
      },
    )

  echo out.ioacc.1

  Nil
}

fn codepoint(g: String) -> Result(Int, Nil) {
  case string.to_utf_codepoints(g) {
    [cp] -> Ok(string.utf_codepoint_to_int(cp))
    _ -> Error(Nil)
  }
}

fn match_substrings(
  string: List(a),
  substrings: List(List(a)),
) -> Result(List(Int), Nil) {
  // substrings |> list.index_fold(None, fn(acc, substring, i) {

  // }

  case string {
    [] -> Ok([])
    _ -> {
      let r =
        substrings
        |> list.index_map(pair.new)
        |> list.find_map(fn(si) {
          list_match_head(string, si.0)
          |> result.map(fn(rest) { #(si.1, rest) })
        })

      r
      |> result.map(fn(ir) {
        match_substrings(ir.1, substrings)
        |> result.map(fn(rest) { [ir.0, ..rest] })
      })
      |> result.flatten
    }
  }
}

fn list_match_head(ref: List(a), q: List(a)) -> Result(List(a), Nil) {
  case ref, q {
    [r, ..rr], [q, ..qr] if r == q -> list_match_head(rr, qr)
    r, [] -> Ok(r)
    _, _ -> Error(Nil)
  }
}

fn trace_to_string(trace: List(Trace)) -> String {
  trace
  |> list.fold("", fn(acc, t) {
    case t {
      R -> acc <> " R"
      L -> acc <> " L"
      F(n) -> acc <> " " <> int.to_string(n)
    }
  })
}

type Cover(a) {
  Cover(cost: Int, words: List(List(a)))
}

fn coverage(words: List(List(a)), s: List(a), budget: Int) -> Option(Cover(a)) {
  case s {
    [] -> Some(Cover(0, []))
    _ -> {
      let branches =
        splits(s)
        |> list.filter_map(fn(split) {
          try_split(words, split.0, split.1, budget) |> option.to_result(Nil)
        })
      case branches {
        [] -> None
        [best, ..rest] -> {
          Some(list.fold(rest, best, cheaper))
        }
      }
    }
  }
}

fn cheaper(a: Cover(a), b: Cover(a)) -> Cover(a) {
  case a.cost <= b.cost {
    True -> a
    False -> b
  }
}

fn splits(list: List(a)) -> List(#(List(a), List(a))) {
  int.range(1, list.length(list) + 1, [], fn(acc, length) {
    [list.split(list, length), ..acc]
  })
}

fn try_split(
  words: List(List(a)),
  prefix: List(a),
  rest: List(a),
  budget: Int,
) -> Option(Cover(a)) {
  // echo #(words, prefix) as "try"
  case list.contains(words, prefix), budget > 0 {
    True, _ -> reuse(coverage(words, rest, budget))
    False, True -> buy(prefix, coverage([prefix, ..words], rest, budget - 1))
    False, False -> None
  }
}

fn reuse(cover: Option(Cover(a))) -> Option(Cover(a)) {
  // echo cover as "reuse"
  cover
}

fn buy(prefix: List(a), cover: Option(Cover(a))) -> Option(Cover(a)) {
  // echo prefix as "buy"
  option.map(cover, fn(cover) {
    Cover(cover.cost + list.length(prefix), [prefix, ..cover.words])
  })
}

fn trace_forward(
  scaffolding: set.Set(Vec2),
  pos: Vec2,
  dir: dir.Dir,
  closed: set.Set(Vec2),
  end: Vec2,
  intersections: set.Set(Vec2),
) -> List(RawTrace) {
  // echo pos
  // process.sleep(200)
  case pos == end {
    True -> []
    False -> {
      let next = dir.walk(pos, dir)
      case
        set.contains(scaffolding, next)
        && { !set.contains(closed, next) || set.contains(intersections, next) }
      {
        True -> [
          Forward(1),
          ..trace_forward(
            scaffolding,
            next,
            dir,
            set.insert(closed, pos),
            end,
            intersections,
          )
        ]
        False -> [
          RotateCw(1),
          ..trace_forward(
            scaffolding,
            pos,
            dir.rotate_cw(dir),
            closed,
            end,
            intersections,
          )
        ]
      }
    }
  }
}
