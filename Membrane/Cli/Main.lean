import Membrane.Cli.Protocol

/-!
# Membrane.Cli.Main (IO Stdio Framing Entrypoint)

Minimal IO boundary forwarding stdio to the pure `handleRequest` kernel.
-/

def main (args : List String) : IO UInt32 := do
  let input ← (← IO.getStdin).readToEnd
  let (code, output) := Membrane.Cli.handleRequest args input
  if code == 0 then
    (← IO.getStdout).putStr output
  else
    (← IO.getStderr).putStr output
  return code
