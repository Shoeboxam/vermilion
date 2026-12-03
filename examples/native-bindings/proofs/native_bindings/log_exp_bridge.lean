import Vermilion.Obligations
import native_bindings.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_bindings.log_exp_bridge

-- vrml:begin native_bindings.log_exp_bridge.ensures_0_0 c67a777c2c357f5c
/--
Generated VC `native_bindings.log_exp_bridge.ensures_0_0`.

- Rust source: `examples/native-bindings/native_bindings.rs:11:13-11:46`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0_0`
- Statement hash: `c67a777c2c357f5c`
-/
def ensures_0_0_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-bindings/native_bindings.rs"
  startLine := 11
  startColumn := 13
  endLine := 11
  endColumn := 46
  assertId := "0_0"
  functionName := "native_bindings.log_exp_bridge"
  kind := "ensures"
  statementHash := "c67a777c2c357f5c"
}
@[vrml_obligation] theorem ensures_0_0
    (p : _root_.Real)
    (epsilon : _root_.Real)
    (requires_0 : ((5 : _root_.Real) / (10 : _root_.Real)) ≤ p)
    (requires_1 : p < ((10 : _root_.Real) / (10 : _root_.Real)))
    (requires_2 : native_bindings.log_odds p ≤ epsilon) :
    p ≤ (_root_.Real.exp epsilon * (((10 : _root_.Real) / (10 : _root_.Real)) - p)) := by
  have hp : 0 < p := by norm_num at requires_0; linarith
  have hd : 0 < 1 - p := by norm_num at requires_1; linarith
  have hlog : Real.log (p / (1 - p)) ≤ epsilon := by
    simpa [native_bindings.log_odds, Vermilion.realDiv, ne_of_gt hd] using requires_2
  have hr := (Real.log_le_iff_le_exp (div_pos hp hd)).mp hlog
  simpa using (div_le_iff₀ hd).mp hr
-- vrml:end native_bindings.log_exp_bridge.ensures_0_0

-- vrml:begin native_bindings.log_exp_bridge.ensures_0_1 d28873d11b36487a
/--
Generated VC `native_bindings.log_exp_bridge.ensures_0_1`.

- Rust source: `examples/native-bindings/native_bindings.rs:11:48-11:71`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0_1`
- Statement hash: `d28873d11b36487a`
-/
def ensures_0_1_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-bindings/native_bindings.rs"
  startLine := 11
  startColumn := 48
  endLine := 11
  endColumn := 71
  assertId := "0_1"
  functionName := "native_bindings.log_exp_bridge"
  kind := "ensures"
  statementHash := "d28873d11b36487a"
}
@[vrml_obligation] theorem ensures_0_1
    (p : _root_.Real)
    (epsilon : _root_.Real)
    (requires_0 : ((5 : _root_.Real) / (10 : _root_.Real)) ≤ p)
    (requires_1 : p < ((10 : _root_.Real) / (10 : _root_.Real)))
    (requires_2 : native_bindings.log_odds p ≤ epsilon) :
    _root_.Real.exp epsilon ≥ ((10 : _root_.Real) / (10 : _root_.Real)) := by
  have h := ensures_0_0 p epsilon requires_0 requires_1 requires_2
  norm_num at requires_0 requires_1 h
  have hd : 0 < 1 - p := by linarith
  have he : 1 ≤ Real.exp epsilon := by nlinarith
  simpa only [div_self (by norm_num : (10 : Real) ≠ 0)] using he
-- vrml:end native_bindings.log_exp_bridge.ensures_0_1

end native_bindings.log_exp_bridge

