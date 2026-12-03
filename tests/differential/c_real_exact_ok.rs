// expect: pass
use vstd::prelude::*;
verus! {
proof fn exact() {
    assert(0.1real + 0.2real == 0.3real);
    assert(9007199254740993.1real - 9007199254740993.0real == 0.1real);
}
}
