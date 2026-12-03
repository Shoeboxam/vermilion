// expect: fail @ 5
use vstd::prelude::*;
verus! {
proof fn wrong() {
    assert(0.1real + 0.2real == 0.4real);
}
}
