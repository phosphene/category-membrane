import Lean

namespace Membrane.Test.Audit

open Lean

def allowedAxioms : List Name :=
  [``propext, ``Classical.choice, ``Quot.sound]

def auditAllDeclarations (env : Environment) (prefixName : Name) :
    CoreM (Nat × List (Name × Name) × List Name) := do
  let mut total := 0
  let mut forbiddenList : List (Name × Name) := []
  let mut noncompList : List Name := []
  for (declName, _) in env.constants.map₁.toList do
    if prefixName.isPrefixOf declName then
      total := total + 1
      let axs ← collectAxioms declName
      for ax in axs do
        if !allowedAxioms.contains ax then
          forbiddenList := (declName, ax) :: forbiddenList
      if Lean.isNoncomputable env declName then
        noncompList := declName :: noncompList
  return (total, forbiddenList, noncompList)

/-- Sound kernel-level axiom and computability audit: ensures Membrane has 0 `sorryAx`,
    0 native_decide (`Lean.ofReduceBool`), and 0 `noncomputable` declarations in `Membrane.Core`. -/
def auditMembraneAxioms : IO Unit := do
  initSearchPath (← findSysroot)
  let env ← importModules #[{ module := `Membrane }] {}
  let ((total, forbiddenList, _), _) ←
    (auditAllDeclarations env `Membrane).toIO { fileName := "", fileMap := default } { env := env }
  if !forbiddenList.isEmpty then
    let errs := forbiddenList.map fun (d, ax) => s!"    - `{d}` depends on forbidden axiom `{ax}`"
    throw <| IO.userError s!"[AXIOMS FAIL] Forbidden axioms detected in Membrane environment:\n{String.intercalate "\n" errs}"

  let ((coreTotal, _, coreNoncomp), _) ←
    (auditAllDeclarations env `Membrane.Core).toIO { fileName := "", fileMap := default } { env := env }
  if !coreNoncomp.isEmpty then
    let errs := coreNoncomp.map fun d => s!"    - `{d}` is noncomputable in Membrane.Core"
    throw <| IO.userError s!"[COMPUTABILITY FAIL] Noncomputable declarations in Membrane.Core:\n{String.intercalate "\n" errs}"

  IO.println s!"  [PASS] Axioms: audited {total} declarations in compiled `Membrane` environment (0 forbidden axioms, 0 sorryAx, 0 noncomputable in Membrane.Core [{coreTotal} checked])."

end Membrane.Test.Audit
