# Chapter 33: Linear Projections and Hidden Markov Models (Appendix B)

**Lines**: 31729–31898 | **Pages**: 1400–1404 | **Equations**: 0 tagged, 29 untagged plausible, 3 untagged suspect, 1 tagged wrong chapter | **Viz keys**: 0


## Section B.1: Linear projections

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | — | `$$\frac{1}{(1+r)a + w - a'} = \beta V'(a')$$` | For reference we state the following theorems about linear least-squares projections. We let Y be an ( n × 1) vector of  | untagged_plausible |  | 0 |
| 2 | — | `$$a' = \frac{1}{\beta}\,a + w - \frac{w}{B}$$` | Letting x = X -EX and y = Y -EY , we define the following covariance matrices | untagged_plausible |  | 0 |
| 3 | — | `$$a^* = \bar{a} - \beta w < \bar{a}$$` | [NEEDS DESCRIPTION] | untagged_suspect |  | 0 |
| 4 | — | `$$W(a,1) = \log\!\left(\frac{w}{B}\right) - B + \beta\!\left\{\frac{1}{1-\beta}\!\left[\log\!\left(\frac{B}{\beta}\righ...$$` | This equation states that the errors from the projection are orthogonal to each variable included in X . | untagged_plausible |  | 1400 |
| 5 | — | `$$= \frac{1}{1-\beta}\!\left[\log\!\left(\frac{B}{\beta}\right) - 1\right] + \frac{B}{\beta w}\,a = V(a)$$` | Theorem B.1.3. (Orthogonality principle) | untagged_plausible |  | 1400 |
| 6 | — | `$$\frac{1}{(1+r)a + w - a'} = \beta V'(a')$$` | Suppose that | untagged_plausible |  | 1400 |
| 7 | — | `$$a' = \frac{1}{\beta}\,a - \frac{w}{B}$$` | /negationslash | untagged_plausible |  | 1400 |

