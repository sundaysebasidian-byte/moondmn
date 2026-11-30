///|
fn lint_snippet(element : String) -> String raise @types.EngineError {
  @model.lint(
    @model.parse_model(
      "<definitions xmlns='https://www.omg.org/spec/DMN/20230324/MODEL/'>" +
      element +
      "</definitions>",
    ),
  ).stringify()
}

///|
fn lint_table_test(
  text : String,
  attrs~ : String = "",
) -> String raise @types.EngineError {
  lint_snippet(
    "<decision name='d'><decisionTable " +
    attrs +
    ">" +
    text +
    "</decisionTable></decision>",
  )
}

///|
test "lint reports malformed decision table columns and row width" {
  let report = lint_table_test(
    "<input/><rule><outputEntry><text>1</text></outputEntry></rule>",
  )
  assert_true(report.contains("no output columns"))
  assert_true(report.contains("missing inputExpression"))
  assert_true(report.contains("rule column count mismatch"))
  assert_true(
    lint_table_test("<output name='d'/><output name='d'/>").contains(
      "duplicate output name",
    ),
  )
}

///|
test "lint reports unsupported policy and Collect operator or output arity" {
  assert_true(
    lint_table_test("<output/>", attrs="hitPolicy='unknown'").contains(
      "E_HIT_POLICY_UNSUPPORTED",
    ),
  )
  assert_true(
    lint_table_test("<output/>", attrs="hitPolicy='COLLECT' aggregation='frob'").contains(
      "unsupported Collect aggregation",
    ),
  )
  assert_true(
    lint_table_test(
      "<output name='a'/><output name='b'/>",
      attrs="hitPolicy='C#'",
    ).contains("aggregation requires exactly one output"),
  )
}

///|
test "lint checks FEEL language for inputs, output cells and defaults" {
  let report = lint_table_test(
    "<input><inputExpression expressionLanguage='SQL'><text>x</text></inputExpression><inputValues expressionLanguage='SQL'/></input><output><defaultOutputEntry expressionLanguage='SQL'/><outputValues expressionLanguage='SQL'/></output><rule><inputEntry/><outputEntry expressionLanguage='SQL'/></rule>",
  )
  for
    name in [
      "inputExpression", "inputValues", "defaultOutputEntry", "outputValues", "outputEntry",
    ] {
    assert_true(report.contains("non-FEEL " + name))
  }
}

///|
test "lint exposes blank decisions rather than accepting them silently" {
  assert_true(
    lint_snippet(
      "<decision name='d'><description>missing body</description></decision>",
    ).contains("E_DMN_EXPRESSION"),
  )
}

///|
test "lint reports an unresolved BKM requirement" {
  assert_true(
    lint_snippet(
      "<businessKnowledgeModel name='b'><knowledgeRequirement><requiredKnowledge href='#not-found'/></knowledgeRequirement></businessKnowledgeModel>",
    ).contains("E_REFERENCE"),
  )
}

///|
test "a trimmed wildcard does not cause a bogus table coverage warning" {
  assert_eq(
    lint_table_test(
      "<input><inputExpression><text>x</text></inputExpression></input><output/><rule><inputEntry><text>&#x200B; - &#xFEFF;</text></inputEntry><outputEntry><text>1</text></outputEntry></rule>",
    ),
    "[]",
  )
}
