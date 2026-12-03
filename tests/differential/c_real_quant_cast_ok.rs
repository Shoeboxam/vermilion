// expect: pass
use vstd::prelude::*;
verus! {
pub open spec fn translate(x: real) -> real { x + 0.0real }
proof fn casts(i: int) {
    assert((i + 1) as real == i as real + 1.0real);
    assert(forall |x: real| #[trigger] translate(x) == x);
}
}
