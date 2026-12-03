#!/usr/bin/env bash
set -euo pipefail
repository="$(cd "$(dirname "$0")/../.." && pwd)"
"$repository/scripts/run_example.sh" "$repository/examples/native-reals" native_reals.rs \
  --lib NativeReals --manual-proofs "$@"
"$repository/scripts/run_example.sh" "$repository/examples/native-reals" native_reals_wrong.rs \
  --expect-failure "$@"
