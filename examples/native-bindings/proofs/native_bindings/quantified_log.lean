import Vermilion.Obligations
import native_bindings.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_bindings.quantified_log

-- vrml:begin native_bindings.quantified_log.ensures_0 8a6d74a3bdc3f748
/--
Generated VC `native_bindings.quantified_log.ensures_0`.

- Rust source: `examples/native-bindings/native_bindings.rs:24:13-24:71`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0`
- Statement hash: `8a6d74a3bdc3f748`
- Triggers (Verus, for future e-matching): ⟨_root_.Real.log x⟩
-/
def ensures_0_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-bindings/native_bindings.rs"
  startLine := 24
  startColumn := 13
  endLine := 24
  endColumn := 71
  assertId := "0"
  functionName := "native_bindings.quantified_log"
  kind := "ensures"
  statementHash := "8a6d74a3bdc3f748"
}
@[vrml_obligation] theorem ensures_0
    (no_param : Int) :
    (∀ (x : _root_.Real), ((x > ((10 : _root_.Real) / (10 : _root_.Real))) → (_root_.Real.log x > ((0 : _root_.Real) / (10 : _root_.Real))))) := by
  norm_num
  intro x hx
  exact Real.log_pos hx
-- vrml:end native_bindings.quantified_log.ensures_0

end native_bindings.quantified_log

