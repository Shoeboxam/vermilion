---
title: Typed native Lean specification bindings with checked CLI freshness
labels: [feature, vcgen]
state: closed
github: null
---

Implemented the initial restricted native function/type binding vertical slice
on top of native mathematical reals. Identifier-only JSON sidecars assign
current-crate bodyless spec declarations actual existing Lean definitions;
exact signatures, inhabitance and transitive axiom dependencies are checked.
Unsupported source refinements and target signatures fail closed. No arbitrary
Lean snippets, fabricated constructors or fake inhabitants are introduced.

Rust `Real.log`/`Real.exp` contracts and a user definition work end-to-end with
persistent handwritten Lean twins and Rust contract consumers. Native checking
rebuilds transitive imports and current shared Specs/Evidence, checks actual
proof types and bodies, disables stale shortcuts, and withholds editor/watch
freshness claims. This first slice is explicitly one-shot CLI-only.

Commands: `./examples/native-bindings/run.sh`,
`python3 scripts/test_native_bindings.py`,
`./scripts/test_emission_modes.sh examples/native-bindings`, and the smoke suite.
See [the guide](../../native-lean-bindings.md). General signatures, watch/editor
native dependency tracking and end-to-end OpenDP privacy are not claimed.
