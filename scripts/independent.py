"""Second derivation. No imports from the primary checker or from SciPy.

Balanced Fisher tails use normalized adjacent-weight ratios with an
outward integer enclosure. Software maxima use positive-polynomial bounds
in odds coordinates instead of Bernstein subdivision.
"""

from fractions import Fraction as Q
from math import comb, factorial

if not __debug__:
    raise RuntimeError("Enable assertions")


def small():
    # Compare the conditional tail of |X-Y| directly with a score envelope.
    f = e = diff = 0
    fisher2 = pooled2 = 0
    f_only, b_only = set(), set()
    n = 42
    choose = [comb(n, x) for x in range(n + 1)]
    for s in range(85):
        row = range(max(0, s - n), min(n, s) + 1)
        mass = {x: choose[x] * choose[s - x] for x in row}
        for i in row:
            j = s - i
            w = mass[i] * 3**i * 7 ** (n - i) * 999 ** (n - j)
            ft = sum(
                mass[x] for x in row if abs(2 * x - s) >= abs(i - j)
            ) * 10000 <= sum(mass.values())
            bt = 49 * (i - j) ** 2 > 9 * s * (84 - s)
            w2 = mass[i] * 71 ** (n + i - j) * 29 ** (n - i + j)
            fisher2 += ft * w2
            pooled2 += bt * w2
            if ft and not bt:
                f_only.add((i, j))
            if bt and not ft:
                b_only.add((i, j))
            if ft:
                f += w
            if bt:
                e += w
            if 0 < s < 84 and 49 * (i - j) ** 2 >= 9 * s * (84 - s):
                diff += mass[i]
    assert f_only == {(13, 0), (0, 13), (29, 42), (42, 29)}
    assert len(b_only) == 28 and min(j for i, j in b_only) == 3
    reverse = pooled2 - fisher2
    assert 10000 * reverse > 767 * 100**84
    edge = min(comb(42, 13) * p**13 * (1 - p) ** 29 for p in (Q(1, 4), Q(7, 20)))
    rectangle = edge * Q(99, 100) ** 42 - comb(42, 3) * Q(1, 100) ** 3
    assert rectangle > Q(478, 10000)
    print("Only Fisher", sorted(f_only), "Only pooled", len(b_only))
    print(
        "Fisher and pooled power at (0.71, 0.29)", fisher2 / 100**84, pooled2 / 100**84
    )
    print("Reverse gain", reverse / 100**84, "rectangle bound", float(rectangle))
    d = 10**168
    assert 10000 * diff > 2**84 and 10**8 * (f - e) > 12561124 * d
    print("Exact difference numerator", f - e)
    print("42 Fisher, exact pooled, advantage", f / d, e / d, (f - e) / d)


