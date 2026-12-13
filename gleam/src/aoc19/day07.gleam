import aoc19/intcode.{run_to_end_io}
import gleam/int
import gleam/list
import gleam/result

pub fn main() -> Nil {
  let mem = intcode.read("19_07.txt")

  let phase_settings = list.permutations([0, 1, 2, 3, 4])
  phase_settings
  |> list.map(fn(setting) {
    setting
    |> list.fold(0, fn(acc, phase) {
      let ioacc = #([phase, acc], [])
      let out =
        run_to_end_io(
          intcode.Peripherals(mem, ioacc, 0, 0),
          fn(ioacc) {
            case ioacc {
              #([head, ..tail], a) -> #(#(tail, a), head)
              #([], _) -> panic as "eof"
            }
          },
          fn(ioacc, v) { #(#(ioacc.0, [v, ..ioacc.1]), True) },
        )
      case out.ioacc {
        #(_, [head]) -> head
        _ -> panic as "empty output"
      }
    })
  })
  |> list.fold(0, int.max)
  |> echo

  let _mem =
    intcode.example(
      "3,26,1001,26,-4,26,3,27,1002,27,2,27,1,27,26,27,4,27,1001,28,-1,28,1005,28,6,99,0,0,5",
    )
  // let phase_settings = [[9, 8, 7, 6, 5]]
  let _mem =
    intcode.example(
      "3,52,1001,52,-5,52,3,53,1,52,56,54,1007,54,5,55,1005,55,26,1001,54,-5,54,1105,1,12,1,53,54,53,1008,54,0,55,1001,55,1,55,2,53,55,53,4,53,1001,56,-1,56,1005,56,6,99,0,0,0,0,10",
    )
  let phase_settings = list.permutations([5, 6, 7, 8, 9])
  phase_settings
  |> list.map(fn(setting) {
    let state =
      setting
      |> list.map(fn(phase) { intcode.Peripherals(mem, #([phase], []), 0, 0) })
    run_loop(state, 0)
  })
  |> list.fold(0, int.max)
  |> echo
  Nil
}

fn run_loop(
  state: List(intcode.Peripherals(#(List(Int), List(Int)))),
  in: Int,
) -> Int {
  //#(Int, List(intcode.Peripherals(List(Int), List(Int)))) {
  let new_state =
    state
    |> list.map_fold(#(False, in), fn(acc, state) {
      let #(_, in) = acc
      let periperals =
        intcode.Peripherals(
          state.mem,
          #(list.append(state.ioacc.0, [in]), []),
          state.ip,
          state.rb,
        )
      // io.println(
      //   " ip: " <> int.to_string(periperals.ip) <> " acc: " <> int.to_string(in),
      // )
      let out =
        run_to_end_io(
          periperals,
          fn(ioacc) {
            case ioacc {
              #([head, ..tail], o) -> #(#(tail, o), head)
              #([], _) -> panic as "eof"
            }
          },
          fn(ioacc, v) { #(#(ioacc.0, [v, ..ioacc.1]), False) },
        )

      // note: this is a difference between the examples and the real input:
      // in the real input the stop opcode is directly following the last output, so we don't have to
      // start an additional round to know that the programs have halted.
      // this works with both: if the ip points to a stop but the output was still written, directly signal
      // that the outer loop is done. In the examples start another round where input is passed though to output.
      let v = list.first(out.ioacc.1) |> result.unwrap(in)
      #(#(intcode.is_halt(out), v), out)
    })
  let #(#(halted, out), new_state) = new_state
  case halted {
    True -> out
    False -> run_loop(new_state, out)
  }
}
