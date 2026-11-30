///|
test "Collect retains distinct named keys and id fallback in each output row" {
  let m = @model.parse_model(
    "<definitions xmlns='https://www.omg.org/spec/DMN/20230324/MODEL/'><decision name='d'><decisionTable hitPolicy='COLLECT'><output name='kind'/><output id='id-fallback'/><rule><outputEntry><text>1</text></outputEntry><outputEntry><text>2</text></outputEntry></rule><rule><outputEntry><text>3</text></outputEntry><outputEntry><text>4</text></outputEntry></rule></decisionTable></decision></definitions>",
  )
  let value = @model.evaluate_decision(m, "d", Map([]))
  guard value is List([Context(a), Context(b)]) else {
    fail("expected two rows")
  }
  assert_eq(a["kind"].text(), "1")
  assert_eq(a["id-fallback"].text(), "2")
  assert_eq(b["kind"].text(), "3")
  assert_eq(b["id-fallback"].text(), "4")
}

///|
test "each decision and service output sees the same model type registry" {
  let m = @model.parse_model(
    "<definitions xmlns='https://www.omg.org/spec/DMN/20230324/MODEL/'><itemDefinition name='LocalType'><typeRef>number</typeRef></itemDefinition><decision id='a' name='A'><literalExpression><text>x instance of LocalType</text></literalExpression></decision><decision id='b' name='B'><informationRequirement><requiredDecision href='#a'/></informationRequirement><literalExpression><text>A and x instance of LocalType</text></literalExpression></decision><decisionService name='S'><outputDecision href='#a'/><outputDecision href='#b'/></decisionService></definitions>",
  )
  let args = @types.json_context("{\"x\":1}")
  assert_eq(@model.evaluate_decision(m, "B", args).text(), "true")
  let outputs = @model.evaluate_service(m, "S", args)
  assert_eq(outputs["A"].text(), "true")
  assert_eq(outputs["B"].text(), "true")
  assert_false(args.contains("$types"))
}
