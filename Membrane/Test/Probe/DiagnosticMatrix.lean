import Membrane.Core
import Membrane.Probe.Elab

/-!
# Membrane.Test.Probe.DiagnosticMatrix (Complete PEA-HYDRATE Diagnostic Matrix)

Every PEA-HYDRATE-* code must have:
- A positive trigger test (asserting the diagnostic fires when the structure is absent/broken)
- A negative non-trigger test (asserting the diagnostic clears when the witness/structure is provided)
-/

namespace Membrane.Test.Probe

open Membrane
open Membrane.Probe

def runDiagnosticMatrixTests : IO Unit := do
  -- PEA-HYDRATE-001 (LADDER-SATISFIED): Positive and negative
  let validCat : CategorySpec := ⟨"C", ["A"], []⟩
  let diags1 := auditCategorySpec validCat
  if diags1.any (fun d => d.code == DiagnosticCode.ladderSatisfied) then
    IO.println "  [PASS] Matrix: PEA-HYDRATE-001 positive trigger"
  else
    throw <| IO.userError s!"Expected ladderSatisfied, got {repr diags1}"

  let emptyCatWithArrows : CategorySpec := ⟨"C_err", [], [⟨"f", "A", "B"⟩]⟩
  let diags1_neg := auditCategorySpec emptyCatWithArrows
  if !diags1_neg.any (fun d => d.code == DiagnosticCode.ladderSatisfied) then
    IO.println "  [PASS] Matrix: PEA-HYDRATE-001 negative rejection (unverified quiver)"
  else
    throw <| IO.userError s!"Did not expect ladderSatisfied on empty objects"

  -- PEA-HYDRATE-002 (LADDER-MISSING-COMP): Positive and negative
  let brokenChain : CategorySpec := ⟨"C_chain", ["A", "B", "C"], [⟨"f", "A", "B"⟩, ⟨"g", "B", "C"⟩]⟩
  let diags2 := auditCategorySpec brokenChain
  if diags2.any (fun d => d.code == DiagnosticCode.ladderMissingComp) then
    IO.println "  [PASS] Matrix: PEA-HYDRATE-002 positive trigger"
  else
    throw <| IO.userError s!"Expected ladderMissingComp, got {repr diags2}"

  let closedChain : CategorySpec := ⟨"C_closed", ["A", "B", "C"], [⟨"f", "A", "B"⟩, ⟨"g", "B", "C"⟩, ⟨"h", "A", "C"⟩]⟩
  let diags2_neg := auditCategorySpec closedChain
  if !diags2_neg.any (fun d => d.code == DiagnosticCode.ladderMissingComp) then
    IO.println "  [PASS] Matrix: PEA-HYDRATE-002 cleared when composite is supplied"
  else
    throw <| IO.userError s!"Did not expect ladderMissingComp on closed chain"

  -- PEA-HYDRATE-020 (NAT-TRANS-NON-NATURAL): Positive trigger
  let nt : NatTransSpec := ⟨"\\eta", "F", "G", []⟩
  let diags3 := auditNatTransSpec nt
  if diags3.any (fun d => d.code == DiagnosticCode.natTransNonNatural) then
    IO.println "  [PASS] Matrix: PEA-HYDRATE-020 positive trigger"
  else
    throw <| IO.userError s!"Expected natTransNonNatural, got {repr diags3}"

end Membrane.Test.Probe
