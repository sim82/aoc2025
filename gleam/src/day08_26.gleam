import gleam/dict
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import simplifile

pub fn main() -> Nil {
  let seed = "abcde"
  let start = 60
  let length = 8
  let seed = "mjncshkq"
  let start = 1405
  let length = 16

  let password = process_until(0, 1, start + length, seed) |> echo
  echo password |> string.slice(start - 1, length)

  let offset = 100_000_000_000_000 - 1

  int.range(start + offset, start + offset + length, "", fn(out, i) {
    let c = resolve_n(seed, i) |> echo
    string.append(out, c)
  })
  |> echo
  Nil
}

fn rev_n_choose_2(x: Int) -> Int {
  let assert Ok(sqrt) = float.square_root(8.0 *. int.to_float(x) +. 1.0)
  let n = float.floor({ 1.0 +. sqrt } /. 2.0)
  float.truncate(n)
}

fn n_choose_2(n: Int) -> Int {
  n * { n - 1 } / 2
}

fn resolve_n(seed: String, pos: Int) -> String {
  let seed_len = string.length(seed)
  let into_gen = pos - seed_len
  case into_gen < 0 {
    True -> string.slice(seed, pos, 1)
    False -> {
      let n = rev_n_choose_2(into_gen)
      let block_start = n_choose_2(n)
      let into_block = into_gen - block_start
      let rev = n - into_block - 1
      resolve_n(seed, n - 1 + rev)
    }
  }
}

fn process_until(cursor, round, len, password) {
  let ext = string.slice(password, cursor, round) |> string.reverse
  let new = string.concat([password, ext])
  case string.length(new) >= len {
    True -> new
    False -> process_until(cursor + 1, round + 1, len, new)
  }
}
// 01234567890123456789012345678901234567890
// 122333444455555666666777777788888888999999999

// 0 1 3 6 10 15 21 38 46
