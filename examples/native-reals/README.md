# Native mathematical real numbers

From the repository root:

```sh
./scripts/build.sh
./examples/native-reals/run.sh
./scripts/test_native_reals.sh
```

Verus is the frontend only (`--no-verify`); Lean judges every obligation.
Raw Verus `real` reaches Mathlib `Real`, with exact rational literals:
`0.1 + 0.2 = 0.3` is exact, including the example beyond `2^53`. Integers
remain Lean `Int`; real division is never Euclidean integer division.
Integer-to-real casts are exact and `floor()` rounds down, not toward zero.
Integer-only spec signatures with floor nested under integer division or
remainder also retain their required noncomputable marker.
The example also exercises nonlinear inequalities, quantification, a
real-valued spec conditional, and division under a nonzero hypothesis.

## Interactive proofs and modular use

`generated/` holds disposable machine proof attempts. `proofs/native_reals/`
is the tracked, user-editable twin. The runner reconciles it and kernel-checks
it as the arbiter; no unresolved proof holes count as success.

The handwritten floor enclosure uses actual Mathlib theorems
`Int.floor_le` and `Int.lt_floor_add_one`. The separate Rust `floor_consumer`
calls `floor_enclosure` and consumes that guarantee through the translated
callee contract, rather than repeating the Lean proof. The other manual
blocks demonstrate `norm_num`, `Int.floor_eq_iff`, and `sq_nonneg`/`nlinarith`.
Proof bodies survive regeneration while statement hashes match.

```sh
./examples/native-reals/run.sh --per-file
./examples/native-reals/run.sh --per-function
```

`scripts/test_native_reals.sh` checks identical obligations, statement hashes,
and diagnostics in both layouts, malformed rational rejection and traversal
hygiene, and that **both** negative postconditions are rejected independently.
The negative file deliberately fails at Lean, not at the frontend.

## Semantics and trust

There are no trusted external contracts in this example. All sixteen positive
obligations are kernel-checked; five use handwritten Lean proofs, the rest
use the default ladder. `realDiv` uses Mathlib field division only for a
nonzero divisor. At zero it returns an opaque function of the numerator,
matching Verus/SMT underspecification; Mathlib's totalized `x / 0 = 0` cannot
prove the negative example. The opaque zero-value primitive is an embedding
convention like the existing integer `divZero`, not an assumed proof fact.
The lowering, syntactic VC generator, and ordinary checking/reporting path
remain in the [translation trust boundary](../../docs/trust.md).

This example does **not** implement IEEE 754, directed rounding, extended-real
partial arithmetic, Dashu, native type/function bindings, or OpenDP numerical
certification. Those require the next native-binding/abstract-scalar slice.
