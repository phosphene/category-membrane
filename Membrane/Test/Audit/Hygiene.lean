import Lean

namespace Membrane.Test.Audit

open Lean

/-- Maximum allowed line count for micro-modules under `Membrane/Core/`. -/
def maxCoreModuleLines : Nat := 90

private def checkFileEncoding (path : System.FilePath) (enforceLineCap : Bool) : IO Unit := do
  let bytes ← IO.FS.readBinFile path
  match String.fromUTF8? bytes with
  | none =>
    throw <| IO.userError s!"[HYGIENE FAIL] Invalid UTF-8 sequence in {path}"
  | some text =>
    for c in text.toList do
      let val := c.val.toNat
      if val < 32 && val != 10 && val != 13 && val != 9 then
        throw <| IO.userError
          s!"[HYGIENE FAIL] Stray control character (0x{Nat.toDigits 16 val}) in {path}"
    if enforceLineCap then
      let lineCount := (text.splitOn "\n").length - (if text.endsWith "\n" then 1 else 0)
      if lineCount > maxCoreModuleLines then
        throw <| IO.userError
          s!"[HYGIENE FAIL] {path} exceeds {maxCoreModuleLines} lines ({lineCount} lines)"

/-- Audits UTF-8 validity, control characters, and line caps. -/
def auditSourceTree (root : System.FilePath) (enforceLineCap : Bool) : IO Unit := do
  let mut count := 0
  for entry in (← root.walkDir) do
    if entry.extension == some "lean" then
      count := count + 1
      checkFileEncoding entry enforceLineCap
  let capMsg := if enforceLineCap then s!", all <= {maxCoreModuleLines} lines" else ""
  IO.println s!"  [PASS] Hygiene: audited {count} files under `{root}` (valid UTF-8, zero control chars{capMsg})."

def runAudit : IO UInt32 := do
  checkFileEncoding "Membrane.lean" false
  auditSourceTree "Membrane/Core" true
  auditSourceTree "Membrane" false
  return 0

end Membrane.Test.Audit
