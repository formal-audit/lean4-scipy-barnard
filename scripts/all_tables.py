"""Compare every public default decision, without assuming table symmetries."""

from math import comb

import numpy as np
import scipy
from scipy import stats

if not __debug__:
    raise RuntimeError("Enable assertions")
print("NumPy", np.__version__, "SciPy", scipy.__version__, flush=True)
n = 42
den = 10**168
diffs = [[], []]
powers = [0, 0]
counts = [0, 0]
for i in range(43):
    for j in range(43):
        table = [[i, j], [42 - i, 42 - j]]
        s = i + j
        observed = comb(n, i) * comb(n, j)
        masses = [
            comb(n, jj) * comb(n, s - jj) for jj in range(max(0, s - n), min(n, s) + 1)
        ]
        decisions = (
            10000 * sum(t for t in masses if t <= observed) <= sum(masses),
            49 * (i - j) ** 2 > 9 * s * (84 - s),
        )
        for k, fn in enumerate((stats.fisher_exact, stats.barnard_exact)):
            pv = float(fn(table).pvalue)
            if not 0 <= pv <= 1:
                raise AssertionError((fn.__name__, i, j, pv))
            if (pv <= 1e-4) != decisions[k]:
                diffs[k].append([i, j, pv])
            if pv <= 1e-4:
                powers[k] += observed * 3**i * 7 ** (n - i) * 999 ** (n - j)
                counts[k] += 1
for k, label in enumerate(("Fisher", "pooled Barnard")):
    print(label, counts[k], "rejections of 1849 tables, power", powers[k] / den)
    print("Decision differences from mathematical rule", diffs[k])
print("Difference numerator", powers[0] - powers[1])
print("Advantage", (powers[0] - powers[1]) / den)
assert not any(diffs), diffs
