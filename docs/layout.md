# Repository guide

[Results](results.md) · [Prior work](prior-work.md) · [Verification](verification.md) · [Credits](CREDITS.md)

## Library

Import [Barnard](../Barnard.lean) for the complete development. The proofs share [Defs](../Barnard/Defs.lean), whose definitions appear verbatim in the independent [Challenge](../Palomar/Challenge.lean).

| Module | Role |
| --- | --- |
| [Model](../Barnard/Model.lean) | Monotonicity of finite weighted sums and score exclusion by a common-rate witness |
| [Power](../Barnard/Power.lean) | Half-rate constraint at $(13,0)$ and a power bound uniform over calibrated rules |
| [Exact](../Barnard/Exact.lean) | Calibration of the maximal rule and normalization of the alternative weights |
| [Prefix](../Barnard/Prefix.lean) | Summation by parts and decreasing convex geometric weights |
| [Cutoff](../Barnard/Cutoff.lean) | Strict score comparison with $(30,12)$, coefficient arrays, prefix inequalities and witness |
| [Binomial](../Barnard/Binomial.lean) | Pascal recursion and the binomial identity for the normalizer |
| [Size](../Barnard/Size.lean) | Extending a sum to a larger rectangle and bounding size from event inclusion |
| [Region](../Barnard/Region.lean) | Diagonal reduction, complement symmetry, cutoff equivalence and exact power gain |
| [Crossing](../Barnard/Crossing.lean) | Opposite power comparison and characterization of disagreements |

## Evidence and entry points

| Location | Contents |
| --- | --- |
| [Palomar](../Palomar/) | Standalone statements, [proofs](../Palomar/Solution.lean), [comparison selection](../Palomar/comparator.json) and [formalization metadata](../Palomar/formalization.yaml) |
| [Manuscript](paper/) | AMS source, PDF and the vector score-tail figure |
| [Figures](figures/) | README rendering of the manuscript figure |
| [Scripts](../scripts/) | Axiom audit, synchronization, exact computations, SciPy checks and figure generation |
| [Outputs](outputs/) | Axiom results, exact calculations and versioned software observations |
| [Workflows](../.github/workflows/) | Lean and document checks, and the manual Palomar mechanical preflight |
