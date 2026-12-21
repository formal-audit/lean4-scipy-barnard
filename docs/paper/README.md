# When Fisher’s exact test beats pooled Barnard testing

[Manuscript](main.pdf) · [AMS source](main.tex) · [Results](../results.md) · [Verification](../verification.md)

Run pdfLaTeX from the repository root with the AMS article class, geometry, booktabs, microtype, xcolor, graphicx and hyperref installed. Output goes to `.lake/paper/`.

```sh
mkdir -p .lake/paper
(
  cd docs/paper
  for pass in 1 2 3; do
    pdflatex -interaction=nonstopmode -halt-on-error -output-directory=../../.lake/paper main.tex
  done
)
```

The source includes [tail.pdf](tail.pdf). To regenerate it separately, run the following from the repository root with ReportLab 4.4.10 available.

```sh
mkdir -p .lake/figure
(cd .lake/figure && python3 ../../scripts/figure.py)
pdftocairo -png -singlefile -r 216 .lake/figure/tail.pdf .lake/figure/tail
```

The [figure program](../../scripts/figure.py) computes the inclusion mask with integers and samples the curve with floating-point arithmetic. The [global maximum certificates](../verification.md#exact-arithmetic) use rational arithmetic.
