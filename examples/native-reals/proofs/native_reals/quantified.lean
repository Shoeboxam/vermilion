import Vermilion.Obligations
import native_reals.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_reals.quantified

-- vrml:begin native_reals.quantified.ensures_0 c610c1fd1e5a72c8
/--
Generated VC `native_reals.quantified.ensures_0`.

- Rust source: `examples/native-reals/native_reals.rs:26:13-26:64`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0`
- Statement hash: `c610c1fd1e5a72c8`
- Triggers (Verus, for future e-matching): ⟨native_reals.positive_part x⟩
-/
def ensures_0_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 26
  startColumn := 13
  endLine := 26
  endColumn := 64
  assertId := "0"
  functionName := "native_reals.quantified"
  kind := "ensures"
  statementHash := "c610c1fd1e5a72c8"
}
@[vrml_obligation] theorem ensures_0
    (no_param : Int) :
    (∀ (x : _root_.Real), (native_reals.positive_part x ≥ ((0 : _root_.Real) / (10 : _root_.Real)))) := by
  vrml [native_reals.half, native_reals.positive_part, native_reals.floor_real]
-- vrml:end native_reals.quantified.ensures_0

end native_reals.quantified

