# Chapter 18: Incomplete Markets Models

**Lines**: 18860–19963 | **Pages**: 811–862 | **Equations**: 48 tagged, 55 untagged plausible, 2 untagged suspect | **Viz keys**: 0


## Section 18.2: Asavings problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 18.2.1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | We constrain holdings of a single asset to a grid A = [0 &lt; ¯ a 1 &lt; ¯ a 2 &lt; · · · &lt; ¯ a n ] . For given value | tagged |  | 812 |
| 2 | 18.2.2 | `$$c_t + a_{t+1} = (1+r)a_t + ws_t$$` | We constrain holdings of a single asset to a grid A = [0 &lt; ¯ a 1 &lt; ¯ a 2 &lt; · · · &lt; ¯ a n ] . For given value | tagged |  | 812 |
| 3 | 18.2.3 | `$$v(a, s) = \max_{a' \in \mathcal{A}} \left\{ u[(1+r)a + ws_i - a'] + \beta \sum_{j=1}^{n} P(i, j) v(a', s_j) \right\}$$` | The Bellman equation, for each i ∈ [1 , . . . , m ] and each h ∈ [1 , . . . , n ] , is | tagged |  | 812 |

## Section 18.2.1: Wealth-employment distributions

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 4 | — | `$$\text{Prob}(a_{t+1} = a', s_{t+1} = s') = \sum_{a} \sum_{s} \text{Prob}(a_{t+1} = a' \| s_t = a, s_t = s) \cdot \text{...$$` | Define the unconditional distribution of ( a t , s t ) pairs, λ t ( a, s ) = Prob( a t = a, s t = s ). The exogenous Mar | untagged_plausible |  | 813 |
| 5 | — | `$$\lambda_{t+1}(a', s') = \sum_{a} \sum_{s} \lambda_t(a, s) \text{Prob}(s_{t+1} = s' \| s_t = s) \cdot \mathcal{I}(a', a...$$` | or where we define the indicator function I ( a ′ , a, s ) = 1 if a ′ = g ( a, s ), and 0 otherwise. 2 The indicator fun | untagged_plausible |  | 813 |
| 6 | 18.2.4 | `$$\lambda_{t+1}(a', s') = \sum_{s} \sum_{\{a: a' = g(a,s)\}} \lambda_t(a, s) \mathcal{P}(s, s')$$` | or where we define the indicator function I ( a ′ , a, s ) = 1 if a ′ = g ( a, s ), and 0 otherwise. 2 The indicator fun | tagged |  | 813 |
| 7 | 18.2.4 | `$$\lambda_{t+1}(a',s') = \sum_{s} \sum_{\{a: a' = g(a,s)\}} \lambda_t(a,s) \mathcal{P}(s,s')$$` | [NEEDS DESCRIPTION] | tagged |  | 813 |
| 8 | — | `$$\text{Prob}(a_{t+1} = a', s_{t+1} = s') \| (a_t = a, s_t = s)] = \text{Prob}(a_{t+1} = a' \| s_t = a, s_t = s) \cdot \t...$$` | element of x be the pair ( a i , s h ), where j = ( i -1) m + h . Denote x ′ = [(¯ a 1 , ¯ s 1 ) , (¯ a 1 , ¯ s 2 ) , .  | untagged_plausible |  | 814 |
| 9 | — | `$$\lambda(\tilde{a}_i, \tilde{s}_k) = \text{Prob}(a_t = \tilde{a}_i, s_t = \tilde{s}_k) = \pi_{\infty}(j)$$` | Suppose that the Markov chain associated with P is asymptotically stationary and has a unique invariant distribution π ∞ | untagged_plausible |  | 814 |

## Section 18.2.2: Reinterpretation of the distribution λ

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 10 | — | `$$E(a\|r) = \sum_{a,s} \lambda(a, s) g(a, s)$$` | In a model of this type, for a given interest rate r , the population mean | untagged_plausible |  | 815 |

## Section 18.2.3: Example 1: a pure credit model

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 11 | — | `$$\sum_{a,s} \lambda(a, s) g(a, s) = 0$$` | - (c) When λ ( a, s ) describes the cross-section of households at each date, the loan market clears | untagged_plausible |  | 816 |

## Section 18.2.4: Equilibrium computation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 12 | — | `$$\sum_{a,s} \lambda_j(a, s) g(a, s) = c_j^*$$` | Huggett computed equilibria by using an iterative algorithm that adjusted r to make ∑ a,s λ ( a, s ) g ( a, s ) = 0. He  | untagged_plausible |  | 816 |

## Section 18.2.5: Example 2: a model with capital

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 13 | — | `$$k_{t+1} = (1 - \delta)k_t + x_t$$` | The next model was created by Rao Aiyagari (1994). He used a version of the savings problem in an economy with many agen | untagged_plausible |  | 816 |
| 14 | — | `$$c_t + x_t = \bar{r}k_t + ws_t$$` | where δ ∈ (0 , 1) is a depreciation rate and x t is gross investment. The household's consumption is constrained by | untagged_plausible |  | 816 |
| 15 | — | `$$c_t + k_{t+1} = (1 + \bar{r} - \delta)k_t + ws_t$$` | where ˜ r is the rental rate on capital and w is a competitive wage, to be determined later. The preceding two equations | untagged_plausible |  | 817 |
| 16 | — | `$$K = \sum_{k,s} \lambda(k, s) g(k, s)$$` | Assume an initial distribution across households of λ ( k, s ). The average level of capital per household K satisfies | untagged_plausible |  | 817 |
| 17 | — | `$$N = \xi_a' k$$` | where k ′ = g ( k, s ). Assuming that we start from the invariant distribution, the average level of employment is | untagged_plausible |  | 817 |
| 18 | — | `$$w = \partial F(K, N) / \partial N \newline \bar{r} = \partial F(K, N) / \partial K$$` | There is an aggregate production function whose arguments are the average levels of capital and employment. The producti | untagged_plausible |  | 817 |
| 19 | 18.2.5 | `$$w = \partial F(K, N) / \partial N$$` | - (a) The prices ( w, r ) satisfy | tagged |  | 818 |
| 20 | — | `$$r = \partial F(K, N) / \partial K - \delta;$$` | - (c) The probability distribution λ ( k, s ) is a stationary distribution associated with [ g ( k, s ) , P ] ; that is, | untagged_plausible |  | 818 |
| 21 | — | `$$\lambda(k', s') = \sum_{\{k,s': g(k,s) = k'\}} \lambda(k, s) \mathcal{P}(s, s');$$` | - (d) The cross-section average value of K is implied by the average of the households' decisions | untagged_plausible |  | 818 |

## Section 18.2.6: Computation of equilibrium

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 22 | — | `$$K = \sum_{k,s} \lambda(k, s) g(k, s)$$` | 2. Compute the average value of capital associated with λ j ( k, s ), namely, | untagged_plausible |  | 818 |
| 23 | — | `$$K_{j+1} = \xi K_j + (1 - \xi) K_j^*$$` | 3. For a fixed 'relaxation parameter' ξ ∈ (0 , 1), compute a new estimate of K from method | untagged_plausible |  | 819 |

## Section 18.3: Unification and further analysis

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 24 | 18.3.1a | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | For convenience, recall the basic savings problem. The household's objective is to maximize | tagged |  | 819 |
| 25 | 18.3.1b | `$$c_t + a_{t+1} = w_t + (1 + r)a_t$$` | For convenience, recall the basic savings problem. The household's objective is to maximize | tagged |  | 819 |
| 26 | 18.3.1c | `$$a_{t+1} \geq -\phi$$` | subject to the borrowing constraint | tagged |  | 819 |

## Section 18.4: The nonstochastic savings problem when β (1 + r ) &lt; 1

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 27 | 18.4.1 | `$$L = \sum_{t=0}^{\infty} \beta^t \left[ u(c_t) + \phi_t \left[ (1+r)a_t + ws_t - c_t - a_{t+1} \right] \right]$$` | It is useful briefly to study the nonstochastic version of the savings problem when β (1 + r ) &lt; 1. For β (1 + r ) =  | tagged |  | 820 |
| 28 | 18.4.2 | `$$u'(c_t) \geq \beta(1+r)u'(c_{t+1}), \quad = \text{ if } a_{t+1} > -\phi$$` | where { θ t } ∞ t =0 is a sequence of nonnegative Lagrange multipliers on the budget constraint. The first-order conditi | tagged |  | 820 |
| 29 | 18.4.3 | `$$u'(c_{t+1}) = \frac{1}{\beta(1+r)} u'(c_t)$$` | When a t +1 &gt; -φ , the first-order condition implies | tagged |  | 820 |
| 30 | 18.4.4 | `$$c_t = \ell = ws - r\phi$$` | We can compute the steady level of consumption when the household eventually becomes permanently stuck at the borrowing  | tagged |  | 820 |
| 31 | 18.4.5 | `$$a_0 = (1+r)^{-1} \sum_{t=0}^{\infty} (1+r)^{-t} (c_t - ws)$$` | If we solve the budget constraint (18 . 3 . 1 b ) forward, we obtain the presentvalue budget constraint | tagged |  | 820 |
| 32 | 18.4.6 | `$$\phi \leq \frac{ws}{r}$$` | If consumption is required to be nonnegative, 6 equation (18 . 4 . 4) implies that the debt limit must satisfy | tagged |  | 821 |
| 33 | — | `$$\bar{a} = \begin{cases} -\phi, & \text{if } r < \rho, \\ a_0, & \text{if } r = \rho. \end{cases}$$` | In summary, in the deterministic case, the steady-state demand for assets is -φ when (1 + r ) &lt; β -1 (i.e., when r &l | untagged_plausible |  | 821 |

## Section 18.5: Borrowing limits: natural and ad hoc

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 34 | 18.5.1 | `$$a_t \geq -\frac{1}{1+r} \sum_{j=1}^{\infty} w s_{t+j} (1+r)^{-j}$$` | We return to the stochastic case and take up the issue of debt limits. Imposing c t ≥ 0 implies the emergence of what Ai | tagged |  | 822 |
| 35 | 18.5.2 | `$$a_t \geq -\frac{\underline{s}\, w}{r}$$` | Since the right side is a random variable, not known at t , we have to supplement equation (18 . 5 . 1) to obtain the bo | tagged |  | 822 |
| 36 | 18.5.3 | `$$a_t \geq -\phi$$` | Aiyagari (1994) calls this the natural debt limit. To accommodate possibly more stringent debt limits, beyond those dict | tagged |  | 822 |
| 37 | 18.5.4 | `$$\phi = \min\left\{b, \frac{\underline{s}\, w}{r}\right\}$$` | Aiyagari (1994) calls this the natural debt limit. To accommodate possibly more stringent debt limits, beyond those dict | tagged |  | 822 |

## Section 18.5.1: A candidate for a single state variable

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 38 | — | `$$z_t = ws_t + (1+r)a_t - r\phi$$` | For the special case in which s is i.i.d., Aiyagari showed how to cast the model in terms of a single state variable to  | untagged_plausible |  | 823 |
| 39 | 18.5.5a | `$$c_t + \hat{a}_{t+1} \leq z_t$$` | where ˆ a t ≡ a t + φ . In terms of the single state variable z t , the household's budget set can be represented recurs | tagged |  | 823 |
| 40 | 18.5.5b | `$$z_{t+1} = ws_{t+1} + (1+r)\hat{a}_{t+1} - r\phi$$` | where ˆ a t ≡ a t + φ . In terms of the single state variable z t , the household's budget set can be represented recurs | tagged |  | 823 |
| 41 | 18.5.6 | `$$v(z_t, s_t) = \max_{\hat{a}_{t+1} \geq 0} \left\{ u(z_t - \hat{a}_{t+1}) + \beta E v(z_{t+1}, s_{t+1}) \right\}$$` | Aiyagari's Bellman equation (single state variable $z_t$): | tagged |  | 823 |
| 42 | 18.5.7 | `$$\hat{a}_{t+1} = A(z_t, s_t)$$` | More generally, with a serially correlated state, associated with the solution of the Bellman equation is a policy funct | tagged |  | 823 |

## Section 18.5.2: Supermartingale convergence again

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 43 | 18.5.8 | `$$u'(c_t) \geq \beta(1+r) E_t u'(c_{t+1}), \quad = \text{ if } \hat{a}_{t+1} > 0$$` | Let's revisit a main issue from chapter 17, but now consider the possible case β (1 + r ) &lt; 1. From equation (18 . 5  | tagged |  | 824 |
| 44 | — | `$$M_t = \beta^t (1+r)^t u'(c_t) \geq 0$$` | We can use equation (18 . 5 . 8) to deduce significant aspects of the limiting behavior of mean assets as a function of  | untagged_plausible |  | 824 |
| 45 | 18.5.9 | `$$E_t(M_{t+1} - M_t) \leq 0$$` | Then M t +1 -M t = β t (1 + r ) t [ β (1 + r ) u ′ ( c t +1 ) -u ′ ( c t )]. Equation (18 . 5 . 8) can be written | tagged |  | 824 |
| 46 | — | `$$v'(z_{\max}) \geq E_t^r \left[ ws_{t+1} + (1+r) A(z_{\max}) - r\phi \right] > v' \left[ ws_{\max} + (1+r) A(z_{\max})...$$` | of both v ( · ) and A ( · ). For the case in which s t is i. i. d., Aiyagari (1994) uses the following argument by contr | untagged_plausible |  | 825 |

## Section 18.6: Average assets as a function of r

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 47 | — | `$$(a_{t+1} + \phi) + c_t \leq (a_t + \phi) + ws_t$$` | Proof: It is sufficient to note that when r = 0, φ disappears from the right side of equation (18 . 5 . 5 b ) (the consu | untagged_plausible |  | 827 |

## Section 18.7: Computed examples

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 48 | — | `$$\log s_t = \rho \log s_{t-1} + u_t$$` | The utility function is u ( c ) = (1 -µ ) -1 c 1 -µ , with µ = 3. We set β = . 96. We used two specifications of the Mar | untagged_plausible |  | 829 |

## Section 18.8.1: Optimal stationary allocation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 49 | 18.8.1 | `$$F_K(K_0, N) - \delta = \rho$$` | Because there is no aggregate risk and the aggregate endowment is constant, a stationary optimal allocation would have c | tagged |  | 831 |

## Section 18.9: Amodel with capital and private IOUs

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 50 | 18.9.1 | `$$E a(r) = K(r)$$` | Figure 18.6.1 can be used to depict the equilibrium of Aiyagari's model described above. The single asset is capital. Th | tagged |  | 832 |

## Section 18.10: Private IOUs only

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 51 | 18.10.1 | `$$E a(r, \phi) = 0$$` | It is easy to compute the equilibrium of Mark Huggett's (1993) model with Figure 18.6.1. Recall that in Huggett's model  | tagged |  | 833 |

## Section 18.10.4: Bewley's basic model of fiat money

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 52 | 18.10.2 | `$$E a(0) = \frac{M}{p}$$` | This version of the model is set up to generate a demand for fiat money, an inconvertible currency supplied in a fixed n | tagged |  | 835 |

## Section 18.11: Amodel of seigniorage

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 53 | 18.11.1 | `$$M_{t+1} = M_t + pG$$` | The household side of the model is described in the previous section; we continue to summarize this in a stationary dema | tagged |  | 836 |
| 54 | — | `$$\frac{M_{t+1}}{p_t} = \frac{M_t}{p_{t-1}} \cdot \frac{p_{t-1}}{p_t} + G$$` | which for t ≥ 1 can be expressed | untagged_plausible |  | 836 |
| 55 | 18.11.2 | `$$\bar{a} = \frac{G}{r}$$` | We shall seek a stationary equilibrium with p t -1 p t = (1 + r ) for t ≥ 1 and M t +1 p t = ¯ a for t ≥ 0. These guesse | tagged |  | 837 |
| 56 | — | `$$\bar{a} = M_0/p_0 + G$$` | After r is determined, the initial price level can be determined by the time 0 version of the government budget constrai | untagged_plausible |  | 837 |

## Section 18.12: Exchange rate indeterminacy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 57 | 18.12.1 | `$$\bar{a}_1 = \bar{a}_1(1+r) + G_1$$` | Stationary versions of the two countries' budget constraints are | tagged |  | 839 |
| 58 | 18.12.2 | `$$\bar{a}_2 = \bar{a}_2(1+r) + G_2$$` | Stationary versions of the two countries' budget constraints are | tagged |  | 839 |
| 59 | — | `$$\bar{a}_1 + \bar{a}_2 = \frac{(G_1 + G_2)}{-r}$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 839 |
| 60 | — | `$$\frac{M_{i,1}}{p_{i,0}} = \frac{M_{i,0}}{p_{i,0}} + G_i$$` | Setting this curve against Ea 1 ( r ) + Ea 2 ( r ) determines a stationary equilibrium rate of return r . To determine t | untagged_plausible |  | 839 |
| 61 | 18.12.3 | `$$a_i = \frac{M_{i,0}}{p_{i,0}} + G_i$$` | Setting this curve against Ea 1 ( r ) + Ea 2 ( r ) determines a stationary equilibrium rate of return r . To determine t | tagged |  | 839 |
| 62 | — | `$$(\bar{a}_1 + \bar{a}_2) - (G_1 + G_2) = \frac{M_{1,0} + eM_{2,0}}{p_{1,0}}$$` | Add these and use p 1 , 0 = ep 2 , 0 to get | untagged_plausible |  | 839 |

## Section 18.13: Interest on currency

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 63 | — | `$$m_{t+1} + p_t c_t \leq (1+\hat{r})m_t + p_t w_t - \tau p_t$$` | As in the earlier fiat money model, there is one asset, fiat currency, issued by a government. Households cannot borrow  | untagged_plausible |  | 840 |
| 64 | — | `$$M_{t+1} = M_t + \hat{r}M_t - \tau p_t$$` | where m t +1 ≥ 0 is currency carried over from t to t +1, p t is the price level at t , ˜ r is nominal interest on curre | untagged_plausible |  | 840 |

## Section 18.13.1: Explicit interest

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 65 | — | `$$\tau = \hat{r}M/p$$` | In the first setting, the government leaves the money supply fixed, setting M t +1 = M t ∀ t , and undertakes to support | untagged_plausible |  | 841 |
| 66 | — | `$$\frac{m_{t+1}}{p_t} + c_t \leq \frac{m_t}{p_t}(1+\hat{r}) + w_t - \hat{r}\frac{M}{p}$$` | Substituting this into the household's budget constraint and rearranging gives | untagged_plausible |  | 841 |

## Section 18.13.4: Implicit interest through deflation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 67 | — | `$$\frac{M_{t+1}}{p_t} = \frac{M_t}{p_t} \cdot \frac{p_{t-1}}{p_{t-1}}(1+g)$$` | There is another arrangement equivalent to paying explicit interest on currency. Here the government aspires to pay inte | untagged_plausible |  | 844 |
| 68 | — | `$$\tau = \frac{M_t}{p_t}(1+r)g$$` | We seek a steady state with constant real balances and inverse of the gross inflation rate p t -1 p t = (1 + r ). Such a | untagged_plausible |  | 844 |
| 69 | 18.13.1 | `$$c_t + \frac{m_{t+1}}{p_t} + \frac{m_t}{p_t m_t}\leq \frac{m_t}{p_{t-1}}(1+r) + w_t - \frac{M_t}{p_{t-1}}$$` | The household's budget constraint with taxes set in this way becomes | tagged |  | 844 |

## Section 18.14: Precautionary savings

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 70 | — | `$$u'[{(1+r)a_0 + w_0 - a_1^*}] = \beta(1+r)E_0 u'[(1+r)a_1^* + w_1]$$` | In a partial equilibrium savings problem, it has been known since Leland (1968) and Sandmo (1970) that precautionary sav | untagged_plausible |  | 845 |
| 71 | — | `$$u'[(1+r)a_0 + w_0 - a_0^d] = \beta(1+r)E_0 u'[(1+r)a_0^d + w_1]$$` | where 1+ r is the gross interest rate, w t is labor income (endowment) in period t = 0 , 1, a 0 is an initial asset leve | untagged_plausible |  | 845 |
| 72 | — | `$$u'[(1+r)a_0 + w_0 - a_0^s] = \beta(1+r)u'[(1+r)a_0^s + w_1]$$` | where 1+ r is the gross interest rate, w t is labor income (endowment) in period t = 0 , 1, a 0 is an initial asset leve | untagged_plausible |  | 845 |
| 73 | — | `$$> \beta(1+r)u'[(1+r)a_0^s + w_1]$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 845 |

## Section 18.15.1: Aiyagari's model again

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 74 | 18.15.1 | `$$v(k, s) = \max_{c, k'} \{u(c) + \beta E[v(k', s') \| s]\}$$` | Aiyagari's Bellman equation (single state variable $z_t$): | tagged |  | 848 |
| 75 | 18.15.2 | `$$c + k' = \hat{r}k + wa + (1-\delta)k$$` | where the maximization is subject to | tagged |  | 848 |
| 76 | 18.15.3a | `$$\hat{r} = r(K, N) = \alpha \left(\frac{K}{N}\right)^{\alpha-1}$$` | and the prices ˜ r and w are fixed numbers satisfying | tagged |  | 848 |
| 77 | 18.15.3b | `$$w = w(K, N) = (1-\alpha)\left(\frac{K}{N}\right)^{\alpha}$$` | and the prices ˜ r and w are fixed numbers satisfying | tagged |  | 848 |
| 78 | 18.15.4 | `$$K = \int k \lambda(k, s) dk ds$$` | Stationary equilibrium condition (Aiyagari model): Find interest rate $r^*$ such that: | tagged |  | 848 |
| 79 | 18.15.5 | `$$N = \int s \lambda(k, s) dk ds$$` | Stationary equilibrium condition (Aiyagari model): Find interest rate $r^*$ such that: | tagged |  | 848 |

## Section 18.15.2: Krusell and Smith's extension

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 80 | 18.15.6 | `$$v(k, s; \lambda, z) = \max_{c, k'} \{u(c) + \beta E[v(k', s'; \lambda', z') \| (s, z, \lambda)]\}$$` | Krusell and Smith (1998) modify Aiyagari's model by adding an aggregate productivity shock z to the price equations, ema | tagged |  | 849 |
| 81 | 18.15.7a | `$$c + k' = r(K, N, z)k + w(K, N, z)s + (1-\delta)k$$` | where the maximization is subject to | tagged |  | 849 |
| 82 | 18.15.7b | `$$\hat{r} = r(K, N, z) = z\alpha\left(\frac{K}{N}\right)^{\alpha-1}$$` | where the maximization is subject to | tagged |  | 849 |
| 83 | 18.15.7c | `$$w = w(K, N, z) = z(1-\alpha)\left(\frac{K}{N}\right)^{\alpha}$$` | [NEEDS DESCRIPTION] | tagged |  | 849 |
| 84 | 18.15.7d | `$$\lambda' = H(\lambda, z)$$` | [NEEDS DESCRIPTION] | tagged |  | 849 |
| 85 | 18.15.8 | `$$K_t = \int k \lambda_t(k, s) dk ds$$` | where ( K,N ) is a stochastic processes determined from | tagged |  | 849 |
| 86 | 18.15.9 | `$$N_t = \int s \lambda_t(k, s) dk ds$$` | where ( K,N ) is a stochastic processes determined from | tagged |  | 849 |
| 87 | — | `$$v(k, s; m, z) = \max_{c, k'} \{u(c) + \beta E[v(k', s'; m', z') \| (s, z, m)]\}$$` | Aiyagari's Bellman equation (single state variable $z_t$): | untagged_plausible |  | 850 |

## Section 18.16: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 88 | — | `$$a_{t+1} + c_t \leq (1+r)a_t + w_t$$` | Ahousehold has preferences over consumption of a single good ordered by a value function defined recursively by v ( β t  | untagged_plausible |  | 852 |
| 89 | — | `$$A_{t+1} + c_t + mI_t \leq R A_t + w_t$$` | Aworker seeks to maximize E ∑ ∞ t =0 β t u ( c t ), where β ∈ (0 , 1) and u ( c ) = c 1 -σ (1 -σ ) , and E is the expect | untagged_plausible |  | 853 |
| 90 | — | `$$\lambda(1-U) = f(U)[1 - F(\bar{w})]U$$` | b. Given the typical worker's policy (i.e., his reservation wage), display a difference equation for the unemployment ra | untagged_plausible |  | 854 |
| 91 | — | `$$E \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | Consider the following setup. There is a continuum of households that maximize | untagged_plausible |  | 854 |
| 92 | — | `$$c_t + k_{t+1} + \tau \leq y + \max(x_t, g) k_t^\alpha, \quad c_t \geq 0, \; k_{t+1} \geq 0, \; t \geq 0$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 854 |
| 93 | — | `$$v(k, x) = \max\{u[\max(x, g)k^\alpha - k' - \tau] + \beta \sum_{x'} v(k', x') P(x, x')\}$$` | Given the government policy parameters τ, g , the household's Bellman equation is | untagged_plausible |  | 855 |
| 94 | — | `$$k' = G(k, x)$$` | The solution of this problem is attained by a decision rule | untagged_suspect |  | 855 |
| 95 | — | `$$Y = \sum_k \sum_{x'} (x \times k^\alpha) \lambda(\hat{k}, x)$$` | The average (or per capita) physical output of the economy is | untagged_plausible |  | 855 |
| 96 | — | `$$v = \sum_{x_1} x_1 k^\alpha \lambda(k, x_1) + \max(g, x_2) \sum_{x_2} k^\alpha \lambda(k, x_2)$$` | The average return on capital to households, including investment insurance, is | untagged_plausible |  | 855 |
| 97 | — | `$$E \sum_{t=0}^{\infty} \beta^t (1-\theta)^{-1} (c_t (h - h_t)^\psi)^{1-\theta}$$` | Workers choose { c t , h t } ∞ t =0 to maximize | untagged_plausible |  | 856 |
| 98 | — | `$$a_{t+1} = R(a_t + y_t - c_t)$$` | where β ∈ (0 , 1), and θ is a coefficient of relative risk aversion, subject to the asset accumulation equation | untagged_plausible |  | 856 |
| 99 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | household chooses a policy for { c t , a t +1 } ∞ t =0 to maximize | untagged_suspect |  | 858 |
| 100 | — | `$$c_t + a_{t+1} = (1+r)a_t + w_t$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 858 |
| 101 | — | `$$\mathcal{T}_{-1} = \frac{M_0}{p}, \quad \mathcal{T}_{-1} = \int \mathcal{T}_{-1}(i) di$$` | d. Now add a government to the model, starting from initial conditions consistent with the equilibrium Λ( a, s ) distrib | untagged_plausible |  | 858 |
| 102 | — | `$$c_0 + a_1 \leq w_0 + (1 + r_0) a_0 + \hat{\mathcal{T}}_{-1}(i)$$` | 0, and ˜ T -1 ( i ) is the real value of transfers awarded to consumer i . A typical household's budget constraint becom | untagged_plausible |  | 859 |
| 103 | — | `$$A_{t+1} = A_t + \frac{M_{t+1} - M_t}{p}, \quad t \geq 0$$` | currency and that uses it to purchase one-period risk-free IOUs issued by consumers. The monetary authority's budget con | untagged_plausible |  | 860 |
| 104 | — | `$$A_{t+1} + En(0) = \frac{M_{t+1}}{p}$$` | subject to A t +1 ≥ 0 for t ≥ 0 and A 0 = 0, where A t +1 is the stock of oneperiod IOU's that the monetary authority pu | untagged_plausible |  | 860 |
| 105 | — | `$$A_{t+1} = \frac{M_{t+1} - M_0}{p}$$` | a. Solve the difference equation (1) backwards to verify that | untagged_plausible |  | 860 |

## Flagged for Review (2 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 855, 858

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 855,858
```
