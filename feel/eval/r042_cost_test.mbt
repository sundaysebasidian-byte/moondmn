///|
test "positional local calls preserve arity, names and parameter order" {
  assert_eq(@eval.feel_eval("(function(a,b) a - b)(10,3)").text(), "7")
  assert_eq(@eval.feel_eval("(function(a,b) a - b)(b:3,a:10)").text(), "7")
  for
    source in [
      "(function(a,b) a - b)(9)", "(function(a,b) a - b)(9,8,7)", "(function(a,b) a - b)(x:9,8)",
    ] {
    let result = @eval.feel_eval(source) catch {
      e => @types.Text(@types.error_code(e))
    }
    assert_eq(result.text(), "E_ARITY")
  }
}

///|
test "builtin name membership is unchanged and independent of list callers" {
  let names = @builtins.names()
  for name in names {
    assert_true(@builtins.has(name))
  }
  names.push("fake function")
  assert_false(@builtins.has("fake function"))
  assert_eq(
    @eval.feel_eval("years and months duration(date(2023,1,1), date(2023,2,1))").text(),
    "P1M",
  )
}

///|
test "union keeps the first exact text and structural FEEL value in mixed lists" {
  let result = @eval.feel_eval(
    "union([\"甲\",2.00, {x: 1}, null], [\"甲\", \"乙\", 2, {x: 1}, null], [true,\"乙\"])",
  )
  assert_eq(
    result.json().stringify(),
    "[\"甲\",2,{\"x\":1},null,\"乙\",true]",
  )
}

///|
test "list replace predicate and index branches leave the source list unchanged" {
  let comparison = @eval.feel_eval(
    "{source:[1,2,3], replaced:list replace(source, function(x,y) x > y, 2), atIndex:list replace(source, 1, 4)}",
  )
  guard comparison is Context(c) else { fail("expected context") }
  assert_eq(c["source"].json().stringify(), "[1,2,3]")
  assert_eq(c["replaced"].json().stringify(), "[1,2,2]")
  assert_eq(c["atIndex"].json().stringify(), "[4,2,3]")
}

///|
test "simple for expressions and explicit partial reads keep their results" {
  assert_eq(
    @eval.feel_eval("for i in [1,2,3], j in [4,5] return i * j")
    .json()
    .stringify(),
    "[4,5,8,10,12,15]",
  )
  assert_eq(
    @eval.feel_eval("for i in [1,2,3] return count(partial) + i")
    .json()
    .stringify(),
    "[1,3,5]",
  )
}

///|
test "list replace predicate keeps its input snapshot across a host callback" {
  let original = [@types.Text("first"), @types.Text("second")]
  let visit = []
  let pred = @types.Function({
    name: "host",
    params: ["item", "replacement"],
    callback: args => {
      visit.push(args[0].text())
      original[1] = @types.Text("changed by host")
      @types.Boolean(false)
    },
  })
  let result = @builtins.call("list replace", [
    @types.List(original),
    pred,
    @types.Text("new"),
  ])
  assert_eq(visit.join(","), "first,second")
  assert_eq(result.json().stringify(), "[\"first\",\"second\"]")
  assert_eq(original[1].text(), "changed by host")
}
