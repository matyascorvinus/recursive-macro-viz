# Chapter 17: Self-Insurance

**Lines**: 18280–18859 | **Pages**: 786–810 | **Equations**: 50 tagged, 10 untagged plausible, 2 untagged suspect | **Viz keys**: 1


## Section 17.2: The consumer's environment

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 17.2.1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | An agent orders consumption streams according to | tagged |  | 786 |
| 2 | 17.2.2 | `$$a_{t+1} = (1+r)(a_t - c_t) + y_{t+1}$$` | The agent can hold nonnegative amounts of a single risk-free asset that has a net rate of return r , where (1 + r ) β =  | tagged |  | 786 |
| 3 | 17.2.3 | `$$V(a) = \max_{c} \left\{ u(c) + \sum_{s=1}^{S} \beta \Pi_s V\left[(1+r)(a-c) + \bar{y}_s\right] \right\}$$` | The Bellman equation for an agent with a &gt; 0 is | tagged |  | 786 |

## Section 17.3: Nonstochastic endowment

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 4 | 17.3.1 | `$$c_t + b_t \leq \beta b_{t+1} + y_t$$` | For convenience, we temporarily use our alternative notation. We let b t be the amount of one-period debt that the consu | tagged |  | 788 |
| 5 | 17.3.2 | `$$b_{t+1} \leq 0$$` | with b 0 = 0. Here -b t is the consumer's asset position before the realization of his time t endowment. In this notatio | tagged | [VIZ: Supermartingale Convergence] | 788 |
| 6 | 17.3.3 | `$$b_t \leq \sum_{j=0}^{\infty} \beta^j y_{t+j} \equiv \bar{b}_t$$` | where in terms of b t +1 , we would express a no-borrowing constraint ( a t +1 ≥ y t +1 ) as | tagged |  | 788 |
| 7 | 17.3.4 | `$$\sum_{j=0}^{\infty} \beta^j c_t \leq \sum_{j=0}^{\infty} \beta^j y_t$$` | The no-borrowing constraint (17 . 3 . 2) is evidently more stringent than the natural borrowing constraint on one-period | tagged |  | 788 |
| 8 | 17.3.5 | `$$u'(c_t) \geq u'(c_{t+1}), \quad = \text{ if } b_{t+1} < \bar{b}_{t+1}, \quad t \geq 0$$` | Solve (17 . 3 . 1) forward and impose the initial condition b 0 = 0 and the terminal condition lim T →∞ β T +1 b T +1 =  | tagged |  | 788 |
| 9 | 17.3.6 | `$$\bar{c} = \sum_{j=0}^{\infty} \beta^j y_j$$` | When c t ≥ 0, under the natural borrowing constraints, this is the only restriction that the budget constraints (17 . 3  | tagged |  | 788 |
| 10 | 17.3.6 | `$$\frac{\bar{c}}{1 - \beta} = \sum_{j=0}^{\infty} \beta^j y_j$$` | It is possible to satisfy these first-order conditions by setting c t = c for all t ≥ 0, where c is the constant consump | tagged |  | 788 |
| 11 | 17.3.7 | `$$\sum_{j=0}^{\infty} \beta^j c_{t+j} + b_t = \sum_{j=0}^{\infty} \beta^j y_{t+j}$$` | At equality, the sequence of budget constraints (17 . 3 . 1) implies that debt b t satisfies the following equation: | tagged |  | 789 |
| 12 | — | `$$b_t = \beta^{-1} \sum_{j=0}^{\infty} \beta^j (\bar{c} - y_j) = \beta^{-1} \left[ \frac{\bar{c}}{1-\beta} - \frac{\bet...$$` | Under the particular consumption-smoothing policy (17 . 3 . 6), b t is given by | untagged_plausible |  | 789 |

## Section 17.3.1: An ad hoc borrowing constraint: nonnegative assets

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 13 | 17.3.8 | `$$u'(c_t^*) \geq u'(c_{t+1}^*), \quad = \text{ if } c_t^* < a_t^*$$` | We continue to assume a known endowment sequence but now impose a noborrowing constraint (1 + r ) -1 b t +1 ≤ 0 ∀ t ≥ 0. | tagged |  | 789 |
| 14 | 17.3.9 | `$$\sum_{j=1}^{\infty} \beta^j c_{t+j} = a_t + \sum_{j=1}^{\infty} \beta^j y_{t+j}$$` | Solving the budget constraint (17 . 2 . 2) at equality forward for a t and rearranging gives | tagged |  | 790 |
| 15 | 17.3.10 | `$$\sum_{j=0}^{\infty} \beta^j c_{t+j} = \sum_{j=0}^{\infty} \beta^j y_{t+j}$$` | At dates t ≥ 1 for which a t = y t , so that the no-borrowing constraint was binding at time t -1, (17 . 3 . 9) becomes | tagged |  | 790 |
| 16 | 17.3.11 | `$$x_t \equiv \frac{r}{1+r} \sum_{j=0}^{\infty} (1+r)^{-j} y_j$$` | In more detail, suppose that an agent arrives in period t with zero savings and knows that the borrowing constraint will | tagged |  | 791 |
| 17 | 17.3.12 | `$$\bar{c} \equiv \lim_{t \to \infty} c_t^* = \sup_t x_t \equiv \bar{x}$$` | Proposition 1: Given a borrowing constraint and a nonstochastic endowment stream, the limit of the nondecreasing optimal | tagged |  | 791 |
| 18 | — | `$$0 < \sum_{j=t}^{\tau} (1+r)^{t-j}(c_j^* - y_j) = (1+r)^{t-\tau}(c_\tau^* - a_\tau^*)$$` | Proof: We will first show that ¯ c ≤ ¯ x . Suppose to the contrary that ¯ c &gt; ¯ x . Then conditions a and b imply tha | untagged_plausible |  | 791 |
| 19 | — | `$$\sum_{j=t}^{\infty} (1+r)^{t-j} c_j^* < \sum_{j=t}^{\infty} (1+r)^{t-j} x_t = \sum_{j=t}^{\infty} (1+r)^{t-j} y_j$$` | To show that ¯ c ≥ ¯ x , suppose to the contrary that ¯ c &lt; ¯ x . Then there is an x t such that c ∗ j &lt; x t for a | untagged_plausible |  | 791 |
| 20 | — | `$$\sum_{j=1}^{\tau} (1+r)^{-j} c_j^* < a_t^* + \sum_{j=t+1}^{\infty} (1+r)^{t-j} y_j - \epsilon$$` | where the last weak inequality uses a ∗ t ≥ y t . Therefore, there is an /epsilon1 &gt; 0 and ˆ τ &gt; t such that for a | untagged_plausible |  | 792 |
| 21 | — | `$$(1+r)^{t-\tau} c_\tau^* < (1+r)^{t-\tau} a_\tau^* - \epsilon$$` | and after invoking budget constraint (17 . 2 . 2) repeatedly, | untagged_suspect |  | 792 |
| 22 | — | `$$c_\tau^* < a_\tau^* - (1+r)^{\tau-t} \epsilon$$` | and after invoking budget constraint (17 . 2 . 2) repeatedly, | untagged_suspect |  | 792 |
| 23 | — | `$$\mathcal{T} = \{t : x_t > x_s, s < t\}$$` | More generally, we know that at each date t ≥ 1 for which the no-borrowing constraint is binding at date t -1, consumpti | untagged_plausible |  | 792 |

## Section 17.3.2: Example: periodic endowment process

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 24 | 17.3.13a | `$$x_t\big\|_{\text{odd}} = \frac{1}{1+r} \sum_{j=0}^{\infty} (1+r)^{-2j} = (1-\beta) \sum_{j=0}^{\infty} \beta^{2j} = \f...$$` | Suppose that the endowment oscillates between one unit of the consumption good in even periods and zero units in odd per | tagged |  | 793 |
| 25 | 17.3.13b | `$$x_t\big\|_{\text{odd}} = \frac{1}{1+r} x_t\big\|_{\text{even}} = \frac{1}{1+\beta}$$` | Suppose that the endowment oscillates between one unit of the consumption good in even periods and zero units in odd per | tagged |  | 793 |

## Section 17.4: Quadratic preferences

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 26 | 17.4.1 | `$$E_0 \left( \lim_{T \to \infty} \beta^T b_T^2 \right) = 0$$` | This constrains the asymptotic rate at which debt can grow. Subject to this constraint, solving (17 . 3 . 1) forward yie | tagged |  | 793 |
| 27 | 17.4.2 | `$$b_0 = \sum_{j=0}^{N-1} \beta^j (y_{t+j} - c_{t+j})$$` | This constrains the asymptotic rate at which debt can grow. Subject to this constraint, solving (17 . 3 . 1) forward yie | tagged |  | 793 |
| 28 | 17.4.3 | `$$E_t c_{t+1} = c_t$$` | The weakness of constraint (17 . 4 . 1) allows the household's first-order condition to prevail with equality at all t ≥ | tagged |  | 794 |
| 29 | 17.4.4 | `$$c_t = \frac{r}{1+r} \left[ -b_t + E_t \sum_{j=0}^{N} \left( \frac{1}{1+r} \right)^j y_{t+j} \right]$$` | Equation (17 . 4 . 4) is a version of the permanent income hypothesis and tells the consumer to set his current consumpt | tagged |  | 794 |
| 30 | 17.4.5 | `$$b_{t+1} = b_t + r E_t \sum_{j=0}^{\infty} \left( \frac{1}{1+r} \right)^j y_{t+j} - (1+r) y_t$$` | Equation (17 . 4 . 4) is a version of the permanent income hypothesis and tells the consumer to set his current consumpt | tagged |  | 794 |
| 31 | 17.4.6 | `$$b_{t+1} = b_t + (1+r)[y_0 - y_t]$$` | Equations (17 . 4 . 4) and (17 . 4 . 5) imply that under the optimal policy, c t , b t both have unit roots and that the | tagged |  | 794 |

## Section 17.5: Stochastic endowment process: i.i.d. case

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 32 | 17.5.1 | `$$u'(c) \geq \sum_{s=1}^{S} \beta(1+r) \Pi_s V'\left[(1+r)(a-c) + \bar{y}_s\right]$$` | With uncertain endowments, the first-order condition for the optimization problem (17 . 2 . 3) is | tagged |  | 795 |
| 33 | 17.5.2 | `$$V'(a) \geq \sum_{s=1}^{S} \beta(1+r) \Pi_s V'(a_s')$$` | with equality if the nonnegativity constraint on savings is not binding. The Benveniste-Scheinkman formula implies u ′ ( | tagged |  | 795 |
| 34 | 17.5.3 | `$$V'\left[(1+r)(a-c) + \bar{y}_s\right] \leq V'(a)$$` | Although assets diverge to infinity, they do not increase monotonically. Since assets are used for self-insurance, low i | tagged |  | 796 |
| 35 | 17.5.4 | `$$u'(c_t) \geq \sum_{s=1}^{S} \beta(1+r) \Pi_s u'(c_s')$$` | Euler inequality (binding at borrowing constraint): | tagged |  | 796 |

## Section 17.6: Stochastic endowment process: general case

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 36 | 17.6.1 | `$$\bar{c} \equiv \lim_{t \to \infty} c_t^* = \sup_t x_t \equiv \bar{x}$$` | ∣ where E ( ·\| I t ) is the expectation operator conditioned upon information set I t . Assuming a bounded utility funct | tagged |  | 797 |
| 37 | — | `$$P\{a \leq x_t \leq a + \epsilon \,\|\, I_t\} < 1 - \epsilon$$` | for all I t and t ≥ 0, then P (lim t →∞ c t = ∞ ) = 1. | untagged_plausible |  | 797 |

## Section 17.7: Intuition

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 38 | 17.7.1 | `$$\epsilon < \sum_{s=1}^{S} \Pi_s c_s'$$` | on utility functions whose marginal utility of consumption is strictly convex, i.e., u ′′′ &gt; 0 if the function is thr | tagged |  | 799 |

## Section 17.8: Endogenous labor supply

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 39 | 17.8.1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t, h_t), \quad 0 < \beta < 1$$` | At each date t ≥ 0, a household chooses c t ≥ 0 and h t ∈ [0 , 1], where c t is the consumption of a single good and h t | tagged |  | 800 |
| 40 | 17.8.2 | `$$c_t + h_t e_t w = RA_t + (1-h_t)e_t w - A_{t+1}$$` | The consumer can hold nonnegative amounts of a single asset that bears a constant net rate of interest r &gt; 0. We assu | tagged |  | 800 |
| 41 | 17.8.3 | `$$J(Y, e) = \max_{c, h} u(c, h)$$` | Step 1: Form the indirect utility function J ( Y, e ) defined as | tagged |  | 801 |
| 42 | 17.8.4 | `$$c + hew = Y, \quad 0 \leq h \leq 1, c \geq 0$$` | Step 1: Form the indirect utility function J ( Y, e ) defined as | tagged |  | 801 |
| 43 | 17.8.5 | `$$\frac{u_2(c, h)}{u_1(c, h)} \geq ew, \quad = \text{ if } h < 1$$` | Here Y = RA + we -A ′ stands for total current expenditures on consumption an leisure. The first-order necessary conditi | tagged |  | 801 |
| 44 | 17.8.6 | `$$J_1(Y, e) = u_1(c(Y, e), h(Y, e)) \quad \forall Y \in (0, +\infty)$$` | The right side of (17 . 8 . 3) is attained by policy functions c = c ( Y, e ) , h = h ( Y, e ). Under assumptions A1-A3, | tagged |  | 801 |
| 45 | 17.8.7 | `$$V(A_0, e_0) = \max_{\{c_t, h_t\}} E_0 \sum_{t=0}^{\infty} \beta^t J(Y_t, e_t)$$` | Step 2: Solve the intertemporal maximization problem | tagged |  | 801 |
| 46 | 17.8.8 | `$$Y_t + A_{t+1} = RA_t + e_t w, \quad t \geq 0$$` | subject to the sequence of constraints | tagged |  | 801 |
| 47 | 17.8.9 | `$$V(A, e) = \max_{A' \in \Gamma(A, e)} \left\{ J(RA + ew - A', e) + \beta E[V(A', e') \| e] \right\}$$` | and given A 0 ≥ 0. The Bellman equation associated with this problem is | tagged |  | 801 |
| 48 | — | `$$\Gamma(A, e) = \{A' : 0 \leq A' \leq RA + ew\}$$` | where subject to | untagged_plausible |  | 801 |
| 49 | 17.8.10 | `$$V_1(A, e) = RJ_1(Y(A, e), e) \quad \forall A \in [0, +\infty]$$` | An optimum policy Y = Y ( A,e ) and the implied A ′ = A ( A,e ) attain | tagged |  | 802 |
| 50 | 17.8.11 | `$$V_1(A, h) = RJ_1(A, e) = Ru_1(c, h)$$` | Under assumptions A1-A3, Zhu shows that V ( A,e ) is continuous, strictly increasing, strictly concave in A , continuous | tagged |  | 802 |
| 51 | 17.8.12 | `$$V_1(A, e) \geq \beta R E[V_1(A', e') \| e], \quad = \text{ if } A' > 0$$` | Zhu shows that A ( A,e ) is continuous and weakly increasing in A and that Y ( A,e ) is strictly increasing in A . Furth | tagged |  | 802 |
| 52 | — | `$$V(A_t, e_t) = J(Y(A_t, e_t), e_t) + \beta \sum_{e'} V(A(A_t, e_t), e') \pi(e' \| e_t) \equiv \bar{V}(A_t, e_t)$$` | Outcome with endogenous labor supply: The first-order necessary condition for asset choice is | untagged_plausible |  | 802 |

