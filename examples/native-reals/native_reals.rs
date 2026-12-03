use vstd::prelude::*;

verus! {

pub open spec fn half(x: real) -> real { x / 2.0 }

pub open spec fn positive_part(x: real) -> real {
    if x >= 0.0 { x } else { 0.0 }
}

pub open spec fn floor_real(x: real) -> int { x.floor() }

pub struct RealPair { pub a: real, pub b: real }

// The return type and explicit type arguments contain no `real`; the
// noncomputable comparison is reached through a monomorphic datatype field.
pub open spec fn compare_pair(r: RealPair) -> int {
    if r.a < r.b { 1int } else { 0int }
}

proof fn pair_compare(r: RealPair)
    ensures compare_pair(r) >= 0int,
{}

// Int-only signatures still need noncomputable bodies beneath literal div/mod.
pub open spec fn floor_half(i: int) -> int { (i as real).floor() / 2 }
pub open spec fn floor_remainder(i: int) -> int { (i as real).floor() % 2 }

proof fn exact_arithmetic()
    ensures
        0.1real + 0.2real == 0.3real,
        half(1.0) == 0.5real,
        9007199254740993.1real - 9007199254740993.0real == 0.1real,
        1int / 2int == 0int,
{}

proof fn nonlinear(x: real, y: real)
    ensures x * x + y * y >= 2.0real * x * y,
{}

proof fn quantified()
    ensures forall |x: real| #[trigger] positive_part(x) >= 0.0,
{}

proof fn casts(i: int)
    ensures
        (i + 1) as real == i as real + 1.0,
        floor_real(2.7real) == 2int,
        floor_real(-2.7real) == -3int,
        floor_half(i) == i / 2,
        floor_remainder(i) == i % 2,
{}

// This contract is proved in the persistent Lean twin using Mathlib's floor lemmas.
proof fn floor_enclosure(x: real)
    ensures (x.floor() as real) <= x && x < ((x.floor() + 1) as real),
{}

// Modular call: no reproduction of the handwritten Lean proof in this body.
proof fn floor_consumer(x: real)
    ensures x < ((x.floor() + 1) as real),
{
    floor_enclosure(x);
}

// The Rust type parameter must not capture the native Lean Real type name.
proof fn native_type_is_not_shadowed<Real>(x: real, marker: Real)
    ensures x + 0.0real == x,
{}

proof fn nonzero_division(x: real, y: real)
    requires y != 0.0real,
    ensures (x / y) * y == x,
{}

}
