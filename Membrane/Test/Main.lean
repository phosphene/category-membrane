import Plausible
import Membrane
import Membrane.Core
import Membrane.Test.Audit.Hygiene
import Membrane.Test.Audit.ModuleGraph
import Membrane.Test.Audit.Axioms
import Membrane.Test.Audit.Lint
import Membrane.Test.Audit.Syntax
import Membrane.Test.Ingress.Basic
import Membrane.Test.Ingress.RoundTrip
import Membrane.Test.Probe.Basic
import Membrane.Test.Probe.DiagnosticMatrix
import Membrane.Test.Properties.PlausibleProps
import Membrane.Test.Properties.Falsification
import Membrane.Test.Snapshots.Flackian
import Membrane.Test.CLI.Subprocess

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
  IO.println "=== PHOSPHENE CATEGORY MEMBRANE PRODUCTION DFT SUITE     ==="
  IO.println "============================================================"

  IO.println "=== [Layer 1a] Source Hygiene & Micro-Module Cap (<= 90 lines) ==="
  let hRes ← Membrane.Test.Audit.runAudit
  if hRes != 0 then return hRes

  IO.println "=== [Layer 1b] Module Graph & Core Isolation Audit ==="
  Membrane.Test.Audit.runModuleGraphAudit

  IO.println "=== [Layer 1c] Kernel Axioms & Computability (Zero sorryAx, 0 noncomputable) ==="
  Membrane.Test.Audit.auditMembraneAxioms

  IO.println "=== [Layer 1d] Static Linters & Scoped Syntax Isolation ==="
  Membrane.Test.Audit.runSyntaxAudit

  IO.println "=== [Layer 2a] Anamorphic Ingress Contract Unit Suite ==="
  Membrane.Test.Ingress.runIngressTests

  IO.println "=== [Layer 2b] Round-Trip Idempotence & Adversarial Ingress Safety ==="
  Membrane.Test.Ingress.runRoundTripTests

  IO.println "=== [Layer 3a] Elaboration Probe & Diagnostic Logic Suite ==="
  Membrane.Test.Probe.runProbeTests

  IO.println "=== [Layer 3b] Complete Diagnostic Trigger / Clear Matrix ==="
  Membrane.Test.Probe.runDiagnosticMatrixTests

  IO.println "=== [Layer 4a] Plausible Randomized Property Testing (100 samples) ==="
  let p1 ← checkProp "prop_empty_arrows_always_single_diag"
    (∀ (cat : CategorySpec), prop_empty_arrows_always_single_diag cat = true)
  if !p1 then return 1

  let p2 ← checkProp "prop_empty_arrows_never_missing_comp"
    (∀ (cat : CategorySpec), prop_empty_arrows_never_missing_comp cat = true)
  if !p2 then return 1

  IO.println "=== [Layer 4b] Mutation & Falsification Suite ==="
  Membrane.Test.Properties.runFalsificationSuite

  IO.println "=== [Layer 5] End-to-End Golden Protocol Snapshot Suite ==="
  Membrane.Test.Snapshots.runSnapshotTests

  IO.println "=== [Layer 6] Subprocess CLI Execution & Stream Pipe Integration ==="
  Membrane.Test.CLI.runSubprocessTests

  IO.println "============================================================"
  IO.println "=== ALL PHOSPHENE CATEGORY MEMBRANE DFT LAYERS PASSED    ==="
  IO.println "============================================================"
  return 0
