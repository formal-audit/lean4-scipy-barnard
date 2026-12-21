"""Scale the group sizes with the Sobol budget. The public calls are
unmodified. Repeated instrumented runs separately verify the score mask.
"""

from fractions import Fraction as Q
from unittest.mock import patch

import numpy as np
import scipy
from scipy import stats
from scipy.stats import _hypotests as hyp

if not __debug__:
    raise RuntimeError("Enable assertions")
print("NumPy", np.__version__, "SciPy", scipy.__version__, flush=True)


def check_budget(k):
    m = k * 25 // 16
    n = 4 * m
    N = m + n
    obs = [[1, 0], [m - 1, n]]
    v = stats.barnard_exact(obs, n=k).pvalue
    # Compare scaled differences 4x-y to the observed value 4.
    x, y = np.arange(m + 1, dtype=np.int64)[:, None], np.arange(n + 1, dtype=np.int64)
    s = x + y
    mask = (0 < s) & (s < N) & ((4 * x - y) ** 2 * (N - 1) >= 16 * s * (N - s))
    raw = hyp.shgo

    def instrumented(f, *args, **kw):
        assert np.array_equal(mask, kw["args"][2])
        return raw(f, *args, **kw)

    with patch.object(hyp, "shgo", instrumented):
        assert abs(v - stats.barnard_exact(obs, n=k).pvalue) < 1e-12
    mass = Q(m, N) * Q(N - 1, N) ** (N - 1)
    print(
        "budget",
        k,
        "groups",
        m,
        n,
        "returned",
        float(v),
        "null mass of (1,0)",
        float(mass),
        flush=True,
    )
    assert v < 0.05 and mass > Q(735, 10000)


for points in (32, 64, 128, 256):
    check_budget(points)
