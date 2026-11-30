///|
test "numeric table cells match the FEEL interpreter across types and cache bounds" {
  for check in ["0", "000000002", "999999999", "1000000000", "? + 1 = 3"] {
    let xml = "<definitions xmlns='https://www.omg.org/spec/DMN/20230324/MODEL/'><decision name='d' id='d'><decisionTable hitPolicy='FIRST'><input><inputExpression><text>x</text></inputExpression></input><output><defaultOutputEntry><text>false</text></defaultOutputEntry></output><rule><inputEntry><text>" +
      check +
      "</text></inputEntry><outputEntry><text>true</text></outputEntry></rule></decisionTable></decision></definitions>"
    let model = @model.parse_model(xml)
    let ctx = Map([("?", @types.Number(@types.decimal_int(777)))])
    for i in 0..<64 {
      ctx["field_" + i.to_string()] = @types.Number(@types.decimal_int(i))
    }
    for
      input in [
        @types.Null,
        @types.Text("2"),
        @types.Boolean(true),
        @types.List([]),
        @types.Number(@types.decimal_int(0)),
        @types.Number(@types.decimal("2.00")),
        @types.Number(@types.decimal("2.01")),
        @types.Number(@types.decimal("999999999")),
        @types.Number(@types.decimal("1000000000")),
      ] {
      // Restrict arithmetic to numeric values; unrelated type errors should
      // still come from the ordinary predicate path, not this cache test.
      if check == "? + 1 = 3" && !(input is Number(_)) {
        continue
      }
      ctx["x"] = input
      let expected = @eval.unary_test(check, input, ctx)
      let actual = @model.evaluate_decision(model, "d", ctx)
      assert_true(actual.equals(@types.Boolean(expected)))
      assert_eq(ctx["?"].text(), "777")
    }
  }
}
