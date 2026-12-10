import Membrane.Core
import Membrane.Cli.Protocol

/-!
# Membrane.Test.Main (Test Driver and Snapshot Suite)

Tests pure protocol dispatch and LaTeX/JSON ingress roundtrips.
-/

def testHelp : IO Unit := do
  let (code, out) := Membrane.Cli.handleRequest ["--help"] ""
  if code != 0 || !out.contains "category-cli" then
    throw <| IO.userError s!"Help test failed: {out}"

def testLatexIngress : IO Unit := do
  let sketch := "Consider a micro-dynamics category $\\mathcal{M}$ with objects $m_1, m_2, m_3$:\n" ++
                "$f : m_1 \\to m_2$\n" ++
                "$g : m_2 \\to m_3$\n" ++
                "Tuning natural transformation:\n" ++
                "$\\eta : F \\Rightarrow G$\n"
  let (code, report) := Membrane.Cli.handleRequest ["hydrate-latex"] sketch
  if code != 0 then
    throw <| IO.userError s!"LaTeX hydration failed: {report}"
  if !report.contains "PEA-HYDRATE-001-LADDER-SATISFIED" then
    throw <| IO.userError s!"Expected ladder satisfied diagnostic: {report}"
  if !report.contains "PEA-HYDRATE-002-LADDER-MISSING-COMP" then
    throw <| IO.userError s!"Expected missing composition diagnostic: {report}"
  if !report.contains "PEA-HYDRATE-020-NAT-TRANS-NON-NATURAL" then
    throw <| IO.userError s!"Expected non-natural diagnostic: {report}"

def main : IO UInt32 := do
  IO.println "=== Running category-membrane Test Suite ==="
  testHelp
  IO.println "  [PASS] CLI Help Protocol"
  testLatexIngress
  IO.println "  [PASS] LaTeX Ingress & Probe Verification"
  IO.println "=== ALL CATEGORY MEMBRANE TESTS PASSED ==="
  return 0
