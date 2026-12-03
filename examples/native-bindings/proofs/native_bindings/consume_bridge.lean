import Vermilion.Obligations
import native_bindings.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_bindings.consume_bridge

-- vrml:begin native_bindings.consume_bridge.call_requires_0_0 3d99a4c856e7f6c2
/--
Generated VC `native_bindings.consume_bridge.call_requires_0_0`.

- Rust source: `examples/native-bindings/native_bindings.rs:17:3-17:29`
- Rust/SST construct: call log_exp_bridge
- AssertId: `0_0`
- Statement hash: `3d99a4c856e7f6c2`
-/
def call_requires_0_0_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-bindings/native_bindings.rs"
  startLine := 17
  startColumn := 3
  endLine := 17
  endColumn := 29
  assertId := "0_0"
  functionName := "native_bindings.consume_bridge"
  kind := "call_requires"
  statementHash := "3d99a4c856e7f6c2"
}
@[vrml_obligation] theorem call_requires_0_0
    (p : _root_.Real)
    (epsilon : _root_.Real)
    (requires_0 : ((5 : _root_.Real) / (10 : _root_.Real)) ≤ p)
    (requires_1 : p < ((10 : _root_.Real) / (10 : _root_.Real)))
    (requires_2 : native_bindings.log_odds p ≤ epsilon) :
    ((5 : _root_.Real) / (10 : _root_.Real)) ≤ p := by
  vrml [native_bindings.log_odds]
-- vrml:end native_bindings.consume_bridge.call_requires_0_0

-- vrml:begin native_bindings.consume_bridge.call_requires_0_1 ce30f0f1c37a43e5
/--
Generated VC `native_bindings.consume_bridge.call_requires_0_1`.

- Rust source: `examples/native-bindings/native_bindings.rs:17:3-17:29`
- Rust/SST construct: call log_exp_bridge
- AssertId: `0_1`
- Statement hash: `ce30f0f1c37a43e5`
-/
def call_requires_0_1_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-bindings/native_bindings.rs"
  startLine := 17
  startColumn := 3
  endLine := 17
  endColumn := 29
  assertId := "0_1"
  functionName := "native_bindings.consume_bridge"
  kind := "call_requires"
  statementHash := "ce30f0f1c37a43e5"
}
@[vrml_obligation] theorem call_requires_0_1
    (p : _root_.Real)
    (epsilon : _root_.Real)
    (requires_0 : ((5 : _root_.Real) / (10 : _root_.Real)) ≤ p)
    (requires_1 : p < ((10 : _root_.Real) / (10 : _root_.Real)))
    (requires_2 : native_bindings.log_odds p ≤ epsilon) :
    p < ((10 : _root_.Real) / (10 : _root_.Real)) := by
  vrml [native_bindings.log_odds]
-- vrml:end native_bindings.consume_bridge.call_requires_0_1

-- vrml:begin native_bindings.consume_bridge.call_requires_0_2 73be81acbcb91bbd
/--
Generated VC `native_bindings.consume_bridge.call_requires_0_2`.

- Rust source: `examples/native-bindings/native_bindings.rs:17:3-17:29`
- Rust/SST construct: call log_exp_bridge
- AssertId: `0_2`
- Statement hash: `73be81acbcb91bbd`
-/
def call_requires_0_2_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-bindings/native_bindings.rs"
  startLine := 17
  startColumn := 3
  endLine := 17
  endColumn := 29
  assertId := "0_2"
  functionName := "native_bindings.consume_bridge"
  kind := "call_requires"
  statementHash := "73be81acbcb91bbd"
}
@[vrml_obligation] theorem call_requires_0_2
    (p : _root_.Real)
    (epsilon : _root_.Real)
    (requires_0 : ((5 : _root_.Real) / (10 : _root_.Real)) ≤ p)
    (requires_1 : p < ((10 : _root_.Real) / (10 : _root_.Real)))
    (requires_2 : native_bindings.log_odds p ≤ epsilon) :
    native_bindings.log_odds p ≤ epsilon := by
  vrml [native_bindings.log_odds]
-- vrml:end native_bindings.consume_bridge.call_requires_0_2

-- vrml:begin native_bindings.consume_bridge.ensures_1 0b000c854f9da08b
/--
Generated VC `native_bindings.consume_bridge.ensures_1`.

- Rust source: `examples/native-bindings/native_bindings.rs:16:13-16:46`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `1`
- Statement hash: `0b000c854f9da08b`
-/
def ensures_1_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-bindings/native_bindings.rs"
  startLine := 16
  startColumn := 13
  endLine := 16
  endColumn := 46
  assertId := "1"
  functionName := "native_bindings.consume_bridge"
  kind := "ensures"
  statementHash := "0b000c854f9da08b"
}
@[vrml_obligation] theorem ensures_1
    (p : _root_.Real)
    (epsilon : _root_.Real)
    (requires_0 : ((5 : _root_.Real) / (10 : _root_.Real)) ≤ p)
    (requires_1 : p < ((10 : _root_.Real) / (10 : _root_.Real)))
    (requires_2 : native_bindings.log_odds p ≤ epsilon)
    (call_log_exp_bridge_ensures_0 : p ≤ (_root_.Real.exp epsilon * (((10 : _root_.Real) / (10 : _root_.Real)) - p)))
    (call_log_exp_bridge_ensures_1 : _root_.Real.exp epsilon ≥ ((10 : _root_.Real) / (10 : _root_.Real))) :
    p ≤ (_root_.Real.exp epsilon * (((10 : _root_.Real) / (10 : _root_.Real)) - p)) := by
  vrml [native_bindings.log_odds]
-- vrml:end native_bindings.consume_bridge.ensures_1

end native_bindings.consume_bridge

