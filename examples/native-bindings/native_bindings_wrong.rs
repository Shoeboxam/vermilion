use vstd::prelude::*;
verus! {
uninterp spec fn ln(x: real) -> real;
proof fn false_logarithmic_inequality(x: real)
    requires x > 1.0real,
    ensures ln(x) < 0.0real,
{}
}
