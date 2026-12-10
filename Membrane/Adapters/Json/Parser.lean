import Lean
import Membrane.Core
import Membrane.Ingress.Project

/-!
# Membrane.Adapters.Json.Parser (Canonical JSON Wire Format Ingress)

Provides structured, programmatic JSON ingress for external agents and tools.
-/

namespace Membrane.Adapters.Json

open Lean
open Membrane

def parseCategoryJson (j : Json) : Except String CategorySpec := do
  let name ← j.getObjValAs? String "name"
  let objsJson ← j.getObjVal? "objects"
  let objs ← objsJson.getArr?
  let objects ← objs.mapM (fun x => x.getStr?)
  let arrowsJson ← j.getObjVal? "arrows"
  let arrs ← arrowsJson.getArr?
  let arrows ← arrs.mapM fun a => do
    let an ← a.getObjValAs? String "name"
    let asrc ← a.getObjValAs? String "src"
    let atgt ← a.getObjValAs? String "tgt"
    return ⟨an, asrc, atgt⟩
  return ⟨name, objects.toList, arrows.toList⟩

def parseCatIRJson (s : String) : Except (List Diagnostic) CatIR := do
  match Json.parse s with
  | .error e =>
    .error [⟨.parseSyntaxError, .error, "JSON", s!"JSON parse error: {e}", "Verify valid JSON syntax."⟩]
  | .ok j =>
    match j.getObjValAs? String "title" with
    | .error e =>
      .error [⟨.parseSyntaxError, .error, "JSON", s!"Missing title: {e}", "Top-level object must have 'title'."⟩]
    | .ok title =>
      let cats := match j.getObjVal? "categories" with
        | .ok (.arr arr) => arr.filterMap (fun c => (parseCategoryJson c).toOption) |>.toList
        | _ => []
      .ok ⟨title, cats, [], [], [], [], []⟩

end Membrane.Adapters.Json
