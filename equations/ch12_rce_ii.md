# Chapter 12: Recursive Competitive Equilibrium II

**Lines**: 11571–12298 | **Pages**: 502–532 | **Equations**: 102 tagged, 14 untagged plausible, 2 untagged suspect | **Viz keys**: 0


## Section 12.2: The stochastic growth model

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 12.2.1 | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t u(c_t(s^t), \ell_t(s^t)) \pi_t(s^t)$$` | A representative household has preferences over nonnegative streams of consumption c t ( s t ) and leisure /lscript t (  | tagged |  | 502 |
| 2 | — | `$$\lim_{c \to 0} u_c(c, \ell) = \lim_{\ell \to 1} u_\ell(c, \ell) = \infty$$` | where β ∈ (0 , 1) and u is strictly increasing in its two arguments, twice continuously differentiable, strictly concave | untagged_plausible |  | 502 |
| 3 | 12.2.2 | `$$1 = \ell_t(s^t) + n_t(s^t)$$` | In each period, the representative household is endowed with one unit of time that can be devoted to leisure /lscript t  | tagged |  | 503 |
| 4 | 12.2.3a | `$$c_t(s^t) + x_t(s^t) \leq A_t(s^t) F(k_t(s^{t-1}), n_t(s^t))$$` | The technology is | tagged |  | 503 |
| 5 | 12.2.3b | `$$k_{t+1}(s^t) = (1 - \delta) k_t(s^{t-1}) + x_t(s^t)$$` | The technology is | tagged |  | 503 |
| 6 | — | `$$\lim_{i \to 0} F_i(k, n) > 0, \quad F_{ii}(k, n) < 0, \quad \text{for } i = k, n;$$` | We assume that the production function satisfies standard assumptions of positive but diminishing marginal products, | untagged_plausible |  | 503 |
| 7 | — | `$$\lim_{k \to 0} F_k(k, n) = \lim_{n \to 0} F_n(k, n) = \infty$$` | and the Inada conditions, | untagged_plausible |  | 503 |
| 8 | — | `$$\lim_{k \to \infty} F_k(k, n) = \lim_{n \to \infty} F_n(k, n) = 0$$` | Since the production function has constant returns to scale, we can define | untagged_plausible |  | 503 |
| 9 | 12.2.4 | `$$F(k, n) \equiv n f(\hat{k}) \quad \text{where} \quad \hat{k} = \frac{k}{n}$$` | Another property of a linearly homogeneous function F ( k, n ) is that its first derivatives are homogeneous of degree 0 | tagged |  | 503 |
| 10 | 12.2.5a | `$$F_k(k, n) = \frac{\partial n f(k/n)}{\partial k} = f'(\hat{k})$$` | Another property of a linearly homogeneous function F ( k, n ) is that its first derivatives are homogeneous of degree 0 | tagged |  | 503 |

## Section 12.3: Lagrangian formulation of the planning problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 11 | 12.2.5b | `$$F_n(k, n) = \frac{\partial n f(k/n)}{\partial n} = f(\hat{k}) - f'(\hat{k})\hat{k}$$` | The planner chooses an allocation { c t ( s t ) , /lscript t ( s t ) , x t ( s t ) , n t ( s t ) , k t +1 ( s t ) } ∞ t  | tagged |  | 504 |
| 12 | — | `$$L = \sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t(s^t) \{ u(c_t(s^t), 1 - n_t(s^t)) + \mu_t(s^t) [A_t(s^t) F(k_t(s^{t-...$$` | where µ t ( s t ) is a process of Lagrange multipliers on the technology constraint. First-order conditions with respect | untagged_plausible |  | 504 |
| 13 | 12.3.1a | `$$u_c(s^t) = \mu_t(s^t)$$` | where the summation over s t +1 \| s t means that we sum over all possible histories ˜ s t +1 such that ˜ s t = s t . | tagged |  | 504 |