## Section 17.9: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 53 | — | `$$b_t + c_t \leq y_t + (1+r)^{-1} b_{t+1}$$` | Exercise 17.1 A consumer has preferences over sequences of a single consumption good that are ordered by ∑ ∞ t =0 β t u  | untagged_plausible |  | 805 |
| 54 | 1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_{it}), \quad \beta \in (0, 1)$$` | A pure endowment economy consists of two households with identical preferences but different endowments. A household of  | tagged |  | 807 |
| 55 | 2 | `$$y_{1t+1} = y_{1t} + \sigma \epsilon_{t+1}$$` | where c it is time t consumption of a single consumption good, u ( c it ) = u 1 c it -. 5 u 2 c 2 it , where u 1 , u 2 & | tagged |  | 807 |
| 56 | 3 | `$$y_{2t+1} = y_{2t} - \sigma \epsilon_{t+1}$$` | where σ &gt; 0 and /epsilon1 t +1 is an i.i.d. process Gaussian process with mean 0 and variance 1. The household of typ | tagged |  | 808 |
| 57 | 4 | `$$c_{it} + R_t^{-1} b_{it+1} = y_{it} + b_{it}$$` | Part II. Now assume that markets are incomplete. There is only one traded asset: a one-period risk-free bond that both h | tagged |  | 808 |
| 58 | 5 | `$$\lim_{t \to +\infty} \beta^t u'(c_{it}) E_t b_{it+1} = 0$$` | where b it is the value in terms of time t consumption goods of household's i holdings of one-period risk-free bonds. We | tagged |  | 808 |
| 59 | 1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t \frac{c_t^{1-\gamma} - 1}{1-\gamma}, \quad \beta \in (0,1)$$` | A consumer orders consumption streams according to | tagged |  | 809 |
| 60 | 2 | `$$c_t + R^{-1} b_{t+1} = y_t + b_t$$` | where γ &gt; 1 and E 0 is the mathematical expectation conditional on time 0 information. The consumer can borrow or len | tagged |  | 809 |
| 61 | 3 | `$$y_{t+1} = y_t \exp(\sigma_y \epsilon_{t+1} + \mu)$$` | where b t is the level of the asset that the consumer brings into period t . The household is subject to a 'natural' bor | tagged |  | 809 |
| 62 | — | `$$Ex = \exp(\mu + \sigma^2/2)$$` | - a. Give a closed-form expression for the consumer's optimal consumption and asset accumulation plan. | untagged_plausible |  | 809 |

## Flagged for Review (2 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 792

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 792
```
