import Vermilion.Ir

open Vermilion.Ir

private def expr (input : String) : Except String Expr := do
  let forms ← readSexps input
  if forms.size != 1 then throw "expected one expression"
  decodeExpr forms[0]!

#eval do
  for malformed in ["(real 1 0)", "(real 1 -1)", "(real 1)",
      "(real 1.0 10)", "(real 1 10 20)", "(real-to-int)", "(int-to-real 1)"] do
    match expr malformed with
    | .ok _ => throw (IO.userError s!"accepted malformed real expression: {malformed}")
    | .error _ => pure ()
  let .ok e := expr "(real -27 10)" | throw (IO.userError "rejected exact real")
  unless e.render == "((-27 : _root_.Real) / (10 : _root_.Real))" do
    throw (IO.userError s!"unexpected rendering: {e.render}")
  let .ok cast := expr "(int-to-real (var \"end\"))" | throw (IO.userError "rejected cast")
  unless cast.names.contains "end" do
    throw (IO.userError "cast traversal lost its variable")
  for op in [BinOp.ediv, BinOp.emod] do
    let nested := Expr.binary op (.realToInt (.intToReal (.var "i"))) (.int 2)
    unless nested.needsClassical do
      throw (IO.userError "literal integer division/remainder lost nested real noncomputability")
  let body := Expr.realToInt (.intToReal (.var "end_"))
  let q := Expr.quant true #[{ name := "end", ty := .real }] #[] body
  unless q.hygienic.hygieneViolations.isEmpty do
    throw (IO.userError "real cast traversal broke capture avoidance")
  let pairId : FunctionId := { crateName := "test", modules := #[], name := "Pair" }
  let nestedId : FunctionId := { crateName := "test", modules := #[], name := "Nested" }
  let pair : DataView := { id := pairId, typeParams := #[], variants := #[
    { name := "Pair", fields := #[{ name := "x", ty := .real }] }] }
  let nested : DataView := { id := nestedId, typeParams := #[], variants := #[
    { name := "Nested", fields := #[{ name := "pair", ty := .data pairId #[] }] }] }
  let fnId : FunctionId := { crateName := "test", modules := #[], name := "compare" }
  let spec : SpecFn := {
    id := fnId
    span := default
    typeParams := #[]
    binders := #[{ name := "r", ty := .data nestedId #[] }]
    ret := .int
    body := .int 0
    visible := true
    decreases := #[]
  }
  unless (classicalClosure #[spec] #[nested, pair]).contains fnId.qualified do
    throw (IO.userError "transitive real datatype fields lost noncomputability")
  IO.println "native real parser/rendering/traversal checks passed"
