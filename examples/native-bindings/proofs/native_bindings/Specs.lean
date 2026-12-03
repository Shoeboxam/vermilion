import Vermilion.Obligations
import Vermilion.Native
import Vermilion.Examples.NativeNumerics

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

vrml_native_guard_environment "native_bindings"

vrml_native_check Real.log : (_root_.Real → _root_.Real)


vrml_native_check Real.exp : (_root_.Real → _root_.Real)


vrml_native_check Vermilion.Examples.NativeNumerics.bump : (_root_.Real → _root_.Real)


-- vrml:spec native_bindings.log_odds examples/native-bindings/native_bindings.rs:6:1
noncomputable def native_bindings.log_odds (p : _root_.Real) : _root_.Real :=
  _root_.Real.log (_root_.Vermilion.realDiv p (((10 : _root_.Real) / (10 : _root_.Real)) - p))

