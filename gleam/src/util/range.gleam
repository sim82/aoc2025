import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}

pub type Range {
  Range(start: Int, end: Int)
}

pub fn size(range: Range) -> Int {
  1 + range.end - range.start
}

pub fn contains(range: Range, i: Int) -> Bool {
  range.start <= i && range.end >= i
}

pub fn overlap(r1: Range, r2: Range) -> Result(Range, Nil) {
  case r1.end < r2.start || r2.end < r1.start {
    True -> Error(Nil)
    False -> Ok(Range(int.min(r1.start, r2.start), int.max(r1.end, r2.end)))
  }
}

// merge two ranges; r1.start must be <= r2.start
pub fn merge(r1: Range, r2: Range) -> Option(Range) {
  case r1.end >= r2.start - 1 {
    True -> Some(Range(r1.start, r2.end))
    False -> None
  }
}

pub fn merge_all(ranges: List(Range)) -> List(Range) {
  let sorted = list.sort(ranges, fn(r0, r1) { int.compare(r0.start, r1.start) })
  list.fold(sorted, [], fn(acc, range) {
    case acc {
      [head, ..tail] ->
        case merge(head, range) {
          Some(merged) -> [merged, ..tail]
          None -> [range, head, ..tail]
        }
      [] -> [range]
    }
  })
}
