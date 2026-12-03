import Vermilion.Obligations
import native_reals.Specs

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

namespace native_reals.casts

-- vrml:begin native_reals.casts.ensures_0_0 3b55f8526e3d762a
/--
Generated VC `native_reals.casts.ensures_0_0`.

- Rust source: `examples/native-reals/native_reals.rs:31:9-31:43`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0_0`
- Statement hash: `3b55f8526e3d762a`
-/
def ensures_0_0_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 31
  startColumn := 9
  endLine := 31
  endColumn := 43
  assertId := "0_0"
  functionName := "native_reals.casts"
  kind := "ensures"
  statementHash := "3b55f8526e3d762a"
}
@[vrml_obligation] theorem ensures_0_0
    (i : Int) :
    (((i + 1) : _root_.Int) : _root_.Real) = (((i : _root_.Int) : _root_.Real) + ((10 : _root_.Real) / (10 : _root_.Real))) := by
  vrml [native_reals.half, native_reals.positive_part, native_reals.floor_real]
-- vrml:end native_reals.casts.ensures_0_0

-- vrml:begin native_reals.casts.ensures_0_1 5434f41d7e8199b9
/--
Generated VC `native_reals.casts.ensures_0_1`.

- Rust source: `examples/native-reals/native_reals.rs:32:9-32:36`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0_1`
- Statement hash: `5434f41d7e8199b9`
-/
def ensures_0_1_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 32
  startColumn := 9
  endLine := 32
  endColumn := 36
  assertId := "0_1"
  functionName := "native_reals.casts"
  kind := "ensures"
  statementHash := "5434f41d7e8199b9"
}
@[vrml_obligation] theorem ensures_0_1
    (i : Int) :
    native_reals.floor_real ((27 : _root_.Real) / (10 : _root_.Real)) = 2 := by
  exact Int.floor_eq_iff.mpr (by norm_num)
-- vrml:end native_reals.casts.ensures_0_1

-- vrml:begin native_reals.casts.ensures_0_2 946a426a0d2a66b3
/--
Generated VC `native_reals.casts.ensures_0_2`.

- Rust source: `examples/native-reals/native_reals.rs:33:9-33:38`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0_2`
- Statement hash: `946a426a0d2a66b3`
-/
def ensures_0_2_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 33
  startColumn := 9
  endLine := 33
  endColumn := 38
  assertId := "0_2"
  functionName := "native_reals.casts"
  kind := "ensures"
  statementHash := "946a426a0d2a66b3"
}
@[vrml_obligation] theorem ensures_0_2
    (i : Int) :
    native_reals.floor_real (((0 : _root_.Real) / (10 : _root_.Real)) - ((27 : _root_.Real) / (10 : _root_.Real))) = (0 - 3) := by
  exact Int.floor_eq_iff.mpr (by norm_num)
-- vrml:end native_reals.casts.ensures_0_2

-- vrml:begin native_reals.casts.ensures_0_3 5ccc86164e7ada7a
/--
Generated VC `native_reals.casts.ensures_0_3`.

- Rust source: `examples/native-reals/native_reals.rs:38:9-38:31`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0_3`
- Statement hash: `5ccc86164e7ada7a`
-/
def ensures_0_3_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 38
  startColumn := 9
  endLine := 38
  endColumn := 31
  assertId := "0_3"
  functionName := "native_reals.casts"
  kind := "ensures"
  statementHash := "5ccc86164e7ada7a"
}
@[vrml_obligation] theorem ensures_0_3
    (i : Int) :
    native_reals.floor_half i = (i / 2) := by
  vrml [native_reals.half, native_reals.positive_part, native_reals.floor_real, native_reals.floor_half, native_reals.floor_remainder]
-- vrml:end native_reals.casts.ensures_0_3

-- vrml:begin native_reals.casts.ensures_0_4 e27959fbbf74c416
/--
Generated VC `native_reals.casts.ensures_0_4`.

- Rust source: `examples/native-reals/native_reals.rs:39:9-39:36`
- Rust/SST construct: function postcondition (`ensures`)
- AssertId: `0_4`
- Statement hash: `e27959fbbf74c416`
-/
def ensures_0_4_meta : Vermilion.ObligationMeta := {
  rustFile := "examples/native-reals/native_reals.rs"
  startLine := 39
  startColumn := 9
  endLine := 39
  endColumn := 36
  assertId := "0_4"
  functionName := "native_reals.casts"
  kind := "ensures"
  statementHash := "e27959fbbf74c416"
}
@[vrml_obligation] theorem ensures_0_4
    (i : Int) :
    native_reals.floor_remainder i = (i % 2) := by
  vrml [native_reals.half, native_reals.positive_part, native_reals.floor_real, native_reals.floor_half, native_reals.floor_remainder]
-- vrml:end native_reals.casts.ensures_0_4

end native_reals.casts