def balanced(n, d, w, p, a, b, r, L, h, target):
    # Work forward on the positive half of the central hypergeometric.
    # The nearest-to-mode weight is one. Recur with directed rounding.
    s = n - ((n - d) % 2)
    first = (s + 1) // 2
    lo = hi = 10**36
    weight = tail = 0
    for x in range(first, s + 1):
        weight += lo * (1 if 2 * x == s else 2)
        if 2 * x >= s + d:
            tail += hi
        num, den = (n - x) * (s - x), (x + 1) * (n - s + x + 1)
        lo, hi = lo * num // den, (hi * num + den - 1) // den
    assert 20 * h * tail < weight
    # Bound a subset of null outcomes via two independent binomial pmfs.
    # Only evaluate probabilities rounded down, using exact starting values.
    u = 10**27
    probs = [u * pow(n - r, n) // pow(n, n)]
    for x in range(L):
        probs.append(probs[-1] * (n - x) * r // ((x + 1) * (n - r)))
    partial = h * sum(
        probs[x] * probs[y]
        for x in range(L + 1)
        for y in range(x)
        if x + y <= L and b * (x - y) ** 2 >= a * (x + y)
    )
    assert 20 * partial > u * u and 2 * n * d * d * b <= a * (n - w) * (n + w)
    # Count success pairs directly inside the central event, with X-Y=d.
    # This needs only one Hoeffding penalty, bounded via exp(1)>2.7.
    start = (n - w + d + 1) // 2
    X, Y = start, start - d
    z = comb(n, X) * comb(n, Y) * p ** (n + d) * (1000 - p) ** (n - d)
    acc = z
    while X + Y + 2 <= n + w:
        z, rem = divmod(z * (n - X) * (n - Y), (X + 1) * (Y + 1))
        assert not rem
        acc += z
        X, Y = X + 1, Y + 1
    penalty = 2 * Q(10, 27) ** (w * w // n)
    base = 1000 ** (2 * n)
    assert acc * 10**10 // base > (target + penalty) * 10**10
    print(
        n,
        "Fisher upper, null lower, gain lower",
        h * tail / weight,
        partial / u**2,
        acc / base - float(penalty),
        flush=True,
    )


def boundary():
    # Sharpness of the divergence regime.
    for s in range(1, 100):
        num = 2 * sum(
            comb(s, j)
            for j in range(1 + s // 2, s + 1)
            if 10000 * (2 * j - s) ** 2 >= 223**2 * s
        )
        if s == 5:
            assert 16 * num == 2**s
        else:
            assert 1000 * num < 42 * 2**s
    lam = Q(101, 100)
    u = sum(lam**i / factorial(i) for i in range(25))
    u += lam**25 / factorial(25) / (1 - lam / 26)
    gain = (sum(lam**i / factorial(i) for i in range(6)) + Q(1, 120)) / u - 1
    assert gain > Q(24, 10000)
    print("Rare alternative, reverse advantage", float(gain), flush=True)


def polynomial(m, n, i, j, low, high):
    # The cross product is independently derived from squared risk differences.
    N = m + n

    def score(x, y):
        p = Q(x + y, N)
        return (Q(x, m) - Q(y, n)) ** 2 / (p * (1 - p)) if 0 < p < 1 else Q(0)

    t = score(i, j)
    A, B = [comb(m, x) for x in range(m + 1)], [comb(n, y) for y in range(n + 1)]
    c = [
        sum(
            A[x] * B[s - x]
            for x in range(max(0, s - n), min(m, s) + 1)
            if score(x, s - x) >= t
        )
        for s in range(N + 1)
    ]
    assert c == c[::-1]
    # In odds z, the convex polynomial lies below its chord L(z).
    # The ratio L(z)/(1+z)^N has at most one interior maximum.
    memo = {}

    def value(a):
        if a not in memo:
            x, y = a.numerator, a.denominator
            acc = 0
            f = 1
            for v in reversed(c):
                acc = acc * x + v * f
                f *= y
            memo[a] = Q(acc, f // y)
        return memo[a]

    best = Q(0)
    todo = [(Q(0), Q(1))]
    while todo:
        a, b = todo.pop()
        fa, fb = value(a), value(b)
        best = max(best, fa / (1 + a) ** N, fb / (1 + b) ** N)
        assert best < high
        slope = (fb - fa) / (b - a)
        assert slope > 0
        # Avoid raising a large rational stationary point to the Nth power.
        # If the derivative has constant sign the endpoint check suffices.
        if slope * (1 + a) <= N * fa or slope * (1 + b) >= N * fb:
            continue
        if fb < high * (1 + a) ** N:
            continue
        # Chord error can be bounded via second derivatives, but a tangent
        # to (1+z)^N at the midpoint suffices to prove the upper inequality.
        m0 = (a + b) / 2
        t0 = high * (1 + m0) ** (N - 1)
        if fa < t0 * (1 + m0 + N * (a - m0)) and fb < t0 * (1 + m0 + N * (b - m0)):
            continue
        todo.extend([(a, m0), (m0, b)])
    assert low < best < high
    print(
        (m, n, i, j), "enclosure checked by chords", float(best), len(memo), flush=True
    )


if __name__ == "__main__":
    small()
    boundary()
    balanced(6800, 97, 400, 507, 25, 9, 5, 30, 1, Q(68, 10000))
    balanced(149000, 536, 2000, 502, 27, 7, 10, 60, 2, Q(14, 10000))
    polynomial(50, 200, 1, 0, Q(9203192391, 10**11), Q(9203192393, 10**11))
    polynomial(133, 891, 1, 0, Q(54982581, 10**9), Q(54982583, 10**9))
    print("Independent checks passed.")
