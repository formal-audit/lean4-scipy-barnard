# When Fisher’s exact test beats pooled Barnard testing

[AMS-style paper](paper/fisher_barnard.pdf) · [TeX source](paper/fisher_barnard.tex) · [Literature audit](LITERATURE.md) · [Verification guide](VERIFICATION.md)

Research draft, December 20, 2026.

## An exact counterexample

Two independent binomial groups have 42 observations each. Compare the two-sided probability-ordered Fisher test to the two-sided pooled score test with full null maximization at level 0.0001.

| Success rates | Fisher power | Pooled Barnard power | Advantage |
|---|---:|---:|---:|
| 0.30 and 0.001 | 49.0241% | 36.4629% | Fisher by 12.5611 percentage points |
| 0.71 and 0.29 | 42.5226% | 50.2002% | Barnard by 7.6776 percentage points |

Lean 4 checks both directions in [crossing42](Barnard/Crossing.lean). The full rejection region and the first exact power difference are proved in [Region.lean](Barnard/Region.lean). Both SciPy 1.17.0 and 1.18.1 matched the exact decisions on every one of the 1,849 tables for these group sizes at this level. The first example also extends to an entire rectangle of alternatives in Section 2.

The unrestricted balanced claim appears in software manuals. The 1985 Suissa–Shuster paper specifies a finite range of sizes and levels. We leave its stated range intact. Previous authors already documented unequal-size reversals and the rare-event mechanism. See the [priority audit](LITERATURE.md) for how far the novelty claim goes.

## General result

At every fixed conventional level, Fisher eventually has higher power simultaneously for every pair of distinct rates bounded away from zero and one, provided both sample sizes grow. This holds even when the allocation fraction varies and approaches zero. The paper proves a sharper information condition, a continuous limiting cutoff, a local power formula, and a leading asymptotic for the log ratio of miss probabilities. It gives a rare-event example where the ordering goes back the other way.

Section 2 has finite 5% examples in which both success rates are near one half. The sample sizes are sufficient examples, with no claim of minimality. The analytic theorems are written proofs. Lean covers the finite results specified in the [verification guide](VERIFICATION.md).

## A separate numerical issue

```python
from scipy.stats import barnard_exact
print(barnard_exact([[1, 0], [49, 200]]).pvalue)
```

The two tested builds returned 0.04608662362868489. Exact polynomial bounds put the ideal p-value between 0.09203192391 and 0.09203192393. Six disjoint outcomes give a false-positive probability above 9.183% at nominal 5% for a common rate of 1/175. A second design gives over 5.118% at nominal 1%. These are lower bounds for specified designs. They do not estimate the frequency of the problem in practice.

## Reproduce

With Lean 4.24.0 and Python 3.12, run from the repository root.

```sh
lake build
python paper/verify.py
python checks/independent.py
```

The Lean project imports only Std and its own modules. The two exact checkers use only the Python standard library. A clean Lean build takes several minutes on the test machine. The [verification guide](VERIFICATION.md) covers the additional SciPy calls, build transcripts and proof boundaries.
