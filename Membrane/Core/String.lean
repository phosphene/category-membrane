/-!
# Membrane.Core.String (String Utility Helpers)

Pure ASCII whitespace trimming and string manipulation helpers
without requiring Batteries or extra imports.
-/

namespace Membrane

/-- Drop leading whitespace characters (spaces, tabs, newlines, carriage returns). -/
def dropLeadingWhitespace (cs : List Char) : List Char :=
  match cs with
  | [] => []
  | c :: rest =>
    if c == ' ' || c == '\t' || c == '\r' || c == '\n' then
      dropLeadingWhitespace rest
    else
      c :: rest

/-- Trim leading and trailing whitespace from a String. -/
def trimWhitespace (s : String) : String :=
  let leading := dropLeadingWhitespace s.toList
  let trailing := dropLeadingWhitespace leading.reverse
  String.ofList trailing.reverse

/-- Strips prefix from string if present. -/
def stripPrefix (pfx : String) (s : String) : String :=
  if s.startsWith pfx then
    String.ofList (s.toList.drop pfx.length)
  else
    s

/-- Strips suffix from string if present. -/
def stripSuffix (sfx : String) (s : String) : String :=
  if s.endsWith sfx then
    String.ofList (s.toList.reverse.drop sfx.length).reverse
  else
    s

end Membrane
