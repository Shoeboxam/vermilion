use vstd::prelude::*;
verus! {
pub uninterp spec fn ln(x: real) -> real;
pub uninterp spec fn exp(x: real) -> real;
pub uninterp spec fn bump(x: real) -> real;
pub open spec fn log_odds(p: real) -> real { ln(p / (1.0real - p)) }

// This is an implementation obligation, not an assumed logarithm axiom.
pub proof fn log_exp_bridge(p: real, epsilon: real)
    requires 0.5real <= p, p < 1.0real, log_odds(p) <= epsilon,
    ensures p <= exp(epsilon) * (1.0real - p), exp(epsilon) >= 1.0real,
{}

pub proof fn consume_bridge(p: real, epsilon: real)
    requires 0.5real <= p, p < 1.0real, log_odds(p) <= epsilon,
    ensures p <= exp(epsilon) * (1.0real - p),
{ log_exp_bridge(p, epsilon); }

proof fn native_user_definition(x: real)
    ensures bump(x) > x,
{}

proof fn quantified_log()
    ensures forall|x: real| x > 1.0real ==> #[trigger] ln(x) > 0.0real,
{}
}
