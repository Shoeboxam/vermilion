# Randomized response: native bindings and integration checkpoint

**Status: not end-to-end verified.** No production privacy theorem or new
certification marker is claimed. No implementation obligation is discharged
by a new axiom, `sorry`, or `admit`.

## Source identities and baseline

- Vermilion real-number foundation: commit `25a6395` on `lean-spec-bindings`.
- OpenDP RR source: `origin/verified-randomized-response-alerus`,
  `0556ab78136222192b985de96c08c5f02fe404ef`.
- Separate integration branch `verification/rr-interval-lean` in
  `../../opendp-rr-interval` relative to Vermilion. Original RR and PR-stack
  branches remain intact.
- Existing directed implementation copied unchanged from PR-stack head
  `145384919eb75c2badc4d8b434cb90d9ed898851`, under
  `rust/src/traits/directed/`; no parallel interval implementation.
- The unmodified RR harness passes its pinned Verus
  `0.2026.11.02.8bf68ee` / Rust `1.99.1`: **37 verified, 0 errors**, plus
  vstd **2159 verified, 0 errors**. Native baseline: **13 RR tests pass**.
  Its Verus baseline must not be confused with a Vermilion verdict.

Reproduction in the OpenDP integration worktree:

```sh
cd rust/opendp_verus
cargo +1.99.1 verus verify  # use that project's pinned Verus release
cd ..
cargo +1.99.1 test --no-default-features --features contrib measurements::randomized_response --lib
cargo +1.99.1 test --no-default-features --features contrib traits::directed --lib
```

## Checked native-binding vertical slice

The [registration guide](../native-lean-bindings.md) documents the new typed,
identifier-only `--bindings` workflow. Native targets are actual imported Lean
constants, not uninterpreted replacement symbols. Current restrictions fail
closed on unsupported signatures, erased source refinements, structurally
observable opaque native types, implicit/dependent/universe-polymorphic targets,
unknown/conflicting IDs and mapping source functions with bodies.

The example `examples/native-bindings` has **8 successful obligations** in
four unit twins, including a handwritten Mathlib proof of the translated Rust
postcondition:

```
1/2 ≤ p < 1  ∧  log(p/(1-p)) ≤ epsilon
  ⇒ p ≤ exp(epsilon)*(1-p) ∧ 1 ≤ exp(epsilon).
```

A second Rust proof calls this function and consumes the checked contract.
Other tests cover quantified logarithms and a user-defined native function.
A false `x > 1 ⇒ log x < 0` postcondition is independently rejected.
This is a conditional numerical bridge: no proof yet supplies its epsilon
premise from the production numerical computation.

Native signatures are checked against the constant's actual full type with
`Meta.isDefEq`. Opaque type aliases require actual `Inhabited` synthesis.
Targets, inhabitance, accepted logical proofs and typeclass evidence are
audited with `Lean.collectAxioms`, allowing only standard propext/choice/quotient
axioms. Imported `sorryAx` and custom axiom dependencies are rejected. Canonical
expected theorem types are elaborated before user proof text; current theorem
types must agree, and proof blocks cannot escape to top-level commands.

Native checks rebuild imports transitively with Lake, force current shared
Specs/Evidence recompilation, and actually elaborate current manual proofs.
Config changes require regeneration; source-only imported dependency edits
invalidate previous success even if Rust/proposition hashes are unchanged.
Native checks disable verdict caches and identical-twin skips. Watch refuses
native manifests, and the editor withholds stored native green checkmarks:
this first slice supports one-shot CLI checks only.

Validation performed:

- `./scripts/build.sh` and `./scripts/run_suite.sh --smoke` pass; the suite
  includes the new example and native-binding failure/freshness matrix.
- `python3 scripts/test_native_bindings.py` passes: exact function bindings,
  actual manual checking via the direct checker, wrong arity/result,
  implicit/dependent/refined/bodied targets (including alias-hidden implicit
  binders), missing/unknown/conflicting IDs, imported holes/custom axioms,
  proof axiom dependencies, imported notation/macro/instance/namespace
  pollution, proof-term boundary escapes, opaque EReal types, missing
  inhabitance, interactive evidence in both layouts and mandatory `--only`
  Evidence validation, changed config and transitive dependency-only freshness.
