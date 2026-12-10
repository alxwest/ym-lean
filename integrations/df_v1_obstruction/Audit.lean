import DFYM.JWS11OriginalVerifierObstruction

open Lean in
run_cmd do
  let env ← getEnv
  let audited : List Name := [`DFYM.JWS11OriginalVerifierObstruction]
  let modules := env.allImportedModuleNames
  let linked := modules.filter (fun m => m.toString == "JWScaffold" || m.toString == "JWNativePrefix")
  logInfo m!"INTAKE_SCAFFOLD_IMPORTS {linked}"
  let mut roots : List Name := []
  let mut counts : Std.HashMap Name Nat := {}
  for (n, _) in env.constants.toList do
    if let some idx := env.getModuleIdxFor? n then
      let module := modules[idx]!
      if audited.contains module then
        roots := n :: roots
        counts := counts.insert module ((counts[module]?.getD 0) + 1)
  for m in audited do
    let number := counts[m]?.getD 0
    if number == 0 then
      throwError "Missing audited declarations from {m}"
    logInfo m!"INTAKE_MODULE|{m}|{number}|{← Lean.findOLean m}"
  let foundation : List Name := [`propext,`Classical.choice,`Quot.sound]
  let forbidden : List Name := [
    `DFYM.JWScaffold.HCR, `DFYM.JWScaffold.K06, `DFYM.JWScaffold.K06Calibration,
    `DFYM.JWScaffold.k06Instance, `DFYM.JWScaffold.S_converges,
    `DFYM.JWScaffold.jw, `DFYM.JWScaffold.jw_conditional]
  let mut seen : Std.HashSet Name := {}
  let mut todo := roots
  while let n :: rest := todo do
    todo := rest
    unless seen.contains n do
      seen := seen.insert n
      let some info := env.find? n | throwError "Missing {n}"
      if forbidden.contains n then
        throwError "Deferred K01/K06/B04 dependency {n}"
      if let .axiomInfo _ := info then
        if !foundation.contains n then
          throwError "Non-foundational axiom {n}"
      if let some idx := env.getModuleIdxFor? n then
        if linked.contains modules[idx]! then
          throwError "Scaffold or native prefix declaration used: {n}"
      let deps := info.getUsedConstantsAsSet
      if deps.contains `sorryAx then
        throwError "Dependency on an admitted declaration {n}"
      todo := deps.toList ++ todo
  logInfo m!"INTAKE_AUDIT_PASS {audited.length} modules; {roots.length} root declarations; {seen.size} total dependencies; standard axioms only; no K01/K06/B04"
