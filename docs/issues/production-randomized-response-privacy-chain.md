---
title: Mechanically connect production Boolean randomized response to its returned epsilon
labels: [feature, foundations, vcgen]
state: open
github: null
---

Reuse the existing OpenDP `verified-randomized-response-alerus` formalization
and PR-stack directed interval implementation. The final event-privacy theorem
must concern actual returned `Measurement` computation and privacy-map epsilon,
not an independently specified Lean or Verus mechanism.

Native mathematical reals and typed `Real.log`/`Real.exp` bindings are available;
the translated Rust log-to-factor bridge is proved using Mathlib and consumed by
a Rust caller. The separate OpenDP integration branch uses actual `SInterval`
privacy-cost computation and passes native regressions. This is not end-to-end
verification.

Remaining work: source frontend/lowering migration, OpenDP-owned `SoftFloat`
adapter proofs, required finite/positive interval operations, actual epsilon
bound, fallible entropy and full error-payload law, and returned constructor /
closure/shared-state correspondence. Never trust OpenDP wrappers to discharge
these obligations. General EReal and RDP/MultiDP are deferred.

Source identities, checked/trusted/unproved boundaries, commands and precise
migration failures are recorded in
[the checkpoint report](../reports/randomized-response-native-bindings.md).
