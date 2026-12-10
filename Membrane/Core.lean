import Membrane.Core.Diagnostic
import Membrane.Core.IR
import Membrane.Core.Ladder
import Membrane.Core.String

/-!
# Membrane.Core (Root Facade for Abstract Categorical IR and Diagnostics)

Re-exports core data structures:
- `Diagnostic`: Severity, `PEA-HYDRATE-*` codes, and structured reports.
- `IR`: `CatIR`, `CategorySpec`, `ArrowSpec`, `FunctorSpec`, `NatTransSpec`, `DiagramSpec`.
- `Ladder`: `CategoryRung`, `FunctorRung`, `NatTransRung`.
- `String`: `trimWhitespace`.
-/
