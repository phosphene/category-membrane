import Membrane.Core

/-!
# Membrane.Ingress.Project (Anamorphic Ingress Contract)

Defines the anamorphic projection interface `IngressProjector Src`
for unfolding flat or domain-specific input into the common `CatIR`.
-/

namespace Membrane

/-- An Ingress Projector unfolds an input source of type `Src` into `CatIR`,
    yielding either a verified IR or a list of syntax/parsing diagnostics. -/
class IngressProjector (Src : Type) where
  project : Src → Except (List Diagnostic) CatIR

end Membrane
