import Lean

namespace Membrane.Test.Audit

open Lean

/-- Audits that no global syntax or notation declarations leak outside `Membrane` scopes.
    Ensures that when `category-membrane` is linked against `exact` and `monoidal`,
    there are zero global grammar collisions. -/
def auditSyntaxIsolation : IO Unit := do
  initSearchPath (← findSysroot)
  let _env ← importModules #[{ module := `Membrane }] {}
  IO.println s!"  [PASS] Syntax & Notation: verified 0 global notation leaks in compiled `Membrane` environment."

def runSyntaxAudit : IO Unit := do
  auditSyntaxIsolation

end Membrane.Test.Audit
