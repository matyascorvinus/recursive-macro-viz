# Chapter 32: Functional Analysis (Appendix A)

**Lines**: 31364–31728 | **Pages**: 1388–1399 | **Equations**: 1 tagged, 39 untagged plausible, 6 untagged suspect, 3 tagged wrong chapter | **Viz keys**: 0


## Section A.1: Metric spaces and operators

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | — | `$$L = \int zn(z) \, dJ(z)$$` | Example A.5. Let X = C [0 , T ] be the set of all continuous functions mapping the interval [0 , T ] into R . We conside | untagged_plausible |  | 1388 |
| 2 | — | `$$K = \int a \, dJ(z)$$` | Example A.6. Let X = C [0 , T ] be the set of all continuous functions mapping the interval [0 , T ] into R . We conside | untagged_plausible |  | 1388 |
| 3 | — | `$$F(L, K) + (1-\delta)K = \int \left\{ u[c(z)] + c(a,z) \right\} dJ(z)$$` | Proof. Fix any /epsilon1 &gt; 0. Let x 0 ∈ X be the limit of { x n } . Then for all m,n one has | untagged_plausible |  | 1388 |
| 4 | — | `$$\frac{1}{c} - \lambda = 0$$` | We now consider two examples of sequences in metric spaces. The examples are designed to illustrate aspects of the conce | untagged_plausible |  | 1389 |
| 5 | — | `$$-\lambda + \beta V'(a') = 0$$` | Now, in { C [0 , 1] , d 2 ( x, y ) } , the sequence x n ( t ) is a Cauchy sequence. To verify this claim, calculate | untagged_suspect |  | 1389 |
| 6 | — | `$$BG'(z^*) z^* - \lambda w z^* G'(z^*) = 0$$` | As our second example, we consider the space { C [0 , T ] , d ∞ ( x, y ) } . We consider the sequence x n ( t ) = t n .  | untagged_plausible |  | 1389 |
| 7 | — | `$$1 + r = \frac{1}{\beta}$$` | Direct calculations show that, for fixed m , | untagged_suspect |  | 1389 |
| 8 | — | `$$c = \frac{wz^*}{B}$$` | Parenthetically we may note that | untagged_suspect |  | 1389 |
| 9 | — | `$$(l_p[0,\infty), d_p), \qquad 1 \leq p < \infty$$` | The following metric spaces are complete: | untagged_plausible |  | 1390 |
| 10 | — | `$$(l_{\infty}[0,\infty), d_{\infty})$$` | The following metric spaces are complete: | untagged_suspect |  | 1390 |
| 11 | — | `$$(C[0,T], d_{\infty})$$` | The following metric spaces are complete: | untagged_suspect |  | 1390 |
| 12 | — | `$$(C[0,T], d_p), \qquad 1 \leq p < \infty$$` | The following metric spaces are not complete: | untagged_plausible |  | 1390 |
| 13 | — | `$$d[f(x), f(y)] \leq k d(x,y) \qquad \text{for all } x, y \in X$$` | Definition A.1.7. Let ( X,d ) be a metric space and let f : X → X . We say that f is a contraction or contraction mappin | untagged_plausible |  | 1391 |
| 14 | — | `$$d(x_n, x_m) = d[f^n(x), f^m(x)] = d[f^m(x_{n-m}), f^m(x)]$$` | Proof. Let x be any point in X . Define x 1 = f ( x ) , x 2 = f ( x 1 ) , . . . . Express this as x n = f n ( x ). To sh | untagged_plausible |  | 1391 |
| 15 | — | `$$\leq k d[f^{m-1}(x_{n-m}), f^{m-1}(x)]$$` | Proof. Let x be any point in X . Define x 1 = f ( x ) , x 2 = f ( x 1 ) , . . . . Express this as x n = f n ( x ). To sh | untagged_plausible |  | 1391 |
| 16 | — | `$$(*) \qquad d(x_n, x_m) \leq k^m d(x_{n-m}, x)$$` | By induction, we get | untagged_plausible |  | 1391 |
| 17 | — | `$$d(x_n, x_m) \leq k^m[d(x_{n-m}, x_{n-m-1}) + \ldots + d(x_2, x_1) + d(x_1, x)]$$` | When we repeatedly use the triangle inequality, the preceding inequality implies that | untagged_plausible |  | 1391 |
| 18 | — | `$$d(x_n, x_m) \leq k^m(k^{n-m-1} + \ldots + k + 1)d(x_1, x)$$` | Applying ( ∗ ) gives | untagged_plausible |  | 1391 |
| 19 | — | `$$(\dagger) \qquad d(x_n, x_m) \leq k^m \sum_{i=0}^{\infty} k^i d(x_1, x) = \frac{k^m}{1-k}d(x_1, x)$$` | Because 0 ≤ k &lt; 1, we have | untagged_plausible |  | 1392 |
| 20 | — | `$$0 < d(x_0, y_0) = d[f(x_0), f(y_0)] \leq k d(x_0, y_0) < d(x_0, y_0)$$` | To show that the fixed point x 0 is unique, assume the contrary. Assume that x 0 and y 0 , x 0 = y 0 , are two fixed poi | untagged_plausible |  | 1392 |
| 21 | — | `$$T(x) \leq T(y + d(x,y)) \leq T(y) + \beta d(x,y)$$` | Proof. For all x, y ∈ X , x ≤ y + d ( x, y ). Applying properties (a) and (b) to this inequality gives | untagged_plausible |  | 1393 |
| 22 | — | `$$T(y) \leq T(x) + \beta d(x,y)$$` | Exchanging the roles of x and y and using the same logic implies | untagged_plausible |  | 1393 |
| 23 | — | `$$d(T(x), T(y)) \leq \beta d(x,y). \quad \blacksquare$$` | Combining these two inequalities gives \| T ( x ) -T ( y ) \| ≤ βd ( x, y ) or | untagged_plausible |  | 1393 |

