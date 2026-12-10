import Membrane
import Batteries.Tactic.Lint

-- Run Batteries linters across Membrane declarations
#lint- only impossibleInstance nonClassInstance simpNF simpComm checkType synTaut unusedHavesSuffices in Membrane
