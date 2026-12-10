import Membrane.Core
import Membrane.Adapters.LaTeX.Parser
import Membrane.Adapters.Json.Parser
import Membrane.Probe.Elab
import Membrane.Egress.LaTeXReport
import Membrane.Egress.JsonReport
import Membrane.Cli.Protocol
import Membrane.Verification.Soundness

/-!
# Membrane (Root Facade for category-membrane)

Exposes the general-purpose boundary layer connecting external NL, LaTeX,
and JSON workflows to `phosphene/exact` and `phosphene/monoidal`.
-/
