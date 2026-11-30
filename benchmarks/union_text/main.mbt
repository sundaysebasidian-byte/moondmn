///|
fn main {
  bench_union() catch {
    e => abort(e.to_string())
  }
}

///|
fn bench_union() -> Unit raise {
  let left = Array::makei(2048, i => @types.Text("sku-" + i.to_string()))
  let right = Array::makei(2048, i => {
    @types.Text("sku-" + (i + 1024).to_string())
  })
  let args = [@types.List(left), @types.List(right)]
  let tick = @bench.monotonic_clock_start()
  for _ in 0..<20 {
    guard @builtins.call("union", args) is List(result) else {
      abort("expected list")
    }
    assert_eq(result.length(), 3072)
    assert_eq(result[0].text(), "sku-0")
    assert_eq(result[3071].text(), "sku-3071")
  }
  println("union_ms=" + (@bench.monotonic_clock_end(tick) / 1000.0).to_string())
}
