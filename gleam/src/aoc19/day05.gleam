import aoc19/intcode.{mem_read, mem_write, run_to_end_io}
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import util/input

pub fn main() -> Nil {
  let mem = intcode.read("19_05.txt")
  let _mem1 =
    run_to_end_io(mem, 0, fn() { 1 }, fn(o) {
      echo o
      Nil
    })

  let _mem2 =
    run_to_end_io(mem, 0, fn() { 5 }, fn(o) {
      echo o
      Nil
    })

  Nil
}
