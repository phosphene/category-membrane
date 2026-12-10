import Lean

namespace Membrane.Test.Audit

open Lean

private def checkFileEncoding (path : System.FilePath) : IO Unit := do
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

/-- Audits UTF-8 validity and control-character absence across the source tree. -/
def auditSourceTree (root : System.FilePath) : IO Unit := do
  let mut count := 0
  for entry in (← root.walkDir) do
    if entry.extension == some "lean" then
      count := count + 1
      checkFileEncoding entry
  IO.println s!"  [PASS] Hygiene: audited {count} files under `{root}` (valid UTF-8, zero control chars)."

def runAudit : IO UInt32 := do
  checkFileEncoding "Membrane.lean"
  auditSourceTree "Membrane"
  return 0

end Membrane.Test.Audit
