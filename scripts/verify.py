"""Integer certificates for the Fisher vs pooled Barnard comparison.
No packages are required. Run without -O so all assertions are checked.
"""

from fractions import Fraction as Q
from itertools import accumulate, pairwise
from math import comb, factorial, lcm

if not __debug__:
    raise RuntimeError("Run with assertions enabled.")


def small():
    n, k = 42, 13
    fish = Q(2 * comb(n, k), comb(2 * n, k))
    mass = 0
    for i in range(n + 1):
        for j in range(n + 1):
            s = i + j
            if 0 < s < 2 * n and (i - j) ** 2 * (2 * n - k) >= k * s * (2 * n - s):
                mass += comb(n, i) * comb(n, j)
    barn = Q(mass, 4**n)
    assert fish < Q(1, 10000) < barn
    p = Q(3, 10)
    py0 = Q(999, 1000) ** n
    gain = py0 * comb(n, k) * p**k * (1 - p) ** (n - k) - (1 - py0)
    print(
        "42 each: Fisher, Barnard lower, power gain lower",
        float(fish),
        float(barn),
        float(gain),
    )
    assert gain > Q(844, 10000)


def exact_region():
    # At the next score after (13,0), the half-rate null still excludes
    # rejection. The open region above that second witness is exact.
    c = [0] * 85
    witness = f = barn = 0
    for i in range(43):
        for j in range(43):
            s = i + j
            wt = comb(42, i) * comb(42, j)
            alt = wt * 3**i * 7 ** (42 - i) * 999 ** (42 - j)
            if 0 < s < 84 and 49 * (i - j) ** 2 >= 9 * s * (84 - s):
                witness += wt
            if 49 * (i - j) ** 2 > 9 * s * (84 - s):
                c[s] += wt
                barn += alt
            cond = [
                comb(42, k) * comb(42, s - k)
                for k in range(max(0, s - 42), min(s, 42) + 1)
            ]
            if 10000 * sum(w for w in cond if w <= wt) <= comb(84, s):
                f += alt
    assert 10**11 * witness > 10725295 * 2**84 and c == c[::-1]
    B = list(accumulate(comb(84, i) - 10000 * t for i, t in enumerate(c)))
    assert B[84] >= 0 and min(accumulate(B[:84])) >= 0
    assert f - barn > 12561124 * 10**160
    print("Exact difference numerator", f - barn)
    print("Fisher and pooled power at n=42", f / 10**168, barn / 10**168)


