import gleam/int
import gleam/list
import gleam/string
import render.{type RenderPath}
import shape.{type Path, type Point, Line, Path, Point}

//changing color number to string
pub fn hue_color(hue: Int) -> String {
  "hsl(" <> int.to_string(hue) <> ", 100%, 50%)"
}

//divide lines into n paths, the ith path's color number
//first path = start_hue, last path = end_hue
pub fn hue_at(start_hue: Int, end_hue: Int, i: Int, n: Int) -> Int {
  case n <= 1 {
    True -> start_hue
    False -> start_hue + { end_hue - start_hue } * i / { n - 1 }
  }
}

/// value btw a and b, t=0 -> a, 1 -> b, 0.5 -> middle
/// mixes the value bts 2 values by the proportion t
fn lerp(a: Float, b: Float, t: Float) -> Float {
  a +. { b -. a } *. t
}

fn lerp_point(a: Point, b: Point, t: Float) -> Point {
  Point(x: lerp(a.x, b.x, t), y: lerp(a.y, b.y, t))
}

/// divide one path to n short paths
/// Each piece covers only its own section of the original line,
/// and takes only its share of the drawing time
pub fn split_path(path: Path, n: Int) -> List(Path) {
  let n = int.max(n, 1)
  case path.shape {
    Line(a, b) ->
      list.repeat(Nil, n)
      |> list.index_map(fn(_, i) {
        let t0 = int.to_float(i) /. int.to_float(n)
        let t1 = int.to_float(i + 1) /. int.to_float(n)
        Path(
          shape: Line(lerp_point(a, b, t0), lerp_point(a, b, t1)),
          start: lerp(path.start, path.end, t0),
          end: lerp(path.start, path.end, t1),
          thickness: path.thickness,
        )
      })
  }
}

/// Split the whole drawing into pieces and turn them into a list of RenderPaths
/// with colors, so the first pieces use start_hue and the last pieces use end_hue.
pub fn gradient_paths(
  paths: List(Path),
  start_hue: Int,
  end_hue: Int,
  pieces: Int,
) -> List(RenderPath) {
  let all = list.flat_map(paths, fn(p) { split_path(p, pieces) })
  let total = list.length(all)
  list.index_map(all, fn(piece, i) {
    render.render_path(piece, hue_color(hue_at(start_hue, end_hue, i, total)))
  })
}

/// coloring the slider for colors to rainbow
pub const rainbow_track =
  "-webkit-appearance: none; appearance: none; height: 10px; border-radius: 5px; background: linear-gradient(to right, hsl(0,100%,50%), hsl(60,100%,50%), hsl(120,100%,50%), hsl(180,100%,50%), hsl(240,100%,50%), hsl(300,100%,50%), hsl(360,100%,50%));"

/// shows the range of color that we chose
pub fn css_gradient(start_hue: Int, end_hue: Int) -> String {
  let stops =
    list.repeat(Nil, 13)
    |> list.index_map(fn(_, i) { hue_color(hue_at(start_hue, end_hue, i, 13)) })
    |> string.join(", ")
  "linear-gradient(to right, " <> stops <> ")"
}
