import Membrane.Core.Diagnostic
import Membrane.Core.IR

/-!
# Membrane.Core.Ladder (The Atomic Primitive Ladder)

Defines the progressive rungs of categorical and functorial structure:
1. ObjectQuiver: Objects and arrows only.
2. HasIdQuiver: Quiver equipped with identities.
3. HasCompQuiver: Quiver equipped with composition.
4. SemicategoryRung: Associativity holds.
5. CategoryRung: Identity and associativity laws hold (full Category).
-/

namespace Membrane

inductive CategoryRung where
  | rawQuiver
  | withId
  | withComp
  | semicategory
  | fullCategory
  deriving Repr, BEq, DecidableEq, Inhabited

def CategoryRung.asString : CategoryRung → String
  | .rawQuiver     => "Quiver (Objects & Arrows)"
  | .withId        => "Quiver + HasId"
  | .withComp      => "Quiver + HasComp"
  | .semicategory  => "Semicategory (Associative Composition)"
  | .fullCategory  => "Category (Unital & Associative)"

inductive FunctorRung where
  | prefunctor
  | semifunctor
  | fullFunctor
  deriving Repr, BEq, DecidableEq, Inhabited

def FunctorRung.asString : FunctorRung → String
  | .prefunctor  => "Prefunctor (Object & Morphism Mapping)"
  | .semifunctor => "Semifunctor (Preserves Composition)"
  | .fullFunctor => "Functor (Preserves Identities & Composition)"

inductive NatTransRung where
  | familyOfMorphisms
  | naturalTransformation
  | naturalIsomorphism
  deriving Repr, BEq, DecidableEq, Inhabited

def NatTransRung.asString : NatTransRung → String
  | .familyOfMorphisms      => "Component Morphism Family"
  | .naturalTransformation  => "Natural Transformation (Commuting Naturality Square)"
  | .naturalIsomorphism     => "Natural Isomorphism (Invertible Components)"

end Membrane
