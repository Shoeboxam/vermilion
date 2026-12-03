use vstd::prelude::*;

verus! {

proof fn false_postcondition(x: real)
    ensures x * x < 0.0,
{}

// SMT real division is unspecified at zero; Mathlib's `div_zero` must NOT apply.
proof fn zero_division_is_unknown()
    ensures 1.0real / 0.0real == 0.0real,
{}

}
