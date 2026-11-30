///|
test "decision evaluation leaves previously bound namespace contexts untouched" {
  let m = @model.parse_model(
    "<definitions namespace='local' xmlns='https://www.omg.org/spec/DMN/20230324/MODEL/'><decision name='d'><literalExpression><text>value</text></literalExpression></decision></definitions>",
  )
  let inputs = Map([("value", @types.Number(@types.decimal_int(12)))])
  @model.bind_input(
    inputs,
    "prior",
    @types.Number(@types.decimal_int(1)),
    model_namespace="local",
  )
  let before = inputs["$imports"].json().stringify()
  assert_eq(@model.evaluate_decision(m, "d", inputs).text(), "12")
  assert_eq(inputs["$imports"].json().stringify(), before)
}

///|
test "ID-only typed input works via JSON decoding and decision service" {
  let m = @model.parse_model(
    "<definitions xmlns='https://www.omg.org/spec/DMN/20230324/MODEL/'><inputData id='issued'><variable typeRef='date'/></inputData><decision name='Year' id='yearResult'><informationRequirement><requiredInput href='#issued'/></informationRequirement><literalExpression><text>issued.year</text></literalExpression></decision><decisionService name='S'><inputData href='#issued'/><outputDecision href='#yearResult'/></decisionService></definitions>",
  )
  let a = @model.json_inputs(m, "{\"issued\":\"2025-10-12\"}")
  assert_true(a["issued"] is Date(_))
  assert_eq(@model.evaluate_decision(m, "Year", a).text(), "2025")
  assert_eq(@model.evaluate_service(m, "S", a)["Year"].text(), "2025")
}
