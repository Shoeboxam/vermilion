#!/usr/bin/env bash
# Structured real syntax, both emission layouts, and both independent negative guards.
set -euo pipefail
repository="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repository"
source scripts/lean_env.sh
vrml_lake_build_if_stale vrml_gen Vermilion
lean tests/native_reals.lean
./scripts/test_emission_modes.sh examples/native-reals
python3 - <<'PY'
import json
from pathlib import Path
records = [json.loads(line) for line in Path('.vermilion/native_reals_wrong-check.json').read_text().splitlines() if line.startswith('{')]
failed = {r.get('vermilion', {}).get('obligation') for r in records if r.get('level') == 'error'}
assert failed == {
    'native_reals_wrong.false_postcondition.ensures_0',
    'native_reals_wrong.zero_division_is_unknown.ensures_0',
}, failed
ir = Path('.vermilion/native_reals-ir.sexp').read_text()
assert '(realdiv ' in ir and '(ediv (int 1) (int 2))' in ir
assert '(real 90071992547409931 10)' in ir
print('real regressions passed: exact literals, distinct divisions, and both false claims rejected')
PY
