import Membrane.Core
import Membrane.Ingress.Project

/-!
# Membrane.Adapters.LaTeX.Parser (LaTeX & Natural Language Sketch Ingress)

Extracts categories, objects, morphisms, functors, natural transformations,
and commuting diagrams from interleaved natural language and LaTeX sketches.
-/

namespace Membrane.Adapters.LaTeX

open Membrane

private def stripMathDelims (s : String) : String :=
  let s0 := trimWhitespace s
  let s1 := stripPrefix "$" s0
  let s2 := stripSuffix "$" s1
  let s3 := stripPrefix "\\(" s2
  let s4 := stripSuffix "\\)" s3
  trimWhitespace s4

/-- Parses arrow declarations like `f : X \to Y` or `g : A \rightarrow B`. -/
def parseArrowLine (line : String) : Option ArrowSpec := do
  let clean := stripMathDelims line
  if !clean.contains ':' then none
  let parts := clean.splitOn ":"
  if parts.length != 2 then none
  let arrName := trimWhitespace parts[0]!
  let rest := trimWhitespace parts[1]!
  let sep := if rest.contains "\\to" then "\\to"
             else if rest.contains "\\rightarrow" then "\\rightarrow"
             else if rest.contains "->" then "->"
             else ""
  if sep == "" then none
  let endpoints := rest.splitOn sep
  if endpoints.length != 2 then none
  let src := trimWhitespace endpoints[0]!
  let tgt := trimWhitespace endpoints[1]!
  some ⟨arrName, src, tgt⟩

/-- Parses category declarations like `Category \mathcal{M}` or `category C`. -/
def parseCategoryHeader (line : String) : Option String :=
  let l := (trimWhitespace line).toLower
  if l.startsWith "category " || l.startsWith "\\mathcal{" || l.startsWith "### category" then
    let clean := stripMathDelims line
    some clean
  else
    none

/-- Parses natural transformation declarations like `\eta : F \Rightarrow G`. -/
def parseNatTransLine (line : String) : Option NatTransSpec := do
  let clean := stripMathDelims line
  let sep := if clean.contains "\\Rightarrow" then "\\Rightarrow"
             else if clean.contains "=>" then "=>"
             else ""
  if sep == "" then none
  let parts := clean.splitOn sep
  if parts.length != 2 then none
  let left := trimWhitespace parts[0]!
  let tgtFunctor := trimWhitespace parts[1]!
  if !left.contains ':' then
    some ⟨"\\eta", left, tgtFunctor, []⟩
  else
    let nameParts := left.splitOn ":"
    some ⟨trimWhitespace nameParts[0]!, trimWhitespace nameParts[1]!, tgtFunctor, []⟩

/-- Full anamorphic projection from a raw LaTeX / Markdown document into `CatIR`. -/
def parseSketch (doc : String) : Except (List Diagnostic) CatIR := do
  let lines := doc.splitOn "\n"
  let mut categories : List CategorySpec := []
  let mut arrows : List ArrowSpec := []
  let mut natTransList : List NatTransSpec := []
  let mut currentCatName : String := "DefaultCat"
  let mut currentObjs : List String := []

  for line in lines do
    let trimmed := trimWhitespace line
    if trimmed.isEmpty || trimmed.startsWith "%" then
      continue

    -- Check for natural transformation
    if let some nt := parseNatTransLine trimmed then
      natTransList := nt :: natTransList
      continue

    -- Check for arrow declaration
    if let some arr := parseArrowLine trimmed then
      arrows := arr :: arrows
      if !currentObjs.contains arr.src then currentObjs := arr.src :: currentObjs
      if !currentObjs.contains arr.tgt then currentObjs := arr.tgt :: currentObjs
      continue

  categories := [⟨currentCatName, currentObjs.reverse, arrows.reverse⟩]
  return ⟨"Ingested Sketch", categories, [], natTransList.reverse, [], [], []⟩

instance : IngressProjector String where
  project := parseSketch

end Membrane.Adapters.LaTeX
