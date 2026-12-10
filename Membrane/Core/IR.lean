import Membrane.Core.Diagnostic

/-!
# Membrane.Core.IR (Abstract Categorical Intermediate Representation)

Abstract, wire-format-agnostic IR representing categorical sketches:
categories, objects, morphisms, functors, natural transformations,
diagrams, dual covenants, roof/floor spans, and monoidal structures.
-/

namespace Membrane

/-- Morphism arrow descriptor in a sketch. -/
structure ArrowSpec where
  name : String
  src : String
  tgt : String
  deriving Repr, BEq, Inhabited

/-- Category specification in a sketch. -/
structure CategorySpec where
  name : String
  objects : List String
  arrows : List ArrowSpec
  deriving Repr, BEq, Inhabited

/-- Functor specification between categories. -/
structure FunctorSpec where
  name : String
  srcCat : String
  tgtCat : String
  objMap : List (String × String) := []
  arrowMap : List (String × String) := []
  deriving Repr, BEq, Inhabited

/-- Natural transformation specification between two functors. -/
structure NatTransSpec where
  name : String
  srcFunctor : String
  tgtFunctor : String
  components : List (String × String) := []
  deriving Repr, BEq, Inhabited

/-- Commuting diagram / triangle / square specification. -/
inductive DiagramType where
  | triangle
  | square
  | polygon (n : Nat)
  deriving Repr, BEq, Inhabited

structure DiagramSpec where
  name : String
  diagType : DiagramType
  pathA : List String
  pathB : List String
  isAsymptotic : Bool := false
  defectSymbol : Option String := none
  deriving Repr, BEq, Inhabited

/-- Dual universal covenant specification (e.g. ker vs coker, or Coim vs Im). -/
structure DualCovenantSpec where
  name : String
  ambientCategory : String
  subobjectVertex : String
  quotientVertex : String
  mediatorArrow : String
  isIsoClaimed : Bool
  deriving Repr, BEq, Inhabited

/-- Monoidal structure specification. -/
structure MonoidalSpec where
  catName : String
  tensorSymbol : String
  unitSymbol : String
  associatorSymbol : Option String := none
  leftUnitorSymbol : Option String := none
  rightUnitorSymbol : Option String := none
  braidingSymbol : Option String := none
  deriving Repr, BEq, Inhabited

/-- The top-level abstract categorical sketch IR. -/
structure CatIR where
  title : String
  categories : List CategorySpec := []
  functors : List FunctorSpec := []
  natTrans : List NatTransSpec := []
  diagrams : List DiagramSpec := []
  covenants : List DualCovenantSpec := []
  monoidals : List MonoidalSpec := []
  deriving Repr, BEq, Inhabited

end Membrane
