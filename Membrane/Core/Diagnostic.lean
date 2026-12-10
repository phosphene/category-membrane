import Lean

/-!
# Membrane.Core.Diagnostic (Diagnostic Severity, PEA-HYDRATE Codes & Diagnostic Records)

Every observation, unclosed mediator, or ladder gap is captured in a structured
diagnostic record with a deterministic `PEA-HYDRATE-*` code.
-/

namespace Membrane

/-- Diagnostic severity level. -/
inductive Severity where
  | info
  | warning
  | error
  deriving Repr, BEq, DecidableEq, Inhabited

/-- Deterministic PEA-HYDRATE error/warning/info diagnostic codes. -/
inductive DiagnosticCode where
  | ladderSatisfied
  | ladderMissingComp
  | ladderMissingId
  | ladderMissingAssoc
  | ladderMissingCategory
  | functorMissingAction
  | functorMissingPreservation
  | natTransNonNatural
  | natTransChoiceDependent
  | dualCovenantUnverifiedIso
  | roofFloorUnclosedMediator
  | defectNonTrivial
  | monoidalMissingAssociator
  | monoidalMissingUnitors
  | monoidalCoherenceFailed
  | finiteModelCounterexample
  | parseSyntaxError
  deriving Repr, BEq, DecidableEq, Inhabited

def DiagnosticCode.asString : DiagnosticCode → String
  | .ladderSatisfied            => "PEA-HYDRATE-001-LADDER-SATISFIED"
  | .ladderMissingComp          => "PEA-HYDRATE-002-LADDER-MISSING-COMP"
  | .ladderMissingId            => "PEA-HYDRATE-003-LADDER-MISSING-ID"
  | .ladderMissingAssoc         => "PEA-HYDRATE-004-LADDER-MISSING-ASSOC"
  | .ladderMissingCategory      => "PEA-HYDRATE-005-LADDER-MISSING-CAT"
  | .functorMissingAction       => "PEA-HYDRATE-010-FUNCTOR-MISSING-ACTION"
  | .functorMissingPreservation => "PEA-HYDRATE-011-FUNCTOR-MISSING-LAWS"
  | .natTransNonNatural         => "PEA-HYDRATE-020-NAT-TRANS-NON-NATURAL"
  | .natTransChoiceDependent    => "PEA-HYDRATE-021-NAT-CHOICE-DEPENDENT"
  | .dualCovenantUnverifiedIso  => "PEA-HYDRATE-030-DUAL-COVENANT-UNVERIFIED-ISO"
  | .roofFloorUnclosedMediator  => "PEA-HYDRATE-040-ROOF-FLOOR-UNCLOSED-MEDIATOR"
  | .defectNonTrivial           => "PEA-HYDRATE-041-DEFECT-NON-TRIVIAL"
  | .monoidalMissingAssociator  => "PEA-HYDRATE-050-MONOIDAL-MISSING-ASSOC"
  | .monoidalMissingUnitors     => "PEA-HYDRATE-051-MONOIDAL-MISSING-UNITORS"
  | .monoidalCoherenceFailed    => "PEA-HYDRATE-052-MONOIDAL-COHERENCE-FAILED"
  | .finiteModelCounterexample  => "PEA-HYDRATE-060-FINITE-MODEL-COUNTEREXAMPLE"
  | .parseSyntaxError           => "PEA-HYDRATE-099-PARSE-SYNTAX-ERROR"

/-- A structured diagnostic record tied back to source symbols. -/
structure Diagnostic where
  code : DiagnosticCode
  severity : Severity
  symbol : String
  message : String
  guidance : String
  deriving Repr, BEq, Inhabited

end Membrane
