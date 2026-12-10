import Membrane.Cli.Protocol

/-!
# Membrane.Test.CLI.Subprocess (Subprocess CLI Integration & Determinism)

Tests:
1. Determinism: byte-for-byte identical output across repeated invocations.
2. Real subprocess execution of `category-cli` via `IO.Process.output`.
-/

namespace Membrane.Test.CLI

open Membrane
open Membrane.Cli

def runSubprocessTests : IO Unit := do
  -- 1. Byte-for-byte determinism test
  let input := "Category C\n$f : A \\to B$\n$g : B \\to C$\n"
  let (code1, out1) := handleRequest ["hydrate-latex"] input
  let (code2, out2) := handleRequest ["hydrate-latex"] input
  if code1 != code2 || out1 != out2 then
    throw <| IO.userError "Non-deterministic output detected in handleRequest!"
  IO.println "  [PASS] CLI determinism: byte-for-byte output identity across repeated runs"

  -- 2. Real subprocess execution
  let exePath := ".lake/build/bin/category-cli"
  let proc ← IO.Process.output {
    cmd := exePath,
    args := #["version"]
  }
  if proc.exitCode != 0 || !proc.stdout.contains "category-cli v0.1.0" then
    throw <| IO.userError s!"Subprocess category-cli version failed: {proc.stderr}"
  IO.println "  [PASS] Subprocess execution: `category-cli version` over OS process boundary"

  -- 3. Stdin/stdout pipe execution over OS boundary
  let child ← IO.Process.spawn {
    cmd := exePath,
    args := #["hydrate-latex"],
    stdin := .piped,
    stdout := .piped,
    stderr := .piped
  }
  let (stdin, child) ← child.takeStdin
  stdin.putStr input
  stdin.flush
  let stdout ← child.stdout.readToEnd
  let exitCode ← child.wait
  if exitCode != 0 || !stdout.contains "[EXACT HYDRATION REPORT]" then
    throw <| IO.userError s!"Subprocess category-cli hydrate-latex pipe failed (exit code {exitCode}): {stdout}"
  IO.println "  [PASS] Subprocess pipe: real stdin/stdout stream over OS process boundary"

end Membrane.Test.CLI
