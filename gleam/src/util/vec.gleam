import gleam/int
import gleam/string

pub type Vec2 {
  Vec2(x: Int, y: Int)
}

pub type Vec3 {
  Vec3(x: Int, y: Int, z: Int)
}

pub fn vec2_add(a: Vec2, b: Vec2) -> Vec2 {
  Vec2(a.x + b.x, a.y + b.y)
}

pub fn vec2_sub(a: Vec2, b: Vec2) -> Vec2 {
  Vec2(a.x - b.x, a.y - b.y)
}

pub fn vec2_min(v1: Vec2, v2: Vec2) -> Vec2 {
  Vec2(int.min(v1.x, v2.x), int.min(v1.y, v2.y))
}

pub fn parse_vec2(s: String) -> Result(Vec2, Nil) {
  let assert Ok(#(a, b)) = string.split_once(s, ",")
  let assert Ok(a) = a |> string.trim |> int.parse
  let assert Ok(b) = b |> string.trim |> int.parse
  Ok(Vec2(a, b))
}

pub fn v3dist(v1: Vec3, v2: Vec3) -> Float {
  let Vec3(x1, y1, z1) = v1
  let Vec3(x2, y2, z2) = v2
  let dx = x1 - x2
  let dy = y1 - y2
  let dz = z1 - z2
  let d = dx * dx + dy * dy + dz * dz
  let assert Ok(d) = int.square_root(d)
  d
}

pub fn neighbors4(v: Vec2) -> List(Vec2) {
  [
    Vec2(v.x - 1, v.y),
    Vec2(v.x + 1, v.y),
    Vec2(v.x, v.y - 1),
    Vec2(v.x, v.y + 1),
  ]
}

pub fn neighbor(v: Vec2, n: Int) -> Vec2 {
  case n {
    0 -> Vec2(v.x - 1, v.y)
    1 -> Vec2(v.x + 1, v.y)
    2 -> Vec2(v.x, v.y - 1)
    _ -> Vec2(v.x, v.y + 1)
  }
}

pub const offsets8: List(#(Int, Int)) = [
  #(-1, -1),
  #(0, -1),
  #(1, -1),
  #(-1, 0),
  #(1, 0),
  #(-1, 1),
  #(0, 1),
  #(1, 1),
]
