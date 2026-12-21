# When Fisher’s exact test beats pooled Barnard testing, in Lean 4

[![Lean Action CI](https://github.com/formal-audit/lean4-scipy-barnard/actions/workflows/lean.yml/badge.svg?branch=main)](https://github.com/formal-audit/lean4-scipy-barnard/actions/workflows/lean.yml?query=branch%3Amain)

With **42 observations per group** at level $10^{-4}$, Fisher’s exact test can beat the pooled Barnard test by **12.56 percentage points**. Change only the success rates and the pooled test can win by **7.68 points**. Both comparisons use exact two-sided tests.

| Success rates | Fisher power | Pooled Barnard power | Advantage in percentage points |
| --- | ---: | ---: | ---: |
| $0.30,\ 0.001$ | 49.0241% | 36.4629% | Fisher by 12.5611 |
| $0.71,\ 0.29$ | 42.5226% | 50.2002% | Pooled by 7.6776 |

[Manuscript (PDF)](docs/paper/main.pdf) · [TeX source](docs/paper/main.tex) · [All results and proof scope](docs/results.md) · [Prior work](docs/prior-work.md)

## Definitions

Let $X$ and $Y$ be independent binomial counts with fixed group sizes $m,n$ and success rates $p_1,p_2$. Write $N=m+n$, $r=m/N$ and $S=X+Y$. The pooled score is

$$
Z=\frac{X-rS}{\sqrt{r(1-r)S(1-S/N)}}.
$$

Set $Z=0$ at $S=0,N$. **Fisher** conditions on $S$ and sums the hypergeometric masses no greater than the observed mass. **Pooled Barnard** takes the largest null probability of an absolute score at least as large as the observed one, over all common success rates. Both include ties and reject at $p\le\alpha$.

[Lean definitions](Barnard/Defs.lean) use integer weights and test every rational common rate. Continuity of the finite null polynomial gives the real-rate interpretation in the manuscript.

## Results

The [Challenge](Palomar/Challenge.lean) states the finite comparisons independently of the library. The [Solution](Palomar/Solution.lean) proves them in the namespace `BarnardChallenge`.

| Declaration | Statement |
| --- | --- |
| `edge42` | At $(13,0)$ Fisher rejects and every calibrated pooled rule accepts. |
| `cutoff42` | The exact pooled region is $49(X-Y)^2>9S(84-S)$. |
| `disagreements42` | Only $(13,0),(0,13),(29,42),(42,29)$ are Fisher-only. Every pooled-only outcome has $Y\ge3$. |
| `alt_normalized`, `exactGain42` | The total weight at $(.30,.001)$ is $10^{168}$ and the exact power difference has numerator [`exactGapNum`](Barnard/Defs.lean). |
| `balanced_power_gap` | Fisher gains more than $0.12561124$ in power against any rule requiring a calibrated pooled tail at each rejection. |
| `crossing42` | The maximal pooled rule loses at $(.30,.001)$ and gains more than $0.0767$ at $(.71,.29)$. |
| `firstTable50`, `firstTable133` | Rejecting $(1,0)$ alone forces null rejection probabilities above 7.372% and 4.77% at the specified designs. |
| `sizeFivePercent`, `sizeOnePercent` | Rejecting the [specified outcome sets](docs/results.md#software-and-size) forces probabilities above 9.183% and 5.118% at nominal levels 5% and 1%. |

### Beyond the Lean statements

| Manuscript result | Evidence |
| --- | --- |
| Fisher gains over 4.78 points on $[.25,.35]\times(0,.01]$ at the balanced design above. | [Disagreement sets and a binomial bound](docs/results.md#balanced-power) |
| At 5%, Fisher gains over 0.68 points with 6,800 per group and over 0.14 points with 149,000 per group. | [Exact arithmetic and analytic tail bounds](docs/results.md#conventional-levels) |
| At fixed levels Fisher eventually wins throughout compact interior alternatives as both groups grow, even when one allocation fraction vanishes. | [Cutoffs, local power, miss ratios and a rare-event exception](docs/results.md#limiting-power) |
| At exponentially shrinking levels the powers can tend to one for Fisher and zero for pooled Barnard. | [Proposition 5.1](docs/results.md#shrinking-levels) |
| The ideal pooled $p$-value can exceed a reported numerical value enough to reverse a decision. | [Polynomial enclosures, grid bounds and SciPy transcripts](docs/results.md#software-and-size) |

## Proof outline

At $(13,0)$ the conditional $p$-value is about $0.00008155$. The pooled tail already exceeds $0.00010725$ at common rate $1/2$. This forces every calibrated rejection to have a higher score. Summing weights gives the first power gap. The exact region uses the sharper witness $(30,12)$.

| Step | Lean |
| --- | --- |
| Order tails, exclude low scores and compare power | [Model](Barnard/Model.lean), [Power](Barnard/Power.lean), [Exact](Barnard/Exact.lean) |
| Group by the total and bound the polynomial by summation by parts | [Prefix](Barnard/Prefix.lean), [Cutoff](Barnard/Cutoff.lean), [Binomial](Barnard/Binomial.lean) |
| Recover the region and compare both alternatives | [Region](Barnard/Region.lean), [Crossing](Barnard/Crossing.lean) |
| Lower-bound null rejection probabilities by inclusion | [Size](Barnard/Size.lean) |

### A separate numerical issue

For groups of 50 and 200, `scipy.stats.barnard_exact([[1, 0], [49, 200]])` returned $0.04608662\ldots$ on the tested SciPy 1.17.0 and 1.18.1 builds. The ideal maximum lies in $(0.09203192391,0.09203192393)$.

![The null tail near zero peaks at 0.09203 before the first positive grid location. The default result at one half is 0.04609.](docs/figures/tail.png)

The [traces](docs/verification.md#scipy-experiments) check which outcomes the software rejected. Lean proves what those rejections imply for size. The frequency of such designs in practice is unknown.

## Prior work

[Suissa and Shuster (1985)](https://academic.oup.com/jrsssa/article/148/4/317/7105942) restrict their comparison to common sizes 10 through 150 at levels $.01,.025,.05$. The examples here lie outside that range. [Kang and Ahn (2008)](https://pmc.ncbi.nlm.nih.gov/articles/PMC3921682/) connect rare nulls to losses under imbalance. [Boschloo’s ordering](https://doi.org/10.1111/j.1467-9574.1970.tb00104.x) preserves Fisher’s rejection region by ordering on its conditional $p$-value. [Literature and formal precedents](docs/prior-work.md)

## Verification

Lean is pinned at `v4.37.1` with its standard library. Run from the repository root. [Verification guide](docs/verification.md)

```sh
lake build
bash scripts/check.sh
lake env lean scripts/Audit.lean
python3 scripts/check_sync.py
lake env lake comparator --config=Palomar/comparator.json
```

[Comparator configuration](Palomar/comparator.json) · [Palomar metadata](Palomar/formalization.yaml)

## Layout

```text
Barnard/  binomial weights, calibration, exact cutoff, power and size
Palomar/  Challenge, Solution, Comparator configuration and metadata
docs/     manuscript, figures, result map, prior work and recorded outputs
scripts/  Lean audit, exact arithmetic, SciPy experiments and figure source
```

[Library entry point](Barnard.lean) · [Repository guide](docs/layout.md)

## Credits

The-Anh Vu-Le maintains the repository. [Credits](docs/CREDITS.md)

## License

[Apache-2.0](LICENSE).
