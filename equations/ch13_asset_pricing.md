# Chapter 13: Asset Pricing Theory

**Lines**: 12299–13380 | **Pages**: 533–578 | **Equations**: 94 tagged, 48 untagged plausible, 1 untagged suspect | **Viz keys**: 0


## Section 13.2: Euler equations

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 13.2.1 | `$$E_t \sum_{j=0}^{\infty} \beta^j u(c_{t+j}), \quad 0 < \beta < 1$$` | The agent has wealth A t &gt; 0 at time t and wants to use this wealth to maximize expected lifetime utility, | tagged |  | 533 |
| 2 | 13.2.2 | `$$c_t + R_t^{-1} L_t + p_t N_t \le A_t$$` | To finance future consumption, the agent can transfer wealth over time through bond and equity holdings. One-period bond | tagged |  | 533 |
| 3 | 13.2.3 | `$$A_{t+1} = L_t + (p_{t+1} + y_{t+1}) N_t$$` | and next period's wealth is | tagged |  | 534 |
| 4 | 13.2.4 | `$$u'(c_t) R_t^{-1} = E_t \beta u'(c_{t+1})$$` | The stochastic dividend is the only source of exogenous fundamental uncertainty, with properties to be specified as need | tagged |  | 534 |
| 5 | 13.2.5 | `$$u'(c_t) p_t = E_t \beta (p_{t+1} + y_{t+1}) u'(c_{t+1})$$` | The stochastic dividend is the only source of exogenous fundamental uncertainty, with properties to be specified as need | tagged |  | 534 |
| 6 | 13.2.6 | `$$\lim_{T \to \infty} E_t \beta^T u'(c_{t+T}) N_{t+T}^{-1} L_{t+T} = 0$$` | These Euler equations give a number of insights into asset prices and consumption. Before turning to these, we first not | tagged |  | 534 |
| 7 | 13.2.7 | `$$\lim_{T \to \infty} E_t \beta^T u'(c_{t+T}) p_{t+T} N_{t+T} = 0$$` | These Euler equations give a number of insights into asset prices and consumption. Before turning to these, we first not | tagged |  | 534 |

