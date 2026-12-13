import gleam/int
import gleam/list

pub fn cartesian_power(chars: List(Int), length: Int) -> List(List(Int)) {
  case length {
    0 -> []
    1 -> chars |> list.map(fn(c) { [c] })
    _ -> {
      int.range(
        from: 1,
        to: length,
        with: cartesian_power(chars, 1),
        run: fn(acc, _) {
          list.flat_map(acc, fn(stem) {
            list.map(chars, fn(char) { [char, ..stem] })
          })
        },
      )
    }
  }
}

pub fn cartesian_power_string(
  chars: List(String),
  length: Int,
) -> List(String) {
  case length {
    0 -> []
    1 -> chars
    _ -> {
      int.range(from: 1, to: length, with: chars, run: fn(acc, _) {
        list.flat_map(acc, fn(stem) {
          list.map(chars, fn(char) { stem <> char })
        })
      })
    }
  }
}
