---
title: Mathematical Markdown conversion test
---

# Standard notation

Inline: $\zeta(s)$ and \(s=\sigma+it\).

$$
\zeta(s)=\prod_p(1-p^{-s})^{-1},\qquad \Re(s)>1.
$$

\[
P(u)=\sum_{p,k\geq 1}(\log p)\delta(u-k\log p).
\]

# Exported notation (intentionally escaped)

\\[ F(s)=\sum\_{n=1}^{\infty}\frac{f(n)}{n^s}. \\]

\\[ \mathcal D[f]\(s) = \mathcal D[g]\(s). \\]

\\[ 1\<p_1\leq p_2,\qquad f\*g,\qquad \mu_f\*\mu_g. \\]

\\[ \mathcal D\[f\*g\]\(s)=\mathcal D[f]\(s)\mathcal D[g]\(s). \\]

# Code is not modified

```text
\sum\_ and f\*g and \\[ ... \\]
```
