# Typed native Lean specifications (initial CLI slice)

Rust stays ordinary Verus. Declare a bodyless monomorphic specification and
select its mathematical meaning in an explicit JSON sidecar:

```rust
pub uninterp spec fn ln(x: real) -> real;
```

```json
{"functions":[{"rust":"my_crate::ln","module":"MyMath","lean":"Real.log"}]}
```

`rust` is the canonical crate/module/declaration path (the crate is normally
the Rust file stem); `module` is a Lake module target; `lean` is an exact
constant name. Both Lean names are identifier segments, **not expressions or
source snippets**. Arrays retain duplicate entries so conflicts are rejected.
Unknown fields, declarations, malformed identifiers and duplicate source IDs
are errors. Mapping a function with a Rust body is forbidden.

```sh
./scripts/run_example.sh examples/my-example source.rs \
  --bindings examples/my-example/bindings.json --manual-proofs --lib MyProofs
./examples/native-bindings/run.sh
python3 scripts/test_native_bindings.py
```

User mathematical definitions are ordinary Lean modules registered in Lake
and built by Lake, including transitive imports. The initial slice deliberately
restricts their elaboration environment: relative to the trusted
`Vermilion.Native` baseline (including Mathlib log/exp and EReal), native imports
must not add parser/notation/macro/elaborator registrations, change existing
global instances, or add global instances other than `Inhabited`/`SizeOf`.
They must not declare names in the Rust crate emission namespaces. This prevents
an unrelated imported `>` notation, arithmetic dictionary or shadowing definition
from silently changing translated Rust semantics. Unsupported environments
fail closed, including changes made transitively; arbitrary Lean metaprogramming
and build-time IO remain in Lean's conventional trusted tooling boundary. The example module
`lean/Vermilion/Examples/NativeNumerics.lean` demonstrates a user definition.
The example's Rust `log_exp_bridge` postcondition is proved interactively using
Mathlib's `Real.log_le_iff_le_exp`. Another Rust proof consumes its contract.
This proves a **conditional numerical bridge**, not OpenDP's privacy theorem.

## Supported signatures

Initially: standalone, bodyless, monomorphic spec functions over mathematical
`int`, `real`, `bool` (Lean `Prop`, **not** `Bool`) and mapped opaque types.
`nat`, machine integers, ordinary records/collections, recommends, generic,
dependent and implicit/instance-parameter target signatures are rejected.
This deliberately avoids silently assuming preservation of refinements erased
by the Int embedding. Target type compatibility is checked with Lean's
`Meta.isDefEq` on the **constant's actual full type**, without elaborator
coercions or inserted implicit arguments. Universe-polymorphic targets fail.

Calls resolve in a document-local extension of the shipped vstd resolved
application mechanism; obligations refer directly to `_root_.Real.log`,
`_root_.Real.exp`, etc. They are not new opaque constants. Resolution applies
inside local spec definitions, quantifiers and lowered callee/trait contracts.
Native calls conservatively force noncomputability of containing definitions.
As Lean mathematical meanings they do not promise Verus SMT visibility parity.

An optional `types` array has the same entry shape. A monomorphic
`#[verifier::external_body]` source type can map to a native type such as
`EReal`; the source must be opaque (`DatatypeTransparency::Never`), without
invariants or type bounds. Lean emits a reducible alias and **requires actual
`Inhabited` instance synthesis**. It never invents a constructor or default.
Construction, field/variant operations, field mutation and extensional equality
on mapped types are refused; internal datatype field facts are not imported.
No claim identifies Mathlib's totalized EReal arithmetic with OpenDP's partial
arithmetic. General extended-real operations are outside this slice.

## Trust and axiom policy

The mapping is an explicit **semantic specification choice** at the translation
trust boundary. Type checking does not prove that it faithfully models Rust.
Native target constants and inhabitance probes are checked with
`Lean.collectAxioms`; accepted native logical/evidence proofs are audited too.
Only `propext`, `Classical.choice` and `Quot.sound` are allowed. Dependencies on
`sorryAx` or other custom axioms fail, including imported opaque/theorem bodies.
Negative fixtures in the regression script intentionally contain holes/axioms;
they never discharge a successful obligation and are removed after the test.

Consumed `external_body` contracts are separately recorded as
`trusted_contracts` and printed as trusted external contracts. Generic trait
interfaces are not themselves reported as external implementations. A passing
proof is relative to those contracts and the native model choices; it does not
verify an external dependency's executable implementation. In particular, the
randomized-response work may trust Dashu primitives, **not** OpenDP-owned
adapters, interval operations, samplers or constructors.

## Freshness and proof twins

Each native manifest records its config path/hash, native module inventory and
policy version. Direct `vrml_check` rejects an edited config until regeneration,
builds native modules and the verifier libraries with real Lake dependency
tracking, disables experimental verdict-cache and identical-twin skips, and
recompiles shared Specs/Evidence before checking current obligations. Static
manual-proof recognition never suffices: the current twin must elaborate and
pass the dependency axiom audit. The checker elaborates canonical expected
propositions before user proof text and compares the actual theorem types;
identical printed signatures with different local notation cannot pass.
Native Specs twins must exactly mirror machine definitions; outside proof
bodies all native twin scaffolding must match the generated module (shared
helpers belong in the imported user module). Each body must parse as one proof
term, not top-level commands. Unit twins retain current imports. Native evidence
is always selected/validated, including under `--only`, and uses its actual
flattened instance declaration identity rather than its manifest marker name.
This also applies to native-only,
manual-only and `--only` checks. Signature checks run even when no VCs remain.
Both emission layouts retain the shared/manual proof synchronization model.
Dependency-body edits preserve proof text but force rechecking, including
transitive edits that leave all proposition hashes unchanged.

**One-shot CLI only.** Native-aware watch is refused; an existing native source
cannot silently rerun without `--bindings`. The editor withholds persisted
native verification checkmarks and labels them CLI-only instead of inferring
freshness from Rust modification times. Interactive Lean twin editing remains
available. Run the explicit command again after any dependency edit. This is
not a snapshot-isolated build: concurrent edits during a check are unsupported.

The end-to-end OpenDP randomized-response entropy and Measurement constructor
connections are not established by this feature. See the [integration
report](reports/randomized-response-native-bindings.md) for actual progress.