def balanced(n, d, w, p, a, b, rate, cutoff, sides, gain_bound):
    """The comparison level is .05, and the null score barrier is sqrt(a/b)."""
    # Fisher rejects whenever the signed difference is >= d.
    # Evaluate its worst conditional tail at the most central feasible total.
    s = n - (n - d) % 2
    x0 = (s + d) // 2
    mid = 0
    lo = s - x0 + 1
    c = comb(n, lo) * comb(n, s - lo)
    for x in range(lo, x0):
        mid += c
        y = s - x
        c, rem = divmod(c * (n - x) * y, (x + 1) * (n - y + 1))
        assert rem == 0
    total = comb(2 * n, s)
    fisher = Q(sides * (total - mid), 2 * total)
    assert fisher < (Q(49841, 1000000) if sides == 1 else Q(49986, 1000000))
    # Null mass of a subset on which the score is >= sqrt(a/b).
    # The common success probability is rate/n. Factor out a common power.
    c = [comb(n, i) for i in range(cutoff + 1)]
    partial = 0
    for t in range(1, cutoff + 1):
        count = sum(
            c[i] * c[t - i]
            for i in range(t // 2 + 1, t + 1)
            if b * (2 * i - t) ** 2 >= a * t
        )
        partial += sides * count * rate**t * (n - rate) ** (cutoff - t)
    # Keep this as a ratio of integers. Large gcds are unnecessary.
    num = partial * (n - rate) ** (2 * n - cutoff)
    den = n ** (2 * n)
    assert num * 100000 > den * (5185 if sides == 1 else 5030)
    assert 2 * n * d * d * b <= a * (n * n - w * w)
    # The common difference is Bin(2n,p)-n under (p,1-p).
    u, v = p.numerator, p.denominator
    pm = comb(2 * n, n + d) * u ** (n + d) * (v - u) ** (n - d)
    base = v ** (2 * n)
    # e^t >= partial sum. Use a rational upper bound for the Hoeffding term.
    tail = 2 / sum(Q(w * w, n) ** k / factorial(k) for k in range(65))
    # Lose at most one tail probability when p_F - p_B is negative, and
    # another when restricting the gain to central tables.
    target = gain_bound + 2 * tail
    assert pm * target.denominator > target.numerator * base
    print(
        n,
        "each: Fisher upper, Barnard lower, P(X-Y=d), 2*tail upper, gain >",
        float(fisher),
        num / den,
        pm / base,
        2 * float(tail),
        float(gain_bound),
        flush=True,
    )


def poisson():
    for a, b, rate, k, sides in [(25, 9, 10, 30, 1), (27, 7, 20, 60, 2)]:
        t = sum(
            Q(rate, 2) ** s
            / factorial(s)
            * sum(
                comb(s, i)
                for i in range(1 + s // 2, s + 1)
                if b * (2 * i - s) ** 2 >= a * s
            )
            for s in range(1, k + 1)
        )
        # Rational upper bound for exp(rate), using the geometric tail.
        upper = sum(Q(rate**i, factorial(i)) for i in range(100))
        upper += Q(rate**100, factorial(100)) / (1 - Q(rate, 101))
        print("Poisson lower at", rate, float(sides * t / upper))
        assert sides * t / upper > (Q(5191, 100000) if sides == 1 else Q(5031, 100000))


def mask(m, n, i, j):
    """Pooled two-sided ordering by cross multiplication with Python ints."""
    s0 = i + j
    assert 0 < s0 < m + n and n * i != m * j
    a, b = (n * i - m * j) ** 2, s0 * (m + n - s0)
    return [
        [
            0 < x + y < m + n
            and (n * x - m * y) ** 2 * b >= a * (x + y) * (m + n - x - y)
            for y in range(n + 1)
        ]
        for x in range(m + 1)
    ]


def coefficients(m, n, i, j):
    tail = mask(m, n, i, j)
    c = [0] * (m + n + 1)
    for x, row in enumerate(tail):
        for y, take in enumerate(row):
            if take:
                c[x + y] += comb(m, x) * comb(n, y)
    return c


def split(t):
    """de Casteljau half split. Multiply both children's denominators by 2^N."""
    n = len(t) - 1
    left, right = [], []
    for k in range(n, -1, -1):
        left.append(t[0] << k)
        right.append(t[-1] << k)
        t = [x + y for x, y in pairwise(t)]
    return left, right[::-1]


def certify(c, tol=Q(1, 10**12)):
    """Enclose max of sum c[k] p^k (1-p)^(N-k) by exact subdivision."""
    n = len(c) - 1
    binoms = [comb(n, k) for k in range(n + 1)]
    den = lcm(*binoms)
    coeff = [u * (den // v) for u, v in zip(c, binoms)]
    lower = Q(max(coeff[0], coeff[-1]), den)
    active = [(coeff, den)]
    while active:
        k = max(range(len(active)), key=lambda j: Q(max(active[j][0]), active[j][1]))
        t, den = active.pop(k)
        high = Q(max(t), den)
        if high - lower <= tol:
            return lower, high
        lhs, rhs = split(t)
        den <<= n
        lower = max(lower, Q(lhs[-1], den))
        active.extend([(lhs, den), (rhs, den)])
    raise AssertionError("empty partition")


WITNESSES = [(1, 0), (2, 0), (2, 1), (3, 0), (3, 1), (3, 2)]


def null_mass(m, n, q, events):
    return sum(
        comb(m, i) * comb(n, j) * q ** (i + j) * (1 - q) ** (m + n - i - j)
        for i, j in events
    )


def scipy_certificates():
    m, n = 50, 200
    mass = null_mass(m, n, Q(1, 175), WITNESSES)
    print("Null mass of the six outcomes", float(mass))
    assert mass > Q(9183, 100000)
    for i, j in WITNESSES:
        c = coefficients(m, n, i, j)
        lo, hi = certify(c)
        assert lo <= hi and hi - lo <= Q(1, 10**12)
        if (i, j) == (1, 0):
            assert Q(9203192391, 10**11) < lo <= hi < Q(9203192393, 10**11)
        print(
            (i, j),
            "global p bounds (rounded for display)",
            float(lo),
            float(hi),
            "p at one half",
            float(Q(sum(c), 2 ** (m + n))),
            flush=True,
        )


def second_case():
    events = [(1, 0), (2, 0), (3, 0), (3, 1), (3, 2)]
    mass = null_mass(133, 891, Q(1, 1024), events)
    assert mass > Q(5118, 100000)
    print("Null mass of five outcomes", float(mass), flush=True)
    lo, hi = certify(coefficients(133, 891, 1, 0), Q(1, 10**9))
    assert lo > Q(54982581, 10**9) and hi < Q(54982583, 10**9)
    print("133 vs 891 global p bounds (rounded)", float(lo), float(hi), flush=True)


if __name__ == "__main__":
    small()
    exact_region()
    poisson()
    balanced(6800, 97, 400, Q(507, 1000), 25, 9, 5, 30, 1, Q(68, 10000))
    balanced(149000, 536, 2000, Q(502, 1000), 27, 7, 10, 60, 2, Q(14, 10000))
    scipy_certificates()
    second_case()
    print("All exact inequalities passed.")
