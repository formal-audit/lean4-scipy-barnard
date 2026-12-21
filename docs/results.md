# Results and proof scope

[Manuscript](paper/main.pdf) · [Lean statements](../Palomar/Challenge.lean) · [Proofs](../Palomar/Solution.lean) · [Reproduction guide](verification.md)

Power means rejection probability at a specified alternative. Size is the supremum of rejection probabilities under the common-rate null. A witness at one common rate gives a lower bound on size. All decimal powers below are rounded. The inequalities use exact constants.

## Balanced power

In [§2](paper/main.pdf#page=3), $X,Y$ are success counts out of 42 each, $s=X+Y$, and $\alpha=10^{-4}$. Fisher uses two-sided probability ordering. A rule is calibrated here if every rejected table has an absolute pooled score tail of probability at most $\alpha$ at every rational common rate. The maximal such rule is `exactPooled`.

| Result | Value or bound | Proof |
| --- | --- | --- |
| Edge table $(13,0)$ | Fisher $p=0.00008155466\ldots$. The pooled tail at $1/2$ is $0.00010725295\ldots$. | [`fish13`, `halfNull` and `excludes13`](../Barnard/Power.lean), [arithmetic](outputs/verify.txt) |
| Exact pooled region | $49(X-Y)^2>9s(84-s)$, including the convention that neither degenerate total rejects. | [`region42` and `cutoff42`](../Barnard/Region.lean) |
| Region differences | Fisher alone rejects $(13,0),(0,13),(29,42),(42,29)$. A pooled-only rejection requires $Y\ge3$. | [`disagreements42`](../Barnard/Crossing.lean) |
| $(.30,.001)$ | Fisher $0.4902406313$, pooled $0.3646293882$. The gain exceeds $0.12561124$ against every calibrated rule. | [`balanced_power_gap`](../Barnard/Power.lean), [`alt_normalized`](../Barnard/Exact.lean), [`exactGain42`](../Barnard/Region.lean) |
| $(.71,.29)$ | Fisher $0.4252262042$, pooled $0.5020018189$. The pooled gain exceeds $0.0767$. | [`otherDirection` and `crossing42`](../Barnard/Crossing.lean), [powers](outputs/independent.txt) |
| $.25\le p_1\le .35$ and $0<p_2\le .01$ | Fisher gains more than $0.0478$. | The manuscript uses the region differences, binomial unimodality and a factorial moment bound. [`small`](../scripts/independent.py) checks the endpoint arithmetic. |

For the rectangle it suffices to credit Fisher with $(13,0)$ alone and charge it for every outcome with $Y\ge3$. The minimum of the first binomial point mass on the given interval occurs at an endpoint. The probability of the charged event is at most $\binom{42}{3}p_2^3$. The resulting lower bound is $0.04788548\ldots$.

### How the exact cutoff is certified

The tail through $(30,12)$ is too large at common rate $1/2$. Every rejection must therefore lie strictly above this score. For the converse, let $C_s$ be the sum of $\binom{42}{x}\binom{42}{y}$ over the strict region at total $s$, and set

$$
B_s=\sum_{i=0}^s\left(\binom{84}{i}-10^4C_i\right).
$$

[Cutoff](../Barnard/Cutoff.lean) checks the stored coefficients against the defining sums, complement symmetry, $B_{84}\ge0$ and $\sum_{i=0}^sB_i\ge0$ for $s<84$. For $u\le1/2$ the weights $u^s(1-u)^{84-s}$ decrease and have nonnegative second differences. [Summation by parts](../Barnard/Prefix.lean) applied twice and [Pascal normalization](../Barnard/Binomial.lean) bound the entire rejection probability by $10^{-4}$. Complement symmetry gives the other half. Every table in the region has its entire tail there.

[`exactGapNum`](../Barnard/Defs.lean) is the integer numerator of the first gain over $10^{168}$. The [primary](outputs/verify.txt) and [independent](outputs/independent.txt) computations report it in full.

## Conventional levels

At $\alpha=.05$ the [finite construction](paper/main.pdf#page=4) takes the alternative $(p,1-p)$. In the central window $\lvert S-n\rvert\le w$ every pooled rejection is a Fisher rejection and $X-Y=d_0$ gives a strict gain. The table gives sufficient designs. Minimal sizes are unknown.

| Test | $n$ per group | $p$ | $d_0$ | $w$ | Squared score barrier | Fisher tail upper bound | Null mass lower bound at barrier | Fisher power gain |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Upper | 6,800 | .507 | 97 | 400 | $25/9$ | .049841 | .05185 | $>.0068$ |
| Two-sided | 149,000 | .502 | 536 | 2,000 | $27/7$ | .049986 | .05030 | $>.0014$ |

The null witnesses use $5/n$ and $10/n$, respectively. The argument bounds the lost mass outside the window by Hoeffding's inequality. The [primary](../scripts/verify.py) and [independent](../scripts/independent.py) checks use different summations and error bounds. The analytic reduction is in the manuscript.

## Limiting power

These are manuscript proofs. Put $N=m+n$, $r=m/N$, $v=r(1-r)$ and $h=1$ for the upper tail or $2$ for the absolute score. Levels range over a compact subinterval of $(0,h/2)$. Write $z=\Phi^{-1}(1-\alpha/h)$ and define

$$
\theta=\operatorname{logit}p_1-\operatorname{logit}p_2,\qquad
\operatorname{logit}q=r\operatorname{logit}p_1+(1-r)\operatorname{logit}p_2,\qquad
V_*=Nvq(1-q).
$$

| Manuscript result | Statement |
| --- | --- |
| [Lemma 3.1](paper/main.pdf#page=5) | At every $t>0$ and allocation $a\in[0,1]$ the worst strict Poisson boundary tail $H_a(t)$ exceeds $h\overline\Phi(t)$. For an upper test the worst sign accounts for rare successes and rare failures. |
| [Proposition 4.1](paper/main.pdf#page=7) | $c_\alpha(a)=\sup\{t>0:H_a(t)>\alpha\}$ is finite and continuous. Its excess over $z$ is uniformly positive. Eventually $T\ge c_\alpha(r)+\epsilon$ implies rejection and rejection requires $T>c_\alpha(r)-\epsilon$. |
| [Lemma 4.2](paper/main.pdf#page=8) | As $vs(1-s/N)$ grows, conditional cutoffs approach $z$. At bounded conditional variance, Fisher acceptance bounds the signed contrast from above, or its absolute value for two sides. |
| [Theorem 1.1](paper/main.pdf#page=2) | For sufficiently large $V_*$ Fisher rejects more often for $p_1>p_2$ in the upper test and either direction in the two-sided test. The rejection probability inequality holds at equality as well. No allocation limit is required. |
| [Interior consequence](paper/main.pdf#page=2) | On a fixed compact interval of interior rates the comparison holds simultaneously once both samples are sufficiently large. At fixed distinct rates in the specified direction both powers tend to one. |
| [Rare boundary, §4](paper/main.pdf#page=9) | With equal groups, rates $(1/n,.01/n)$ and a two-sided 5% test, the lower limit of pooled power minus Fisher power exceeds $.0024$. [Integer checks](../scripts/independent.py) cover the small totals and the final bound. |

**Local alternatives.** If both sizes grow, $p_i\to p\in(0,1)$ and $\mu=\sqrt{Nv}(p_1-p_2)/\sqrt{p(1-p)}$ stays bounded, the powers are $g_h(z,\mu)+o(1)$ and $g_h(c_\alpha(r),\mu)+o(1)$, where $g_h(t,\mu)=\overline\Phi(t-\mu)+(h-1)\overline\Phi(t+\mu)$. The gap stays bounded away from zero.

The [examples in §4](paper/main.pdf#page=10) use $\mu=(z+b)/2$ for a cutoff lower bound $b$. In balance, the Poisson witnesses at means 10 and 20 exceed $.05191$ and $.05031$ at the respective weak thresholds. [Arithmetic](outputs/verify.txt)

| Test | Allocation | Level | $b$ | Fisher power | Pooled power at most |
| --- | ---: | ---: | ---: | ---: | ---: |
| Upper | 1:1 | .05 | $5/3$ | .50435 | .49565 |
| Two-sided | 1:1 | .05 | $\sqrt{27/7}$ | .50084 | .49925 |
| Two-sided | 1:7 | .05 | $\sqrt7$ | .63417 | .36584 |
| Two-sided | 1:31 | .01 | $\sqrt{31}$ | .93267 | .06734 |

**Miss probabilities.** Let $M_F$ and $M_B$ be the respective probabilities of accepting. If $V_*\to\infty$, $\lvert\theta\rvert\sqrt{V_*}\to\infty$ and $v\lvert\theta\rvert=o(\sqrt{V_*})$, then

$$
\frac{\log(M_B/M_F)}{\lvert\theta\rvert\sqrt{V_*}}=c_\alpha(r)-z+o(1).
$$

## Shrinking levels

[Proposition 5.1](paper/main.pdf#page=10) fixes equal sizes $n$ and interior rates $p_1>p_2$. Put $u=(p_1+p_2)/2$, $t=(p_1-p_2)/(2\sqrt{u(1-u)})$. With natural logarithms and binary entropy $H_2$, the negative log $p$-values divided by $n$ converge in probability to

$$
I=2H_2(u)-H_2(p_1)-H_2(p_2),\qquad f(t)=(1+t)\log(1+t)+(1-t)\log(1-t)
$$

for Fisher and pooled Barnard respectively. If $p_1+p_2\ne1$, then $I>f(t)$. For $f(t)<\gamma<I$ at level $\exp(-n\gamma)$, Fisher power tends to one and pooled power to zero.

## Software and size

The [§6 experiments](paper/main.pdf#page=11) use SciPy 1.17.0 and 1.18.1 with pooled variance, two sides and groups in columns. The default call at $(X,Y)=(1,0)$ gives the following values. The ideal intervals are certified by [Bernstein subdivision](outputs/verify.txt) and [chords in odds coordinates](outputs/independent.txt).

| Group sizes | Returned $p$ | Ideal $p$ interval | Rate for the single table | Null mass of $(1,0)$ |
| --- | ---: | --- | ---: | ---: |
| 50, 200 | .04608662 | $(.09203192391,.09203192393)$ | $1/250$ | $>.07372$ |
| 133, 891 | .00965722 | $(.054982581,.054982583)$ | $1/1024$ | $>.0477$ |

The [Lean size results](../Barnard/Size.lean) apply to any rule rejecting at least the indicated outcomes. Write $A=\{(1,0),(2,0),(2,1),(3,0),(3,1),(3,2)\}$. The [traces](verification.md#scipy-experiments) check the decisions and the inclusion masks.

| Group sizes | Nominal level | Required rejections | Common rate | Event mass | Proved lower bound |
| --- | ---: | --- | ---: | ---: | ---: |
| 50, 200 | .05 | $A$ | $1/175$ | .0918327657 | $>.09183$ |
| 133, 891 | .01 | $A\setminus\{(2,1)\}$ | $1/1024$ | .0511849103 | $>.05118$ |

At $(50,200)$ the 64-point search found the higher peak for $(1,0)$. Scaling the design with the search budget gives [distinct failures](outputs/budgets-1.18.1.txt).

| Sobol points | Group sizes | Returned $p$ | Single-table mass at $1/N$ |
| ---: | ---: | ---: | ---: |
| 32 | 50, 200 | .04608662 | .07372338 |
| 64 | 100, 400 | .04644674 | .07364955 |
| 128 | 200, 800 | .04587306 | .07361270 |
| 256 | 400, 1600 | .04601251 | .07359429 |

## Polynomial and grid bounds

[Section 7](paper/main.pdf#page=12) groups outcomes by total to obtain $P(u)=\sum_s C_s u^s(1-u)^{N-s}$ with $C_s\ge0$.

| Result | Scope |
| --- | --- |
| Global enclosure | Bernstein coefficients bound each subinterval. Repeated subdivision contracts the largest adjacent coefficient difference. For symmetric tails a separate odds transformation gives upper bounds from chords and tangents. |
| Predetermined grid | For $0<\varepsilon\le1$, a grid spaced in $\arcsin\sqrt u$ with $O(\sqrt{N/\varepsilon})$ points guarantees $\max P\le e^\varepsilon\max_G P$. For fixed $\varepsilon$ the order $\sqrt N$ is necessary over this polynomial class. |
| Equally spaced rates | For $m/N\to1/5$, outcome $(1,0)$ and $2\le k=o(N)$ intervals, the sampled maximum tends to $2\overline\Phi(2)\approx.0455$. The single-table mass at $1/N$ tends to $1/(5e)>.0735$. This limit concerns sampling without local refinement. |
