// expect: fail @ 5
use vstd::prelude::*;
verus! {
proof fn unknown() {
    assert(1.0real / 0.0real == 0.0real);
}
}
