import Vermilion.Obligations

set_option linter.unusedVariables false
set_option linter.style.nameCheck false
set_option linter.dupNamespace false

inductive native_reals.RealPair where
  | RealPair (a : _root_.Real) (b : _root_.Real)
deriving Inhabited

@[simp, grind] def native_reals.RealPair.is_RealPair : native_reals.RealPair → Prop
  | .RealPair _ _ => True
instance (x : native_reals.RealPair) : Decidable (native_reals.RealPair.is_RealPair x) := by
  cases x
  exact isTrue trivial

@[simp, grind] def native_reals.RealPair.get_RealPair_a : native_reals.RealPair → _root_.Real
  | .RealPair a _ => a

@[simp, grind] def native_reals.RealPair.get_RealPair_b : native_reals.RealPair → _root_.Real
  | .RealPair _ b => b

-- vrml:spec native_reals.compare_pair examples/native-reals/native_reals.rs:17:1
noncomputable def native_reals.compare_pair (r : native_reals.RealPair) : Int :=
  (Vermilion.iteP (native_reals.RealPair.get_RealPair_a r < native_reals.RealPair.get_RealPair_b r) 1 0)

-- vrml:spec native_reals.half examples/native-reals/native_reals.rs:5:1
noncomputable def native_reals.half (x : _root_.Real) : _root_.Real :=
  (_root_.Vermilion.realDiv x ((20 : _root_.Real) / (10 : _root_.Real)))

-- vrml:spec native_reals.positive_part examples/native-reals/native_reals.rs:7:1
noncomputable def native_reals.positive_part (x : _root_.Real) : _root_.Real :=
  (Vermilion.iteP (x ≥ ((0 : _root_.Real) / (10 : _root_.Real))) x ((0 : _root_.Real) / (10 : _root_.Real)))

-- vrml:spec native_reals.floor_real examples/native-reals/native_reals.rs:11:1
noncomputable def native_reals.floor_real (x : _root_.Real) : Int :=
  _root_.Int.floor x

-- vrml:spec native_reals.floor_half examples/native-reals/native_reals.rs:26:1
noncomputable def native_reals.floor_half (i : Int) : Int :=
  ((_root_.Int.floor ((i : _root_.Int) : _root_.Real)) / 2)

-- vrml:spec native_reals.floor_remainder examples/native-reals/native_reals.rs:27:1
noncomputable def native_reals.floor_remainder (i : Int) : Int :=
  ((_root_.Int.floor ((i : _root_.Int) : _root_.Real)) % 2)

