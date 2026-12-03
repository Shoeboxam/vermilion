#!/usr/bin/env bash
set -euo pipefail
repository="$(cd "$(dirname "$0")/../.." && pwd)"
"$repository/scripts/run_example.sh" "$repository/examples/native-bindings" native_bindings.rs \
  --bindings examples/native-bindings/bindings.json --lib NativeBindings --manual-proofs "$@"
"$repository/scripts/run_example.sh" "$repository/examples/native-bindings" native_bindings_wrong.rs \
  --bindings examples/native-bindings/wrong-bindings.json --expect-failure "$@"
