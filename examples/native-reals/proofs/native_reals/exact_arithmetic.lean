import Vermilion.Obligations
import native_reals.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_reals.exact_arithmetic

-- vrml:begin native_reals.exact_arithmetic.ensures_0_0 78c4c25af3a023e8
/--
Generated VC `native_reals.exact_arithmetic.ensures_0_0`.

- Rust source: `examples/native-reals/native_reals.rs:15:9-15:37`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0_0`
- Statement hash: `78c4c25af3a023e8`
-/
def ensures_0_0_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 15
  startColumn := 9
  endLine := 15
  endColumn := 37
  assertId := "0_0"
  functionName := "native_reals.exact_arithmetic"
  kind := "ensures"
  statementHash := "78c4c25af3a023e8"
}
@[vrml_obligation] theorem ensures_0_0
    (no_param : Int) :
    (((1 : _root_.Real) / (10 : _root_.Real)) + ((2 : _root_.Real) / (10 : _root_.Real))) = ((3 : _root_.Real) / (10 : _root_.Real)) := by
  vrml [native_reals.half, native_reals.positive_part, native_reals.floor_real]
-- vrml:end native_reals.exact_arithmetic.ensures_0_0

-- vrml:begin native_reals.exact_arithmetic.ensures_0_1 2cdf102764d68e01
/--
Generated VC `native_reals.exact_arithmetic.ensures_0_1`.

- Rust source: `examples/native-reals/native_reals.rs:16:9-16:29`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0_1`
- Statement hash: `2cdf102764d68e01`
-/
def ensures_0_1_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 16
  startColumn := 9
  endLine := 16
  endColumn := 29
  assertId := "0_1"
  functionName := "native_reals.exact_arithmetic"
  kind := "ensures"
  statementHash := "2cdf102764d68e01"
}
@[vrml_obligation] theorem ensures_0_1
    (no_param : Int) :
    native_reals.half ((10 : _root_.Real) / (10 : _root_.Real)) = ((5 : _root_.Real) / (10 : _root_.Real)) := by
  norm_num [native_reals.half, Vermilion.realDiv]
-- vrml:end native_reals.exact_arithmetic.ensures_0_1

-- vrml:begin native_reals.exact_arithmetic.ensures_0_2 bd4deffffc852f3e
/--
Generated VC `native_reals.exact_arithmetic.ensures_0_2`.

- Rust source: `examples/native-reals/native_reals.rs:17:9-17:67`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0_2`
- Statement hash: `bd4deffffc852f3e`
-/
def ensures_0_2_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 17
  startColumn := 9
  endLine := 17
  endColumn := 67
  assertId := "0_2"
  functionName := "native_reals.exact_arithmetic"
  kind := "ensures"
  statementHash := "bd4deffffc852f3e"
}
@[vrml_obligation] theorem ensures_0_2
    (no_param : Int) :
    (((90071992547409931 : _root_.Real) / (10 : _root_.Real)) - ((90071992547409930 : _root_.Real) / (10 : _root_.Real))) = ((1 : _root_.Real) / (10 : _root_.Real)) := by
  vrml [native_reals.half, native_reals.positive_part, native_reals.floor_real]
-- vrml:end native_reals.exact_arithmetic.ensures_0_2

-- vrml:begin native_reals.exact_arithmetic.ensures_0_3 32a18600d07e8a0e
/--
Generated VC `native_reals.exact_arithmetic.ensures_0_3`.

- Rust source: `examples/native-reals/native_reals.rs:18:9-18:28`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0_3`
- Statement hash: `32a18600d07e8a0e`
-/
def ensures_0_3_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 18
  startColumn := 9
  endLine := 18
  endColumn := 28
  assertId := "0_3"
  functionName := "native_reals.exact_arithmetic"
  kind := "ensures"
  statementHash := "32a18600d07e8a0e"
}
@[vrml_obligation] theorem ensures_0_3
    (no_param : Int) :
    (1 / 2) = 0 := by
  vrml [native_reals.half, native_reals.positive_part, native_reals.floor_real]
-- vrml:end native_reals.exact_arithmetic.ensures_0_3

end native_reals.exact_arithmetic

