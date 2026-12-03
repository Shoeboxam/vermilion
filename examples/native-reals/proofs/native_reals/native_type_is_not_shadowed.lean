import Vermilion.Obligations
import native_reals.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_reals.native_type_is_not_shadowed

-- vrml:begin native_reals.native_type_is_not_shadowed.ensures_0 fa42810fc815ba8a
/--
Generated VC `native_reals.native_type_is_not_shadowed.ensures_0`.

- Rust source: `examples/native-reals/native_reals.rs:50:13-50:29`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0`
- Statement hash: `fa42810fc815ba8a`
-/
def ensures_0_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 50
  startColumn := 13
  endLine := 50
  endColumn := 29
  assertId := "0"
  functionName := "native_reals.native_type_is_not_shadowed"
  kind := "ensures"
  statementHash := "fa42810fc815ba8a"
}
@[vrml_obligation] theorem ensures_0
    (Real : Type) [Inhabited Real]
    (x : _root_.Real)
    (marker : Real) :
    (x + ((0 : _root_.Real) / (10 : _root_.Real))) = x := by
  vrml [native_reals.half, native_reals.positive_part, native_reals.floor_real]
-- vrml:end native_reals.native_type_is_not_shadowed.ensures_0

end native_reals.native_type_is_not_shadowed

