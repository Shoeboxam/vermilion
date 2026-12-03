import Vermilion.Obligations
import native_bindings.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_bindings.native_user_definition

-- vrml:begin native_bindings.native_user_definition.ensures_0 9c9f2202fb493f79
/--
Generated VC `native_bindings.native_user_definition.ensures_0`.

- Rust source: `examples/native-bindings/native_bindings.rs:20:13-20:24`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0`
- Statement hash: `9c9f2202fb493f79`
-/
def ensures_0_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-bindings/native_bindings.rs"
  startLine := 20
  startColumn := 13
  endLine := 20
  endColumn := 24
  assertId := "0"
  functionName := "native_bindings.native_user_definition"
  kind := "ensures"
  statementHash := "9c9f2202fb493f79"
}
@[vrml_obligation] theorem ensures_0
    (x : _root_.Real) :
    _root_.Vermilion.Examples.NativeNumerics.bump x > x := by
  simp [Vermilion.Examples.NativeNumerics.bump]
-- vrml:end native_bindings.native_user_definition.ensures_0

end native_bindings.native_user_definition

