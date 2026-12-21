# Verification guide

[Results and scope](results.md) · [Manuscript build](paper/README.md) · [Project layout](layout.md)

## Lean

Use [Lean 4.37.1](../lean-toolchain) via Elan. The [manifest](../lake-manifest.json) uses only the bundled standard library. Comparator needs Linux and bubblewrap. Run the following from the repository root.

```sh
lake build
lake env lean scripts/Audit.lean
python3 scripts/check_sync.py
lake env lake comparator --config=Palomar/comparator.json
```

| Check | Meaning |
| --- | --- |
| [Build](../lakefile.toml) | Elaborates the library and the Palomar modules. The `sorry` warnings in [Challenge](../Palomar/Challenge.lean) mark statements for Comparator. |
| [Audit](../scripts/Audit.lean) | Imports full proof bodies for each library module and [Solution](../Palomar/Solution.lean). Every project declaration must use only a subset of `propext`, `Classical.choice` and `Quot.sound`. [Axiom output](outputs/lean.txt) |
| [Synchronization](../scripts/check_sync.py) | Checks the shared definition block, compared theorem names, metadata alignment, README coverage, audit imports, power numerator and local documentation links. |
| [Comparator](../Palomar/comparator.json) | Compares the standalone Challenge with the Solution in a sandbox and checks the permitted axioms and proof terms with Lean and NanoDa. |

The formal statements use natural-number weights. For rates $a/b,c/d$, divide `power m n a b c d r` by $b^m d^n$. The pooled predicate quantifies over $0\le a\le b$ with $b>0$. Polynomial continuity extends the bound from rational to real rates in [§8](paper/main.pdf#page=13). The formalization of the software examples begins with explicit rejection conditions on a Boolean rule.

## Exact arithmetic

Run with Python 3.12 and assertions enabled. The arithmetic checks use only the standard library.

```sh
bash scripts/check.sh
```

The script runs [verify.py](../scripts/verify.py) and [independent.py](../scripts/independent.py) and compares their outputs with [the primary transcript](outputs/verify.txt) and [the independent transcript](outputs/independent.txt). The programs test inequalities with integers or rational numbers. Decimals are for display.

| Problem | Primary calculation | Independent calculation |
| --- | --- | --- |
| Balanced comparison | Hypergeometric probability ordering, half-rate witnesses and diagonal prefix bounds | Absolute differences at each fixed total, region differences, power sums and the rectangle estimate |
| Large balanced designs | Central hypergeometric complement and exact rare-null mass with a common denominator | Outward rounding of successive mass ratios, a lower bound on rare binomial probabilities and direct summation inside the central window |
| Poisson witnesses | Truncated Poisson mixtures and a Taylor remainder for the exponential | Small-total inequalities and limiting gain for the rare alternative |
| Global maxima at $(1,0)$ | Integer Bernstein coefficients and de Casteljau subdivision | Rational chords and tangents in odds coordinates |

The analytic proofs in sections 3 through 5 and the general grid bounds in §7 are in the manuscript. The arithmetic checks cover their specified finite calculations.

## SciPy experiments

Use Python 3.12.16, NumPy 2.3.5 and a separate environment for each SciPy version. The loop creates virtual environments under the ignored Lake directory.

```sh
set -e
export OPENBLAS_NUM_THREADS=1
for version in 1.17.0 1.18.1; do
  python3.12 -m venv ".lake/scipy-$version"
  py=".lake/scipy-$version/bin/python"
  "$py" -m pip install "numpy==2.3.5" "scipy==$version"
  "$py" scripts/reproduce.py
  "$py" scripts/all_tables.py
  "$py" scripts/budgets.py
done
```

| Experiment | SciPy 1.17.0 | SciPy 1.18.1 |
| --- | --- | --- |
| [Default calls and masks](../scripts/reproduce.py) | [Trace](outputs/reproduce-1.17.0.txt) | [Trace](outputs/reproduce-1.18.1.txt) |
| [Every balanced table at level $10^{-4}$](../scripts/all_tables.py) | [Decisions](outputs/all-1.17.0.txt) | [Decisions](outputs/all-1.18.1.txt) |
| [Scaled designs and Sobol budgets](../scripts/budgets.py) | [Results](outputs/budgets-1.17.0.txt) | [Results](outputs/budgets-1.18.1.txt) |

Each public call uses successes in the first row and groups in columns. The trace and budget programs repeat calls with an instrumented optimizer to compare the inclusion masks with integer cross products. They rely on SciPy's private optimizer interface. The balanced enumeration uses the public functions throughout. Agreement at the specified level does not imply exact numerical equality of the reported $p$-values.

## Palomar

The [manual preflight workflow](../.github/workflows/palomar-preflight.yml) targets the selected GitHub commit and passes [Palomar/comparator.json](../Palomar/comparator.json) and [Palomar/formalization.yaml](../Palomar/formalization.yaml) to the pinned verifier. The [registry policy](https://github.com/PalomarRegistry/PalomarPolicy/blob/main/CONTRIBUTING.md) and [mechanical preflight instructions](https://github.com/PalomarRegistry/PalomarSubmission#readme) describe the public repository and exact-commit requirements. A local Comparator verdict covers the mathematical statements. The hosted workflow checks the submitted repository snapshot.
