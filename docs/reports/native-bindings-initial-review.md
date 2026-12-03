## Review

Read-only review of the current files. No shell, Git commands, builds, or tests were run. Findings below distinguish verified code paths from unexecuted reproduction scenarios.

### Blocker — High: imported notation can change the generated proposition

**Locations:** `lean/Vermilion/Ir/Render.lean:576–579`; `lean/Vermilion/Ir/Print.lean:72–74,203–204`; `lean/Vermilion/Native.lean:61–82`.

Native modules are imported before generated statements elaborate, but comparisons and arithmetic still render through ambient infix notation. The remembered canonical proposition is elaborated in that same imported environment.

Consequently, an ordinary axiom-free native module can export notation that changes `>` into a proposition such as `True`. A false Rust postcondition such as `x > x` can then elaborate differently from its intended Real-order meaning. Expected/actual type comparison agrees on the altered proposition, and axiom auditing cannot detect the semantic substitution.

This exceeds the stated trust boundary: selecting a native function’s meaning must not silently select the meaning of unrelated Rust arithmetic or comparisons.

- **Confirmed:** ambient notation dependency and both sides’ shared elaboration environment.
- **Not executed:** an end-to-end false-success fixture.
- **Correction:** construct/check canonical expressions using fixed semantic constants and dictionaries, rather than ambient notation and instance selection.
- **Regression:** retain a valid native binding, export overriding comparison notation from its module, and ensure an unrelated false Real comparison remains rejected in both layouts.

### Blocker — High: `--only` leaves imported Evidence scaffolding unchecked

**Locations:** `crates/vermilion_backend/src/bin/vrml_check.rs:925–945,1064–1077,243–251`.

`units_of` filters records by the selected function. However, `twin_check` still compiles the shared Evidence twin when another selected unit imports it. That compilation uses `ensure_specs_olean` and `native_audit_copy`, not the scaffold, proof-boundary, and expected-type validation performed by `native_twin_copy`.

When the Evidence owner is excluded, its twin therefore remains an unchecked command-bearing input to selected proofs. A valid evidence dictionary plus added exported notation can alter the environment **before** the selected unit remembers its canonical proposition. Auditing the dictionary’s axioms does not validate those additional commands.

- **Confirmed:** dependency compilation bypasses the native twin validation path.
- **Not executed:** the proposed notation-laundering reproduction.
- **Correction:** validate imported Evidence twins against their generated source independently of the selected obligation set, before compiling/importing them.
- **Regression:** create two consumers, select only the non-owner, alter Evidence scaffolding, and require rejection.

### Note — Low: aliases bypass the implicit-parameter restriction

**Location:** `lean/Vermilion/Native.lean:28–36`.

The parameter scan examines only syntactic `forall` nodes without weak-head normalization. A target whose declared type is an alias for an implicit function type avoids that scan. Subsequent `isDefEq` does not enforce binder annotations; the installed Lean implementation discards them when comparing binding types.

For example, an alias for `{x : Real} → Real` can conceal the unsupported implicit binder from validation of an unused unary mapping.

- **Confirmed:** syntactic scanning gap and binder-insensitive definitional comparison.
- **Impact:** unsupported signatures can pass validation; no false theorem demonstrated. Actual applications may fail elaboration.
- **Correction:** normalize the telescope before each binder check and add an alias-hidden implicit-signature regression.

### Correct

- Source registration rejects refined integer signatures and bodied/generic mappings: `crates/vermilion_direct/src/lower.rs:455–500`.
- Native types require audited, synthesized inhabitance rather than fabricated defaults: `lean/Vermilion/Ir/Render.lean:293`.
- Target/proof auditing rejects dependencies outside the three permitted axioms: `lean/Vermilion/Native.lean:9–13,82`.
- Native checks disable verdict-cache and identical-twin shortcuts and rebuild dependencies: `crates/vermilion_backend/src/bin/vrml_check.rs:730–759,785–790,979`.
- The earlier evidence declaration-name mismatch was corrected by the concurrent writer during review. Current code uses the parsed flattened declaration name for remembering and verification: `crates/vermilion_backend/src/bin/vrml_check.rs:698–710`.

### Residual risks and validation

The existing regression script covers several important boundaries, but not the imported-context and excluded-Evidence cases above. Those require targeted regressions before soundness sign-off.

This review does not establish external implementation correctness, verification of OpenDP-owned wrappers, or final privacy. No conclusion relies on watch-mode freshness or concurrent edits.