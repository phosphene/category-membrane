import Plausible
import Membrane.Core
import Membrane.Probe.Elab

namespace Membrane.Test.Properties

open Plausible
open Membrane
open Membrane.Probe

/-- Generator for a bounded list of Nat identifiers converted to String. -/
instance : Arbitrary CategorySpec where
  arbitrary := do
    let ⟨nObjs, _⟩ ← Gen.chooseNatLt 0 5 (by omega)
    let objs := (List.range nObjs).map (fun i => s!"X{i}")
    return ⟨"AutoCat", objs, []⟩

instance : Shrinkable CategorySpec where
  shrink cat :=
    if cat.objects.isEmpty then []
    else [⟨cat.name, [], []⟩]

/-- Property: Any CategorySpec with no arrows always audits with exactly 1 diagnostic. -/
def prop_empty_arrows_always_single_diag (cat : CategorySpec) : Bool :=
  let diags := auditCategorySpec ⟨cat.name, cat.objects, []⟩
  diags.length == 1

/-- Property: For any category with empty arrows, missing comp is never triggered. -/
def prop_empty_arrows_never_missing_comp (cat : CategorySpec) : Bool :=
  let diags := auditCategorySpec ⟨cat.name, cat.objects, []⟩
  !diags.any (fun d => d.code == DiagnosticCode.ladderMissingComp)

end Membrane.Test.Properties
