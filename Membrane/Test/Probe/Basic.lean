import Membrane.Core
import Membrane.Probe.Elab

namespace Membrane.Test.Probe

open Membrane
open Membrane.Probe

def runProbeTests : IO Unit := do
  -- Test 1: Category with 2 arrows forming a chain without composite generates ladderMissingComp
  let cat : CategorySpec := ⟨"Cat", ["A", "B", "C"], [⟨"f", "A", "B"⟩, ⟨"g", "B", "C"⟩]⟩
  let diags := auditCategorySpec cat
  if diags.any (fun d => d.code == DiagnosticCode.ladderMissingComp) then
    IO.println "  [PASS] Missing composite identified via ladderMissingComp"
  else
    throw <| IO.userError s!"Expected ladderMissingComp, got: {repr diags}"

  -- Test 2: Category with composite present satisfies composition closure
  let cat2 : CategorySpec := ⟨"Cat2", ["A", "B", "C"], [⟨"f", "A", "B"⟩, ⟨"g", "B", "C"⟩, ⟨"h", "A", "C"⟩]⟩
  let diags2 := auditCategorySpec cat2
  if !diags2.any (fun d => d.code == DiagnosticCode.ladderMissingComp) then
    IO.println "  [PASS] Closed composite verified with zero ladderMissingComp"
  else
    throw <| IO.userError s!"Unexpected ladderMissingComp: {repr diags2}"

  -- Test 3: Natural transformation audits
  let nt : NatTransSpec := ⟨"\\eta", "F", "G", []⟩
  let ntDiags := auditNatTransSpec nt
  if ntDiags.any (fun d => d.code == DiagnosticCode.natTransNonNatural) then
    IO.println "  [PASS] Open naturality square flagged via natTransNonNatural"
  else
    throw <| IO.userError s!"Expected natTransNonNatural: {repr ntDiags}"

end Membrane.Test.Probe
