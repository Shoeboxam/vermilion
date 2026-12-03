import Lean
import Vermilion.Obligations
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.EReal.Basic

/-! Proof-side validation of identifier-only native specification bindings.
Checks the constant itself, not a coercion-inserting elaborated application.
The semantic choice of Rust declaration ↔ Lean constant remains explicit trust. -/
namespace Vermilion.Native
open Lean Elab Command Meta Term

-- The initial native slice permits mathematical declarations, not ambient
-- syntax/instance changes to the translated Rust language. Compare against a
-- fresh trusted baseline, independent of native import order.
syntax (name := nativeGuardEnvironment) "vrml_native_guard_environment" str* : command
@[command_elab nativeGuardEnvironment]
unsafe def guardEnvironment : CommandElab := fun stx => do
    liftIO enableInitializersExecution
    let baseline ← liftIO <| importModules (loadExts := true) #[{ module := `Vermilion.Native }] {}
    let env ← getEnv
    let roots := stx[1].getArgs.map (fun root => (root.isStrLit?.getD "").toName)
    env.constants.foldM (init := ()) fun _ name _ => do
      if roots.any (·.isPrefixOf name) && !(baseline.contains name) then
        throwError "native imports occupy reserved Rust emission namespace: {name}"
    -- Inspect registrations as well as resulting syntax kinds: re-registering
    -- an existing parser with a different priority need not add a new kind.
    for moduleName in env.header.moduleNames do
      if (baseline.getModuleIdx? moduleName).isNone then
        let some index := env.getModuleIdx? moduleName | throwError "unknown native import"
        unless (Parser.parserExtension.ext.getModuleEntries env index).isEmpty do
          throwError "native imports add unsupported syntax/notation in {moduleName}"
        unless (macroAttribute.ext.ext.getModuleEntries env index).isEmpty &&
            (Term.termElabAttribute.ext.ext.getModuleEntries env index).isEmpty &&
            (commandElabAttribute.ext.ext.getModuleEntries env index).isEmpty do
          throwError "native imports add unsupported macro/elaborator in {moduleName}"
    let original := Parser.parserExtension.getState baseline
    for (category, state) in (Parser.parserExtension.getState env).categories.toList do
      let some old := original.categories.find? category |
        throwError "native imports add unsupported parser category {category}"
      for (kind, _) in state.kinds do
        unless old.kinds.contains kind do
          throwError "native imports add unsupported syntax/notation {kind}"
    let checkAttribute {α : Type} (attr : KeyedDeclsAttribute α) : CommandElabM Unit := do
      let old := attr.ext.getState baseline
      let new := attr.ext.getState env
      for name in new.declNames do
        unless old.declNames.contains name do
          throwError "native imports add unsupported macro/elaborator {name}"
      for name in new.erased do
        unless old.erased.contains name do
          throwError "native imports remove a trusted macro/elaborator {name}"
    checkAttribute macroAttribute
    checkAttribute Term.termElabAttribute
    checkAttribute commandElabAttribute
    let oldInstances := Meta.instanceExtension.getState baseline
    let newInstances := Meta.instanceExtension.getState env
    for (name, old) in oldInstances.instanceNames.toList do
      let some new := newInstances.instanceNames.find? name |
        throwError "native imports remove a trusted instance {name}"
      unless old.priority == new.priority do
        throwError "native imports reprioritize a trusted instance {name}"
    for (name, _) in newInstances.instanceNames.toList do
      unless oldInstances.instanceNames.contains name do
        let some info := env.find? name | throwError "unknown imported instance {name}"
        let inhabitance ← liftTermElabM do
          forallTelescopeReducing info.type fun _ type =>
            pure ([some ``Inhabited, some ``SizeOf].contains type.getAppFn.constName?)
        unless inhabitance do
          throwError "native imports add unsupported global instance {name} (only Inhabited/SizeOf are allowed)"

private def audit (name : Name) : CommandElabM Unit := do
  unless (← getEnv).contains name do throwError "unknown audited declaration {name}"
  for ax in ← Lean.collectAxioms name do
    unless ax ∈ #[`propext, `Classical.choice, `Quot.sound] do
      throwError "native verification rejects axiom {ax} used by {name}"

syntax "vrml_native_check " ident " : " term : command
elab_rules : command
  | `(vrml_native_check $target:ident : $expected:term) => do
    let name := target.getId.eraseMacroScopes
    let some info := (← getEnv).find? name |
      throwError "unknown native target {name}"
    unless info.levelParams.isEmpty do
      throwError "native target {name} is universe polymorphic"
    liftTermElabM do
      let expected ← Term.elabType expected
      Term.synthesizeSyntheticMVarsNoPostponing
      let expected ← instantiateMVars expected
      if expected.hasMVar then throwError "unresolved native signature metavariables"
      let mut ty ← whnf info.type
      while ty.isForall do
        unless ty.binderInfo == .default do
          throwError "native target {name} has implicit or instance parameters"
        if ty.bindingBody!.hasLooseBVar 0 then
          throwError "native target {name} has dependent parameters"
        ty ← whnf ty.bindingBody!
      unless ← isDefEq info.type expected do
        throwError "native signature mismatch for {name}: actual {info.type}, expected {expected}"
    audit name

-- Expected propositions are elaborated in the generated machine context,
-- before any user proof text. Comparing only printed signatures is unsound:
-- local notation/namespaces can make the same text elaborate differently.
private abbrev Expectations := Std.HashMap Name Expr
initialize expectations : SimplePersistentEnvExtension (Name × Expr) Expectations ←
  registerSimplePersistentEnvExtension {
    addEntryFn := fun entries (name, type) => entries.insert name type
    addImportedFn := fun _ => {}
  }

syntax "vrml_native_proof_body " str : command
elab_rules : command
  | `(vrml_native_proof_body $body:str) => do
    if let .error error := Parser.runParserCategory (← getEnv) `term body.getString then
      throwError "native proof block must contain one proof term, not top-level commands: {error}"

syntax "vrml_native_remember " ident bracketedBinder* " : " term : command
elab_rules : command
  | `(vrml_native_remember $name:ident $binders:bracketedBinder* : $type:term) => do
    let key := name.getId.eraseMacroScopes
    if (expectations.getState (← getEnv)).contains key then
      throwError "duplicate native expectation {key}"
    let expected ← liftTermElabM do
      let stx ← if binders.isEmpty then pure type else `(term| ∀ $binders*, $type)
      let expected ← Term.elabType stx
      Term.synthesizeSyntheticMVarsNoPostponing
      let expected ← instantiateMVars expected
      if expected.hasMVar || expected.hasFVar then
        throwError "native expected proposition is not closed"
      pure expected
    modifyEnv fun env => expectations.addEntry env (key, expected)

syntax "vrml_native_verified " ident : command
elab_rules : command
  | `(vrml_native_verified $target:ident) => do
    let name := target.getId.eraseMacroScopes
    let some expected := (expectations.getState (← getEnv)).get? name |
      throwError "missing native expectation {name}"
    let some actual := (← getEnv).find? name |
      throwError "missing native proof {name}"
    liftTermElabM do
      unless ← isDefEq actual.type expected do
        throwError "native proof changed the elaborated proposition for {name}"
    audit name

syntax "vrml_native_audit " ident : command
elab_rules : command
  | `(vrml_native_audit $target:ident) => audit target.getId.eraseMacroScopes

end Vermilion.Native
