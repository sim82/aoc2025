import gleam/io
import gleam/string

pub fn main() -> Nil {
  let _a = 2

  io.println("Hello from test_gleam!" |> string.drop_start(1))
}
