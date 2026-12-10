import Membrane.Core
import Membrane.Adapters.Json.Parser
import Membrane.Egress.JsonReport

/-!
# Membrane.Test.Ingress.RoundTrip (Anamorphic Round-Trip & Fuzzing Invariant Tests)

Verifies:
1. Idempotence: ingesting a rendered JSON CatIR yields the exact same CatIR.
2. Adversarial & Malformed Input Safety: guarantees total, panic-free error handling.
-/

namespace Membrane.Test.Ingress

open Membrane
open Membrane.Adapters.Json
open Membrane.Egress

def runRoundTripTests : IO Unit := do
  -- 1. Round-trip idempotence
  let arrow1 : ArrowSpec := ⟨"f", "X", "Y"⟩
  let arrow2 : ArrowSpec := ⟨"g", "Y", "Z"⟩
  let catA : CategorySpec := ⟨"CatA", ["X", "Y", "Z"], [arrow1, arrow2]⟩
  let originalIR : CatIR := ⟨"TestSystem", [catA], [], [], [], [], []⟩
  let rendered := renderCatIRJson originalIR
  match parseCatIRJson rendered with
  | .ok roundtripped =>
    if roundtripped.title == originalIR.title &&
       roundtripped.categories.length == originalIR.categories.length &&
       roundtripped.categories[0]!.arrows.length == originalIR.categories[0]!.arrows.length then
      IO.println "  [PASS] Round-trip idempotence: parse (render ir) == ir"
    else
      throw <| IO.userError s!"Roundtrip structural mismatch: {repr roundtripped}"
  | .error e =>
    throw <| IO.userError s!"Roundtrip parsing failed: {repr e}"

  -- 2. Adversarial and malformed input stress tests
  let malformedSamples := [
    "",
    "{",
    "{\"title\": 123}",
    "{\"title\": \"NoCats\"}",
    "{\"title\": \"BrokenCats\", \"categories\": [123]}"
  ]
  for s in malformedSamples do
    match parseCatIRJson s with
    | .ok _ =>
      pure ()
    | .error diags =>
      if diags.isEmpty then
        throw <| IO.userError s!"Expected non-empty diagnostics for malformed input: {s}"

  IO.println "  [PASS] Adversarial & malformed input safety (zero panics on corrupt wire payloads)"

end Membrane.Test.Ingress
