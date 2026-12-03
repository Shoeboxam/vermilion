import Vermilion.Obligations
import native_reals.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_reals.nonzero_division

-- vrml:begin native_reals.nonzero_division.ensures_0 49a37393b277c830
/--
Generated VC `native_reals.nonzero_division.ensures_0`.

- Rust source: `examples/native-reals/native_reals.rs:55:13-55:29`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0`
- Statement hash: `49a37393b277c830`
-/
def ensures_0_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 55
  startColumn := 13
  endLine := 55
  endColumn := 29
  assertId := "0"
  functionName := "native_reals.nonzero_division"
  kind := "ensures"
  statementHash := "49a37393b277c830"
}
@[vrml_obligation] theorem ensures_0
    (x : _root_.Real)
    (y : _root_.Real)
    (requires_0 : (¬ (y = ((0 : _root_.Real) / (10 : _root_.Real))))) :
    ((_root_.Vermilion.realDiv x y) * y) = x := by
  vrml [native_reals.half, native_reals.positive_part, native_reals.floor_real]
-- vrml:end native_reals.nonzero_division.ensures_0

end native_reals.nonzero_division

