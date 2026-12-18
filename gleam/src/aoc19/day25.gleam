import aoc19/intcode
import gleam/io
import gleam/result
import gleam/string
import in

pub fn main() -> Nil {
  let mem = intcode.read("19_25.txt")
  loop(intcode.Peripherals(mem, #("", ""), 0, 0))
  Nil
}

fn loop(peripherial) {
  let end =
    intcode.run_to_end_io(
      peripherial,
      fn(acc) {
        let #(input, output) = acc
        let #(c, input) = pop_char(input)
        #(#(input, output), c)
      },
      fn(acc, v) {
        let #(input, output) = acc
        case v {
          10 -> {
            io.println(output)
            case output {
              "Command?" -> #(#(input, ""), False)
              _ -> #(#(input, ""), True)
            }
          }
          _ -> {
            let output = append(output, v)
            #(#(input, output), True)
          }
        }
      },
    )

  case in.read_line() {
    Ok(line) -> loop(intcode.Peripherals(..end, ioacc: #(line, "")))
    Error(_) -> todo
  }
}

fn pop_char(input: String) -> #(Int, String) {
  string.pop_grapheme(input)
  |> result.map(fn(res) {
    let #(c, rest) = res

    let assert [c] = string.to_utf_codepoints(c)
    let c = string.utf_codepoint_to_int(c)
    #(c, rest)
  })
  |> result.unwrap(#(0, ""))
}

fn append(s, c) {
  let assert Ok(c) = string.utf_codepoint(c)
  let c = string.from_utf_codepoints([c])
  s <> c
}
