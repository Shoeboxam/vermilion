import Vermilion.Obligations
import native_reals.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_reals.nonlinear

-- vrml:begin native_reals.nonlinear.ensures_0 277784153a7de37c
/--
Generated VC `native_reals.nonlinear.ensures_0`.

- Rust source: `examples/native-reals/native_reals.rs:22:13-22:45`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0`
- Statement hash: `277784153a7de37c`
-/
def ensures_0_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 22
  startColumn := 13
  endLine := 22
  endColumn := 45
  assertId := "0"
  functionName := "native_reals.nonlinear"
  kind := "ensures"
  statementHash := "277784153a7de37c"
}
@[vrml_obligation] theorem ensures_0
    (x : _root_.Real)
    (y : _root_.Real) :
    ((x * x) + (y * y)) ≥ ((((20 : _root_.Real) / (10 : _root_.Real)) * x) * y) := by
  norm_num
  nlinarith [sq_nonneg (x - y)]
-- vrml:end native_reals.nonlinear.ensures_0

end native_reals.nonlinear