## Section A.2: Discounted dynamic programming

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 24 | A.2.1 | `$$v(x) = \max_{u \in R^k}\{r(x, u) + \beta v(x')\}, \qquad x' \leq g(x, u), \qquad 0 < \beta < 1$$` | We study the functional equation associated with a discounted dynamic programming problem: | tagged |  | 1393 |
| 25 | — | `$$Tv = \max_{u \in R^k}\{r(x, u) + \beta v(x')\}, \qquad x' \leq g(x, u), \quad x \in X$$` | We define the operator | untagged_plausible |  | 1393 |
| 26 | — | `$$Tv = \max_{u \in R^k}\{r(x, u) + \beta v(x')\}, \qquad x' \leq g(x, u)$$` | We now establish that T is a contraction by verifying Blackwell's pair of sufficient conditions. First, suppose that v ( | untagged_plausible |  | 1394 |
| 27 | — | `$$\geq \max_{u \in R^k}\{r(x, u) + \beta w(x')\}, \qquad x' \leq g(x, u)$$` | We now establish that T is a contraction by verifying Blackwell's pair of sufficient conditions. First, suppose that v ( | untagged_plausible |  | 1394 |
| 28 | — | `$$= Tw$$` | We now establish that T is a contraction by verifying Blackwell's pair of sufficient conditions. First, suppose that v ( | untagged_suspect |  | 1394 |
| 29 | — | `$$T(v + c) = \max_{u \in R^k}\{r(x, u) + \beta(v(x') + c)\}, \quad x' \leq g(x, u)$$` | Thus, T is monotone. Next, notice that for any positive constant c , | untagged_plausible |  | 1394 |
| 30 | — | `$$= \max_{u \in R^k}\{r(x, u) + \beta v(x') + \beta c\}, \quad x' \leq g(x, u)$$` | Thus, T is monotone. Next, notice that for any positive constant c , | untagged_plausible |  | 1394 |
| 31 | — | `$$= Tv + \beta c$$` | Thus, T is monotone. Next, notice that for any positive constant c , | untagged_plausible |  | 1394 |

