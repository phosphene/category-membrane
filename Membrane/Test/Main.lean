import Plausible
import Membrane
import Membrane.Core
import Membrane.Test.Audit.Hygiene
import Membrane.Test.Audit.Axioms
import Membrane.Test.Audit.ModuleGraph
import Membrane.Test.Ingress.Basic
import Membrane.Test.Probe.Basic
import Membrane.Test.Properties.PlausibleProps
import Membrane.Test.Snapshots.Flackian

open Plausible
open Plausible.Decorations
open Membrane
open Membrane.Test.Properties

private def checkProp (label : String) (p : Prop)
    (p' : Decorations.DecorationsOf p := by mk_decorations)
    [Testable p'] : IO Bool := do
  let res ← Testable.checkIO p' { numInst := 100 }
  match res with
  | .success _ =>
      IO.println s!"  [PASS] {label}"
      return true
  | .gaveUp n =>
      IO.eprintln s!"  [FAIL] {label}: gave up after {n} discarded samples"
      return false
  | .failure _ xs _ =>
      IO.eprintln s!"  [FAIL] {label}: counterexample found: {xs}"
      return false

def main : IO UInt32 := do
  IO.println "============================================================"
  IO.println "=== PHOSPHENE CATEGORY MEMBRANE DFT TEST SUITE           ==="
  IO.println "============================================================"

  IO.println "=== [Layer 1] Source Hygiene & Encoding Audit ==="
  let hRes ← Membrane.Test.Audit.runAudit
  if hRes != 0 then return hRes

  IO.println "=== [Layer 2] Module Graph & Core Isolation Audit ==="
  Membrane.Test.Audit.runModuleGraphAudit

  IO.println "=== [Layer 3] Kernel Axioms Audit (Zero sorryAx) ==="
  Membrane.Test.Audit.auditMembraneAxioms

  IO.println "=== [Layer 4] Anamorphic Ingress Contract Unit Suite ==="
  Membrane.Test.Ingress.runIngressTests

  IO.println "=== [Layer 5] Elaboration Probe & Diagnostic Logic Suite ==="
  Membrane.Test.Probe.runProbeTests

  IO.println "=== [Layer 6] Plausible Property-Based Testing Suite ==="
  let p1 ← checkProp "prop_empty_arrows_always_single_diag (100 samples)"
    (∀ (cat : CategorySpec), prop_empty_arrows_always_single_diag cat = true)
  if !p1 then return 1

  let p2 ← checkProp "prop_empty_arrows_never_missing_comp (100 samples)"
    (∀ (cat : CategorySpec), prop_empty_arrows_never_missing_comp cat = true)
  if !p2 then return 1

  IO.println "=== [Layer 7] End-to-End Pure Protocol Snapshot Suite ==="
  Membrane.Test.Snapshots.runSnapshotTests

  IO.println "============================================================"
  IO.println "=== ALL CATEGORY MEMBRANE DFT TEST LAYERS PASSED         ==="
  IO.println "============================================================"
  return 0
