import gleam/dict
import gleam/int
import gleam/list
import gleam/string
import simplifile

pub fn main() -> Nil {
  let assert Ok(f) = simplifile.read("input/26_01.txt")

  let input =
    f
    |> string.split(on: "\n")
    |> list.filter_map(int.parse)

  let count =
    input
    |> list.fold(dict.new(), fn(d, i) {
      case dict.get(d, i) {
        Ok(n) -> dict.insert(d, i, n + 1)
        Error(_) -> dict.insert(d, i, 1)
      }
    })

  // echo count

  let sorted =
    count
    |> dict.to_list
    |> list.sort(fn(l, r) {
      case l, r {
        #(_l1, r1), #(_l2, r2) -> int.compare(r2, r1)
      }
    })
  // echo sorted

  echo mul_first3(sorted)
  echo mul_first3(sorted |> list.reverse)

  Nil
}

fn mul_first3(sorted: List(#(Int, Int))) -> Int {
  sorted
  |> list.take(3)
  |> list.map(fn(t) {
    case t {
      #(v, _) -> v
    }
  })
  |> list.fold(1, fn(acc, i) { acc * i })
}
