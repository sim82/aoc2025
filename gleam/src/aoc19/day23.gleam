import aoc19/intcode
import gleam/dict
import gleam/erlang/process
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set

pub fn main() -> Nil {
  let mem = intcode.read("19_23.txt")

  let bootstrap = process.new_subject()
  let nic_outputs =
    int.range(0, 50, dict.new(), fn(acc, id) {
      let out = process.new_subject()
      process.spawn(fn() { nic(bootstrap, out, id, mem) })
      dict.insert(acc, id, out)
    })

  let nic_inputs =
    await_handshakes(
      dict.new(),
      bootstrap,
      set.from_list(dict.keys(nic_outputs)),
    )

  forward(nic_inputs, nic_outputs)

  Nil
}

fn forward(
  nic_inputs: dict.Dict(Int, process.Subject(Int)),
  nic_outputs: dict.Dict(Int, process.Subject(Int)),
) -> a {
  let selector =
    dict.to_list(nic_outputs)
    |> list.fold(process.new_selector(), fn(acc, source) {
      let #(id, subject) = source
      process.select_map(acc, subject, fn(payload) { #(id, payload) })
    })

  forward_loop(selector, nic_inputs, dict.new(), [], -1)
}

fn forward_loop(
  selector: process.Selector(#(Int, Int)),
  nic_inputs: dict.Dict(Int, process.Subject(Int)),
  next_receiver: dict.Dict(Int, #(Int, Int)),
  nat_buf: List(Int),
  last_y0: Int,
) -> a {
  let res = process.selector_receive(selector, within: 100)
  case res {
    Ok(#(source, payload)) -> {
      case dict.get(next_receiver, source) {
        Ok(#(_, 0)) | Error(Nil) -> {
          // io.println(
          //   "set receiver "
          //   <> int.to_string(source)
          //   <> " -> "
          //   <> int.to_string(payload),
          // )
          forward_loop(
            selector,
            nic_inputs,
            dict.insert(next_receiver, source, #(payload, 2)),
            nat_buf,
            last_y0,
          )
        }
        Ok(#(255, ttl)) -> {
          io.println("255 received " <> int.to_string(payload))
          let nat_buf = [payload, ..nat_buf]
          forward_loop(
            selector,
            nic_inputs,
            dict.insert(next_receiver, source, #(255, ttl - 1)),
            nat_buf,
            last_y0,
          )
        }
        Ok(#(id, ttl)) -> {
          case dict.get(nic_inputs, id) {
            Ok(target) -> {
              // io.println(
              //   "transfer: "
              //   <> int.to_string(payload)
              //   <> " "
              //   <> int.to_string(source)
              //   <> " -> "
              //   <> int.to_string(id),
              // )
              process.send(target, payload)
              forward_loop(
                selector,
                nic_inputs,
                dict.insert(next_receiver, source, #(id, ttl - 1)),
                nat_buf,
                last_y0,
              )
            }
            Error(Nil) -> panic
          }
        }
      }
    }
    Error(_) -> {
      echo "stall"
      case nat_buf {
        [y, x, ..] -> {
          case y == last_y0 {
            True -> {
              io.println("duplicate y: " <> int.to_string(y))
              panic
            }
            False -> Nil
          }
          case dict.get(nic_inputs, 0) {
            Ok(subject) -> {
              process.send(subject, x)
              process.send(subject, y)
            }
            _ -> panic
          }
          forward_loop(selector, nic_inputs, next_receiver, [], y)
        }

        _ -> panic
      }
    }
  }
}

fn await_handshakes(
  acc: dict.Dict(a, b),
  bootstrap: process.Subject(#(a, b)),
  nics: set.Set(a),
) -> dict.Dict(a, b) {
  case set.from_list(dict.keys(acc)) == nics {
    True -> acc
    False -> {
      let assert Ok(#(id, input)) = process.receive(bootstrap, within: 5000)
      await_handshakes(dict.insert(acc, id, input), bootstrap, nics)
    }
  }
}

fn nic(
  bootstrap: process.Subject(#(Int, process.Subject(Int))),
  out: process.Subject(Int),
  id: Int,
  mem: dict.Dict(Int, Int),
) -> intcode.Peripherals(#(process.Subject(Int), process.Subject(Int))) {
  let input = process.new_subject()
  process.send(input, id)
  process.send(bootstrap, #(id, input))
  let _end =
    intcode.run_to_end_io(
      intcode.Peripherals(mem, #(input, out), 0, 0),
      fn(acc) {
        let #(input, _out) = acc
        #(acc, process.receive(input, within: 100) |> result.unwrap(-1))
      },
      fn(acc, v) {
        let #(_input, out) = acc
        // echo #(out, v) as "send"
        process.send(out, v)
        #(acc, True)
      },
    )
}
