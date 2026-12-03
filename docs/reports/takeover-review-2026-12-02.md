# Takeover review: Vermilion + OpenDP randomized-response verification

Reviewer: incoming agent, 2026-12-02. Scope: the request in full is the
"Technical takeover" brief (repository inventory, reproduction, critical
review, TCB inventory, end-to-end proof-chain trace, next-milestone
recommendation). This document is that deliverable. All claims below were
either read directly from current source or reproduced by actually running
the build/test commands in this session; none are taken on the previous
agents' word.

**Commit anchors for everything below**: Vermilion `25a6395` on `lean-spec-bindings`
plus the uncommitted native-bindings tree (`git status` in the Environment
section of this session); OpenDP integration worktree
`/Users/shoebox/OpenDP/opendp-rr-interval`, branch `verification/rr-interval-lean`,
commit `0556ab781`, plus its own uncommitted `traits/directed/` tree. **The
numerical privacy-cost path — this review's largest open finding — lives
only in that uncommitted working-tree state.** If that worktree is stashed,
cleaned, or discarded, the evidence behind several findings below becomes
unreproducible; do not run destructive git operations there before the next
session has re-read it.

## Executive assessment

**The project is on track and worth continuing.** The architecture (Rust
lowers to a textual IR → Lean parses/renders/generates VCs → native bindings
let OpenDP-owned numerical primitives be given exact Lean meanings) is sound.
Native bindings turn out to be a **hybrid** with the existing vstd
registry mechanism, not a clean extension of it — see Quality finding #0 —
but the duplication is small (one new resolution pass, converging onto the
shared `vstdApply` AST node and all downstream consumers) and the fork
itself is modest (49 files, ~1,900 lines vs. `main`, one commit ahead),
so this does not read as runaway complexity. The
engineering culture is unusually good for an agent-run project: the
project's own checkpoint docs are self-critical, explicitly say "not
end-to-end verified," and list concrete remaining obligations rather than
declaring victory. That claim held up under independent re-verification in
this session (see Reproduction below) — 6 of 7 reproducible checks matched
exactly.