## Section 12.4.1: Household

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 14 | 12.3.1b | `$$u_n(s^t) = u_c(s^t) A_t(s^t) F_n(s^t)$$` | Planner's first-order conditions: | tagged |  | 505 |
| 15 | 12.3.1c | `$$u_c(s^t) \pi_t(s^t) = \beta \sum_{s^{t+1}} u_c(s^{t+1}) \pi_{t+1}(s^{t+1}) \left[ A_{t+1}(s^{t+1}) F_k(s^{t+1}) + (1 ...$$` | [NEEDS DESCRIPTION] | tagged |  | 505 |
| 16 | 12.4.1 | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t u(c_t(s^t), 1 - n_t(s^t)) \pi_t(s^t)$$` | First-order conditions with respect to c t ( s t ) and n t ( s t ), respectively, are | tagged |  | 505 |
| 17 | 12.4.2 | `$$\sum_{t=0}^{\infty} \sum_{s^t} q_t^0(s^t) c_t(s^t) \leq \sum_{t=0}^{\infty} \sum_{s^t} w_t^0(s^t) n_t(s^t) + p_{k0} k_0$$` | where η &gt; 0 is a multiplier on the budget constraint (12 . 4 . 2). | tagged |  | 505 |

## Section 12.4.2: Firm of type I

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 18 | 12.4.3a | `$$\beta^t u_c(s^t) \pi_t(s^t) = \eta q_t^0(s^t)$$` | The representative firm of type I operates the production technology (12 . 2 . 3 a ) with capital and labor that it rent | tagged |  | 506 |
| 19 | 12.4.3b | `$$\beta^t u_\ell(s^t) \pi_t(s^t) = \eta w_t^0(s^t)$$` | After substituting (12 . 4 . 5) into (12 . 4 . 4) and invoking (12 . 2 . 4), the firm's objective function can be expres | tagged |  | 506 |
| 20 | 12.4.4 | `$$\sum_{t=0}^{\infty} \sum_{s^t} \left\{ q_t^0(s^t) \left[ c_t(s^t) + x_t(s^t) \right] - r_t^0(s^t) k_t^I(s^t) - w_t^0(...$$` | After substituting (12 . 4 . 5) into (12 . 4 . 4) and invoking (12 . 2 . 4), the firm's objective function can be expres | tagged |  | 506 |
| 21 | 12.4.5 | `$$c_t(s^t) + x_t(s^t) \leq A_t(s^t) F\left(k_t^I(s^t), n_t(s^t)\right)$$` | At the optimal capital-labor ratio ˆ k I/star t ( s t ) that satisfies (12 . 4 . 7), the firm evaluates the expression i | tagged |  | 506 |
| 22 | 12.4.6 | `$$\sum_{t=0}^{\infty} \sum_{s^t} \mu_t(s^t) \left\{ q_t^0(s^t) A_t(s^t) \left[ f\left(\hat{k}_t^I(s^t)\right) - r_t^0(s...$$` | period and state. Here, we summarize the optimal employment decision by using equation (12 . 4 . 7) to eliminate r 0 t ( | tagged |  | 507 |
| 23 | 12.4.7 | `$$q_t^0(s^t) A_t(s^t) f'\left(\hat{k}_t^I(s^t)\right) - r_t^0(s^t) = 0$$` | In an equilibrium, both k I t ( s t ) and n t ( s t ) are strictly positive and finite, so expressions (12 . 4 . 7) and  | tagged |  | 507 |
| 24 | 12.4.9a | `$$q_t^0(s^t) A_t(s^t) F_k(s^t) = r_t^0(s^t)$$` | where we have invoked (12 . 2 . 5). | tagged |  | 507 |

## Section 12.4.3: Firm of type II

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 25 | 12.4.9b | `$$q_t^0(s^t) A_t(s^t) F_n(s^t) = w_t^0(s^t)$$` | The representative firm of type II operates technology (12 . 2 . 3 b ) to transform output into capital. The type II fir | tagged |  | 507 |
| 26 | 12.4.10 | `$$-p_{k0} k_t^{II} + \sum_{t=0}^{\infty} \sum_{s^t} \left[ r_t^0(s^t) k_t^{II}(s^{t-1}) - q_t^0(s^t) x_t(s^t) \right]$$` | Note that the firm's capital stock in period 0, k II 0 , is bought without any uncertainty about the rental price in tha | tagged |  | 507 |
| 27 | 12.4.11 | `$$k_{t+1}^{II}(s^t) = (1 - \delta) k_t^{II}(s^{t-1}) + x_t(s^t)$$` | After substituting (12 . 4 . 11) into (12 . 4 . 10) and rearranging, the type II firm's objective function can be writte | tagged |  | 508 |
| 28 | 12.4.12 | `$$k_{t+1}^{II} \left\{ -p_{k0} + r_0^0(s_0)(1-\delta) + q_0^0(s_0) \sum_{t=0}^{\infty} \sum_{s^t} k_{t+1}^{II}(s^t) \le...$$` | where the firm's profit is a linear function of investments in capital. The profitmaximizing level of the capital stock  | tagged |  | 508 |
| 29 | 12.4.13a | `$$p_{k0} = r_0^0(s_0) + q_0^0(s_0)(1 - \delta)$$` | where the firm's profit is a linear function of investments in capital. The profitmaximizing level of the capital stock  | tagged |  | 508 |

## Section 12.4.4: Equilibrium prices and quantities

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 30 | 12.4.13b | `$$q_t^0(s^t) = \sum_{s^{t+1}} \left[ r_{t+1}^0(s^{t+1}) + q_{t+1}^0(s^{t+1})(1-\delta) \right]$$` | After substituting (12 . 4 . 9 b ) into the household's first-order condition (12 . 4 . 3 b ), we obtain | tagged |  | 508 |
| 31 | 12.4.14a | `$$\beta^t u_\ell(s^t) \pi_t(s^t) = \eta q_t^0(s^t) A_t(s^t) F_n(s^t)$$` | [NEEDS DESCRIPTION] | tagged |  | 509 |

## Section 12.4.5: Implied wealth dynamics

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 32 | — | `$$\beta^t u_c(s^t) \pi_t(s^t) = \eta \sum_{s^{t+1}} \left[ r_{t+1}^0(s^{t+1}) + q_{t+1}^0(s^{t+1})(1-\delta) \right]$$` | Even though trades are only executed at time 0 in the Arrow-Debreu market structure, we can study how the representative | untagged_plausible |  | 510 |
| 33 | 12.4.14b | `$$= \eta \sum_{s^{t+1}} q_{t+1}^0(s^{t+1}) \left[ A_{t+1}(s^{t+1}) F_k(s^{t+1}) + (1-\delta) \right]$$` | Even though trades are only executed at time 0 in the Arrow-Debreu market structure, we can study how the representative | tagged |  | 510 |
| 34 | 12.4.15a | `$$q_t^*(s^t) = \frac{q_t^0(s^t)}{q_0^0(s_0)} = \beta^t \frac{u_c(s^t)}{u_c(s_0)} \pi_t(s^t)$$` | [NEEDS DESCRIPTION] | tagged |  | 510 |
| 35 | 12.4.15b | `$$w_t^*(s^t) = \frac{w_t^0(s^t)}{q_0^0(s_0)}$$` | In chapter 8 we asked the question, what is the implied wealth of a household at time t after history s t when excluding | tagged |  | 510 |
| 36 | 12.4.16 | `$$= r_t^0(s^t) k_t(s^{t-1}) + q_t^0(s^t)(1-\delta) k_t(s^{t-1}) + \sum_{\tau > t, \; s^\tau} \sum_{s^\tau \| s^t} \left\...$$` | [NEEDS DESCRIPTION] | tagged |  | 511 |

## Section 12.5.1: Household

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 37 | 12.5.1 | `$$\hat{c}_t(s^t) + \sum_{s_{t+1}} \hat{a}_{t+1}(s_{t+1}, s^t) \hat{Q}_t(s_{t+1} \| s^t) \leq \hat{w}_t(s^t) n_t(s^t) + \...$$` | At each date t ≥ 0 after history s t , the representative household buys consumption goods ˜ c t ( s t ), sells labor se | tagged |  | 512 |
| 38 | — | `$$L = \sum_{t=0}^{\infty} \sum_{s^t} \left\{ \beta^t u(\hat{c}_t(s^t), 1 - \hat{n}_t(s^t)) \pi_t(s^t) + \eta_t(s^t) \le...$$` | Let η t ( s t ) and ν t ( s t ; s t +1 ) be the nonnegative Lagrange multipliers on the budget constraint (12 . 5 . 1) a | untagged_plausible |  | 512 |
| 39 | 12.5.2a | `$$-\beta^t u_c(\hat{c}_t(s^t), 1 - \hat{n}_t(s^t)) \pi_t(s^t) - \eta_t(s^t) = 0$$` | Inada conditions. The Inada conditions on the utility function ensure that the household will set neither ˜ c t ( s t )  | tagged |  | 513 |
| 40 | 12.5.2b | `$$-\beta^t u_\ell(\hat{c}_t(s^t), 1 - \hat{n}_t(s^t)) \pi_t(s^t) + \eta_t(s^t) \hat{w}_t(s^t) = 0$$` | Inada conditions. The Inada conditions on the utility function ensure that the household will set neither ˜ c t ( s t )  | tagged |  | 513 |
| 41 | 12.5.2c | `$$-\eta_t(s^t) \hat{Q}_t(s_{t+1} \| s^t) + \eta_{t+1}(s^t, s_{t+1}) + \nu_t(s^t, s_{t+1}) = 0$$` | [NEEDS DESCRIPTION] | tagged |  | 513 |
| 42 | 12.5.3a | `$$\frac{u_\ell(\hat{c}_t(s^t), 1 - \hat{n}_t(s^t))}{u_c(\hat{c}_t(s^t), 1 - \hat{n}_t(s^t))} = \hat{w}_t(s^t)$$` | for all s t +1 , t , s t . Next, we proceed under the conjecture that the arbitrary debt limit of zero will not be bindi | tagged |  | 513 |
| 43 | 12.5.3b | `$$\hat{Q}_t(s_{t+1} \| s^t) = \beta \frac{u_c(\hat{c}_{t+1}(s^{t+1}), 1 - \hat{n}_{t+1}(s^{t+1}))}{u_c(\hat{c}_t(s^t), 1...$$` | for all s t +1 , t , s t . Next, we proceed under the conjecture that the arbitrary debt limit of zero will not be bindi | tagged |  | 513 |

## Section 12.5.2: Firm of type I

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 44 | 12.5.4 | `$$\max \left\{ \hat{c}_t(s^t) + \hat{x}_t(s^t) - \hat{r}_t(s^t) \hat{k}_t^I(s^t) - \hat{w}_t(s^t) n_t(s^t) \right\}$$` | [NEEDS DESCRIPTION] | tagged |  | 513 |
| 45 | 12.5.5 | `$$\hat{c}_t(s^t) + \hat{x}_t(s^t) \leq A_t(s^t) F(\hat{k}_t^I(s^t), \hat{n}_t(s^t))$$` | [NEEDS DESCRIPTION] | tagged |  | 513 |
| 46 | 12.5.6a | `$$\hat{r}_t(s^t) = A_t(s^t) F_k(s^t)$$` | The zero-profit conditions are | tagged |  | 513 |
| 47 | 12.5.6b | `$$\hat{w}_t(s^t) = A_t(s^t) F_n(s^t)$$` | The zero-profit conditions are | tagged |  | 513 |

## Section 12.5.3: Firm of type II

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 48 | 12.5.7 | `$$\max \; k_{t+1}^{II}(s^t) \left\{ -1 + \sum_{s_{t+1}} \hat{Q}_t(s_{t+1} \| s^t) \left[ \hat{r}_{t+1}(s^{t+1}) + (1-\de...$$` | A type II firm transforms output into capital, stores capital, and earns its revenues by renting capital to the type I f | tagged |  | 514 |
| 49 | 12.5.8 | `$$1 = \sum_{s_{t+1}} \hat{Q}_t(s_{t+1} \| s^t) \left[ \hat{r}_{t+1}(s^{t+1}) + (1-\delta) \right]$$` | The zero-profit condition is | tagged |  | 514 |

## Section 12.5.4: Equilibrium prices and quantities

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 50 | 12.5.9a | `$$\hat{Q}_t(s_{t+1} \| s^t) = q_{t+1}^0(s^{t+1})$$` | We leave it to the reader to follow the approach taken in chapter 8 to show the equivalence of allocations attained in t | tagged |  | 515 |
| 51 | 12.5.9b | `$$\hat{w}_t(s^t) = w_t^0(s^t)$$` | We leave it to the reader to follow the approach taken in chapter 8 to show the equivalence of allocations attained in t | tagged |  | 515 |
| 52 | 12.5.9c | `$$\hat{r}_t(s^t) = r_t^0(s^t)$$` | [NEEDS DESCRIPTION] | tagged |  | 515 |
| 53 | — | `$$\hat{a}_0 = \left[ r_0^0(s_0) + (1-\delta) \right] k_0 = p_{k0} k_0$$` | The other set of guesses is that the representative household chooses asset portfolios given by ˜ a t +1 ( s t +1 , s t  | untagged_plausible |  | 515 |

## Section 12.5.5: Financing a type II firm

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 54 | — | `$$\left[ r_{t+1}(s^{t+1}) + (1-\delta) \right] k_{t+1}^{II}(s^t)$$` | A type II firm finances purchases of ˜ k II t +1 ( s t ) units of capital in period t after history s t by issuing one-p | untagged_suspect |  | 515 |
| 55 | — | `$$\sum_{s_{t+1}} \hat{Q}_t(s_{t+1} \| s^t) \left[ \hat{r}_{t+1}(s^{t+1}) + (1-\delta) \right] k_{t+1}^{II}(s^t)$$` | consumption goods tomorrow in state s t +1 . In units of today's time t consumption good, these payouts are worth | untagged_plausible |  | 515 |

## Section 12.6.1: Technology is governed by a Markov process

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 56 | — | `$$\pi_t(s^t) = \pi(s_t \| s_{t-1}) \pi(s_{t-1} \| s_{t-2}) \cdots \pi(s_1 \| s_0) \pi_0(s_0)$$` | Let the stochastic event s t be governed by a Markov process, [ s ∈ S , π ( s ′ \| s ) , π 0 ( s 0 )]. We keep our earlie | untagged_suspect |  | 517 |
| 57 | — | `$$A_t(s^t) = s_t A_{t-1}(s^{t-1}) = s_t \, s_{t-1} \cdots s_1 \, A_{-1}$$` | Next, we assume that the aggregate technology level A t ( s t ) in period t is a time-invariant measurable function of i | untagged_plausible |  | 517 |

## Section 12.7: Recursive formulation of the planning problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 58 | 12.7.1 | `$$v(K, A, s) = \max_{C, N, K'} \left\{ u(C, 1-N) + \beta \sum_{s'} \pi(s' \| s) v(K', A', s') \right\}$$` | Planning Bellman equation (stochastic growth model): | tagged |  | 518 |
| 59 | 12.7.2a | `$$K' + C \leq A s F(K, N) + (1-\delta) K$$` | We use capital letters C, N, K to denote objects in the planning problem that correspond to c, n, k , respectively, in t | tagged |  | 518 |
| 60 | 12.7.2b | `$$A' = As$$` | [NEEDS DESCRIPTION] | tagged |  | 518 |
| 61 | 12.7.3a | `$$C = \Omega^C(X)$$` | Using the definition of the state vector X = [ K A s ] , we denote the optimal policy functions as | tagged |  | 518 |
| 62 | 12.7.3b | `$$N = \Omega^N(X)$$` | Using the definition of the state vector X = [ K A s ] , we denote the optimal policy functions as | tagged |  | 518 |
| 63 | 12.7.3c | `$$K' = \Omega^K(X)$$` | [NEEDS DESCRIPTION] | tagged |  | 518 |
| 64 | 12.7.4a | `$$U_c(X) \equiv u_c(\Omega^C(X), 1 - \Omega^N(X))$$` | For convenience, define the functions | tagged |  | 518 |
| 65 | 12.7.4b | `$$U_\ell(X) \equiv u_\ell(\Omega^C(X), 1 - \Omega^N(X))$$` | For convenience, define the functions | tagged |  | 518 |
| 66 | 12.7.4c | `$$F_k(X) \equiv F_k(K, \Omega^N(X))$$` | [NEEDS DESCRIPTION] | tagged |  | 518 |
| 67 | 12.7.4d | `$$F_n(X) \equiv F_n(K, \Omega^N(X))$$` | [NEEDS DESCRIPTION] | tagged |  | 518 |
| 68 | 12.7.5a | `$$U_\ell(X) = U_c(X) A s F_n(X)$$` | Planner's first-order conditions: | tagged |  | 519 |
| 69 | 12.7.5b | `$$1 = \beta \sum_{s'} \Pi(X' \| X) \frac{U_c(X')}{U_c(X)} A' s' F_k(X') + (1-\delta) \Big]$$` | The first-order conditions for the planner's problem can be represented as | tagged |  | 519 |

## Section 12.8.1: A 'Big K , little k ' device

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 70 | — | `$$v_K(K, A, s) = U_c(X) [A s F_k(X) + (1-\delta)]$$` | 4 We are using the envelope condition | untagged_plausible |  | 519 |

## Section 12.8.2: Price system

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 71 | 12.8.1 | `$$K' = G(X)$$` | To decentralize the economy in terms of one-period Arrow securities, we need a description of the aggregate state in ter | tagged |  | 520 |

## Section 12.8.3: Household problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 72 | 12.8.2 | `$$J(a, X) = \max_{c, n, \vec{a}'} \left\{ u(c, 1-n) + \beta \sum_{X'} J(\vec{a}'(X'), X') \hat{\Pi}(X' \| X) \right\}$$` | The perceived law of motion (12 . 8 . 1) for K and the induced transition probabilities ˆ Π( X ′ \| X ) describe the beli | tagged |  | 521 |
| 73 | 12.8.3 | `$$c + \sum_{X'} Q(X' \| X) \vec{a}'(X') \leq w(X) n + a$$` | [NEEDS DESCRIPTION] | tagged |  | 521 |
| 74 | 12.8.4a | `$$c = \sigma^c(a, X)$$` | Here a represents the wealth of the household denominated in units of current consumption goods and a ( X ′ ) represents | tagged |  | 521 |
| 75 | 12.8.4b | `$$n = \sigma^n(a, X)$$` | Here a represents the wealth of the household denominated in units of current consumption goods and a ( X ′ ) represents | tagged |  | 521 |
| 76 | 12.8.4c | `$$\vec{a}'(X') = \sigma^a(a, X, X')$$` | [NEEDS DESCRIPTION] | tagged |  | 521 |
| 77 | 12.8.5a | `$$\mathbb{U}_c(a, X) \equiv u_c(\sigma^c(a, X), 1 - \sigma^n(a, X))$$` | [NEEDS DESCRIPTION] | tagged |  | 521 |
| 78 | 12.8.5b | `$$\mathbb{U}_\ell(a, X) \equiv u_\ell(\sigma^c(a, X), 1 - \sigma^n(a, X))$$` | [NEEDS DESCRIPTION] | tagged |  | 521 |
| 79 | 12.8.6a | `$$\mathbb{U}_\ell(a, X) = \mathbb{U}_c(a, X) w(X)$$` | Planner's first-order conditions: | tagged |  | 521 |
| 80 | 12.8.6b | `$$Q(X' \| X) = \beta \frac{\mathbb{U}_c(\sigma^a(a, X, X'), X')}{\mathbb{U}_c(a, X)} \hat{\Pi}(X' \| X)$$` | Then we can represent the first-order conditions for the household's problem as | tagged |  | 521 |

## Section 12.8.4: Firm of type I

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 81 | 12.8.7 | `$$\max_{c, x, k} \left[ c + x - r(X) k - w(X) n \right]$$` | Recall from subsection 12.5.2 the static optimum problem of a type I firm in a sequential equilibrium. In the recursive  | tagged |  | 522 |
| 82 | 12.8.8 | `$$c + x \leq A s F(k, n)$$` | [NEEDS DESCRIPTION] | tagged |  | 522 |
| 83 | 12.8.9a | `$$r(X) = A s F_k(k, n)$$` | The zero-profit conditions are | tagged |  | 522 |
| 84 | 12.8.9b | `$$w(X) = A s F_n(k, n)$$` | The zero-profit conditions are | tagged |  | 522 |

## Section 12.8.5: Firm of type II

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 85 | 12.8.10 | `$$\max \; k' \left\{ -1 + \sum_{X'} Q(X' \| X) \left[ r(X') + (1-\delta) \right] \right\}$$` | Recall from subsection 12.5.3 the optimum problem of a type II firm in a sequential equilibrium. In the recursive formul | tagged |  | 522 |
| 86 | 12.8.11 | `$$1 = \sum_{X'} Q(X' \| X) \left[ r(X') + (1-\delta) \right]$$` | The zero-profit condition is | tagged |  | 522 |

## Section 12.9.1: Equilibrium restrictions across decision rules

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 87 | 12.9.1a | `$$\bar{n}(X') = \|v(X') + (1 - \delta)\|K'$$` | We now proceed to find the restrictions that this notion of equilibrium imposes across agents' decision rules, the prici | tagged |  | 523 |
| 88 | 12.9.1b | `$$a = \|v(X) + (1 - \delta)\|K$$` | and consequently beginning-of-period assets in a household's budget constraint (12 . 8 . 3) have to satisfy | tagged |  | 523 |
| 89 | — | `$$\sum_{X'} Q(X'\|X)\|v(X') + (1 - \delta)\|K'$$` | By substituting equations (12 . 9 . 1) into a household's budget constraint (12 . 8 . 3), we get | untagged_plausible |  | 523 |
| 90 | 12.9.2 | `$$= \|r(X) + (1 - \delta)\|K + w(X)n - c$$` | [NEEDS DESCRIPTION] | tagged |  | 524 |
| 91 | 12.9.3 | `$$K' = \|A_0 F_k(k, n) + (1 - \delta)\|K + A_0 F_n(k, n)n - c \\= A_0 F(K, \sigma^n(\alpha, X)) + (1 - \delta)K - \sigma^...$$` | Next, by recalling equilibrium condition (12 . 8 . 11) and the fact that K ′ is a predetermined variable when entering n | tagged |  | 524 |
| 92 | 12.9.4 | `$$K' = A_0 F(K, \sigma^n(\|v(X) + (1 - \delta)\|K, X)) \\+ (1 - \delta)K - \sigma^c(\|v(X) + (1 - \delta)\|K, X)$$` | where the second equality invokes Euler's theorem on linearly homogeneous functions and equilibrium conditions K = k , N | tagged |  | 524 |
| 93 | 12.9.5 | `$$G(X) = A_0 F(K, \sigma^n(\|v(X) + (1 - \delta)\|K, X)) \\+ (1 - \delta)K - \sigma^c(\|v(X) + (1 - \delta)\|K, X)$$` | Given the arbitrary perceived law of motion (12 . 8 . 1) for K ′ that underlies the household's optimum problem, the rig | tagged |  | 524 |
| 94 | — | `$$v(X) = AF_k\big(K, \sigma^n(\|v(X) + (1 - \delta)\|K, X)\big)$$` | - a. Given r ( X ), w ( X ), Q ( X ′ \| X ), ˆ Π( X ′ \| X ), the functions σ c ( a, X ), σ n ( a, X ), σ a ( a, X ; X ′ ) | untagged_plausible |  | 525 |
| 95 | — | `$$w(X) = AF_n\big(K, \sigma^n(\|v(X) + (1 - \delta)\|K, X)\big)$$` | - a. Given r ( X ), w ( X ), Q ( X ′ \| X ), ˆ Π( X ′ \| X ), the functions σ c ( a, X ), σ n ( a, X ), σ a ( a, X ; X ′ ) | untagged_plausible |  | 525 |

## Section 12.9.2: Using the planning problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 96 | 12.9.6a | `$$r(X) = AF_k(X)$$` | Rather than directly attacking the fixed point problem (12 . 9 . 5) that is the heart of the equilibrium definition, we' | tagged |  | 525 |
| 97 | 12.9.6b | `$$w(X) = AF_n(X)$$` | Rather than directly attacking the fixed point problem (12 . 9 . 5) that is the heart of the equilibrium definition, we' | tagged |  | 525 |
| 98 | 12.9.6c | `$$Q(X'\|X) = \beta \Pi(X'\|X) \frac{U_c(X')}{U_c(X)} A' F_K(X') + (1 - \delta);$$` | [NEEDS DESCRIPTION] | tagged |  | 525 |
| 99 | 12.9.7a | `$$f_1^p(X) = \sigma^c(\|v(X) + (1 - \delta)\|K, X)$$` | In an equilibrium it will turn out that the household's decision rules for consumption and labor supply will match those | tagged |  | 526 |
| 100 | 12.9.7b | `$$f_2^p(X) = \sigma^n(\|v(X) + (1 - \delta)\|K, X)$$` | In an equilibrium it will turn out that the household's decision rules for consumption and labor supply will match those | tagged |  | 526 |

## Section 12.10: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 101 | 12.A.1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | In this appendix, we cast the single-agent linear quadratic permanent income model of section 2.12 of chapter 2 as a com | tagged |  | 527 |
| 102 | 12.A.2 | `$$c_t + b_t = R^{-1} b_{t+1} + y_t$$` | In this appendix, we cast the single-agent linear quadratic permanent income model of section 2.12 of chapter 2 as a com | tagged |  | 527 |
| 103 | 12.A.3a | `$$z_{t+1} = A_{22} z_t + C_2 w_{t+1}$$` | where y t is an exogenous stationary endowment process, R is a constant gross risk-free interest rate, -R -1 b t ≡ ¯ k t | tagged |  | 527 |
| 104 | 12.A.3b | `$$y_t = U_y z_t$$` | where y t is an exogenous stationary endowment process, R is a constant gross risk-free interest rate, -R -1 b t ≡ ¯ k t | tagged |  | 527 |
| 105 | 12.A.4 | `$$c_t = (1 - \beta) \left[ U_y (I - \beta A_{22})^{-1} z_t - R b_t \right]$$` | where w t +1 is an i.i.d. process with mean zero and identity contemporaneous covariance matrix, A 22 is a stable matrix | tagged |  | 527 |
| 106 | 12.A.5 | `$$b_{t+1} = k_t + R U_y (I - \beta A_{22})^{-1} (A_{22} - I) z_t$$` | where w t +1 is an i.i.d. process with mean zero and identity contemporaneous covariance matrix, A 22 is a stable matrix | tagged |  | 527 |
| 107 | 12.A.6 | `$$\begin{bmatrix} k_{t+1} \\ z_{t+1} \end{bmatrix} = A \begin{bmatrix} k_t \\ z_t \end{bmatrix} + \begin{bmatrix} 0 \\ ...$$` | We can represent the optimal consumption, capital accumulation path compactly as | tagged |  | 528 |
| 108 | 12.A.7 | `$$\hat{c}_t = S_c \begin{bmatrix} k_t \\ z_t \end{bmatrix}$$` | where the matrices A,S c can readily be constructed from the solutions and specifications just mentioned. In addition, i | tagged |  | 528 |
| 109 | 12.A.8 | `$$p_0^t(z^t) = S_c \begin{bmatrix} k_t \\ z_t \end{bmatrix}$$` | Let q 0 t ( z t ) the time 0 price of a unit of time t consumption at history z t . Let π t ( z t ) the probability dens | tagged |  | 528 |
| 110 | 12.A.9 | `$$\mu_t(z^t) = \frac{q_0^t(z^t)}{\beta^t \pi_t(z^t)}$$` | Evidently, the present value of consumption, for example, can be represented as | tagged |  | 528 |
| 111 | 12.A.10 | `$$-\tfrac{1}{2} E_0 \sum_{t=0}^{\infty} \beta^t (\gamma - c_t)^2$$` | Let { p 0 t ( z t ) , r 0 t ( z t ) } ∞ t =0 be a price system, each component of which takes the form of a 'scaled Arro | tagged |  | 529 |
| 112 | 12.A.11 | `$$E_0 \sum_{t=0}^{\infty} \beta^t p_0^t(z^t) c_t(z^t) = E_0 \sum_{t=0}^{\infty} \beta^t [p_0^t(z^t) y_t + r_t^k(z^t) k_...$$` | Let { p 0 t ( z t ) , r 0 t ( z t ) } ∞ t =0 be a price system, each component of which takes the form of a 'scaled Arro | tagged |  | 529 |
| 113 | 12.A.12 | `$$k_{t+1} = (1 - \delta) k_t + x_t$$` | [NEEDS DESCRIPTION] | tagged |  | 529 |
| 114 | 12.A.13 | `$$o_t(z^t) = o_t(z^t) + x_t(z^t)$$` | [NEEDS DESCRIPTION] | tagged |  | 529 |
| 115 | 12.A.14 | `$$E_0 \sum_{t=0}^{\infty} \beta^t [p_0^t(z^t) o_t(z^t) - p_0^t(z^t) y_t - r_t^k(z^t) k_t]$$` | A competitive representative firm chooses processes { k t , c t , x t } ∞ t =0 to maximize | tagged |  | 530 |
| 116 | 12.A.15 | `$$o_t(z^t) = \alpha k_t + \mu(x_t)$$` | subject to the physical technology | tagged |  | 530 |
| 117 | 12.A.16 | `$$r_t^k(z^t) = \alpha$$` | where α &gt; 0. Since the marginal product of capital is α , a good guess is that | tagged |  | 530 |
| 118 | 12.A.17 | `$$\alpha + (1 - \delta) = R$$` | We impose the condition | tagged |  | 530 |

## Flagged for Review (2 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 515, 517

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 515,517
```
