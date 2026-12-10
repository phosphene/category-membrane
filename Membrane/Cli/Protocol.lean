import Membrane.Core
import Membrane.Adapters.LaTeX.Parser
import Membrane.Adapters.Json.Parser
import Membrane.Probe.Elab
import Membrane.Egress.LaTeXReport

/-!
# Membrane.Cli.Protocol (Pure Functional CLI Protocol Kernel)

Decomplects the CLI command handler from `IO` stdio framing.
Executes purely inside Lean with zero side effects.
-/

namespace Membrane.Cli

open Membrane
open Membrane.Adapters.LaTeX
open Membrane.Probe
open Membrane.Egress

/-- Pure request handler: parses input arguments and payload, returns exit code and output string. -/
def handleRequest (args : List String) (input : String) : (UInt32 × String) :=
  match args with
  | ["--help"] | ["-h"] =>
    (0, "category-cli: General-purpose category theory membrane for Exact and Monoidal\n\n" ++
        "Commands:\n" ++
        "  hydrate-latex  : Ingests an NL + LaTeX sketch and emits a hydration report\n" ++
        "  hydrate-json   : Ingests a JSON CatIR sketch and emits a hydration report\n" ++
        "  version        : Displays membrane version\n")
  | ["version"] =>
    (0, "category-cli v0.1.0 (phosphene/category-membrane)\n")
  | ["hydrate-latex"] =>
    match parseSketch input with
    | .error errs =>
      let report := String.intercalate "\n" (errs.map formatDiagnostic)
      (1, s!"[ERROR: Ingress Failed]\n{report}\n")
    | .ok ir =>
      let diags := auditCatIR ir
      (0, renderReport ir diags)
  | ["hydrate-json"] =>
    match Adapters.Json.parseCatIRJson input with
    | .error errs =>
      let report := String.intercalate "\n" (errs.map formatDiagnostic)
      (1, s!"[ERROR: JSON Ingress Failed]\n{report}\n")
    | .ok ir =>
      let diags := auditCatIR ir
      (0, renderReport ir diags)
  | _ =>
    (1, "Unknown command. Run 'category-cli --help' for usage.\n")

end Membrane.Cli
