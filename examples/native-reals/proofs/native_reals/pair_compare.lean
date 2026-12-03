import Vermilion.Obligations
import native_reals.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_reals.pair_compare

-- vrml:begin native_reals.pair_compare.ensures_0 90f578e5037e5ada
/--
Generated VC `native_reals.pair_compare.ensures_0`.

- Rust source: `examples/native-reals/native_reals.rs:22:13-22:36`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0`
- Statement hash: `90f578e5037e5ada`
-/
def ensures_0_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 22
  startColumn := 13
  endLine := 22
  endColumn := 36
  assertId := "0"
  functionName := "native_reals.pair_compare"
  kind := "ensures"
  statementHash := "90f578e5037e5ada"
}
@[vrml_obligation] theorem ensures_0
    (r : native_reals.RealPair) :
    native_reals.compare_pair r ≥ 0 := by
  vrml [native_reals.compare_pair, native_reals.half, native_reals.positive_part, native_reals.floor_real, native_reals.floor_half, native_reals.floor_remainder]
-- vrml:end native_reals.pair_compare.ensures_0

end native_reals.pair_compare

