import Lean
import Membrane.Core
import Membrane.Adapters.Json.Parser

/-!
# Membrane.Egress.JsonReport (Canonical JSON Egress)

Serializes a `CatIR` and its `Diagnostic` records into canonical JSON.
-/

namespace Membrane.Egress

open Lean
open Membrane

def categoryToJson (cat : CategorySpec) : Json :=
  let arrowsJson := cat.arrows.map fun a =>
    Json.mkObj [("name", Json.str a.name), ("src", Json.str a.src), ("tgt", Json.str a.tgt)]
  let objsJson := cat.objects.map Json.str
  Json.mkObj [
    ("name", Json.str cat.name),
    ("objects", Json.arr objsJson.toArray),
    ("arrows", Json.arr arrowsJson.toArray)
  ]

def catIRToJson (ir : CatIR) : Json :=
  let catsJson := ir.categories.map categoryToJson
  Json.mkObj [
    ("title", Json.str ir.title),
    ("categories", Json.arr catsJson.toArray)
  ]

def renderCatIRJson (ir : CatIR) : String :=
  (catIRToJson ir).compress

end Membrane.Egress
