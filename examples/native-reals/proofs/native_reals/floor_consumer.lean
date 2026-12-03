import Vermilion.Obligations
import native_reals.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_reals.floor_consumer

-- vrml:begin native_reals.floor_consumer.ensures_1 578c661c62f4b524
/--
Generated VC `native_reals.floor_consumer.ensures_1`.

- Rust source: `examples/native-reals/native_reals.rs:43:13-43:42`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `1`
- Statement hash: `578c661c62f4b524`
-/
def ensures_1_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 43
  startColumn := 13
  endLine := 43
  endColumn := 42
  assertId := "1"
  functionName := "native_reals.floor_consumer"
  kind := "ensures"
  statementHash := "578c661c62f4b524"
}
@[vrml_obligation] theorem ensures_1
    (x : _root_.Real)
    (call_floor_enclosure_ensures_0 : (((_root_.Int.floor x : _root_.Int) : _root_.Real) ≤ x) ∧ (x < (((_root_.Int.floor x + 1) : _root_.Int) : _root_.Real))) :
    x < (((_root_.Int.floor x + 1) : _root_.Int) : _root_.Real) := by
  vrml [native_reals.half, native_reals.positive_part, native_reals.floor_real]
-- vrml:end native_reals.floor_consumer.ensures_1

end native_reals.floor_consumer

