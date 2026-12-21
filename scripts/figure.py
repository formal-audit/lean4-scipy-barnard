"""Draw the null probability polynomial from the exact integer coefficients."""

import math

from reportlab.lib.colors import HexColor
from reportlab.pdfgen.canvas import Canvas
from verify import coefficients

C = coefficients(50, 200, 1, 0)


def prob(p):
    return math.fsum(c * p**i * (1 - p) ** (250 - i) for i, c in enumerate(C) if c)


doc = Canvas("tail.pdf", pagesize=(460, 137), invariant=True)
doc.setTitle("Pooled score tail probability for one event in 50 versus none in 200")
ink, muted, cyan, alert, grid = ["#182d39", "#415461", "#086478", "#a74123", "#c6d4db"]


def line(x, y, X, Y, c, w=0.4):
    doc.setStrokeColor(HexColor(c))
    doc.setLineWidth(w)
    doc.line(x, y, X, Y)


def text(x, y, t, s=8, col=muted, bold=False, align="left"):
    doc.setFillColor(HexColor(col))
    doc.setFont("Helvetica-Bold" if bold else "Helvetica", s)
    {
        "left": doc.drawString,
        "center": doc.drawCentredString,
        "right": doc.drawRightString,
    }[align](x, y, t)


def dot(x, y, c, r=1.7):
    doc.setFillColor(HexColor(c))
    doc.circle(x, y, r, fill=1, stroke=0)


def draw_panel(panel, x0, x1, limit, title):
    y0, y1 = 26, 112

    def X(p):
        return x0 + (x1 - x0) * p / limit

    def Y(p):
        return y0 + (y1 - y0) * p / 0.10

    text(x0, 124, title, 9, ink, True)
    for q in [0, 0.025, 0.05, 0.075, 0.10]:
        line(x0, Y(q), x1, Y(q), grid)
    for q, t in [(0, "0"), (0.05, ".05"), (0.10, ".10")]:
        text(x0 - 5, Y(q) - 2.6, t, 7.6, align="right")
    doc.setDash(3, 2)
    line(x0, Y(0.05), x1, Y(0.05), alert, 0.8)
    doc.setDash()
    for j in range(5):
        p = j * limit / 4
        text(X(p), 14, f"{p:g}", 7.4, align="center")
    path = doc.beginPath()
    for j in range(1001):
        p = limit * j / 1000
        (path.moveTo if not j else path.lineTo)(X(p), Y(prob(p)))
    doc.setLineWidth(1.25)
    doc.setStrokeColor(HexColor(cyan))
    doc.drawPath(path)
    for j in range(17):
        p = j / 32
        if p <= limit:
            dot(X(p), Y(prob(p)), ink, 1.65 if panel == 0 else 2.1)
    if panel == 0:
        text(x1 - 2, Y(0.05) + 5, "5% cutoff", 7.8, alert, align="right")
        dot(X(0.5), Y(prob(0.5)), alert, 2.3)
        text(x1 - 1, 39, "Default result  0.04609", 7.7, alert, True, "right")
        line(x1 - 2, 49, x1 - 0.7, Y(prob(0.5)) - 4, alert, 0.65)
    else:
        p = 0.00574881
        dot(X(p), Y(prob(p)), cyan, 2.2)
        text(X(p) + 9, Y(prob(p)) - 2, "Peak  0.09203", 8, cyan, True)
        text(X(1 / 32), 40, "First positive grid point", 7.4, ink, False, "center")
        line(X(1 / 32), 49, X(1 / 32), Y(prob(1 / 32)) - 4, ink, 0.6)


for panel, (x0, x1, limit, title) in enumerate(
    [
        (27, 229, 0.5, "A   Left half of the symmetric curve"),
        (266, 453, 0.04, "B   Near the endpoint"),
    ]
):
    draw_panel(panel, x0, x1, limit, title)
text(230, 1.5, "Common success probability under the null", 8, ink, False, "center")
doc.showPage()
doc.save()
