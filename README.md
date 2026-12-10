# Phosphene Category Membrane (`phosphene/category-membrane`)

External CLI membrane and elaboration interface for `phosphene/exact` and `phosphene/monoidal`, exposing Lean 4 1-categorical structures, computable models, and structured diagnostics to external agents and researchers.

## Architecture

Following the recursion-scheme boundary model established in `phosphene/quantale-membrane`:

- **Core Library Isolation:** `phosphene/exact` and `phosphene/monoidal` contain pure category theory, homological algebra, and coherence proofs. They have **zero** knowledge of CLI flags, external ASTs, LaTeX parsing, or JSON serialization.
- **Anamorphic Ingress (`Membrane.Adapters.*`):** Unfolds external formats into an abstract, format-agnostic categorical intermediate representation (`CatIR`). Adapters include LaTeX/NL sketches and canonical JSON.
- **Probe Engine (`Membrane.Probe.*`):** Verifies ladder synthesis (`Quiver` -> `HasId` -> `HasComp` -> `Category`), functorial coupling, and naturality conditions against Lean 4 definitions, emitting structured `PEA-HYDRATE-*` diagnostic codes.
- **Catamorphic Egress (`Membrane.Egress.*`):** Folds verified `CatIR` and diagnostics into pure, zero-Lean feedback (LaTeX reports or machine-readable JSON) using the caller's original symbols.
- **Pure Functional CLI (`Membrane.Cli.*`):** `category-cli` executes via a total, pure functional protocol handler (`handleRequest`) with minimal IO framing.

## Quickstart

```bash
# Verify the entire verification gate
./scripts/verify.sh

# Run category-cli help
lake exe category-cli --help

# Hydrate an NL + LaTeX sketch
lake exe category-cli hydrate-latex < sketch.tex

# Hydrate a programmatic JSON sketch
lake exe category-cli hydrate-json < sketch.json
```