- `./scripts/test_emission_modes.sh examples/native-bindings` passes:
  both layouts exit 0 with identical obligation hashes and diagnostics.
- A fresh read-only independent reviewer identified imported-notation semantic
  pollution, evidence identity/`--only` validation and alias-hidden implicit
  binder issues. Parent fixes and executable regressions now cover each;
  a follow-up read-only review is in progress. The reviewer had no shell and
  did not run tests. Earlier implementation delegation exhausted quota.

## Production numerical refactor (tests, not a proof)

The integration constructor now obtains odds parts from the existing checked
`dyadic53::odds_parts`, constructs numerator and complement with the shared
`SInterval::from_rational`, divides, computes interval `ln`, and extracts
`upper_f64`. There is no intermediate binary64 integer conversion.
`p = 1` still explicitly returns infinity; zero distance still returns zero;
invalid probabilities and numeric errors remain explicit.

**14 RR tests and 36 directed-library tests pass.** The RR tests now also reject
all tested invalid finite/infinite/NaN probabilities and compare the returned
finite cost with a separately directed 512-bit MPFR upper log-odds bound,
without a relative-error allowance, including 132 boundary/deterministically
sampled numerator cases and detection of a chosen one-ULP downward-cost mutation.
This is numerical regression evidence,
not verification of Dashu/OpenDP correspondence or interval enclosure.
The PR library's test dependency `rug` required an explicit `f64` generic
argument in an unrelated sampler test (overloaded comparison inference only).
No certified transcendental guarantee is granted to `N64<Approximate>`.

## Remaining OpenDP-owned obligations

1. **Source migration:** the current Vermilion-pinned frontend does not accept
   the RR branch's newer `verus_verify(dual_spec, open)` annotation syntax.
   An exploratory compatibility copy (not committed production code) removing
   `open` and naming a wildcard lambda lowered 12 functions, but refused Boolean
   XOR and SST resolution markers. Its older-Verus proof run was 32/5 rather
   than the pinned baseline's 37/0 (closed dual-spec visibility differs).
   This is not a verified migration and must not be substituted as the source
   of a production theorem.
2. **Scalar adapters:** prove OpenDP `SoftFloat` finite construction, directed
   division/logarithm and upper conversion from accurate external Dashu and
   binary64 primitive contracts. `SoftFloat` itself is OpenDP-owned, not trusted.
3. **Intervals:** prove the existing `SInterval` finite/positive invariants,
   construction, comparisons, division, logarithm and upper extraction. Keep
   infinity, zero denominator, log domain and error branches explicit.
4. **Actual epsilon:** derive `log(p/(1-p)) ≤ epsilon_returned` from that exact
   executable computation, then consume the checked native numerical bridge
   and instantiate the existing privacy proof with `factor = exp(epsilon)`.
5. **Entropy and output law:** connect successful uniform bytes/word mass and
   input-independent *full error-payload distribution* to actual fallible
   entropy calls and postprocessing. Existing prefix-count and deterministic
   error lemmas are reused; an independently assumed Bernoulli model is not
   a production correspondence proof.
6. **Returned Measurement:** mechanically connect actual `Function` and
   `PrivacyMap` closure erasure/construction to the same `BoolRR` state.
   Capturing a copied state in native source is not itself a checked theorem.
   The `constant_time=true` fallback is outside the current baseline scope.
7. Add the remaining requested privacy-cost, threshold, complement,
   postprocessor, operator-state and bad-enclosure negative mutations against
   the mechanically connected production chain. Do not present isolated
   mutation/model tests as a substitute for the missing bridge.

The final event inequality over the actual returned `Measurement`, with its
actual returned privacy-map epsilon, is **still unproved**.

Temporary local logs (not durable deliverables):
`/tmp/opendp-rr-verus-baseline.log`, `/tmp/opendp-rr-native-baseline.log`,
`/tmp/opendp-rr-interval-native.log`, `/tmp/opendp-rr-directed-native.log`,
`/tmp/vermilion-native-final-build.log`, `/tmp/vermilion-native-final-smoke.log`,
`/tmp/vermilion-native-bindings-tests-final.log`,
`/tmp/vermilion-native-binding-modes-final.log`.
