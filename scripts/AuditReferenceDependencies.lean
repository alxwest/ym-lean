import Lean

/-! Review-only dependency audit. Load the selected compiled modules in a
trusted environment and walk types AND values, including private declarations.
This is not the proof-admission checker and changes no acceptance policy.

Usage: lean --run scripts/AuditReferenceDependencies.lean Module ...
Run upstream modules in their own isolated LEAN_PATH (never mix homonymous
OpenAI and ym-lean YangMills modules).
-/
open Lean

def dotted (s : String) : Name :=
  (s.splitOn ".").foldl Name.str Name.anonymous

def standardAxiom (n : Name) : Bool :=
  [`propext, `Classical.choice, `Quot.sound].contains n

def projectModule (n : Name) : Bool :=
  let s := n.toString
  ["YangMills", "YM.", "MS", "FormalConversion", "IssuedMaxwell",
   "DFYM", "JWS00FieldProvenance"].any (fun p => s.startsWith p)

def main (args : List String) : IO UInt32 := do
  if args.isEmpty then
    IO.eprintln "Specify compiled root modules"
    return 2
  let targets := args.map dotted
  let env ← importModules (targets.toArray.map fun m => { module := m }) {} 0
  let modules := env.allImportedModuleNames
  let mut roots : Array Name := #[]
  for (n, _) in env.constants.toList do
    if let some idx := env.getModuleIdxFor? n then
      if targets.contains modules[idx]! then
        roots := roots.push n
  if roots.isEmpty then
    IO.eprintln "No root declarations found"
    return 2
  for m in targets do
    unless roots.any (fun n => (env.getModuleIdxFor? n).any (fun i => modules[i]! == m)) do
      IO.eprintln s!"No declarations for {m}"
      return 2
  let mut todo := roots.toList
  let mut seen : Std.HashSet Name := {}
  let mut axioms : Std.HashSet Name := {}
  let mut usedModules : Std.HashSet Name := {}
  let mut projectNames : Array Name := #[]
  while let n :: rest := todo do
    todo := rest
    unless seen.contains n do
      seen := seen.insert n
      let some info := env.find? n | do
        IO.eprintln s!"MISSING_DECLARATION {n}"
        return 1
      if let .axiomInfo _ := info then
        axioms := axioms.insert n
      if let some idx := env.getModuleIdxFor? n then
        let m := modules[idx]!
        usedModules := usedModules.insert m
        if projectModule m then projectNames := projectNames.push n
      todo := info.getUsedConstantsAsSet.toList ++ todo
  let ax := axioms.toList.map toString |>.mergeSort
  let proj := usedModules.toList.filter projectModule |>.map toString |>.mergeSort
  IO.println s!"ROOT_MODULES {args}"
  IO.println s!"ROOT_DECLARATIONS {roots.size}"
  IO.println s!"TRANSITIVE_DECLARATIONS {seen.size}"
  IO.println s!"TRANSITIVE_MODULES {usedModules.size}"
  IO.println s!"PROJECT_MODULES {proj}"
  IO.println s!"AXIOMS {ax}"
  let bad := axioms.toList.filter (fun n => !standardAxiom n)
  unless bad.isEmpty do
    IO.eprintln s!"UNAPPROVED_AXIOMS {bad}"
    return 1
  -- For provenance review the project declaration list can be inspected
  -- without conflating a source import edge with a used constant.
  for n in projectNames.toList.map toString |>.mergeSort do
    IO.println s!"PROJECT_DECL {n}"
  IO.println "REFERENCE_DEPENDENCY_AUDIT_PASS"
  return 0
