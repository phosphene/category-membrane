import Lake
open Lake DSL

package «category-membrane» where

require exact from ".." / "exact"
require monoidal from ".." / "monoidal"
require batteries from git "https://github.com/leanprover-community/batteries" @ "v4.36.0"
require aesop from git "https://github.com/leanprover-community/aesop" @ "v4.36.0"
require plausible from git "https://github.com/leanprover-community/plausible" @ "v4.36.0"

@[default_target]
lean_lib Membrane

@[test_driver]
lean_exe «membrane-test» where
  root := `Membrane.Test.Main

lean_exe «category-cli» where
  root := `Membrane.Cli.Main
