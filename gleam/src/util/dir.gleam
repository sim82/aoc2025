import util/vec.{type Vec2}

pub type Dir {
  East
  South
  West
  North
}

pub fn rotate_cw(dir: Dir) -> Dir {
  case dir {
    East -> South
    North -> East
    South -> West
    West -> North
  }
}

pub fn rotate_ccw(dir: Dir) -> Dir {
  case dir {
    East -> North
    North -> West
    South -> East
    West -> South
  }
}

pub fn walk(pos: Vec2, dir: Dir) -> Vec2 {
  case dir {
    East -> vec.Vec2(pos.x + 1, pos.y)
    North -> vec.Vec2(pos.x, pos.y - 1)
    South -> vec.Vec2(pos.x, pos.y + 1)
    West -> vec.Vec2(pos.x - 1, pos.y)
  }
}
