# Native Lean specification bindings

## Scope and validation contract

Implement a small complete Rust → SST → structured IR → Lean → persistent
proof-twin slice before growing toward OpenDP. Lean alone judges obligations.
No IEEE arithmetic implementation and no changes under `case-studies/aeneas/`.

1. Investigate the existing registry, generic trait dictionaries, proof
   synchronization/checking, pinned Verus `real`, and current OpenDP sources.
   Establish `scripts/build.sh` and `scripts/run_suite.sh --smoke` baseline
   before verifier modifications. `.Codex/memory` referenced by AGENTS is absent;
   the corresponding binding directives exist under `.claude/memory`.
2. Add native mathematical `real`: exact constants, arithmetic, comparisons,
   quantifiers, integer casts and floor; keep division at zero underspecified
   as in Verus, not Mathlib's totalized zero. Structured IR throughout.
   Validate positive/negative end-to-end examples and both emission layouts.
3. Add explicit user type/function mappings using a structured sidecar rather
   than a new Rust dialect. Reuse existing spec-function/datatype registration
   and the Lean registry boundary. Restrict initial mappings to monomorphic,
   opaque declarations; reject constructors/fields and incompatible signatures.
   Lean checks target signatures and actual class evidence; no invented default
   values for mapped types. User modules are ordinary Lake modules/imports.
4. Make dependencies fresh before checking, including the experimental cache
   and the shared Specs olean. Preserve manual proofs but always re-elaborate
   them against current mappings/imports. Surface trusted external contracts
   and native semantic mappings separately from verified implementations.
5. Verify generic directed interval addition with quantified enclosure, a
   handwritten Mathlib proof, and another Rust caller consuming its contract.
   Demonstrate a mapped EReal type and actual Real.log with explicit positive
   domain. Include deliberately false variants and mapping/refusal tests.
6. Spike OpenDP using pinned latest PR #2851 sources, documenting finite versus
   partial extended-real semantics. Extend to multiplication/log/kernel only
   where a faithful, tested slice is feasible; never label the original
   OpenDP implementations verified unless they actually pass the pipeline.
7. Update IR/trust/support/tutorial and normative VC policy; report commands,
   exact checked/trusted scope, regressions, and residual blockers. Independent
   soundness review precedes final commits. Coherent local commits; no push.

## Updated handoff: randomized response first

The user superseded the RDP kernel target after the real-number slice:
reuse `verified-randomized-response-alerus`, integrate the existing directed
interval implementation on a separate branch, and mechanically connect entropy,
actual numerical cost and returned Measurement. Priority is typed native functions
→ certified scalar contracts → required interval operations → numerical factor
bridge → entropy/constructor correspondence. Do not trust any OpenDP-owned
wrapper or assert a privacy axiom. General EReal, all interval operations and
MultiDP are deferred. A component theorem is not end-to-end success.

- Real slice committed `25a6395`; 16 positive obligations and two false-real
  negatives; independent review defects fixed (nested real computations and
  real-containing records).
- OpenDP integration worktree: `../opendp-rr-interval` relative to the OpenDP
  root, branch `verification/rr-interval-lean`, based on RR head
  `0556ab78136222192b985de96c08c5f02fe404ef`. Both original branches preserved.
- RR baseline: pinned Verus release `0.2026.11.02.8bf68ee` / Rust `1.99.1`,
  `cargo verus verify`: 37/0 (plus vstd 2159/0). Native RR suite: 13/0.
- The current Vermilion frontend does not parse newer `dual_spec, open`
  annotations. Do not hide this migration blocker with independently specified
  Lean/Rust models. Current production migration is not verified.

## Source identity

Vermilion starts at `7c83bbca96940538eb282a67ca923893e5aa0e06`, also origin HEAD
at investigation time. The parent OpenDP checkout was on
`pca-eigenbasis-sampler`, with no tracked changes. User authorized switching
and pulling the RDP branch. Its remote was force-updated; fast-forward failed,
so the existing local branch was preserved and the latest remote head checked
out detached: `145384919eb75c2badc4d8b434cb90d9ed898851`.

## Ownership

One active source writer at a time. Read-only scouts/reviewers may run in
parallel. Baseline/test runners may generate their normal build artifacts;
no source mutation is authorized for them. The parent owns design decisions,
review synthesis, integration, and commits.
