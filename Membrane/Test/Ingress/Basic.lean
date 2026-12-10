import Membrane.Core
import Membrane.Adapters.LaTeX.Parser
import Membrane.Adapters.Json.Parser

namespace Membrane.Test.Ingress

open Membrane
open Membrane.Adapters.LaTeX
open Membrane.Adapters.Json

def runIngressTests : IO Unit := do
  -- Test 1: Single arrow extraction
  match parseArrowLine "f : X \\to Y" with
  | some ⟨"f", "X", "Y"⟩ => IO.println "  [PASS] parseArrowLine LaTeX \\to"
  | other => throw <| IO.userError s!"Expected f:X->Y, got {repr other}"

  -- Test 2: NatTrans extraction
  match parseNatTransLine "\\eta : F \\Rightarrow G" with
  | some ⟨"\\eta", "F", "G", _⟩ => IO.println "  [PASS] parseNatTransLine LaTeX \\Rightarrow"
  | other => throw <| IO.userError s!"Expected eta:F=>G, got {repr other}"

  -- Test 3: Multi-line LaTeX sketch parse
  let sketch := "Category M\n$f : A \\to B$\n$g : B \\to C$\n$\\mu : G \\Rightarrow H$\n"
  match parseSketch sketch with
  | .ok ir =>
    if ir.categories.length == 1 && ir.categories[0]!.arrows.length == 2 && ir.natTrans.length == 1 then
      IO.println "  [PASS] parseSketch multi-line ingress"
    else
      throw <| IO.userError s!"parseSketch extracted unexpected structure: {repr ir}"
  | .error e =>
    throw <| IO.userError s!"parseSketch failed with error: {repr e}"

  -- Test 4: JSON Ingress
  let jsonStr := "{\"title\": \"CatT\", \"categories\": [{\"name\": \"C1\", \"objects\": [\"A\", \"B\"], \"arrows\": [{\"name\": \"f\", \"src\": \"A\", \"tgt\": \"B\"}]}]}"
  match parseCatIRJson jsonStr with
  | .ok ir =>
    if ir.title == "CatT" && ir.categories.length == 1 then
      IO.println "  [PASS] parseCatIRJson valid payload"
    else
      throw <| IO.userError s!"parseCatIRJson unexpected ir: {repr ir}"
  | .error e =>
    throw <| IO.userError s!"parseCatIRJson failed: {repr e}"

end Membrane.Test.Ingress
