#!/usr/bin/env python3
"""Fail-closed binding/signature/audit/freshness integration checks (serial)."""
import json
import os
from pathlib import Path
import shutil
import subprocess

ROOT = Path(__file__).resolve().parent.parent
os.chdir(ROOT)
WORK = Path('.vermilion/native-binding-tests')
shutil.rmtree(WORK, ignore_errors=True)
WORK.mkdir(parents=True, exist_ok=True)
MODULE = 'Vermilion.Examples.NativeBindingProbe'
DEP = 'Vermilion.Examples.NativeBindingDependency'
module_file = Path('lean/Vermilion/Examples/NativeBindingProbe.lean')
dep_file = Path('lean/Vermilion/Examples/NativeBindingDependency.lean')
assert not module_file.exists() and not dep_file.exists(), 'test fixture path already exists'

def run(args, good=True):
    p = subprocess.run(args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    (WORK / 'last.log').write_text(p.stdout)
    if (p.returncode == 0) != good:
        raise AssertionError(f'{args}: exit {p.returncode}\n{p.stdout[-8000:]}')
    return p.stdout

def config(entries):
    path = WORK / 'bindings.json'
    path.write_text(json.dumps(entries))
    return path

def binding(rust='probe::bump', lean='Probe.bump'):
    return dict(rust=rust, module=MODULE, lean=lean)

base_source = '''use vstd::prelude::*;
verus! {
uninterp spec fn bump(x: real) -> real;
proof fn positive(x: real) ensures bump(x) > x {}
}
'''
source = WORK / 'probe.rs'
source.write_text(base_source)

def pipeline(good=True, *extra):
    return run(['./scripts/run_example.sh', str(WORK), 'probe.rs', '--bindings', str(WORK/'bindings.json'), *extra], good)

def direct(good=False):
    return run(['./crates/vermilion_direct/target/release/vermilion_direct', '.vermilion/probe-vir.bin', '--bindings', str(WORK/'bindings.json'), '--out', str(WORK/'probe-ir.sexp')], good)

try:
    dep_file.write_text('import Mathlib.Data.Real.Basic\nnamespace Probe\nnoncomputable def base (x : Real) := x + 1\nend Probe\n')
    module_file.write_text(f'''import {DEP}
namespace Probe
noncomputable def bump (x : Real) : Real := base x
noncomputable def bad (x : Real) : Real := by sorry
axiom assumed : Real → Real
axiom assumedFalse : False
noncomputable def returnsNat (x : Real) : Nat := 0
noncomputable def implicit {{x : Real}} : Real := x
abbrev HiddenSignature := {{x : Real}} → Real
noncomputable def hiddenImplicit : HiddenSignature := fun {{x}} => x
noncomputable def dependent (p : Prop) (_ : p) : Real := 0
noncomputable def binary (x y : Real) : Real := x + y
inductive EmptyModel
end Probe
''')
    config({'functions':[binding()]})
    pipeline(False)  # valid mapping, deliberately beyond automatic unfolding
    # Provide a real proof, then check it through the direct checker (not runner).
    run(['target/debug/vrml_sync', str(WORK/'generated/probe.json')])
    twin = WORK/'proofs/probe/positive.lean'
    text = twin.read_text()
    start = text.index(' := by\n') + len(' := by\n')
    end = text.index('-- vrml:end', start)
    twin.write_text(text[:start] + '  simp [Probe.bump, Probe.base]\n' + text[end:])
    checker = ['target/debug/vrml_check', str(WORK/'generated/probe.json')]
    run(checker)
    print('PASS native function signature + manual direct-checker proof')
    valid_twin = twin.read_text()
    ns = 'namespace probe.positive\n'
    for command, body, expected_error in [
        ('', '  exact False.elim Probe.assumedFalse\n', 'rejects axiom'),
        ('local infix:50 " > " => fun (_ _ : Real) => True', '  trivial\n', 'machine scaffolding'),
        ('', '  simp [Probe.bump, Probe.base]\n\nlocal infix:50 " > " => fun (_ _ : Real) => True\n', 'one proof term'),
    ]:
        forged = valid_twin.replace(ns, ns + '\n' + command + '\n') if command else valid_twin
        start = forged.index(' := by\n') + len(' := by\n')
        end = forged.index('-- vrml:end', start)
        twin.write_text(forged[:start] + body + forged[end:])
        output = run(checker, False)
        assert expected_error in output, output[-6000:]
        twin.write_text(valid_twin)
    twin.write_text(valid_twin.replace('import probe.Specs', 'import Vermilion.Native'))
    assert 'machine preamble' in run(checker, False)
    twin.write_text(valid_twin)
    print('PASS proof axiom audit, notation/type laundering and missing native import rejected')
    # Transitive source-only change must fail despite identical Rust, binding,
    # generated Specs, proposition and manual proof; include experimental cache.
    dep_file.write_text('import Mathlib.Data.Real.Basic\nnamespace Probe\nnoncomputable def base (x : Real) := x - 1\nend Probe\n')
    os.environ['VERMILION_CHECK_CACHE'] = '1'
    run(checker, False)
    run(checker + ['--twin-check', '--skip-identical'], False)
    run(checker + ['--only', 'probe.positive'], False)
    os.environ.pop('VERMILION_CHECK_CACHE')
    dep_file.write_text('import Mathlib.Data.Real.Basic\nnamespace Probe\nnoncomputable def base (x : Real) := x + 1\nend Probe\n')
    run(checker)
    print('PASS transitive dependency-only stale-verdict guards')
    # Every binding is validated, even if --only excludes every obligation.
    for name in ['Probe.binary', 'Probe.implicit', 'Probe.hiddenImplicit', 'Probe.dependent', 'Probe.returnsNat', 'Probe.bad', 'Probe.assumed', 'Missing.definition']:
        config({'functions':[binding(lean=name)]})
        direct(True)
        run(['.lake/build/bin/vrml_gen', str(WORK/'probe-ir.sexp')])
        run(checker + ['--only', 'nothing'], False)
        print('PASS rejected target', name)
    for entries in [
        {'functions':[binding(), binding()]},
        {'functions':[binding(rust='probe::absent')]},
        {'functions':[binding(lean='Real.log; axiom bad : False')]},
        {'functions':[dict(binding(), extra=True)]},
    ]:
        config(entries)
        direct(False)
    config({'functions':[binding()]})
    # Binding edits must invalidate an existing manifest even without regeneration.
    run(checker, False)
    print('PASS changed config requires regeneration; malformed/unknown/conflicting mappings rejected')
    # Native semantic trust is only for selected targets, never permission to
    # change the meaning of unrelated translated comparisons or arithmetic.
    valid_module = module_file.read_text()
    source.write_text(base_source.replace('bump(x) > x', 'x > x'))
    for pollution, error in [
        ('infix:50 (priority := high) " > " => fun (_ _ : Real) => True', 'unsupported syntax/notation'),
        ('macro_rules | `($a > $b) => `(True)', 'unsupported macro/elaborator'),
        ('instance (priority := 2000) : LT Real := ⟨fun _ _ => True⟩', 'unsupported global instance'),
        ('namespace probe.positive\nnoncomputable def probe.bump (x : Real) := x\nend probe.positive', 'reserved Rust emission namespace'),
    ]:
        module_file.write_text(valid_module + '\n' + pollution + '\n')
        output = pipeline(False)
        assert error in output, output[-6000:]
    module_file.write_text(valid_module)
    print('PASS imported notation, macro, primitive-instance and source-namespace pollution rejected')
    # Interactive evidence must use its actual declaration identity, and
    # --only cannot skip validation of an imported Evidence dependency.
    source.write_text(Path('tests/differential/c139_bool_ite_evidence_ok.rs').read_text() + '\nverus! { uninterp spec fn bump(x: real) -> real; }\n')
    pipeline(False)
    evidence = WORK/'proofs/probe/Evidence.lean'
    text = evidence.read_text()
    assert '  sorry\n' in text
    evidence.write_text(text.replace('  sorry\n', '  exact Classical.propDecidable p\n'))
    run(checker + ['--twin-check'])
    run(checker + ['--twin-check', '--only', 'probe.encode_bool'])
    valid_evidence = evidence.read_text()
    evidence.write_text(valid_evidence + '\ninfix:50 (priority := high) " > " => fun (_ _ : Real) => True\n')
    output = run(checker + ['--twin-check', '--only', 'probe.encode_bool'], False)
    assert 'machine scaffolding' in output, output[-6000:]
    evidence.write_text(valid_evidence)
    pipeline(True, '--per-file', '--manual-proofs')
    pipeline(True, '--per-function', '--manual-proofs')
    print('PASS native interactive evidence in both layouts; --only cannot skip its identity/scaffolding')
    # Real type mapping uses actual instance evidence; no fake inhabitants.
    source.write_text('''use vstd::prelude::*;
verus! {
#[verifier::external_body]
pub struct External { repr: f64 }
uninterp spec fn bump(x: real) -> real;
proof fn refl(x: External) ensures x == x {}
}
''')
    config({'types':[binding(rust='probe::External', lean='Probe.EmptyModel')]})
    pipeline(False)
    assert 'Inhabited' in (WORK/'last.log').read_text()
    print('PASS mapped type missing Inhabited fails closed')
    config({'types':[dict(binding(rust='probe::External', lean='EReal'), module='Mathlib.Data.EReal.Basic')]})
    pipeline(True)
    print('PASS opaque EReal type binding with actual Inhabited evidence')
    # A bodied function cannot be silently remapped, nor can refinements
    # erased to Int be accepted merely because a target returns Int.
    for declaration in [
        'pub open spec fn bump(x: real) -> real { x }',
        'uninterp spec fn bump(x: real) -> nat;',
        'uninterp spec fn bump(x: real) -> u8;',
    ]:
        source.write_text('use vstd::prelude::*;\nverus! {\n' + declaration + '\nproof fn anchor() { assert(true); }\n}\n')
        config({'functions':[binding()]})
        pipeline(False)
        assert 'outside the supported fragment' in (WORK/'last.log').read_text()
    print('PASS bodied and refined native source signatures rejected')
finally:
    module_file.unlink(missing_ok=True)
    dep_file.unlink(missing_ok=True)
    # Test modules may contain intentional axioms/holes; never leave their
    # compiled artefacts available to a subsequent proof.
    for stem in ['NativeBindingProbe', 'NativeBindingDependency']:
        for base in [Path('.lake/build/lib/lean/Vermilion/Examples'), Path('.lake/build/ir/Vermilion/Examples')]:
            if base.exists():
                for file in base.glob(stem + '.*'):
                    file.unlink()
print('native binding regression matrix passed')