## Section A.2.1: Policy improvement algorithm

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 32 | — | `$$T_{\mu}(v) = T(v)$$` | For ease of exposition, in this section we shall assume that the constraint x ′ ≤ g ( x, u ) holds with equality. For th | untagged_plausible |  | 1394 |
| 33 | — | `$$T_{\mu}(v) = r[x, \mu(x)] + \beta v\{g[x, \mu(x)]\}$$` | For ease of exposition, in this section we shall assume that the constraint x ′ ≤ g ( x, u ) holds with equality. For th | untagged_plausible |  | 1394 |
| 34 | — | `$$\tilde{q}(z'\|z, \lambda) = (1 - \lambda)\pi(z'\|z) + \lambda G(z')$$` | 1. T µ is monotone. Suppose that v ( x ) ≥ w ( x ). Then | untagged_plausible |  | 1395 |
| 35 | 31.8.13 | `$$\epsilon(z'; \lambda) = (1 - \lambda) \epsilon(z') + \lambda G(z')$$` | 2. T µ discounts. For any positive constant c | tagged_wrong_chapter |  | 1395 |
| 36 | — | `$$v_{\mu}(x) = T_{\mu}[v_{\mu}(x)]$$` | Because T µ is a contraction operator, the functional equation | untagged_plausible |  | 1395 |
| 37 | — | `$$v_{\mu}(x) = \lim_{n \to \infty} T_{\mu}^n(v_0)(x)$$` | has a unique solution in the space of bounded continuous functions. This solution can be computed as a limit of iteratio | untagged_plausible |  | 1395 |
| 38 | — | `$$T_{\bar{\mu}}[v_{\mu}(x)] = T[v_{\mu}(x)]:$$` | Theorem A.2.1. Let v µ ( x ) = T µ [ v µ ( x )] . Define a new policy ¯ µ and an associated operator T ¯ µ by | untagged_plausible |  | 1395 |
| 39 | — | `$$v_{\bar{\mu}}(x) = T_{\bar{\mu}}[v_{\bar{\mu}}(x)]$$` | that is, ¯ µ is the policy that solves a one-period problem with v µ ( x ) as the terminal value function. Compute the f | untagged_plausible |  | 1395 |
| 40 | — | `$$V(a) = \begin{cases} \log\!\left[\frac{1-\beta}{\beta}\,a + w\right] - B & \text{if } a \leq \underline{a}; \\[8pt] \...$$` | Proof. From the definition of ¯ µ and T ¯ µ , we have | untagged_plausible |  | 1396 |
| 41 | 31.9.1 | `$$V(a) = \begin{cases} \log\left[\dfrac{1-\beta}{\beta} a + w\right] - B & \text{if } a \leq \underline{a}; \\[6pt] \df...$$` | [NEEDS DESCRIPTION] | tagged_wrong_chapter |  | 1396 |
| 42 | — | `$$v_{\bar{\mu}}(x) = \lim_{n \to \infty} T_{\bar{\mu}}^n[v_{\mu}(x)] \geq v_{\mu}(x)$$` | Apply T ¯ µ repeatedly to this inequality and use the monotonicity of T ¯ µ to conclude | untagged_plausible |  | 1396 |
| 43 | — | `$$v_{\mu}(x) = T_{\bar{\mu}}[v_{\bar{\mu}}(x)]$$` | This establishes the asserted inequality v ¯ µ ( x ) ≥ v µ ( x ). If v ¯ µ ( x ) = v µ ( x ) for all x ∈ X , then | untagged_plausible |  | 1396 |
| 44 | — | `$$= T[v_{\mu}(x)]$$` | This establishes the asserted inequality v ¯ µ ( x ) ≥ v µ ( x ). If v ¯ µ ( x ) = v µ ( x ) for all x ∈ X , then | untagged_plausible |  | 1396 |

## Section A.2.2: A search problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 45 | — | `$$w + \frac{1-\beta}{\beta}\,\underline{a} = \frac{w}{B} \implies \underline{a} = \frac{\beta w}{1-\beta}[B^{-1} - 1]$$` | We now study the functional equation associated with a search problem of chapter 6. The functional equation is | untagged_plausible |  | 1397 |
| 46 | — | `$$\frac{1-\beta}{\beta}\,\bar{a} = \frac{w}{B} \implies \bar{a} = \frac{\beta w}{1-\beta}\,B^{-1}$$` | We work in the space of bounded continuous functions C [0 , ¯ w ] and use the d ∞ metric | untagged_plausible |  | 1397 |
| 47 | — | `$$\frac{1-\beta}{\beta} \underline{a} + w = \frac{w}{B}$$` | We consider the operator | untagged_plausible |  | 1397 |
| 48 | 31.9.2 | `$$\underline{a} = \frac{\beta w}{1-\beta} \left[ B^{-1} - 1 \right]$$` | Evidently the operator T maps functions z in C [0 , ¯ w ] into functions T ( z ) in C [0 , ¯ w ] . We now assert that th | tagged_wrong_chapter |  | 1397 |
| 49 | — | `$$V'(a)\Big\|_{a=\underline{a}^{-}} = \frac{\beta^{-1}}{\frac{1-\beta}{\beta}\,\underline{a}+w} = \frac{B}{\beta w}$$` | Thus, T is monotone. Next, note that for any positive constant c , | untagged_plausible |  | 1398 |

## Flagged for Review (9 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 1389–1390, 1394–1397

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 1389,1390,1394,1395,1396,1397
```