## Section B.2: Hidden Markov models

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 8 | — | `$$W(a,0) = \log\!\left(\frac{w}{B}\right) + \beta\!\left\{\frac{1}{1-\beta}\!\left[\log\!\left(\frac{B}{\beta}\right) -...$$` | Consider an N -state Markov chain. We can represent the state space in terms of the unit vectors S x = { e 1 , . . . , e | untagged_plausible |  | 1401 |
| 9 | — | `$$= \frac{1}{1-\beta}\!\left[\log\!\left(\frac{B}{\beta}\right) - 1\right] + \frac{B}{\beta w}\,a = V(a)$$` | With these definitions, we have | untagged_plausible |  | 1401 |
| 10 | — | `$$W(a, 0) = \log(c) + \beta V(a')$$` | With these definitions, we have | untagged_plausible |  | 1401 |
| 11 | — | `$$= \log\left(\frac{w}{B}\right) + \beta \left\{ \frac{1}{1-\beta} \left[ \log\left(\frac{w}{B}\right) - 1 \right] + \f...$$` | which implies the linear 'state-space' representation | untagged_plausible |  | 1401 |
| 12 | — | `$$= \frac{1}{1-\beta} \left( \log\left(\frac{w}{B}\right) - 1 \right) + \frac{B}{\beta w} a = V(a)$$` | We want to append a 'measurement equation.' Suppose that x t is not observed, but that y t , a noisy function of x t , i | untagged_plausible |  | 1401 |
| 13 | — | `$$a_t = \underline{a} + \beta w = \frac{\beta w}{1-\beta} [B^{-1} - 1] + \beta w < \frac{\beta w}{1-\beta} B^{-1} - \be...$$` | We want to append a 'measurement equation.' Suppose that x t is not observed, but that y t , a noisy function of x t , i | untagged_plausible |  | 1401 |
| 14 | — | `$$\text{Prob}(y_t = f_j \mid x_t = e_i) = Q_{ij}$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 1401 |
| 15 | — | `$$\frac{K}{L} = \frac{1}{\beta}\frac{K}{\beta L} = w - \frac{w}{BL}$$` | which suggests the 'observer equation' | untagged_plausible |  | 1402 |
| 16 | 31.9.9 | `$$\frac{K}{\gamma L} = \frac{1}{\gamma} \frac{K}{L} = w - \frac{w}{BL}$$` | It follows from the definition of u t that E u t \| x t = 0. Thus, we have the linear state-space system | tagged_wrong_chapter |  | 1402 |

## Section B.3: Nonlinear filtering

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 17 | — | `$$\mu_t(i) = \text{Prob}\{x_t = i \mid y_1 = \eta_1, \ldots, y_t = \eta_t\}$$` | We seek a recursive formula for computing the conditional distribution of the hidden state: | untagged_plausible |  | 1402 |
| 18 | — | `$$p(\xi_t, \eta_1, \ldots, \eta_t) = \text{Prob}\{x_t = \xi_t, y_1 = \eta_1, \ldots, y_t = \eta_t\}$$` | Denote the history of observed y t 's up to t as η t = col ( η 1 , . . . , η t ) . Define the conditional probabilities | untagged_plausible |  | 1402 |
| 19 | — | `$$x_{t+1}x'_{t+1} = P'x_t(P'x_t)' + P'x_tv'_{t+1}$$` | 1 Notice that | untagged_plausible |  | 1402 |
| 20 | — | `$$+ v_{t+1}(P'x_t)' + v_{t+1}v'_{t+1}$$` | 1 Notice that | untagged_suspect |  | 1402 |
| 21 | — | `$$v_{t+1}v'_{t+1} = \text{diag}(P'x_t) + \text{diag}(v_{t+1}) - P'\text{diag}\,x_t P$$` | Substituting into this equation the facts that x t +1 x ′ t +1 = diag x t +1 = diag ( P ′ x t )+diag v t +1 gives | untagged_plausible |  | 1402 |
| 22 | — | `$$- P'x_tv'_{t+1}(P'x_t)'$$` | Substituting into this equation the facts that x t +1 x ′ t +1 = diag x t +1 = diag ( P ′ x t )+diag v t +1 gives | untagged_suspect |  | 1402 |
| 23 | — | `$$E\left[v_{t+1}v'_{t+1} \mid x_t\right] = \text{diag}(P'x_t) - P'\text{diag}\,x_t P$$` | It follows that | untagged_plausible |  | 1402 |
| 24 | — | `$$E\left[u_t u'_t \mid x_t\right] = \text{diag}(Q'x_t) - Q'\text{diag}\,x_t Q$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 1402 |
| 25 | — | `$$p(\xi_t \mid \eta^t) = \frac{p(\xi_t, \eta_t \mid \eta^{t-1})}{\sum_{\xi_t} p(\eta_t \mid \xi_t) p(\xi_t \mid \eta^{t...$$` | and assume p ( η 1 , . . . , η t ) $\neq$ 0. Then apply the calculus of conditional expectations to compute | untagged_plausible |  | 1403 |
| 26 | — | `$$= \frac{\sum_{\xi_{t-1}} p(\eta_t \mid \xi_t) \, p(\xi_t \mid \xi_{t-1}) p(\xi_{t-1} \mid \eta^{t-1})}{\sum_{\xi_t} \...$$` | and assume p ( η 1 , . . . , η t ) $\neq$ 0. Then apply the calculus of conditional expectations to compute | untagged_plausible |  | 1403 |
| 27 | — | `$$\mu_t(i+1) = \frac{\sum_k Q_{kj} P_{ki} \mu_t(i)}{\sum_l \sum_k Q_{lj} P_{lk} \mu_t(k)}$$` | This result can be written | untagged_plausible |  | 1403 |
| 28 | — | `$$\hat{\mu}(t+1) = \text{diag}(Q_j) P' \mu(t)$$` | where η t +1 = j is the value of y at t +1 We can represent this recursively as | untagged_plausible |  | 1403 |
| 29 | — | `$$\mu(t+1) = \frac{\hat{\mu}(t+1)}{<\hat{\mu}(t+1), \underline{1}>}$$` | where η t +1 = j is the value of y at t +1 We can represent this recursively as | untagged_plausible |  | 1403 |
| 30 | — | `$$p(\xi_t, \eta_t \mid \eta^{t-1}) = \sum_{\xi_{t-1}} p(\xi_t, \eta_t, \xi_{t-1} \mid \eta^{t-1})$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 1403 |
| 31 | — | `$$= \sum_{\xi_{t-1}} p(\xi_t, \eta_t \mid \xi_{t-1}, \eta^{t-1}) p(\xi_{t-1} \mid \eta^{t-1})$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 1403 |
| 32 | — | `$$p(\xi_t, \eta_t \mid \xi_{t-1}, \eta^{t-1}) = p(\xi_t \mid \xi_{t-1}, \eta^{t-1}) p(\eta_t \mid \xi_t, \xi_{t-1}, \et...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 1403 |
| 33 | — | `$$= p(\xi_t \mid \xi_{t-1}) p(\eta_t \mid \xi_t)$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 1403 |

## Flagged for Review (4 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 1402

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 1402
```
