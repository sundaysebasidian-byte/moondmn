///|
// Exercise a late matching cached rule; vary only the number of irrelevant
// context entries, as when this table is embedded in a larger decision model.
fn main {
  run() catch {
    e => abort(e.to_string())
  }
}

///|
fn run() -> Unit raise {
  let xml = StringBuilder()
  xml.write_string(
    "<definitions xmlns='https://www.omg.org/spec/DMN/20230324/MODEL/'><decision id='d' name='d'><decisionTable hitPolicy='FIRST'><input><inputExpression><text>sku</text></inputExpression></input><output/>",
  )
  for i in 0..<192 {
    let s = i.to_string()
    xml.write_string(
      "<rule><inputEntry><text>" +
      s +
      "</text></inputEntry><outputEntry><text>" +
      s +
      "</text></outputEntry></rule>",
    )
  }
  xml.write_string("</decisionTable></decision></definitions>")
  let model = @model.parse_model(xml.to_string())
  let expected = @types.Number(@types.decimal_int(191))
  for width in [0, 128] {
    let ctx = Map([("sku", expected)])
    for i in 0..<width {
      ctx["field_" + i.to_string()] = expected
    }
    let t = @bench.monotonic_clock_start()
    for _ in 0..<500 {
      assert_true(@model.evaluate_decision(model, "d", ctx).equals(expected))
    }
    println(
      "scope=" +
      width.to_string() +
      " ms=" +
      (@bench.monotonic_clock_end(t) / 1000.0).to_string(),
    )
  }
}
