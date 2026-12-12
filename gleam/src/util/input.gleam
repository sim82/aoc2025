import simplifile

pub fn read(name: String) -> String {
  let assert Ok(f) = simplifile.read("input/" <> name)
  f
}
