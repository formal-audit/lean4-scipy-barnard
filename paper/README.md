# Manuscript and data

Compile the [source](fisher_barnard.tex) with Tectonic, or run pdfLaTeX twice with the AMS article class and the packages in the preamble.

```sh
cd paper
tectonic fisher_barnard.tex
```

The vector figure [tail.pdf](tail.pdf) is included. To regenerate it within this directory, run `python figure.py` with ReportLab 4.4.10. It uses the exact integer inclusion mask and renders the probability curve with floating-point arithmetic. The proof of the maximum uses separate rational certificates.

The [verification guide](../VERIFICATION.md) documents the scripts, software versions and formalization. For a direct check in this directory, run the following.

```python
from verify import coefficients, certify
low, high = certify(coefficients(50, 200, 1, 0))
print(float(low), float(high))
```

The arguments are the two group sizes and their success counts. This implementation handles a nonzero absolute pooled score. Its runtime increases with the total number of observations.
