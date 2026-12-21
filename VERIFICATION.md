# Verification guide

## Lean 4.24.0

Run `lake build` from the repository root. A full rebuild uses `lake clean` followed by `lake build`. The [build transcript](checks/lean.txt) includes the axiom reports printed by the Lean sources. The development has no external package dependencies, proof placeholders, native decision procedures or project axioms. The principal proofs report only standard Lean axioms, including classical choice in the rule that quantifies over all rational rates. The code uses kernel evaluation for closed finite checks.

| File | What it proves or defines |
|---|---|
| [Model.lean](Barnard/Model.lean) | Exact factorial weights, conditional probability ordering including ties, the balanced pooled tail, power monotonicity, and exclusion by a rational witness for every calibrated rule. |
| [Power.lean](Barnard/Power.lean) | At 42 per group and level 1/10000, the half-rate witness at (13,0) forces the power gap above 0.12561124. |
| [Exact.lean](Barnard/Exact.lean) | The maximal rule using all rational common rates satisfies calibration. The alternative weights sum to their stated denominator. |
| [Prefix.lean](Barnard/Prefix.lean) | Two summations by parts give an inequality for decreasing convex weights. Geometric monomials have these properties on the required half-domain. |
| [Cutoff.lean](Barnard/Cutoff.lean) | Each entry of two stored coefficient arrays is checked against the defining counts. The endpoint and 84 double-prefix tests hold. The half-rate tail at (30,12) is too large to reject. |
| [Binomial.lean](Barnard/Binomial.lean) | A proof by Pascal recursion gives the homogeneous binomial identity used to normalize the finite certificate. |
| [Region.lean](Barnard/Region.lean) | The diagonal bound applies to the actual two-dimensional sum. For every feasible table the exact decision is equivalent to 49 times the squared difference exceeding 9 times the product of total successes and failures. The integer difference numerator under rates (3/10, 1/1000) is computed over 10^168. |
| [Crossing.lean](Barnard/Crossing.lean) | The ordering changes when the alternative becomes (71/100, 29/100) at exactly the same design and level. |
| [Size.lean](Barnard/Size.lean) | Any procedure containing the measured rejection events has the stated lower bound on size. Single-table lower bounds also rule out the returned p-values for the two examples. |

The modeled pooled rule tests every rational rate a/b, b positive. Its equivalence to a supremum over real rates follows from continuity of a finite polynomial. That interpretation is in the paper. The formal model uses exact natural-number weights and never calls Python. Lean does not verify the SciPy executable, its floating-point semantics, the two large balanced designs or the asymptotic sections.

## Independent computation

Run with assertions enabled, without the Python optimization flag.

```sh
python paper/verify.py
python checks/independent.py
```

These are separate implementations in this project. They are independent of each other’s code. They do not constitute external peer review.

- For the small case the primary checker uses probability-ordered masses. The other uses absolute differences within each fixed total. Both return the same 168-digit difference numerator as Lean.
- For the 5% designs the primary checker uses a central hypergeometric complement. The other uses directed integer bounds on ratios of successive masses over a half row. It separately bounds the rare null probabilities from below by rounding the individual binomial probabilities down. Under the alternative it sums the gain directly inside the central window, so it uses only one Hoeffding penalty.
- For the two (1,0) software examples the primary algorithm uses exact Bernstein subdivision. The second uses chords and tangents after transforming to odds. Both prove the intervals printed in the paper.
- The [primary output](paper/verify.txt) and [independent output](checks/independent.txt) display rounded decimals. The decisions use integer or rational comparisons.

## Software observations

The tested environment used Python 3.12.16, NumPy 2.3.5 and separately SciPy 1.17.0 and 1.18.1. In an environment with those packages, run the following from the repository root.

```sh
export OPENBLAS_NUM_THREADS=1
python paper/reproduce.py
python checks/all_tables.py
python checks/budgets.py
```

| Check | SciPy 1.17.0 | SciPy 1.18.1 |
|---|---|---|
| Default calls, optimizer tracing and inclusion masks | [output](paper/reproduce.txt) | [output](paper/reproduce-1.18.1.txt) |
| All 1,849 tables for the balanced design, both public functions | [output](checks/all-1.17.0.txt) | [output](checks/all-1.18.1.txt) |
| 32, 64, 128 and 256 Sobol points on scaled tables | [output](checks/budgets-1.17.0.txt) | [output](checks/budgets-1.18.1.txt) |

Tracing and budget checks first call the public function and then instrument its optimizer to compare the membership masks. The tracing layer uses private interfaces and may need adjustment for future versions. All-tables enumeration uses the public functions throughout. The two software sizes are exact lower bounds conditional on the observed decisions. They do not measure how often real studies use these designs.

## Analytic checks

The mathematical proofs were reviewed separately from the finite computations. Key points for a referee are the need for a strict excess to the right of the normal threshold, the irrational-allocation averaging step, and uniformity when a sample fraction vanishes. The proof uses strict and weak tail sandwiches to avoid continuity assumptions in the threshold. At the endpoints it handles the discontinuity in the mean with fixed count sets. In the miss-ratio argument the centered binomial moment bound controls atypical totals even when the log odds vary. The example with rates 1/n and 0.01/n shows why some restriction near the boundary is necessary.

The paper directory includes [compilation instructions](paper/README.md).
