import Membrane.Core
import Membrane.Probe.Elab

/-!
# Membrane.Egress.LaTeXReport (Catamorphic Egress into Pure LaTeX and Natural Language)

Folds verified `CatIR` and `PEA-HYDRATE-*` diagnostics into an intuitive,
clean, zero-Lean LaTeX report suitable for frontier models and human researchers.
-/

namespace Membrane.Egress

open Membrane

/-- Formats a single diagnostic record into LaTeX / Markdown. -/
def formatDiagnostic (d : Diagnostic) : String :=
  let badge := match d.severity with
    | .info    => "**[VERIFIED]**"
    | .warning => "**[OPEN OBLIGATION]**"
    | .error   => "**[STRUCTURAL DEFECT]**"
  s!"- {badge} `{d.code.asString}` for symbol `${d.symbol}$`:\n" ++
  s!"  {d.message}\n" ++
  s!"  *Constructive Guidance:* {d.guidance}"

/-- Synthesizes the full [EXACT HYDRATION REPORT]. -/
def renderReport (ir : CatIR) (diags : List Diagnostic) : String :=
  let header := s!"# [EXACT HYDRATION REPORT]: {ir.title}\n\n"
  let summary := s!"## 1. Extracted Categorical Architecture\n" ++
    s!"- **Categories:** {ir.categories.length}\n" ++
    s!"- **Functors:** {ir.functors.length}\n" ++
    s!"- **Natural Transformations:** {ir.natTrans.length}\n\n"

  let diagSection := if diags.isEmpty then
    "## 2. Invariant Verification\n**All categorical invariants are closed and verified.**\n"
  else
    "## 2. Structural Diagnostics & Open Rungs\n" ++
    String.intercalate "\n\n" (diags.map formatDiagnostic) ++ "\n"

  header ++ summary ++ diagSection

end Membrane.Egress
