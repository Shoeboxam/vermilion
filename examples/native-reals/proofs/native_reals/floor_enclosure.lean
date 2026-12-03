import Vermilion.Obligations
import native_reals.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_reals.floor_enclosure

-- vrml:begin native_reals.floor_enclosure.ensures_0 02b98011750828cd
/--
Generated VC `native_reals.floor_enclosure.ensures_0`.

- Rust source: `examples/native-reals/native_reals.rs:38:13-38:70`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0`
- Statement hash: `02b98011750828cd`
-/
def ensures_0_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 38
  startColumn := 13
  endLine := 38
  endColumn := 70
  assertId := "0"
  functionName := "native_reals.floor_enclosure"
  kind := "ensures"
  statementHash := "02b98011750828cd"
}
@[vrml_obligation] theorem ensures_0
    (x : _root_.Real) :
    (((_root_.Int.floor x : _root_.Int) : _root_.Real) ≤ x) ∧ (x < (((_root_.Int.floor x + 1) : _root_.Int) : _root_.Real)) := by
  constructor
  · exact Int.floor_le x
  · simpa only [Int.cast_add, Int.cast_one] using Int.lt_floor_add_one x
-- vrml:end native_reals.floor_enclosure.ensures_0

end native_reals.floor_enclosure

