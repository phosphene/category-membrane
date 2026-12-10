import Membrane.Core
import Membrane.Cli.Protocol

namespace Membrane.Test.Snapshots

open Membrane
open Membrane.Cli

def runSnapshotTests : IO Unit := do
  -- Snapshot 1: Flackian downward causation sketch
  let sketch := "Category \\mathcal{M}\n" ++
                "$f : m_1 \\to m_2$\n" ++
                "$g : m_2 \\to m_3$\n" ++
                "Functor G : \\mathcal{M} \\to \\mathcal{S}\n" ++
                "Natural transformation:\n" ++
                "$\\eta : \\text{Id} \\Rightarrow G$\n"

  let (code, report) := handleRequest ["hydrate-latex"] sketch
  if code != 0 then
    throw <| IO.userError s!"hydrate-latex failed: {report}"

  if !report.contains "[EXACT HYDRATION REPORT]" then
    throw <| IO.userError s!"Missing report header: {report}"

  if !report.contains "PEA-HYDRATE-001-LADDER-SATISFIED" then
    throw <| IO.userError s!"Expected ladder satisfied diagnostic: {report}"

  if !report.contains "PEA-HYDRATE-002-LADDER-MISSING-COMP" then
    throw <| IO.userError s!"Expected missing composite diagnostic: {report}"

  if !report.contains "PEA-HYDRATE-020-NAT-TRANS-NON-NATURAL" then
    throw <| IO.userError s!"Expected nat trans diagnostic: {report}"

  IO.println "  [PASS] Flackian downward causation end-to-end hydration snapshot"

end Membrane.Test.Snapshots