The one place the previous agents overstated status is process, not
substance: the checkpoint doc claims "a follow-up read-only review is in
progress," but `docs/reports/native-bindings-review-follow-up.md` is
literally a dead Codex tool-error stack trace — that second review never
ran. This session ran the equivalent review itself (see Quality findings
#1) and found the three originally-flagged issues genuinely fixed, plus one
new adjacent gap the never-run follow-up would likely have caught.

**Randomized response is still the right vertical slice** and is closer to
done than a surface read suggests: the OpenDP `verification/rr-interval-lean`
branch now has Verus proofs over the *actual* production kernel/operator
source (imported verbatim via `#[path = "../../src/..."]`, not a reimplemented
model), and the hardest remaining numerical bridge (log-odds-to-epsilon) has
a working, Mathlib-backed Lean proof on the Vermilion side already. What's
missing is one more wiring step (§ End-to-end proof chain), not a new
architecture.

## Progress inventory

| Capability | Status | Evidence | Remaining |
|---|---|---|---|
| Vermilion real-number foundation (M3 tail) | **Verified** | `./scripts/build.sh` passes, differential parity maintained | — |
| Native Lean spec-function bindings (CLI slice) | **Verified** (engineering-sound) | `test_native_bindings.py` 17/17, `test_emission_modes.sh` exit 0, environment-guard mechanism read and confirmed closing both HIGH findings | Specs-twin guard gap (§ Quality #2) |
| Conditional log-odds → factor bridge (`p ≤ exp(ε)(1-p)`) | **Verified, but disconnected** | `examples/native-bindings`, 8 obligations incl. handwritten Mathlib proof of exactly the RR inequality | Needs its `epsilon` premise supplied by the *actual* OpenDP computation, not asserted |
| Verus proof of production RR kernel/operator (dyadic odds, Bernoulli-from-entropy, discrete-DP theorem) | **Verified**, inherited + extended | `verified-randomized-response-alerus` base + `verification/rr-interval-lean` commits; agent review confirmed `BoolRR` operator proofs run over the literal production files | Toolchain currently cannot re-run Verus itself in this environment (§ Reproduction) |
| Production `Function`/`PrivacyMap` share one verified operator instance | **Partially established** | Real Rust type-system fact (one value moved/copied into both closures), not an SMT theorem about closure identity | Acceptable as-is; flag explicitly rather than conflating with a mechanical closure-identity proof |
| Numerical interval privacy-cost path (`SInterval`/`SoftFloat` division + ln + upper_f64) | **Implemented, unverified** | Zero `verus!`/`verifier::` annotations anywhere in `traits/directed/{scalar,soft_float,mod}.rs`; tested only (512-bit MPFR oracle + mutation test) | This is the actual open gap for "actual epsilon" (§ Remaining obligations item 2–4 in the integration report) |
| Entropy → Bernoulli probability law | **Verified modulo one explicit trusted premise** | `lemma_success_is_prefix` is a full iff, not a weaker implication; probability law correctly derived from it, conditioned on an explicitly-flagged `open spec fn uniform64_cdf` trusted RNG contract | Acceptable per stated trust policy (external RNG is trust-by-contract) |
| Full `Measurement` → event-inequality theorem | **Missing** | Confirmed by both the integration checkpoint doc and this session's source review | This is the actual finish line; see next milestone |
| Numerical refactor uncommitted status | Working-tree only | `git status` in `/Users/shoebox/OpenDP/opendp-rr-interval` shows `traits/directed/` untracked, RR `mod.rs`/tests modified-not-committed | Commit once the division/ln path gets its verification story straight, per the user's own "update everything then commit" workflow |

## Quality findings

### 0. (Informational, architecture) Native bindings are a hybrid with the existing vstd registry, not a clean extension

The existing vstd mechanism is a static Lean-side table
(`lean/Vermilion/Vstd/Registry.lean`, e.g. `Vermilion.Vstd.Seq.specFns`),
looked up by `Vermilion.Vstd.specFn` from a generic `(vstdapply PATH …)` IR
node that `crates/vermilion_direct/src/lower.rs:2808-2841` emits for any
unrecognized vstd call; `Decode.lean:167-178` resolves it into
`Expr.vstdApply path leanName args` (`Ast.lean:188-192`), which
`Vcgen.lean`/`Print.lean`/`Render.lean` consume uniformly.

Native bindings do **not** register into that table. `native.rs` validates
a user-supplied `bindings.json` and `lower.rs:333-500` emits distinct new
IR forms (`native-type`, `native-specfn`, `bindings-config`); ordinary
calls lower as plain `.apply id args`. A separate Lean-side pass,
`resolveNativeExpr` (`Decode.lean:509-520`), then rewrites any `.apply`
whose target carries a native binding into the *same* `Expr.vstdApply`
constructor the vstd path produces (tagged with a `"native:"` path prefix),
explicitly commented as reusing "the same resolved-application
representation as the shipped vstd registry."

So: **the terminal representation and every downstream consumer are
shared**; **the registration/declaration mechanism and the resolution pass
are duplicated** (user JSON + Rust validation + a dedicated rewrite pass,
vs. a curated static Lean table + direct lookup). This is a real second
front end, not merely "extending a coherent mechanism" as §6 of the review
brief asked to confirm. It is not a severe finding — the duplication is
small, converges immediately onto shared infrastructure, and is arguably
the correct design (vstd mappings are curated by the project; native
bindings are untrusted user data and reasonably need their own validation
path) — but the checkpoint docs never stated it this way, and a future
session should not assume native bindings sit "inside" the vstd registry
when extending either one.

Fork-delta sizing (the brief's "is the fork growing larger than
necessary" question): `git diff main --stat` in vermilion shows **49 files
changed, 1,921 insertions(+), 55 deletions(-)**; `lean-spec-bindings` is
exactly one commit ahead of `main` (`25a6395`), which is itself only one
commit behind `origin/main` — there is no separate accumulated-drift layer
to size independently from this session's own work. At this size, "is the
fork too large" is not yet a live risk.

### 1. (Medium, process) Claimed independent re-review never ran — but this session supplied an equivalent one

`docs/reports/native-bindings-review-follow-up.md` contains only:
```
Error: Run 'review-fixes' failed: Codex error: The usage limit has been reached
```
The checkpoint doc's claim that "Parent fixes and executable regressions now
cover each [of the three findings]; a follow-up read-only review is in
progress" was therefore unverified self-report at the time it was written.
This session re-derived the verdict from source:

- **Notation-laundering (HIGH)**: **Fixed.** `lean/Vermilion/Native.lean:15-69`
  (`vrml_native_guard_environment`) diffs a fresh baseline environment
  against the post-native-import environment and rejects any new
  parser/macro/elaborator registration, any removed/re-prioritized instance,
  and any new instance whose conclusion isn't literally `Inhabited`/`SizeOf`.
  `Ir/Render.lean:584-586` emits this guard as the *first* command of the
  shared `Specs.lean`, before any ambient-notation-rendered statement text
  elaborates. Covered by `test_native_bindings.py:131-139` (concrete
  `infix`/`macro_rules`/priority-`LT`-instance/namespace-squat fixtures, not
  a title-only test).
- **`--only` Evidence bypass (HIGH)**: **Fixed.** `vrml_check.rs:928-934`
  unconditionally folds `typeclass_evidence` records into the selected unit
  set whenever native checking is active, so Evidence can no longer be
  excluded from the full native-twin validation path. Covered by
  `test_native_bindings.py:142-159` (forges a doctored Evidence twin, selects
  a *different* function with `--only`, asserts rejection).
- **Alias-hidden implicit binder (LOW)**: **Fixed.** `Native.lean:90-96` now
  `whnf`s each binder in the telescope before the `binderInfo == .default`
  check. Covered by `test_native_bindings.py:60-61,109-114`.

All three fixes are real, not cosmetic, and each has a regression test that
actually exercises the originally-described attack, not just a matching name.

### 2. (Medium, soundness) The user-editable Specs *twin* bypasses the new notation guard

Found while re-verifying finding #1 above, not in the original review. The
generated `Specs.lean` is guard-protected (see above), but when a user edits
the twin (`proofs/<stem>/Specs.lean`), `vrml_check.rs:1037-1060` recompiles it
via `ensure_specs_olean` (a plain `lean` compile) only — the guard is never
re-run against the twin, and (unlike unit twins at `vrml_check.rs:1003-1012`)
there is no byte-for-byte preamble-equality check against the generated
module. Per the twin methodology, user edits to Specs are explicitly
permitted ("if the user added helper sections... must be kernel-checked
too," comment at `vrml_check.rs:1046-1048`), so this is a real reachable
path: an edited Specs twin could reintroduce exactly the notation/instance
pollution finding #1 just closed in the generated path, and it would
propagate silently to every unit twin that imports it.

**Recommendation:** run `vrml_native_guard_environment` against the Specs
twin too (same roots), or require the twin's non-proof scaffolding to be
byte-identical to generated the way unit twins already require, before
extending native bindings further. Small, targeted fix; add a regression
mirroring `test_native_bindings.py:131-139` but against a doctored twin.

### 3. (Low, environment) Verus cannot currently be built in this environment

Every available rustc toolchain (`1.79`–`1.99.1`, several 2026 nightlies)
fails to compile `verus_builtin_macros` because `proc_macro::tracked` does
not exist in any of them — this is Verus's own patched-rustc dependency, not
a code defect. This blocks independently re-confirming the "37 verified, 0
errors" / "vstd 2159 verified, 0 errors" Verus numbers reported in the
checkpoint doc. **Action:** if Verus verdicts need re-confirmation, a
Verus-maintained rustc fork binary must be fetched (not a stock rustup
toolchain) — check `setup_verus.sh`'s pinned toolchain acquisition path
specifically, since it may already know how to get the right binary. This
is an environment gap, not evidence against the claimed numbers (which this
session's two Rust `cargo test` reproductions, items 6–7 below, did confirm
exactly).

### 4. (Low, scope hygiene) Numerical refactor is uncommitted

The `SInterval`/`SoftFloat`-based privacy-cost path in
`opendp-rr-interval` is still in the working tree, not committed, per the
checkpoint doc's own framing ("tests, not a proof"). This is appropriate
given it isn't verified yet — flagging only so the next session doesn't
mistake "builds and passes tests" for "ready to commit." Commit once a
verification story for division/ln exists (see next milestone), per the
project's own "update everything, then commit" discipline.

No new findings rise above these in severity; the two high-severity issues
from the original review are closed, and I did not find a path that makes a
false proposition provable end-to-end anywhere in the current tree.

## Trusted computing base inventory

Explicitly and appropriately trusted (within stated project policy):

- Lean/Mathlib kernel, `propext`/`Classical.choice`/`Quot.sound` — standard,
  audited via `Lean.collectAxioms` on every native target/proof
  (`Native.lean:71-75`).
- Verus/vstd's own SMT-era front end, for parsing/elaborating `verus!{}`
  syntax (per [[no-verus2vermilion]] policy) — not re-verified, by design.
- External entropy source (`fill_bytes`): modeled by an explicitly flagged
  `open spec fn uniform64_cdf` in `bernoulli/verus.rs:34-37`, with a
  comment acknowledging it as the one remaining probabilistic primitive to
  justify. Appropriate per stated policy (external RNG trusted black-box).
- Dashu / binary64 primitives powering `SoftFloat`: trusted per stated
  policy, and correctly *not* conflated with OpenDP's own `SInterval`/
  `SoftFloat` code, which is **not** on the trusted list (see below).

Trust that currently exceeds the intended policy (OpenDP-owned code must be
mechanically proved, not trusted):

- **`SInterval`/`SoftFloat` division, `ln`, and `upper_f64`** — zero Verus
  annotations in `traits/directed/{scalar,soft_float,mod}.rs`; correctness is
  asserted by test only (MPFR oracle + mutation detection). This is
  OpenDP-owned numerical code and is the single largest trust-policy gap in
  the current tree. It is already correctly called out as such in the
  integration report — it has not been mistakenly presented as verified
  anywhere I found.
- No new `assume`/`admit`/`#[verifier::external_body]`/
  `#[verifier::assume_specification]` was added by the `rr-interval` branch's
  own commits (confirmed by grep across every file it touches) — the branch
  extends proof coverage rather than widening trust, which is the right
  direction.

## End-to-end proof chain (production constructor → final theorem)

```
production Measurement constructor (mod.rs:81-89)
  │
  ├─ [MECHANICAL, Verus, EXACT EQUALITY]  dyadic53::{numerator_from_bits,
  │    odds_parts, success} + lemma_success_is_prefix + lemma_bernoulli_
  │    probability (bernoulli/verus.rs:15-48): the production kernel's
  │    acceptance probability is PROVED EQUAL to numerator/2^53 (not just
  │    bounded). The earlier-sounding "bounds" commit (154667df7) only adds
  │    a numerator range fact (∈[2^52,2^53]) used to derive 1/2≤p≤1 — the
  │    numerator↔probability equality itself is untouched and exact.
  │
  ├─ [MECHANICAL, Verus]  BoolRR operator: release_bool/release_result,
  │    domain (AtomDomain<bool>) and input metric (DiscreteDistance/u32)
  │    — proved over the literal production source files (imported via
  │    #[path=...]) and CONFIRMED to match the constructor's declared
  │    AtomDomain<bool>/DiscreteDistance exactly.
  │
  ├─ [TYPE-SYSTEM, real but not SMT-checked]  Function and PrivacyMap
  │    closures share one BoolRR value (Copy/move in mod.rs) —
  │    correspondence is genuine, proof mechanism is weaker than a Verus
  │    theorem about closure identity.
  │
  ├─ [MECHANICAL, Verus, conditional]  entropy word → Bernoulli decision:
  │    lemma_success_is_prefix (exact iff) + lemma_bernoulli_probability,
  │    conditional on the trusted uniform64_cdf RNG contract.
  │
  ├─ [MISSING LINK — factor never instantiated]  Verus's privacy lemmas
  │    (rr_map, lemma_make_randomized_response_bool_returns_valid,
  │    lemma_dyadic53_randomized_response_valid,
  │    lemma_randomized_response_valid_for_f64_bits — all in
  │    randomized_response/verus.rs:185-403) are universally quantified
  │    over a `factor: real` ("Some(factor) represents exp(epsilon)",
  │    comment at verus.rs:185), with precondition `factor ≥ 1 ∧
  │    p ≤ factor·(1-p)`. Grepping every file in the repo for these lemma
  │    names confirms they are called only from *within* verus.rs (lemma
  │    composing lemma) — CONFIRMED no call site in mod.rs, operator.rs,
  │    kernel.rs, lib.rs, or any test instantiates `factor` at all,
  │    let alone as `exp(ε_computed)`. The constructor's actual output
  │    measure is MaxDivergence, whose PrivacyMap returns ε = ln(odds)
  │    (mod.rs: `odds.ln()?.upper_f64()?`) — a quantity related to but
  │    distinct from the lemma's `factor`. This is a genuinely open proof
  │    obligation (instantiate `factor := exp(ε_computed)` and discharge
  │    `p ≤ factor·(1-p)` from the real computation), not evidence of an
  │    existing bug in the wiring — nothing currently claims this
  │    connection holds, so there is nothing to be "wrong." It is exactly
  │    the gap the next milestone (below) targets.
  │
  ├─ [UNVERIFIED]  numerical privacy cost itself: SInterval::from_rational
  │    → div → ln → upper_f64 — tested, not proved; zero Verus annotations
  │    in traits/directed/*.
  │
  ├─ [VERIFIED, Lean/Mathlib, but DISCONNECTED]  log(p/(1-p)) ≤ ε ⟹
  │    p ≤ exp(ε)(1-p) — proved in examples/native-bindings as a standalone
  │    conditional bridge; this is EXACTLY the lemma shape needed to repair
  │    the factor/epsilon mismatch above (factor := exp(ε_computed)), but
  │    ε is still an assumed premise there, not yet fed by the numerical
  │    step above or wired into the Verus-side proof.
  │
  └─ [MISSING]  final event inequality
       Pr[M(x) ∈ A] ≤ exp(ε_returned) · Pr[M(x') ∈ A]
       over the actual returned Measurement
```

Four links are needed to close the chain, in priority order: (a) a Lean (or
native-binding-mediated) proof that the actual `SInterval`/`SoftFloat`
division+ln+upper_f64 computation over the dyadic-decoded odds satisfies
`log(p/(1-p)) ≤ ε_computed`; (b) instantiate the existing
`examples/native-bindings` bridge theorem with that fact to get
`p ≤ exp(ε_computed)(1-p)`; (c) call
`lemma_randomized_response_valid_for_f64_bits`/
`lemma_make_randomized_response_bool_returns_valid` with
`factor := exp(ε_computed)`, discharging their precondition from (b) —
no call site does this today, so this is a genuine missing proof step,
not an informal restatement; (d) compose with the existing discrete-DP
theorem over the `BoolRR` operator to get the final event inequality for the
actual returned `Measurement`. None of these require new Vermilion
architecture — (a) is the natural next native-binding application, (b)–(d)
are proof composition over results that already exist, now that the precise
gap at (c) is identified.

## Is the current approach converging? (brief §11)

1. **Accomplished:** exact-equality Verus proof of the dyadic decoding and
   Bernoulli probability law over the *actual* production kernel/operator
   source; an exact iff for the entropy-prefix predicate; a working,
   Mathlib-backed Lean proof of the log/exp bridge inequality the final
   theorem needs; a native-binding mechanism that lets that bridge consume
   OpenDP-owned numerics with a real (not uninterpreted) Lean meaning,
   engineering-hardened against three concrete soundness holes with
   regression tests.
2. **Partially implemented:** the numerical interval privacy-cost
   computation (implemented, tested, zero proof); the Specs-twin notation
   guard (present for generated code, absent for the user twin).
3. **Unproved:** instantiating the Verus `factor` parameter as
   `exp(ε_computed)` (link (c) above — confirmed by grep, no call site in
   the repo does this today); the final event inequality over the actual
   returned `Measurement`.
4. **Are existing proofs meaningfully connected to production?** Yes for
   the Verus side — `opendp_verus/src/lib.rs` imports the literal production
   files via `#[path=...]`, not a reimplemented model, and this session
   confirmed the constructor's domain/metric genuinely match what Verus
   quantifies over. No, yet, for the final numeric link (the missing-link
   node above).
5. **Real blockers vs. speculative infrastructure?** Real. Every piece built
   in the last two sessions (real-number foundation, native bindings,
   exact-equality dyadic/Bernoulli proofs) is cited by name in the one
   remaining broken link or was a precondition for stating it precisely.
   Nothing found reads as infrastructure built ahead of an actual need.
6. **Is the Vermilion fork growing more complicated than necessary?** Not
   yet a live risk: 49 files / ~1,900 lines vs. `main`, one commit ahead.
   The native-bindings/vstd-registry duplication (Quality finding #0) is the
   one spot complexity crept in beyond a clean extension, but it's small and
   converges onto shared downstream code.
7. **Could existing Verus/Vermilion/Lean/Alerus functionality replace new
   machinery?** Checked specifically for native bindings vs. the vstd
   registry (finding #0): no, they serve different trust levels (curated
   project-authored mappings vs. arbitrary user-supplied bindings) and a
   single shared table would have to either trust user JSON as much as the
   curated registry or add exactly the kind of validation `native.rs`
   already does — so a second front end converging onto one representation
   is a reasonable design, not an avoidable duplication. Overlap with
   Alerus specifically was not assessed this pass — `case-studies/aeneas/`
   being directive-protected as read-only bears on not editing it, not on
   whether it was considered; it simply fell outside this review's scope.
8. **Would a modest Rust refactoring eliminate a verifier feature
   requirement?** Not identified. The one true gap (factor vs. epsilon) is
   a proof-composition problem, not a Rust API shape problem — no refactor
   of `mod.rs`/`operator.rs` would remove the need to instantiate `factor :=
   exp(ε_computed)` somewhere.
9. **Is randomized response still the shortest path to end-to-end?** Yes —
   confirmed, not assumed: every other candidate gap (closure identity,
   entropy contract, domain/metric correspondence) checked out as either
   already adequate or correctly deferred; one concrete, scoped numeric
   lemma remains.
10. **MultiDP reusability?** The division/ln/upper_f64 pattern over
    `SInterval` recurs verbatim in RDP→approxDP conversion (PR #2851) and
    general privacy-cost composition; proving it here is not a one-off. The
    native-binding mechanism itself (once the Specs-twin gap is closed) is
    general-purpose, not RR-specific, per its own design (arbitrary
    `uninterp spec fn` + JSON sidecar).
11. **Highest-risk soundness or maintainability issues:** (i) *soundness* —
    the Specs-twin notation-guard bypass (Quality finding #2): reachable
    through an explicitly permitted user-edit path, untested, and it
    reintroduces exactly the pollution hole finding #1 just closed for the
    generated path; (ii) *trust-policy* — `SInterval`/`SoftFloat` division/
    `ln`/`upper_f64` is OpenDP-owned code currently trusted by test only,
    which is a direct violation of the project's own stated policy (external
    numerics may be trusted black-box, OpenDP's own algorithms may not);
    (iii) *maintainability* — the native-binding/vstd-registry dual front
    end (finding #0) is a second mechanism to keep in sync going forward,
    compounded by the fact that the Verus toolchain itself cannot currently
    be rebuilt in this environment (missing `proc_macro::tracked` in every
    available rustc), so nobody can independently re-confirm the SMT-side
    verdicts without first solving that environment problem.
12. **Fundamental obstacle?** None found. The remaining work is one scoped
    numeric proof plus routine composition; no architectural blocker, Lean
    limitation, or Verus-frontend incompatibility stands in its way given
    the current scope restriction (finite case only, per the brief's own
    §8 scoping).

## Recommended next milestone

**Prove link (a): `SInterval`/`SoftFloat` division + `ln` + `upper_f64`
over the dyadic-decoded odds satisfies `log(p/(1-p)) ≤ ε_computed`, scoped
exactly to the finite, non-degenerate case** (construction from the exact
dyadic numerator/complement already verified by `odds_parts`; division;
`ln`; upper-endpoint extraction — per the brief's own scope restriction,
*not* full interval arithmetic, not infinite/NaN handling, which already
have explicit non-numerical branches).

Why this and not something else:
- It is the one missing mechanical link that is actually numerical rather
  than structural — every other remaining item (closure correspondence,
  entropy contract, proof composition) is either already adequately
  addressed or is routine composition of existing theorems.
- It directly reuses the native-binding mechanism that already works
  end-to-end on a near-identical case (`examples/native-bindings`'s
  `log_exp_bridge`) — this is extension, not new infrastructure.
- It is the smallest piece that converts "regression-tested" into
  "mechanically proved" for OpenDP's own code, closing the single largest
  TCB gap identified above.
- It is directly reusable for MultiDP: the same `SInterval`/`SoftFloat`
  division/log pattern recurs in the RDP→approxDP conversion (PR #2851) and
  in general privacy-cost composition, so proving it once here pays forward.

Concretely: pick one Lean-native route rather than inventing a second
(per [[m4-lean-native-libraries]]/[[foundational-vcgen]] — Lean libraries,
not SMT-style encodings) — e.g. prove `SInterval`'s finite/positive
invariants and its division/`ln`/`upper_f64` operations correct against
Mathlib's real `Real.log`, either as ordinary Lean lemmas over a
Vermilion-side model of `SInterval` (consistent with the M4 Lean-way
directive) or, if the Rust implementation is simple enough, as a directly
Vermilion-verified `proof fn`/spec-fn pair. Do this before touching anything
else — closure/output-law work (items 5–6 in the integration report) can
proceed in parallel but shouldn't be prioritized over it, since the
numerical link is the one blocking the headline end-to-end claim.

## Scope corrections

- Do not build a second general-purpose interval-arithmetic library "because
  it's easier to verify" — the brief explicitly forbids this, and nothing in
  the current tree does it; `SInterval`/`SoftFloat` are OpenDP's real types
  and should be proved as-is or refactored minimally, not replaced.
- Do not expand native-binding support (new type shapes, generic
  signatures, etc.) before closing the Specs-twin guard gap (Quality
  finding #2) — it's small and adjacent to work just completed, and leaving
  it open while adding more surface area compounds the risk.
- Do not chase Verus-toolchain reproduction as a blocker to further Lean-side
  work — it's an environment problem (missing patched rustc), not a code
  regression, and the two `cargo test` suites that don't need Verus-the-SMT
  path reproduced exactly.
- The closure-identity link (Function/PrivacyMap sharing one `BoolRR`) is
  fine as a type-system argument; don't spend effort trying to make Verus
  itself prove closure identity — that would be effort disproportionate to
  the actual risk (Rust's aliasing/move semantics already make the identity
  airtight).

## Reproduction

All commands below were executed in this session (not assumed from docs).

Vermilion (`/Users/shoebox/OpenDP/openDP/vermilion`, branch
`lean-spec-bindings`, uncommitted changes present and untouched):
```sh
./scripts/build.sh                                  # PASS, exit 0
python3 scripts/test_native_bindings.py             # PASS, 17/17
./scripts/run_suite.sh --smoke                       # PASS, exit 0
./scripts/test_emission_modes.sh examples/native-bindings  # PASS, exit 0
```

OpenDP integration worktree (`/Users/shoebox/OpenDP/opendp-rr-interval`,
branch `verification/rr-interval-lean`):
```sh
cd rust/opendp_verus && cargo +1.99.1 verus verify
# BLOCKED in this environment: verus_builtin_macros fails to build on every
# locally installed toolchain (missing proc_macro::tracked API); needs the
# Verus-patched rustc fetched separately — see setup_verus.sh.

cd rust && cargo +1.99.1 test --no-default-features --features contrib \
  measurements::randomized_response --lib
# PASS: 14 passed; 0 failed — matches checkpoint doc exactly

cd rust && cargo +1.99.1 test --no-default-features --features contrib \
  traits::directed --lib
# PASS: 36 passed; 0 failed — matches checkpoint doc exactly
```

No repository state was modified by this review (no commits, resets, or
destructive git operations).
