import Lean

namespace Membrane.Test.Audit

open Lean

private def hasAnyPrefix (modName : Name) (prefixes : List Name) : Bool :=
  prefixes.any fun p => p.isPrefixOf modName

private def checkForbiddenImports (label : String) (roots : Array Name)
    (forbiddenPrefixes : List Name) : IO Unit := do
  initSearchPath (← findSysroot)
  let imports := roots.map fun m => { module := m : Import }
  let env ← importModules imports {}
  let mut violations : List Name := []
  for modName in env.allImportedModuleNames do
    if hasAnyPrefix modName forbiddenPrefixes then
      violations := modName :: violations
  if !violations.isEmpty then
    let errs := violations.map fun m => s!"    - forbidden import `{m}`"
    throw <| IO.userError s!"[MODULE GRAPH FAIL] {label}:\n{String.intercalate "\n" errs}"
  IO.println s!"  [PASS] ModuleGraph ({label}): audited {env.allImportedModuleNames.size} transitive imports."

/-- Audit isolation: Core Membrane modules must NOT import Cli or Test. -/
def auditCoreIsolation : IO Unit := do
  let coreRoots : Array Name := #[
    `Membrane.Core,
    `Membrane.Core.Diagnostic,
    `Membrane.Core.IR,
    `Membrane.Core.Ladder,
    `Membrane.Core.String
  ]
  let forbidden : List Name := [`Membrane.Cli, `Membrane.Test]
  checkForbiddenImports "Membrane Core Isolation" coreRoots forbidden

def runModuleGraphAudit : IO Unit := do
  auditCoreIsolation

end Membrane.Test.Audit