## Section 13.3: Martingale theories of consumption and stock prices

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 8 | 13.3.1 | `$$E_t u'(c_{t+1}) = (\beta R)^{-1} u'(c_t)$$` | First, suppose that the risk-free interest rate is constant over time, R t = R &gt; 1, for all t . Then equation (13 . 2 | tagged |  | 535 |
| 9 | — | `$$\beta R E_t \left( \frac{c_{t+1}}{c_t} \right)^{-\gamma}$$` | Black-Scholes connection: The European call option price is: | untagged_plausible |  | 535 |
| 10 | — | `$$E_0 \beta (p_{t+1} + y_{t+1}) \frac{u'(c_{t+1})}{u'(c_t)} = p_t$$` | Equivalent martingale measure — twisted probability: | untagged_plausible |  | 535 |
| 11 | 13.3.2 | `$$\beta E_t (p_{t+1} + y_{t+1}) \frac{u'(c_{t+1})}{u'(c_t)} + \beta \operatorname{cov}_t \left\{ (y_{t+1} + p_{t+1}), \...$$` | Black-Scholes connection: The European call option price is: | tagged |  | 536 |
| 12 | — | `$$\operatorname{cov}_t \left[ (y_{t+1} + p_{t+1}), \frac{u'(c_{t+1})}{u'(c_t)} \right] = 0$$` | Black-Scholes connection: The European call option price is: | untagged_plausible |  | 536 |
| 13 | 13.3.3 | `$$E_t \beta (p_{t+1} + p_{t+1}) = p_t$$` | These conditions are obviously very restrictive and will only hold under very special circumstances. For example, a suff | tagged |  | 536 |
| 14 | 13.3.4 | `$$p_t = E_t \sum_{j=1}^{\infty} \beta^j y_{t+j} + \xi_t \left( \frac{1}{\beta} \right)^t$$` | We also note that the stochastic difference equation (13 . 3 . 3) has the class of solutions | tagged |  | 536 |

## Section 13.4: Equivalent martingale measure

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 15 | 13.4.1 | `$$a(s_t) = d(s_t) + \beta \sum_{s_{t+1}} \frac{u'[c_{t+1}^i(s_{t+1})]}{u'[c_t^i(s_t)]} a(s_{t+1}) \pi(s_{t+1} \| s_t)$$` | Lucas asset pricing equation (cum-dividend, recursive): | tagged |  | 537 |
| 16 | 13.4.2 | `$$a(s_t) = d(s_t) + R_t^{-1} \sum_{s_{t+1}} a(s_{t+1}) \pi(s_{t+1} \| s_t)$$` | Lucas asset pricing equation (cum-dividend, recursive): | tagged |  | 537 |
| 17 | 13.4.3 | `$$a(s_t) = d(s_t) + R_t^{-1} \hat{E}_t a(s_{t+1})$$` | [NEEDS DESCRIPTION] | tagged |  | 537 |
| 18 | 13.4.4 | `$$R_t^{-1} = R_t^{-1}(s_t) \equiv \beta \sum_{s_{t+1}} \frac{u'[c_{t+1}^i(s_{t+1})]}{u'[c_t^i(s_t)]} \pi(s_{t+1} \| s_t)$$` | Lucas asset pricing equation (cum-dividend, recursive): | tagged |  | 537 |
| 19 | 13.4.5a | `$$\tilde{\pi}(s_{t+1} \| s_t) = R_t \beta \frac{u'[c_{t+1}^i(s_{t+1})]}{u'[c_t^i(s_t)]} \pi(s_{t+1} \| s_t)$$` | Equivalent martingale measure — twisted probability: | tagged |  | 537 |
| 20 | 13.4.5b | `$$\tilde{\pi}_t(s^t) = \tilde{\pi}(s_t \| s_{t-1}) \cdots \tilde{\pi}(s_1 \| s_0) \tilde{\pi}(s_0)$$` | The transformed or 'twisted' transition density ˜ π ( s t +1 \| s t ) can be used to define a twisted joint density | tagged |  | 538 |
| 21 | 13.4.6a | `$$a_T(s_T) = d(s_T)$$` | For example, | tagged |  | 538 |
| 22 | 13.4.6b | `$$a_{T-j}(s_{T-j}) = R_T^{-1} \hat{E}_{T-j} \cdot a_{T-j+1}(s_{T-j+1})$$` | We now turn to the adjective 'martingale.' 9 To understand why this term is applied to ˜ π t ( s t ), consider the parti | tagged |  | 538 |
| 23 | 13.4.6c | `$$a_t(s_t) = R_t^{-1} L_t R_{t+1}^{-1} R_{t+2}^{-1} \cdots R_{T-1}^{-1} a_T(s_T)$$` | 9 Another insight is that the likelihood ratio L ( s t ) ≡ ˜ π t ( s t ) π t ( s t ) is a martingale with respect to the | tagged |  | 538 |
| 24 | 13.4.7 | `$$\tilde{a}_{t,t+j} = \frac{a_{t,j}}{R_t R_{t+1} \cdots R_{t+j-1}}$$` | Black-Scholes connection: The European call option price is: | tagged |  | 538 |
| 25 | 13.4.8 | `$$\hat{E}_t \tilde{a}_{t,t+j} = a_t(s_t) \equiv \tilde{a}_{t,T}$$` | where ˜ E t denotes the conditional expectation under the ˜ π probability measure. Now fix t &lt; T and define the 'defl | tagged |  | 539 |
| 26 | 13.4.9 | `$$\hat{E}[a(s_{t+1}) \| s_t] = R_t [a(s_t) - d(s_t)]$$` | for j = 1 , . . . , T -t . It follows from equation (13 . 4 . 6 c ) that | tagged |  | 539 |
| 27 | 13.4.10 | `$$Y_t = \hat{E}_t \left[ \frac{(a_T - K)^+}{R_t R_{t+1} \cdots R_{t,T-1}} \right]$$` | Black-Scholes connection: The European call option price is: | tagged |  | 539 |
| 28 | 13.4.7 | `$$\tilde{a}_{t,t+j} = \frac{a_{t,j}}{R_t R_{t+1} \cdots R_{t+j-1}}$$` | Black-Scholes connection: The European call option price is: | tagged |  | 539 |

## Section 13.5: Equilibrium asset pricing

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 29 | 13.5.1 | `$$u'(y_t) R_t^{-1} = E_t \beta u'(y_{t+1})$$` | In our endowment economy, a planner that treats all agents the same would like to maximize E 0 ∑ ∞ t =0 β t u ( c t ) su | tagged |  | 541 |
| 30 | 13.5.2 | `$$u'(y_t) p_t = E_t \beta (p_{t+1} + y_{t+1}) u'(y_{t+1})$$` | In our endowment economy, a planner that treats all agents the same would like to maximize E 0 ∑ ∞ t =0 β t u ( c t ) su | tagged |  | 541 |

## Section 13.6: Stock prices without bubbles

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 31 | 13.6.1 | `$$u'(y_t) p_t = E_t \sum_{j=1}^{\infty} \beta^j u'(y_{t+j}) y_{t+j} + E_t \lim_{T \to \infty} \beta^T u'(y_{t+T}) p_{t+T}$$` | Using recursions on equation (13 . 5 . 2) and the law of iterated expectations, which states that E t E t +1 ( · ) = E t | tagged |  | 541 |
| 32 | 13.6.2 | `$$p_t = E_t \sum_{j=1}^{\infty} \beta^j \frac{u'(y_{t+j})}{u'(y_t)} y_{t+j}$$` | to purchase more shares and the price would necessarily be driven up. We can therefore conclude that the equilibrium pri | tagged |  | 542 |
| 33 | 13.6.3 | `$$p_t = p(s_t)$$` | Moreover, after invoking our assumption that the endowment follows a Markov process, it follows that the equilibrium pri | tagged |  | 542 |

## Section 13.7.1: Example 1: logarithmic preferences

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 34 | 13.7.1 | `$$p_t = \frac{\beta}{1 - \beta} y_t$$` | Equivalent martingale measure — twisted probability: | tagged |  | 543 |

## Section 13.7.2: Example 2: finite-state version

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 35 | — | `$$\operatorname{prob}\{y_{t+1} = \sigma_j \| y_t = \sigma_k\} = P_{kj} > 0$$` | Mehra and Prescott (1985) consider a discrete-state version of Lucas's one-kindof-tree model. Let dividends assume the n | untagged_plausible |  | 543 |
| 36 | 13.7.2 | `$$p_t u'(y_t) = \beta E_t (p_{t+1} + y_{t+1}) u'(y_{t+1})$$` | The ( n × n ) matrix P with element P kl is called a stochastic matrix. The matrix satisfies ∑ n l =1 P kl = 1 for each  | tagged |  | 543 |
| 37 | — | `$$p(\sigma_k) u'(\sigma_k) = \beta \sum_{i=1}^{n} p(\sigma_i) u'(\sigma_i) P_{ki} + \beta \sum_{i=1}^{n} \sigma_i u'(\s...$$` | Express the price at t as a function of the state σ k at t , p t = p ( σ k ). Define p t u ′ ( y t ) = p ( σ k ) u ′ ( σ | untagged_plausible |  | 543 |
| 38 | — | `$$v_k = \alpha_k + \beta \sum_{i=1}^{n} P_{ki} v_i$$` | Express the price at t as a function of the state σ k at t , p t = p ( σ k ). Define p t u ′ ( y t ) = p ( σ k ) u ′ ( σ | untagged_plausible |  | 543 |
| 39 | 13.7.3 | `$$v = (I - \beta P)^{-1} \alpha$$` | or in matrix terms, v = α + βPv , where v and α are column vectors. The equation can be represented as ( I -βP ) v = α . | tagged |  | 544 |
| 40 | — | `$$v = (I + \beta P + \beta^2 P^2 + \ldots) \alpha$$` | The price of the asset in state σ k -call it p k -can then be found from p k = v k / [ u ′ ( σ k )]. Notice that equatio | untagged_plausible |  | 544 |
| 41 | — | `$$p(\sigma_k) = p_k = \sum_{i=1}^{n} (I + \beta P + \beta^2 P^2 + \ldots)_{ki} \frac{\alpha_i}{u'(\sigma_k)}$$` | The price of the asset in state σ k -call it p k -can then be found from p k = v k / [ u ′ ( σ k )]. Notice that equatio | untagged_plausible |  | 544 |

## Section 13.7.3: Example 3: growth

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 42 | — | `$$p_t = E_t \left[ \beta \left( \frac{c_{t+1}}{c_t} \right)^{-\gamma} (p_{t+1} + y_{t+1}) \right]$$` | Black-Scholes connection: The European call option price is: | untagged_plausible |  | 544 |
| 43 | 13.7.4 | `$$w_j = \beta \sum_{i=1}^{n} P_{ij} \lambda_j^{1-\gamma} (w_i + 1)$$` | Dividing both sides by y t and rearranging gives or | tagged |  | 544 |

## Section 13.8: Term structure of interest rates

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 44 | 13.8.1 | `$$c_t + R_{t,1}^{-1} L_{1t} + R_{t,2}^{-1} L_{2t} + p_t N_t \le A_t$$` | As an example with one- and two-period safe bonds, the budget constraint and the law of motion for wealth in (13 . 2 . 2 | tagged |  | 545 |
| 45 | 13.8.2 | `$$A_{t+1} = L_{1t} + R_{t+1,1}^{-1} L_{2t} + (y_{t+1} + p_{t+1}) N_t$$` | As an example with one- and two-period safe bonds, the budget constraint and the law of motion for wealth in (13 . 2 . 2 | tagged |  | 545 |
| 46 | — | `$$v(A_t, s_t) = \max_{L_{1t}, L_{2t}} \left\{ u \left[ A_t - R_{1t}^{-1} L_{1t} - R_{2t}^{-1} L_{2t} - p(s_t) N_t \righ...$$` | Given wealth A t and current dividend y t = s t , let v ( A t , s t ) be the optimal value of maximizing expression (13  | untagged_plausible |  | 546 |
| 47 | 13.8.3 | `$$u'(c_t) R_{1t}^{-1} = \beta E_t u'(A_{t+1}, s_{t+1})$$` | where we have substituted for consumption c t and wealth A t +1 from formulas (13 . 8 . 1) and (13 . 8 . 2), respectivel | tagged |  | 546 |
| 48 | 13.8.4 | `$$u'(c_t) R_{2t}^{-1} = \beta E_t \left[ u'(A_{t+1}, s_{t+1}) \, R_{1,t+1}^{-1} \right]$$` | After invoking Benveniste and Scheinkman's result and equilibrium allocation c t = y t (= s t ), we arrive at the follow | tagged |  | 546 |
| 49 | 13.8.5 | `$$R_{1t}^{-1} = \beta E_t \left[ \frac{u'(s_{t+1})}{u'(s_t)} \right] \equiv R_1(s_t)^{-1}$$` | Black-Scholes connection: The European call option price is: | tagged |  | 546 |
| 50 | 13.8.6 | `$$R_{2t}^{-1} = \beta E_t \left[ \frac{u'(s_{t+1})}{u'(s_t)} R_{1,t+1}^{-1} \right] = \beta^2 E_t \left[ \frac{u'(s_{t+...$$` | Black-Scholes connection: The European call option price is: | tagged |  | 546 |
| 51 | 13.8.7 | `$$R_{jt}^{-1} = \beta^j E_t \left[ \frac{u'(s_{t+j})}{u'(s_t)} \right]$$` | $j$-step contingent claim price: | tagged |  | 546 |
| 52 | 13.8.8 | `$$R_{jt} = R_{jt}^{1/j} = \beta^{-1} \left\{ u'(s_t) \left[ E_t u'(s_{t+j}) \right]^{-1} \right\}^{1/j}$$` | The term structure of interest rates is commonly defined as the collection of yields to maturity for bonds with differen | tagged |  | 546 |
| 53 | — | `$$R_{jt} = R_{kt} \left\{ u'(s_t) \left[ E u'(s) \right]^{-1} \right\}^{\frac{j-k}{jk}}$$` | Black-Scholes connection: The European call option price is: | untagged_plausible |  | 547 |
| 54 | 13.8.9 | `$$R_{2t}^{-1} = \beta E_t \left[ \frac{u'(s_{t+1})}{u'(s_t)} R_{1,t+1}^{-1} \right] + \text{cov}_t \left[ \frac{u'(s_{t...$$` | Black-Scholes connection: The European call option price is: | tagged |  | 547 |

## Section 13.9: State-contingent prices

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 55 | 13.9.1 | `$$Q_j(s_j \| s) = \beta^j \frac{u'(s_j)}{u'(s)} f^j(s_j, s)$$` | $j$-step contingent claim price: | tagged |  | 548 |
| 56 | 13.9.2 | `$$f^j(s_j, s) = \int f(s_j, s_{j-1}) f^{j-1}(s_{j-1}, s) ds_{j-1}$$` | where the j -step-ahead transition function obeys | tagged |  | 548 |
| 57 | — | `$$\text{prob}\{s_{t+j} \leq s' \| s_t = s\} = \int_{-\infty}^{s'} f^j(s', s) ds'$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 548 |

## Section 13.9.1: Insurance premium

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 58 | 13.9.3 | `$$q_\alpha(s) = \beta \int \frac{u'(s')}{u'(s)} f(s', s) ds'$$` | From the preceding section, we have | tagged |  | 549 |
| 59 | — | `$$\int u'(s') f(s', s) ds = \text{prob}\{s_{t+1} \leq \alpha \| s_t = s\} \cdot E\{u'(s_{t+1}) \mid s_{t+1} \leq \alpha,...$$` | Upon noting that | untagged_plausible |  | 549 |
| 60 | 13.9.4 | `$$q_\alpha(s) = \frac{\beta}{u'(s)} \text{prob}\{s_{t+1} \leq \alpha \| s_t = s\} \, E\{u'(s_{t+1}) \mid s_{t+1} \leq \a...$$` | we can represent the preceding equation as | tagged |  | 549 |
| 61 | — | `$$q_\alpha(s) = \beta \text{prob}\{s_{t+1} \leq \alpha \| s_t = s\}$$` | Notice that, in the special case of risk neutrality [ u ′ ( s ) is a constant], equation (13 . 9 . 4) collapses to | untagged_plausible |  | 549 |
| 62 | 13.9.5 | `$$1 = \frac{\beta}{u'(s_t)} E\left[ u'(s_{t+1}) H_t(s) \| s_t \right]$$` | Black-Scholes connection: The European call option price is: | tagged |  | 549 |
| 63 | — | `$$H_t(s) = \begin{cases} 0 & \text{if } s_{t+1} > \alpha \\ 1/q_\alpha(s_t) & \text{if } s_{t+1} \leq \alpha. \end{cases}$$` | Another way to represent equation (13 . 9 . 3) that is perhaps more convenient for purposes of empirical testing is wher | untagged_plausible |  | 549 |

## Section 13.9.2: Man-made uncertainty

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 64 | 13.9.6 | `$$q_L(s) = \beta \int \int \frac{u'(s')}{u'(s)} \phi(\omega, s', s) f(s', s) d\omega \, ds'$$` | In addition to pricing assets with returns made risky by nature, we can use the model to price arbitrary man-made lotter | tagged |  | 550 |
| 65 | 13.9.7 | `$$q_L(s) = \beta \int \frac{u'(s')}{u'(s)} f(s', s) \, ds' \cdot \int \omega h(\omega, s) \, d\omega = R_1(s)^{-1} \cdo...$$` | Notice that if ω and s ′ are independent, the integrals of equation (13 . 9 . 6) can be factored and, recalling equation | tagged |  | 550 |

## Section 13.9.3: The Modigliani-Miller theorem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 66 | 13.9.8 | `$$p_t^B = \sum_{j=1}^{\infty} \int r Q_j(s_{t+j} \| s_t) ds_{t+j}$$` | and B number of bonds as follows. Each bond promises to pay off r per period, and r is chosen so that rB is less than al | tagged |  | 551 |
| 67 | 13.9.9 | `$$p_t^S = \sum_{j=1}^{\infty} \int \frac{y_{t+j} - rB}{N} Q_j(s_{t+j} \| s_t) ds_{t+j}$$` | and B number of bonds as follows. Each bond promises to pay off r per period, and r is chosen so that rB is less than al | tagged |  | 551 |
| 68 | 13.9.10 | `$$p_t^B B + p_t^S N = \sum_{j=1}^{\infty} \int y_{t+j} Q_j(s_{t+j} \| s_t) ds_{t+j}$$` | The total value of bonds and shares is then | tagged |  | 551 |
| 69 | 13.9.11 | `$$E m_{t+1} R_{j,t+1} = 1$$` | The total value of the firm is independent of the financing scheme because the equilibrium prices of bonds and shares ad | tagged |  | 551 |
| 70 | 13.9.12 | `$$p_t^B = \sum_{j=1}^{\infty} E_t \left[ \frac{\beta^j u'(s_{t+j})}{u'(s_t)} r \right] = \frac{\beta}{1 - \beta} r E(y^...$$` | where R j,t +1 is the one-period gross rate of return on asset j between t and t +1. It follows that with logarithmic pr | tagged |  | 551 |
| 71 | 13.9.13 | `$$p_t^S = \sum_{j=1}^{\infty} E_t \left[ \frac{y_{t+j} - rB}{N} \cdot \frac{\beta^j u'(s_{t+j})}{u'(s_t)} \right] = \fr...$$` | [NEEDS DESCRIPTION] | tagged |  | 552 |
| 72 | 13.9.14 | `$$E_t \left[ \frac{p_{t+1}^S}{p_t^S} \right] = E_t \left[ \frac{p_{t+1}^B}{p_t^B} \right] = E_t \left[ \frac{y_{t+1}}{y...$$` | Black-Scholes connection: The European call option price is: | tagged |  | 552 |
| 73 | 13.9.15 | `$$E_t \left\{ \left[ 1 - E_t(y_{t+1}) E(y_{t+1}^{-1}) \right] + E_t(y_{t+1}) E_t(y_{t+1}^{-1}) \right\} \frac{r}{p_t^B}$$` | Black-Scholes connection: The European call option price is: | tagged |  | 552 |
| 74 | 13.9.16 | `$$E_t \left[ \frac{(y_{t+1} - rB)/N}{p_t^S} \right] = \frac{E_t(y_{t+1} - rB)}{p_t} + \frac{rBE(y^{-1}) E_t(y_{t+1} - r...$$` | Black-Scholes connection: The European call option price is: | tagged |  | 552 |

## Section 13.10.1: The Ricardian proposition

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 75 | — | `$$\text{prob}\{s_{t+1} \leq s', y_{t+1} \leq y' \| y_t = y, g_t = g\} = \int_0^{s'} \int_0^{y'} f(\{\tilde{s}, \omega\},...$$` | We add to Lucas's model a government that spends current output according to a nonnegative stochastic process { g t } th | untagged_plausible |  | 553 |
| 76 | 13.10.1 | `$$p(s_t) = E_t \sum_{j=1}^{\infty} \beta^j \frac{u'(y(s_{t+j}) - g(s_{t+j}))}{u'(y(s_t) - g(s_t))}$$` | We can here apply the three steps outlined earlier to construct equilibrium prices. Since taxation is lump sum without a | tagged |  | 554 |
| 77 | 13.10.2 | `$$R_j(s_t) = \beta^j E_t \frac{u'(y(s_{t+j}) - g(s_{t+j}))}{u'(y(s_t) - g(s_t))}$$` | $j$-step contingent claim price: | tagged |  | 554 |
| 78 | 13.10.3 | `$$Q_j(s_{t+j} \| s_t) = \beta^j \frac{u'(y(s_{t+j}) - g(s_{t+j}))}{u'(y(s_t) - g(s_t))} f^j(s_{t+j}, s_t)$$` | $j$-step contingent claim price: | tagged |  | 554 |
| 79 | — | `$$q_{t+j}^0(s^{t+j}) = Q_j(s_{t+j} \| s_{t+j-1}) Q_1(s_{t+j-1} \| s_{t+j-2}) \cdots Q_1(s_{t+1} \| s_t)$$` | where f j ( s t + j , s t ) is the j -step-ahead transition function that, for j ≥ 2, obeys equation (13 . 9 . 2). It al | untagged_plausible |  | 554 |
| 80 | 13.10.4 | `$$= \beta^j \frac{u'(y(s_{t+j}) - g(s_{t+j}))}{u'(y(s_t) - g(s_t))} f(s_{t+1}, s_{t+j-1}) \cdots f(s_{t+j}, s_{t+j-2}) ...$$` | [NEEDS DESCRIPTION] | tagged |  | 555 |
| 81 | 13.10.5 | `$$g(s_t) = \tau_t(s^t) + \int Q_1(s_{t+1} \| s_t) b_1(s_{t+1} \| s^t) ds_{t+1} - b_{-1}(s_t \| s^{t-1})$$` | Turning first to the government's budget constraint, we have | tagged |  | 555 |
| 82 | — | `$$\int Q_1(s_{t+1} \| s_t) b_1(s^t) ds_{t+1} = b_1(s^t) \int Q_1(s_{t+1} \| s_t) ds_{t+1} = b_1(s^t) / R_1(s_t)$$` | where b t ( s t +1 \| s t ) is the amount of ( t +1) goods that the government promises at t to deliver, provided the eco | untagged_plausible |  | 555 |
| 83 | 13.10.6 | `$$g(s_t) = \tau_t(s^t) + b_1(s^t) / R_1(s_t) - b_{-1}(s_t \| s^{t-1})$$` | Equation (13 . 10 . 5) then becomes | tagged |  | 555 |
| 84 | 13.10.7 | `$$b_{-1}(s_t \| s^{t-1}) = \tau_t(s^t) - g(s_t) + \int Q_1(s_{t+1} \| s_t) b_1(s_{t+1} \| s^t) ds_{t+1}$$` | We can write the budget constraint (13 . 10 . 5) in the form | tagged |  | 555 |
| 85 | — | `$$\int Q_1(s_{t+1} \| s_t) b_1(s_{t+1} \| s^t) ds_{t+1} = \int Q_1(s_{t+1} \| s_t) \left[ \tau_{t+1}(s^{t+1}) - g(s_{t+1})...$$` | Then we multiply the corresponding budget constraint in period t + 1 by Q 1 ( s t +1 \| s t ) and integrate over s t +1 , | untagged_plausible |  | 555 |
| 86 | — | `$$+ \int \int Q_1(s_{t+2} \| s_t) Q_1(s_{t+2} \| s_{t+1}) b_1(s_{t+2} \| s^{t+1}) ds_{t+2} \, ds_{t+1}$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 556 |
| 87 | 13.10.8 | `$$= \int q_{t+j}^0(s^{t+1}) \left[ \tau_{t+1}(s^{t+1}) - g(s_{t+1}) \right] d(s^{t+1} \| s^t) + \int q_{t+2}^0(s^{t+2}) ...$$` | where we have introduced the following notation for taking multiple integrals, | tagged |  | 556 |
| 88 | — | `$$\int g(s^t) b(s^{t+j} \| s^t) \equiv \int \cdots \int g(s^t) ds_{t+1} \, ds_{t+2} \cdots ds_{t+j}$$` | Expression (13 . 10 . 8) can be substituted into budget constraint (13 . 10 . 7) by eliminating the bond term ∫ Q 1 ( s  | untagged_plausible |  | 556 |
| 89 | 13.10.9 | `$$b_{-1}(s_t \| s^{t-1}) = \tau_t(s^t) - g(s_t) + \sum_{j=1}^{\infty} \int q_{t+j}^0(s^{t+1}) \left[ \tau_{t+j}(s^{t+j})...$$` | [NEEDS DESCRIPTION] | tagged |  | 556 |
| 90 | 13.10.10 | `$$\lim_{J \to \infty} \int q_{t+J}^0(s^{t+J}) b_1(s_{t+J} \| s^{t+J}) d(s^{t+J} \| s^t) = 0$$` | We multiply the corresponding budget constraint in period t +1 by Q 1 ( s t +1 \| s t ) and integrate over s t +1 . The r | tagged |  | 557 |
| 91 | 13.10.11 | `$$c_t(s^t) + \tau_t(s^t) + \int Q_1(s_{t+1} \| s_t) N_t(s^t) ds_{t+1} \leq \left[ y(s_t) + g(s_t) \right] N_{t-1}(s^{t-1...$$` | We multiply the corresponding budget constraint in period t +1 by Q 1 ( s t +1 \| s t ) and integrate over s t +1 . The r | tagged |  | 557 |
| 92 | 13.10.12 | `$$c_t(s^t) + \tau_t(s^t) + \int \left( \tau_{t+1}(s^{t+1}) + \tau_{t+1}(s^{t+1}) \right) Q_1(s_{t+1} \| s_t) ds_{t+1} + ...$$` | where the expression in braces is zero by an arbitrage argument. After consolidating all future budget constraints, we f | tagged |  | 557 |
| 93 | 13.10.13 | `$$c_t(s^t) + \tau_t(s^t) + \sum_{j=1}^{\infty} \left( \tau_{t+j}(s^{t+j}) + \tau_{t+j}(s^{t+j}) \right) q_{t+j}^0(s^{t+...$$` | Finally, we substitute the government's present value budget constraint (13 . 10 . 9) into that of the representative ag | tagged |  | 558 |
| 94 | 13.10.14 | `$$c_t(s^t) + \sum_{j=1}^{\infty} \int \tau_{t+j}(s^{t+j}) q_{t+j}^0(s^{t+j}) d(s^{t+j} \| s^t) \leq g(s_t) - g(s_t) + \s...$$` | 19 We have indexed choice variables by the history s t which is the commodity space for this economy. But it is instruct | tagged |  | 558 |
| 95 | — | `$$u'\left( c_{t+j}(s^{t+j}) \right) q_{t+j}^0(s^{t+j}) = \beta^j u'\left( c_{t+j}(s^{t+j}) \right) f(s_{t+j}, s_{t+j-1}...$$` | After dividing this expression by the corresponding first-order condition with respect to c t + j (˜ s t + j ) where ˜ s | untagged_plausible |  | 558 |
| 96 | — | `$$E_t(\tau_{t+j} - g_{t+j}) = E_t \left( b_{j-1} - b_{j+1} / R_t(s_{t+1}) \right) = E_t \left[ (R_t - \hat{g}_{t+j}) b_...$$` | The next section elaborates on the significance that future government surpluses in equation (13 . 10 . 9) are discounte | untagged_plausible |  | 559 |

## Section 13.10.2: No Ponzi schemes

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 97 | — | `$$b_{-1}(s_t \| s^{t-1}) = \tau_t - g_t + \sum_{j=1}^{\infty} E_t \left[ \beta^j \frac{u'(y_{t+j} - g_{t+j})}{u'(y_t - g...$$` | At each date t , there is now a finite set of possible states of nature, and s t is the history of all past realizations | untagged_plausible |  | 560 |
| 98 | 13.10.15 | `$$= \tau_t - g_t + \sum_{j=1}^{\infty} \left\{ R_{1t}^{-j} E_t (\tau_{t+j} - g_{t+j}) + \text{cov}_t \left[ \frac{\beta...$$` | Bohn (1995) examines the following government policy. Government spending is a fixed fraction (1 -c ) = g t /y t of inco | tagged |  | 560 |
| 99 | 13.10.16 | `$$\lim_{T \to \infty} E_t \sum_{j=0}^{T} \beta^j u'(s_{t+j}) c_{t+j} = 0$$` | 20 Expected lifetime utility is bounded if the sequence of 'remainders' converges to zero, | tagged |  | 560 |
| 100 | 13.10.17 | `$$\lim_{T \to \infty} \sum_{s^{t+T}} q_{t+T}^0\left(s^{t+T+1}\right) b_{t+T}\left(s^{t+T}\right) = 0$$` | where the summation over s t + j \| s t means that we sum over all possible histories ˜ s t + j such that ˜ s t = s t , a | tagged |  | 561 |
| 101 | 13.10.18 | `$$q_{t+j}^0\left(s^{t+j}\right) = \beta^j \frac{u'\left(c \cdot y_{t+j}\left(s^{t+j}\right)\right)}{u'\left(c \cdot y_t...$$` | After substituting equation (13 . 10 . 18), the debt policy, and c t = c · y t into the left-hand side of equation (13 . | tagged |  | 561 |
| 102 | — | `$$R_j^{-1} = E_t \left[ \beta^j \left( \prod_{i=1}^{j} \hat{y}_{t+i} \right)^{-\gamma} \right] = \prod_{i=1}^{j} E(\hat...$$` | Bohn (1995) cautions us that this conclusion of fiscal sustainability might erroneously be rejected if we instead use th | untagged_plausible |  | 561 |
| 103 | 13.10.19 | `$$\lim_{T \to \infty} E_t \left( \frac{b_{t+T+1}}{R_{1,t+T+1}^{T+1}} \right) = \lim_{T \to \infty} E_t \left( \frac{R_1...$$` | We now compute the expected value of future government debt discounted at the safe interest rate and take the limit | tagged |  | 562 |
| 104 | 13.10.20 | `$$E_t(\tau_{t+j} - g_{t+j}) = E_t \left( b_{j-1} - b_{t+j}/R_{t+j+1} \right) = E_t \left[ (R_t - \hat{g}_{t+j}) b_{t+j-...$$` | If R 1 ≤ E (˜ y ) so that the expected value of future debt discounted at the safe interest rate does not converge to ze | tagged |  | 563 |
| 105 | — | `$$d_s = \begin{cases} 0 & \text{if } s_t = 1; \\ 1 & \text{if } s_t = 2. \end{cases}$$` | This appendix sketches a model of Harrison and Kreps (1978) that features heterogeneous beliefs, incomplete markets, sho | untagged_plausible |  | 564 |
| 106 | — | `$$P_a = \begin{bmatrix} \frac{1}{2} & \frac{1}{2} \\ \frac{2}{3} & \frac{1}{3} \end{bmatrix}$$` | Two types h = a, b of investors are distinguished only by their beliefs about a Markov transition matrix P with typical  | untagged_plausible |  | 564 |
| 107 | — | `$$P_b = \begin{bmatrix} \frac{2}{3} & \frac{1}{3} \\ \frac{1}{2} & \frac{1}{2} \end{bmatrix}$$` | while agents of type b think the transition matrix is | untagged_plausible |  | 565 |
| 108 | — | `$$p_s(s) = \beta \left[ \bar{P}_s(s,1) p_s(1) + \bar{P}_s(s,2)(1 + p_s(2)) \right], \quad s = 1, 2$$` | We'll start by pricing the asset under homogeneous beliefs. Suppose that there is only one type of investor, either of t | untagged_plausible |  | 566 |
| 109 | 13.A.1 | `$$\begin{bmatrix} p_s(1) \\ p_s(2) \end{bmatrix} = \beta [I - \beta \bar{P}_s]^{-1} \bar{P}_s \begin{bmatrix} 0 \\ 1 \e...$$` | These equations imply that the equilibrium price vector is | tagged |  | 566 |
| 110 | — | `$$\bar{p}(s) = \beta \max \left\{ \bar{P}_a(s,1) \bar{p}(1) + \bar{P}_a(s,2)(1 + \bar{p}(2)), \right$$` | There are several possibilities. The first is when both types of agent have sufficient wealth to purchase all of the ass | untagged_plausible |  | 567 |
| 111 | 13.A.2 | `$$\left. \bar{P}_b(s,1) \bar{p}(1) + \bar{P}_b(s,2)(1 + \bar{p}(2)) \right\}$$` | Equations (13 .A. 2) form a functional equation that, like a Bellman equation, can be solved by starting with a guess fo | tagged |  | 567 |
| 112 | 13.A.3 | `$$\bar{p}^{\,j+1}(s) = \beta \max \left\{ \bar{P}_a(s,1) \bar{p}^{\,j}(1) + \bar{P}_a(s,2)(1 + \bar{p}^{\,j}(2)), \righ...$$` | Agents of type a are willing to pay | tagged |  | 567 |
| 113 | — | `$$p_b(s) = \begin{cases} \beta \left[ \bar{P}_b(1,1) p(1) + \bar{P}_b(1,2)(1 + \bar{p}(2)) \right], & \text{if } s_t = ...$$` | while agents of type b are willing to pay | untagged_plausible |  | 568 |
| 114 | 13.A.4 | `$$\hat{p}(s) = \beta \min \left\{ \bar{P}_a(s,1) p(1) + \bar{P}_a(s,2)(1 + \hat{p}(2)), \right. \newline \left. \bar{P}...$$` | Outcomes differ when the more optimistic type of investor has insufficient wealth - or insufficient ability to borrow en | tagged |  | 569 |
| 115 | 13.B.1 | `$$s_{t+1} = A s_t + C w_{t+1}$$` | Stochastic linear difference equation: | tagged |  | 570 |
| 116 | 13.B.2 | `$$\pi(s_t \| s_{t-1}) \sim \mathcal{N}(A s_{t-1}, C C')$$` | history of s t . Assume that Ew t +1 w t +1 = I . The conditional density of s t +1 is Gaussian: | tagged |  | 571 |
| 117 | 13.B.3 | `$$\pi(s_t \| s_{t-1}) = K \exp \left\{ -.5 (s_t - A s_{t-1})'(CC')^{-1}(s_t - A s_{t-1}) \right\}$$` | history of s t . Assume that Ew t +1 w t +1 = I . The conditional density of s t +1 is Gaussian: | tagged |  | 571 |
| 118 | 13.B.4 | `$$q_t^0(s') = \frac{\mu'_t [c_t^i(s_t)] \pi(s')}{\mu'_t [c_t^i(s_t)]}$$` | If { c i t ( s t ) } ∞ t =0 is the equilibrium allocation to agent i , and the agent has preferences represented by (8 . | tagged |  | 571 |
| 119 | — | `$$p_0 = \sum_{t=0}^{\infty} \int q_t^0(s') d_t(s) \, d s'$$` | Once again, let { d t ( s t ) } ∞ t =0 be a stream of claims to consumption. The time 0 price of the asset with this div | untagged_plausible |  | 571 |
| 120 | — | `$$p_0 = \sum_{t=0}^{\infty} \int \beta^t \frac{\mu'_t [c_t^i(s_t)]}{\mu'_0 [c_0^i(s_0)]} d_t(s_t) \, \pi(s^t) \, d s^t$$` | Substituting equation (13 .B. 4) into the preceding equation gives or | untagged_plausible |  | 571 |
| 121 | 13.B.5 | `$$p_0 \equiv \sum_{t=0}^{\infty} \beta^t \frac{\mu'_t [c_t^i(s_t)]}{\mu'_0 [c_0^i(s_0)]} d_t(s_t)$$` | Substituting equation (13 .B. 4) into the preceding equation gives or | tagged |  | 571 |
| 122 | 13.B.6 | `$$u(c_t) = -.5(c_t - b)^2$$` | This formula becomes especially useful in the case that the one-period utility function u ( c ) is quadratic, so that ma | tagged |  | 571 |
| 123 | 13.B.7 | `$$d_t = S_d s_t$$` | This formula becomes especially useful in the case that the one-period utility function u ( c ) is quadratic, so that ma | tagged |  | 571 |
| 124 | 13.B.8 | `$$c_t^i = S_{c,i} s_t$$` | where b &gt; 0 is a bliss level of consumption. Furthermore, assume that the equilibrium allocation to agent i is | tagged |  | 572 |
| 125 | 13.B.9 | `$$p_0 = \frac{E_0 \sum_{t=0}^{\infty} \beta^t s_t' S_d' S_f s_t s_0}{S_f s_0}$$` | The utility function (13 .B. 6) implies that u ′ ( c i t ) = b -c i t = b -S ci s t . Suppose that unity is one element  | tagged |  | 572 |
| 126 | — | `$$\alpha_0 = E_0 \sum_{t=0}^{\infty} \beta^t s_t' S_f' S_d s_t$$` | We found that it could be written in the form | untagged_plausible |  | 572 |
| 127 | 13.B.10 | `$$\alpha_0 = s_0' \mu s_0 + \sigma$$` | We found that it could be written in the form | tagged |  | 572 |
| 128 | 13.B.11 | `$$\mu = S_d' S_c + \beta A' \mu A \newline \sigma = \beta \sigma + \beta \; \text{trace} \; (\mu C C')$$` | where µ is an ( n × n ) matrix and σ is a scalar that satisfy | tagged |  | 572 |
| 129 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t U(C_t)$$` | Consider a pure-exchange, representative agent economy. A representative consumer ranks stochastic processes for consump | untagged_plausible |  | 573 |
| 130 | — | `$$C_{t+1} = \lambda_{t+1} C_t$$` | where β ∈ (0 , 1) and U ( C ) = C 1 -γ 1 -γ . The representative consumer's endowment obeys | untagged_plausible |  | 573 |
| 131 | — | `$$P_{ij} = \text{Prob}(\lambda_{t+1} = \bar{\lambda}_j \| \lambda_t = \bar{\lambda}_i)$$` | where λ t +1 is described by a finite state Markov chain with transition matrix | untagged_plausible |  | 573 |
| 132 | — | `$$P_a = \begin{bmatrix} \frac{2}{3} & \frac{1}{3} \\ \frac{1}{4} & \frac{3}{4} \end{bmatrix}$$` | a. Consider the Harrison-Kreps model of a market for an asset set out in appendix A. Suppose that agents of types a beli | untagged_plausible |  | 574 |
| 133 | — | `$$P_b = \begin{bmatrix} \frac{3}{4} & \frac{1}{4} \\ \frac{1}{3} & \frac{2}{3} \end{bmatrix}$$` | while agents of type b think the transition matrix is | untagged_plausible |  | 574 |
| 134 | — | `$$P_a = \begin{bmatrix} \frac{1}{2} & \frac{1}{2} \\ \frac{1}{4} & \frac{3}{4} \end{bmatrix}$$` | b. Consider the model of the asset market in appendix A. Suppose that agents of types a believe the transition matrix | untagged_plausible |  | 574 |
| 135 | — | `$$P_b = \begin{bmatrix} \frac{3}{4} & \frac{1}{4} \\ \frac{1}{2} & \frac{1}{2} \end{bmatrix}$$` | while agents of type b think the transition matrix is | untagged_plausible |  | 574 |
| 136 | — | `$$c_{t+1} = \lambda_{t+1} c_t$$` | Assume that the growth rate of the consumption process { c t } ∞ t =0 of a representative consumer is governed by a fini | untagged_suspect |  | 574 |
| 137 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t), \quad \beta \in (0,1)$$` | where λ t +1 takes one of the values in Λ = [ λ 1 , . . . , λ n ] and P is a stochastic matrix whose elements are transi | untagged_plausible |  | 575 |
| 138 | — | `$$u(c) = \frac{c^{1-\gamma}}{1-\gamma} \quad \text{with } \gamma > 0$$` | where E 0 denotes a mathematical expectation conditional on time 0 information, assumed to include c 0 and λ 0 , and | untagged_plausible |  | 575 |
| 139 | — | `$$u'(c_t) p_t = \beta E_t \left[ u'(c_{t+1})(\zeta + p_{t+1}) \right]$$` | - a. Please price a risk-free consol that promises to pay a constant stream of ζ &gt; 0 units of time t consumption good | untagged_plausible |  | 575 |
| 140 | — | `$$\sum_{t=0}^{\infty} \beta^t \left( \frac{c_t^{1-\gamma}}{1-\gamma} \right)$$` | There is no risk. A consumer has preferences over consumption streams { c t } ∞ t =0 ordered by | untagged_plausible |  | 576 |
| 141 | — | `$$Q(t, t+1) = \delta \left( \frac{X_{t+1}}{X_t} \right)^{-\theta}$$` | Black-Scholes connection: The European call option price is: | untagged_plausible |  | 576 |
| 142 | — | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t \left( \frac{c_t(s^t)^{1-\gamma}}{1-\gamma} \right) \pi_t(s^t)$$` | There is risk. A consumer has preferences over consumption streams { c t } ∞ t =0 ordered by where β ∈ (0 , 1), γ ≥ 1, s | untagged_plausible |  | 577 |
| 143 | — | `$$Q_{ij} = \beta \left( \frac{\bar{x}_j}{\bar{x}_i} \right)^{-\gamma} P_{ij}$$` | There is risk. A consumer has preferences over consumption streams { c t } ∞ t =0 ordered by where β ∈ (0 , 1), γ ≥ 1, s | untagged_plausible |  | 577 |

## Flagged for Review (1 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 574

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 574
```
