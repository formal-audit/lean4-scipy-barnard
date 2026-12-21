# Prior work on exact tests for independent binomials

[Results and scope](results.md) · [Manuscript, §9](paper/main.pdf#page=14) · [Verification](verification.md)

The comparison fixes both group sizes, includes ties, and maximizes over the entire common-rate null. The ordering matters. Fisher conditions on the total number of successes. The pooled test orders by the score $Z$ or its absolute value. A smaller $p$-value at a table can establish different decisions. A **power reversal** requires comparing the probabilities of the full rejection regions at the same alternative.

## Where the balanced claim comes from

| Source | Scope of the claim | Implication for the comparison |
| --- | --- | --- |
| [Barnard (1945)](https://doi.org/10.1038/156177a0) and [Barnard (1947)](https://doi.org/10.1093/biomet/34.1-2.123) | Unconditional inference for $2\times2$ tables. [Fay and Hunsberger (2021), §§5 and 8](https://arxiv.org/pdf/1904.05416) distinguish the CSM ordering from score and conditional probability orderings. | The name “Barnard” alone does not specify a rejection region. |
| [Suissa and Shuster (1985), abstract](https://academic.oup.com/jrsssa/article/148/4/317/7105942) | The authors report uniform power superiority of their exact $Z$ test at common group sizes $10$ through $150$ and $\alpha\in\{.01,.025,.05\}$. [Schlag (2013), discussion of the $Z$ test](https://homepage.univie.ac.at/karl.schlag/research/statistics/exacthypothesistesting8.pdf#page=26) describes the numerical restriction. | The example at $n=42$ uses a smaller level. The $5\%$ examples use larger groups. The original range has not been rechecked here. |
| [Mehta and Hilton (1993)](https://doi.org/10.1080/00031305.1993.10475946) and [Mehta and Senchaudhuri (2003), p. 5](https://www.nbi.dk/~petersen/Teaching/Stat2009/Barnard_ExactTest_TwoBinomials.pdf#page=5) | Conditioning makes the distribution discrete. Maximization must protect against unfavorable common rates. Mehta and Senchaudhuri argue that the first cost dominates in $2\times2$ tables. | These costs can change order even at a fixed balanced design. |
| [Apache Commons Statistics, `Z_POOLED`](https://commons.apache.org/proper/commons-statistics/commons-statistics-inference/apidocs/org/apache/commons/statistics/inference/UnconditionedExactTest.Method.html) and [R Exact, `exact.test`, Details](https://rdrr.io/cran/Exact/man/exact.test.html) | Both extend the pooled comparison to balanced designs without specifying a level or size range. | The strict Fisher advantage contradicts this unrestricted reading. The numerical experiments concern SciPy only. |
| [SciPy, `barnard_exact`, Notes and Examples](https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.barnard_exact.html) | The example states a general power advantage. The default statistic uses pooled variance. | Agreement of the default decisions with the exact rules at $n=42$ separates the statistical counterexample from numerical maximization. |

## What changes when the test changes?

For an observed conditional $p$-value $p_0$, conditional validity gives $\Pr_u(p_F\le p_0\mid S=s)\le p_0$ for each total. Averaging over $S$ and taking the supremum over $u$ preserves the bound. This is the containment argument for [Boschloo (1970)](https://ir.cwi.nl/pub/8128/8128D.pdf). It requires the same conditional ordering and sidedness throughout. The score tail need not have this property.

| Comparison | What the source establishes |
| --- | --- |
| [Berger (1994), p. 9, Table 1 discussion](https://www.public.asu.edu/~rlberge1/papers/comp2x2.pdf#page=11) | At group sizes $(80,20)$ Fisher beats the pooled test on about 32% of his grid of alternatives. This comparison concerns unequal allocation. |
| [Mehrotra, Chan and Berger (2003), Table 2 and discussion](https://doi.org/10.1111/1541-0420.00051) | Their comparisons distinguish the raw difference, unpooled and pooled statistics. They generally favor the score procedure and identify a uniform guarantee for Boschloo. A counterexample for a raw difference alone would leave the pooled claim open. |
| [Berger and Boos (1994)](https://doi.org/10.1080/01621459.1994.10476836) | The supremum is restricted to a confidence set for the nuisance parameter with a noncoverage allowance. This can exclude rare nulls that determine the full-supremum cutoff. |
| [Fay and Hunsberger (2021), §§8 and 11](https://arxiv.org/pdf/1904.05416#page=28) and [Korn and Freidlin (2024)](https://pubmed.ncbi.nlm.nih.gov/38780538/) | The survey distinguishes Fisher–Irwin probability ordering from doubling the smaller one-sided tail. The trial-design discussion uses Boschloo's guarantee to compare required sample sizes. |
| [Araujo-Voces and Quesada (2021)](https://arxiv.org/abs/2110.14315) | Integration over the nuisance rate changes the calibration criterion. |
| [Baas, Racah, Berkman and Villar (2026 revision)](https://arxiv.org/abs/2503.13689v4) | Integer programming selects a rejection boundary for average power with type I error constraints. An optimum for an average need not maximize power pointwise at each alternative. |

## Rare nulls and asymptotic power

For independent binomials the squared pooled score equals Pearson's chi-square statistic. The supremum can follow rates that approach zero or one with the sample sizes. The limiting test size therefore need not agree with the pointwise normal approximation at any fixed interior rate.

| Precedent | Relation to the manuscript |
| --- | --- |
| [Loh (1989)](https://doi.org/10.1214/aos/1176347389) and [Kang, Lee and Park (2006)](https://doi.org/10.1016/j.csda.2006.03.006) | Limiting size bounds and rare binomial regimes precede the power comparison. The latter paper studies lower bounds across allocation ratios. |
| [Kang and Ahn (2008), Table II and power comparisons](https://pmc.ncbi.nlm.nih.gov/articles/PMC3921682/#T2) | They connect boundary peaks to power loss under extreme imbalance. Their table reproduces a balanced lower bound of $.053$ at the nominal $.05$ Pearson threshold. This is a bound on the size of an asymptotic test. The ideal exact rule raises its threshold to control size. |
| [Mori and Kawamura (2026 revision), Theorem 3](https://arxiv.org/pdf/2308.14735v2#page=6) | For fixed dimensions and positive limiting cell proportions, the negative log of the probability-ordered Fisher $p$-value per observation approaches mutual information. At $N=2n$ the limit is $I/2$ in the notation of Proposition 5.1. The manuscript compares the per-group rate $I$ to the pooled exponent $f(t)$. |

A strict tail excess persisting just above a normal cutoff already suggests a local power gap. The manuscript gives explicit balanced witnesses at $5\%$. Lemma 3.1 treats every positive threshold and every limiting allocation. Proposition 4.1 handles fractions approaching zero or one. Theorem 1.1 compares weighted probabilities even when both powers converge to one, and under extra growth conditions it gives the leading log ratio of miss probabilities. The example $(1/n,.01/n)$ explains why the information condition matters.

## Maximization and software evidence

[Shan et al. (2018)](https://doi.org/10.1080/00949655.2018.1425690) analyze the accuracy of grid searches and use polynomial maximization. [Jiang et al. (2021)](https://thermalscience.rs/pdfs/papers-2021/TSCI200220129J.pdf) compare a fixed-point algorithm with grid and polynomial methods. The [certificates](verification.md#exact-arithmetic) here bound the same global maximum by Bernstein subdivision and by inequalities in the odds variable. The grid bound in §7 applies to the largest sampled value on a predetermined grid. Local refinement needs separate evidence.

| Record | Failure mode | Evidence in this project |
| --- | --- | --- |
| [SciPy issue 18798](https://github.com/scipy/scipy/issues/18798) and [PR 26813](https://github.com/scipy/scipy/pull/26813) | Rounding can change inclusion at a tied score. | The optimizer's Boolean masks agree with exact cross products for the traced witnesses. |
| [SciPy issue 26850](https://github.com/scipy/scipy/issues/26850) and [PR 26898](https://github.com/scipy/scipy/pull/26898) | With 32 samples the search returned about $.04284668$ at $1/2$ instead of about $.04284680$. Both values imply rejection at $.05$. The proposal to use 64 samples was closed without merging. | For $(50,200)$ the default value and the certified maximum fall on opposite sides of $.05$. Increasing the budget to 64 finds the peak for this input. A different design, $(100,400)$, exhibits a miss at that budget. |

The [versioned experiments](verification.md#scipy-experiments) establish which outcomes were rejected on the tested builds. The Lean implications use these decisions as explicit premises and lower-bound the total probability of disjoint outcomes. A missed maximum by itself would give no quantitative bound on the frequency of false positives.

## Formal precedents

| Independent project | Shared mathematics and scope |
| --- | --- |
| [StatClaim, FisherComputation](https://github.com/ssm123ssm/statClaim/blob/c39f228a0938cffb3d4ef403282df0e8b7d9e376/StatClaim/Modules/FisherComputation.lean), [FisherPower](https://github.com/ssm123ssm/statClaim/blob/c39f228a0938cffb3d4ef403282df0e8b7d9e376/StatClaim/Modules/FisherPower.lean) and [FisherOneSided](https://github.com/ssm123ssm/statClaim/blob/c39f228a0938cffb3d4ef403282df0e8b7d9e376/StatClaim/Modules/FisherOneSided.lean) | StatClaim checks hypergeometric weights, Fisher rejection and exact power at rational planning points. The balanced comparison here requires a second rejection region derived from the full pooled tail. |
| [ExactCIs, BoschlooValidity](https://github.com/CheyLoveday/ExactCIs-public/blob/d9a7cb9b326af64b31dc2c12f7a84a5b7c86cbe0/formal/ExactCIs/Unconditional/BoschlooValidity.lean) and [GlobalCheckerCore](https://github.com/CheyLoveday/ExactCIs-public/blob/d9a7cb9b326af64b31dc2c12f7a84a5b7c86cbe0/formal/ExactCIs/Unconditional/GlobalCheckerCore.lean) | ExactCIs studies directional Boschloo tests for odds ratios with a nuisance supremum and certificate checking. Its ordering differs from the absolute pooled score. |

The comparison uses Lean's standard library. The linked formalizations were consulted for scope. The proofs do not import their code.

## Search scope, 21 December 2026

The search covered journal records and accessible full texts, arXiv, package references, SciPy issues and pull requests, GitHub Lean sources, indexed Lean community discussions and the [Palomar registry](https://palomar-registry.org/). Searches combined *pooled Z*, *unconditional exact*, *balanced designs*, *Suissa Shuster*, *Fisher more powerful*, *power reversal*, *limiting size*, *Poisson boundary*, *Bahadur slope*, *mutual information*, *nuisance maximization* and *barnard_exact*. Formal searches included *FisherExact*, *Fisher power*, *Barnard*, *Boschloo* and *hypergeometric*.

The search found unequal-size reversals, balanced limiting size evidence, a Fisher exponent and prior optimizer failures. It did not locate an earlier explicit balanced example with the same orderings or a theorem combining the uniform allocation result and miss ratio. Priority remains open. Coverage of paywalled material and theses is partial. The account of Loh and Kang, Lee and Park uses abstracts and the discussion and table in Kang and Ahn.
