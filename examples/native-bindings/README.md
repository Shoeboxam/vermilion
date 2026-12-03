# Native mathematical specification bindings

```sh
./examples/native-bindings/run.sh
./scripts/test_emission_modes.sh examples/native-bindings
python3 scripts/test_native_bindings.py
```

`bindings.json` maps bodyless Rust specifications directly to Mathlib `Real.log`,
`Real.exp`, and a user-defined Lean `bump`. No uninterpreted replacement is used.
`log_exp_bridge` is a translated Rust proof obligation: for `1/2 ≤ p < 1`, a
bound `log(p/(1-p)) ≤ epsilon` implies `p ≤ exp(epsilon)*(1-p)` and a factor at
least one. Its persistent Lean proof uses `Real.log_le_iff_le_exp`; a second
Rust function consumes the proved contract. Quantified log positivity and a
user-defined native function exercise other resolution positions. All eight
positive obligations must elaborate, including the handwritten proofs. The
separate negative file asserts a false logarithmic inequality and must fail.

`generated/` contains disposable machine attempts; `proofs/native_bindings/`
is the user-editable persistent twin. Proof bodies survive unchanged statement
hashes, but native dependency changes always force checking again. The direct
checker audits target/proof axiom dependencies, rejects imported holes/custom
axioms, and Lake-builds imports before accepting any native verdict. Tests cover
both layouts, wrong/implicit/dependent/refined signatures, unknown/conflicting
bindings, missing inhabitance and transitive dependency-only proof invalidation.

Native model choices are semantic specification trust, not proofs of Rust/Lean
correspondence. There are no trusted executable implementations in this example.
This conditional numerical bridge is **not** the final OpenDP privacy theorem:
production interval enclosure, full entropy/error law, and constructor
correspondence must still be mechanically connected. See the
[registration guide](../../docs/native-lean-bindings.md) and
[progress report](../../docs/reports/randomized-response-native-bindings.md).
