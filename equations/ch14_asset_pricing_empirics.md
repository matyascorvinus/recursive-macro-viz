# Chapter 14: Asset Pricing Empirics

**Lines**: 13381–15500 | **Pages**: 579–660 | **Equations**: 150 tagged, 99 untagged plausible, 11 untagged suspect | **Viz keys**: 0


## Section 14.1: Introduction

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 14.1.1 | `$$m_{t+1} = \beta \left( \frac{C_{t+1}}{C_t} \right)^{-\gamma}$$` | Epstein-Zin non-expected utility recursion: | tagged |  | 0 |
| 2 | 14.1.2 | `$$E_t(m_{t+1} R_{j,t+1}) = 1$$` | where β is a discount factor, γ is a coefficient of relative risk aversion, and C t is the consumption of a representati | tagged |  | 0 |

## Section 14.2: Interpretation of risk-aversion parameter

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 3 | — | `$$u(C) = \frac{C^{1-\gamma}}{1-\gamma}$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 579 |
| 4 | — | `$$\gamma = \frac{-C u''(C)}{u'(C)}$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 579 |
| 5 | 14.2.1 | `$$u\left[C - \Delta_c(y, C)\right] = .5 u\left(C + y\right) + .5 u\left(C - y\right)$$` | which is the individual's coefficient of relative risk aversion. We want to interpret the parameter γ in terms of a pref | tagged |  | 579 |
| 6 | 14.2.2 | `$$u\left(C - \Delta_c\right) = u(C) - \Delta_c u'(C) + O\left(\Delta_c^2\right)$$` | 1 Here O ( · ) means terms of order at most ( · ), while o ( · ) means terms of smaller order than ( · ). | tagged |  | 579 |
| 7 | 14.2.3 | `$$u(C + \tilde{y}) = u(C) + \tilde{y} u'(C) + \tfrac{1}{2} \tilde{y}^2 u''(C) + O\left(\tilde{y}^3\right)$$` | Taking a Taylor series expansion of u ( C + ˜ y ) around the point C gives | tagged |  | 580 |
| 8 | 14.2.4 | `$$E u(C + \tilde{y}) = u(C) + \tfrac{1}{2} y^2 u''(C) + o(y^2)$$` | where ˜ y is the random variable that takes value y with probability .5 and -y with probability .5. Taking expectations  | tagged |  | 580 |
| 9 | — | `$$\Delta_c(y, C) = \frac{1}{2} y^2 \left[ \frac{-u''(C)}{u'(C)} \right]$$` | where ˜ y is the random variable that takes value y with probability .5 and -y with probability .5. Taking expectations  | untagged_plausible |  | 580 |
| 10 | — | `$$\Delta_c(y, C) = \frac{1}{2} \gamma \frac{y^2}{C}$$` | For the constant relative risk-aversion utility function, we have | untagged_plausible |  | 580 |
| 11 | 14.2.5 | `$$\Delta_c / y \approx \tfrac{1}{2} \gamma (y/C)$$` | For the constant relative risk-aversion utility function, we have | tagged |  | 580 |

## Section 14.3: The equity premium puzzle

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 12 | 14.3.1 | `$$1 = \beta E_t \left[ (1 + r_{t+1}^i) \frac{u'(C_{t+1})}{u'(C_t)} \right], \quad \text{for } i = s, b$$` | We choose to proceed in the fashion of Hansen and Singleton (1983) and to illuminate the equity premium puzzle by studyi | tagged |  | 582 |
| 13 | 14.3.2 | `$$\frac{C_{t+1}}{C_t} = \varepsilon_0 \exp\left\{\varepsilon_{c,t+1} - \sigma_c^2/2\right\}$$` | We posit these stochastic processes for consumption and rates of return: | tagged |  | 582 |
| 14 | 14.3.3 | `$$1 + r_{t+1}^i = (1 + r^i) \exp\left\{\varepsilon_{i,t+1} - \sigma_i^2/2\right\}, \text{ for } i = s, b$$` | where exp is the exponential function and { ε c,t +1 , ε s,t +1 , ε b,t +1 } are jointly normally distributed with zero  | tagged |  | 582 |
| 15 | 14.3.4 | `$$1 = \beta E \left[ (1 + r_{t+1}^i) \left( \frac{C_{t+1}}{C_t} \right)^{-\gamma} \right] \newline = \beta (1 + r^i) \v...$$` | Assume the utility function u ( C t ) = ( C 1 -γ t -1) / (1 -γ ). After substituting this utility function and the stoch | tagged |  | 582 |
| 16 | 14.3.5 | `$$\log(1 + r^i) = -\log(\beta) + \gamma \log(\varepsilon_0) - (1+\gamma) \gamma \sigma_c^2/2 + \gamma \operatorname{cov...$$` | where the second equality follows from the expression in braces being log normally distributed. Taking logarithms of equ | tagged |  | 583 |
| 17 | 14.3.6 | `$$\log(1 + r^s) - \log(1 + r^b) = \gamma \operatorname{cov}(\varepsilon_s, \varepsilon_c) - \operatorname{cov}(\varepsi...$$` | We now turn to the equity premium by taking the difference between the expressions for the rates of return on stocks and | tagged |  | 583 |
| 18 | 14.3.7 | `$$r^s - r^b \approx \gamma \operatorname{cov}(\varepsilon_s, \varepsilon_c)$$` | Using the approximation log(1+ r ) ≈ r , and noting that the covariance between consumption growth and real yields on bo | tagged |  | 583 |

## Section 14.4: Market price of risk

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 19 | 14.4.1 | `$$q_t = E_t(m_{t+1} p_{t+1})$$` | Gallant, Hansen, and Tauchen (1990) and Hansen and Jagannathan (1991) interpret the equity premium puzzle in terms of th | tagged |  | 584 |
| 20 | 14.4.2 | `$$q_t = E_t m_{t+1} E_t p_{t+1} + \operatorname{cov}_t(m_{t+1}, p_{t+1})$$` | where m t +1 = βu ′ ( C t +1 ) u ′ ( C t ) serves as a stochastic discount factor for discounting the stochastic payoff  | tagged |  | 584 |
| 21 | 14.4.2 | `$$\frac{q_t}{E_t p_{t+1}} \geq E_t p_{t+1}^{-1} \cdot \left( \frac{\sigma_t(m_{t+1})}{E_t m_{t+1}} \right) \sigma_t(p_{...$$` | Applying the Cauchy-Schwarz inequality 6 to the covariance term in the preceding equation gives | tagged |  | 585 |
| 22 | 14.4.3 | `$$E_t R_{t+1} \leq R_{f,t+1} + \left( \frac{\sigma_t(m_{t+1})}{E_t m_{t+1}} \right) \sigma_t(R_{t+1})$$` | where σ t denotes a conditional standard deviation. As an example of (14 . 4 . 2), let the payoff p t +1 be a return R t | tagged |  | 585 |

## Section 14.5.1: Law of one price implies that EmR = 1

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 23 | — | `$$P = \left\{ p : p = c \cdot x \text{ for some } c \in \mathbb{R}^J \right\}$$` | portfolios of the primitive securities: | untagged_plausible |  | 587 |
| 24 | 14.5.1 | `$$\phi(c \cdot x) = c_1 \phi(x_1) + c_2 \phi(x_2) + \cdots + c_J \phi(x_J)$$` | We want to price portfolios, that is, pay outs in P . We seek a price functional φ mapping P into I R : φ : P → I R . | tagged |  | 587 |
| 25 | — | `$$\phi(\hat{c} \cdot x) = \phi(c \cdot x) \text{ if } \hat{c} \cdot x = c \cdot x$$` | An aspect of the law of one price is that φ ( c · x ) depends on c · x , not on c . If any other portfolio has payoff c  | untagged_plausible |  | 587 |
| 26 | — | `$$\phi(c \cdot x) = c \cdot \mathbf{1}$$` | If the x 's are returns , then q = 1 , the unit vector, and | untagged_plausible |  | 587 |

## Section 14.5.2: Inner product representation of price functional

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 27 | 14.5.2 | `$$\phi(p) = E(yp) \quad \forall p \in P$$` | Hansen and Jagannathan used a convenient representation of a linear functional. If y is a scalar random variable, E ( yx | tagged |  | 588 |
| 28 | 14.5.3 | `$$q = E(yz)$$` | Equality (14 . 5 . 2) implies that the vector q of prices of the primitive securities satisfies | tagged |  | 588 |
| 29 | — | `$$\operatorname{cov}(y, p) = E(yp) - E(y) E(p)$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 588 |
| 30 | — | `$$\phi(p) = E(y) E(p) + \operatorname{cov}(y, p)$$` | which implies that the price functional can be represented as | untagged_plausible |  | 588 |

## Section 14.5.3: Admissible stochastic discount factors

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 31 | 14.5.4 | `$$y = m_{t+1} \equiv \frac{\beta u'(C_{t+1})}{u'(C_t)}$$` | In previous sections we constructed structural models of the stochastic discount factor. Our theories often implied that | tagged |  | 589 |
| 32 | 14.5.5 | `$$y = a + x'b + e$$` | Hansen and Jagannathan assume that they observe q and Exx ′ and know the theoretical restriction Eyx = q . Though a stoc | tagged |  | 589 |
| 33 | — | `$$b = [\operatorname{cov}(x, x)]^{-1} \operatorname{cov}(x, y)$$` | where e is orthogonal to x and | untagged_plausible |  | 590 |
| 34 | — | `$$a = Ey - Ex'b$$` | Here cov( x, x ) = E ( xx ′ ) -E ( x ) E ( x ) ′ . We have data that allow us to estimate the second-moment matrix of x  | untagged_plausible |  | 590 |
| 35 | 14.5.6 | `$$b = [\operatorname{cov}(x, x)]^{-1} [q - E(y) E(x)]$$` | Given a guess about E ( y ), asset payoffs x and prices q can be used to estimate b . That the residuals in the projecti | tagged |  | 590 |
| 36 | — | `$$\operatorname{var}(y) = \operatorname{var}(x'b) + \operatorname{var}(e)$$` | Given a guess about E ( y ), asset payoffs x and prices q can be used to estimate b . That the residuals in the projecti | untagged_plausible |  | 590 |
| 37 | 14.5.7 | `$$\|\operatorname{var}(x'b)\|^{\frac{1}{2}} \leq \sigma(y)$$` | We focus on the case in which no risk-free asset is included among the basis securities underlying x . For this case Han | tagged |  | 590 |
| 38 | 14.5.8 | `$$b = [\operatorname{cov}(x, x)]^{-1} [\mathbf{1} - E(y) E(x)]$$` | The bound is computed by solving equation (14 . 5 . 8) and | tagged |  | 591 |

## Section 14.6: Failure of CRRA to attain HJ bound

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 39 | 14.5.9 | `$$\sqrt{b' \operatorname{cov}(x, x) b} \leq \sigma(y)$$` | For time-separable CRRA preferences with discount factor β , the stochastic discount factor m t +1 is simply the margina | tagged |  | 591 |
| 40 | 14.6.1 | `$$m_{t+1} = \beta \left( \frac{C_{t+1}}{C_t} \right)^{-\gamma}$$` | Epstein-Zin non-expected utility recursion: | tagged |  | 591 |
| 41 | 14.6.2 | `$$m_{t+1} = \beta \exp(-\gamma (c_{t+1} - c_t))$$` | For aggregate U.S. data on per capita consumption of nondurables and services, a good approximation to the data is the f | tagged |  | 591 |
| 42 | 14.6.3 | `$$c_t = \mu + c_{t-1} + \sigma_c \varepsilon_t, \quad \{\varepsilon_t\} \; i.i.d. \sim \mathcal{N}(0, 1)$$` | With this model for consumption growth, (14 . 6 . 2) becomes | tagged |  | 592 |
| 43 | 14.6.4 | `$$m_{t+1} = \beta \exp\{-\gamma \mu - \gamma \sigma_c \varepsilon_{t+1}\}$$` | and the log of the stochastic discount factor is | tagged |  | 592 |
| 44 | — | `$$\log m_{t+1} = \log \beta - \gamma \mu - \gamma \sigma_c \varepsilon_{t+1}$$` | Property: If log X ∼ N ( µ x , σ 2 x ), then E ( X ) = exp ( µ x + 1 2 σ 2 x ) and std( X ) = E ( X ) √ (exp( σ 2 x ) -1 | untagged_plausible |  | 592 |
| 45 | 14.6.6 | `$$Em_{t+1} = E[m] = \beta \exp\left[-\gamma \mu + \frac{\sigma_c^2 \gamma^2}{2}\right]$$` | Notice that for small σ 2 c γ 2 , { exp [ σ 2 c γ 2 ] -1 } 1 2 ≈ σ c γ , so that the market price of risk is std( m t +1 | tagged |  | 592 |
| 46 | 14.6.7 | `$$\operatorname{std}(m_{t+1}) \equiv \sigma(m) = E(m) \left\{ \exp\left[\sigma_c^2 \gamma^2\right] - 1 \right\}^{\frac{...$$` | Another convenient way to express the stochastic discount factor m t +1 given by (14 . 6 . 4) is first to represent it i | tagged |  | 592 |
| 47 | 14.6.8 | `$$m_{t+1} = \exp\left(-r_t - \frac{1}{2} \sigma_c^2 \gamma^2 - \gamma \sigma_c \varepsilon_{t+1}\right)$$` | Another convenient way to express the stochastic discount factor m t +1 given by (14 . 6 . 4) is first to represent it i | tagged |  | 592 |

## Section 14.7: Non-expected utility

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 48 | 14.7.1 | `$$V_t = W(C_t, \zeta(V_{t+1}))$$` | To separate risk aversion from intertemporal substitution, Tallarini (2000) assumed preferences that can be described by | tagged |  | 595 |
| 49 | — | `$$\zeta(V_{t+1}) = f^{-1}(E_t f(V_{t+1}))$$` | Here W is an aggregator function that maps today's consumption C and a function ξ of tomorrow's random continuation valu | untagged_plausible |  | 595 |
| 50 | 14.7.2 | `$$f(v) = \begin{cases} v^{1-\gamma} & \text{if } 0 < \gamma \neq 1 \\ \log v & \text{if } \gamma = 1, \end{cases}$$` | /negationslash | tagged |  | 596 |
| 51 | 14.7.3 | `$$W(C, \zeta) = \left\{ (1 - \beta) C^{1-\eta} + \beta \zeta^{1-\eta} \right\}^{\frac{1}{1-\eta}} \quad \begin{array}{l...$$` | /negationslash | tagged |  | 596 |
| 52 | — | `$$V_t = C_t^{1-\beta} \left\{ E_t \left( V_{t+1}^{1-\gamma} \right) \right\}^{\frac{\beta}{1-\gamma}}$$` | Epstein-Zin non-expected utility recursion: | untagged_plausible |  | 596 |
| 53 | — | `$$\log V_t = (1 - \beta) \, c_t + \frac{\beta}{1 - \gamma} \log E_t \left( V_{t+1}^{1-\gamma} \right)$$` | Epstein-Zin non-expected utility recursion: | untagged_plausible |  | 596 |
| 54 | 14.7.4 | `$$\frac{\log V_t}{(1-\beta)} = c_t + \frac{\beta}{(1-\gamma)(1-\beta)} \log E_t \left( V_{t+1}^{1-\gamma} \right)$$` | Epstein-Zin non-expected utility recursion: | tagged |  | 596 |
| 55 | 14.7.5 | `$$\theta = \frac{-1}{(1-\beta)(1-\gamma)}$$` | For our purposes, it is useful to represent (14 . 7 . 4) in another way. Define U t ≡ log V t / (1 -β ) and | tagged |  | 596 |
| 56 | 14.7.6 | `$$U_t = c_t - \beta \theta \log E_t \left[ \exp\left( \frac{-U_{t+1}}{\theta} \right) \right]$$` | Then (14 . 7 . 4) is equivalent with | tagged |  | 597 |
| 57 | — | `$$U_t = c_t + \beta E_t U_{t+1}$$` | Equation (14 . 7 . 6) is the risk-sensitive recursion of Hansen and Sargent (1995). 17 In the special case that γ = 1 (o | untagged_plausible |  | 597 |
| 58 | 14.7.7 | `$$U_t = k_0 + k_1 c_t$$` | To solve recursion (14 . 7 . 6), we use a guess and verify method. We continue to assume that the log consumption proces | tagged |  | 597 |
| 59 | 14.7.8 | `$$k_0 + k_1 c = -\beta \theta \log E_t \exp\left( \frac{-(k_0 + k_1 (\mu + c + \sigma_c \varepsilon_{t+1}))}{\theta} \r...$$` | where k 0 , k 1 are scalar constants. Then solve the Bellman equation: | tagged |  | 597 |
| 60 | 14.7.9 | `$$U_t = \frac{\beta}{(1-\beta)^2} \left[ \mu - \frac{\sigma_c^2}{2\theta(1-\beta)} \right] + \frac{1}{1-\beta} c$$` | for k 0 and k 1 . Direct calculations that again use the properties of log normal random variables show that k 0 = β (1  | tagged |  | 597 |

## Section 14.7.1: Another representation of the utility recursion

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 61 | 14.7.10 | `$$U_t = c_t + \beta E_t U_{t+1} - \frac{\beta}{2\theta} \operatorname{var}_t(U_{t+1})$$` | When log consumption follows the random walk with drift (14 . 6 . 3) or more broadly is a member of a class of models th | tagged |  | 598 |
| 62 | 14.7.11 | `$$U_t = c_t + \beta E_t U_{t+1} + \frac{\beta(1-\gamma)(1-\beta)}{2} \operatorname{var}_t(U_{t+1})$$` | Epstein-Zin non-expected utility recursion: | tagged |  | 598 |

## Section 14.7.2: Stochastic discount factor

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 63 | 14.7.12 | `$$m_{t+1} = \left( \frac{C_t}{C_{t+1}} \right) \left( \frac{\exp(-\theta^{-1} U_{t+1})}{E_t [\exp(-\theta^{-1} U_{t+1})...$$` | With preferences induced by the risk-sensitive recursion (14 . 7 . 6), calculating the intertemporal rate of substitutio | tagged |  | 599 |
| 64 | 14.7.13 | `$$m_{t+1} = \left( \frac{C_t}{C_{t+1}} \right) \left( \frac{\exp\left( (1-\beta)(1-\gamma) U_{t+1} \right)}{E_t [\exp\l...$$` | The term g ( ε t +1 ) ≡ ( exp((1 -β )(1 -γ ) U t +1 ) E t [exp((1 -β )(1 -γ ) U t +1 )] ) is a nonnegative random variab | tagged |  | 600 |
| 65 | 14.7.14 | `$$g(\varepsilon_{t+1}) \equiv \frac{\exp((1-\beta)(1-\gamma) U_{t+1})}{E_t [\exp((1-\beta)(1-\gamma) U_{t+1})]} = \exp\...$$` | The term g ( ε t +1 ) ≡ ( exp((1 -β )(1 -γ ) U t +1 ) E t [exp((1 -β )(1 -γ ) U t +1 )] ) is a nonnegative random variab | tagged |  | 600 |
| 66 | 14.7.15 | `$$w = \frac{\sigma_c}{\theta(1-\beta)}$$` | [NEEDS DESCRIPTION] | tagged |  | 600 |
| 67 | 14.7.16 | `$$w = \sigma_c (1-\gamma)$$` | Using the definition of θ in (14 . 7 . 5), we can also express w as | tagged |  | 600 |
| 68 | — | `$$m_{t+1} = \beta \exp\left(-\gamma \mu - \gamma \sigma_c \varepsilon_{t+1} - \frac{1}{2} w^2 + w \varepsilon_{t+1}\right)$$` | Thus, for a log consumption process described by a random walk with drift (14 . 6 . 3), the stochastic discount factor ( | untagged_plausible |  | 600 |
| 69 | 14.7.17 | `$$= \beta \exp\left(-\left(\mu + \sigma_c \varepsilon_{t+1} - \sigma_c (1-\gamma) \varepsilon_{t+1} + \frac{1}{2} \sigm...$$` | where we have used (14 . 7 . 16) in moving from the first line to the second. Therefore, | tagged |  | 600 |
| 70 | 14.7.18 | `$$\log m_{t+1} = \log \beta - \mu - \gamma \sigma_c \varepsilon_{t+1} - \frac{1}{2} \sigma_c^2 (1-\gamma)^2$$` | Applying standard properties of log normal random variables to formula (14 . 7 . 17) for the stochastic discount factor  | tagged |  | 600 |
| 71 | 14.7.19 | `$$Em_{t+1} = \beta \exp\left[-\mu + \frac{\sigma_c^2}{2} (2\gamma - 1)\right]$$` | Applying standard properties of log normal random variables to formula (14 . 7 . 17) for the stochastic discount factor  | tagged |  | 600 |
| 72 | 14.7.21 | `$$m_{t+1} = \exp\left(-r_t - \frac{1}{2} \sigma_c^2 \gamma^2 - \sigma_c \gamma \varepsilon_{t+1}\right)$$` | [NEEDS DESCRIPTION] | tagged |  | 602 |
| 73 | 14.7.22 | `$$r_t = \mu + \mu - \frac{1}{2} \sigma_c^2 (2\gamma - 1)$$` | [NEEDS DESCRIPTION] | tagged |  | 602 |
| 74 | 14.7.23 | `$$m_{t+1} = \exp\left(-r_t - \frac{1}{2} \sigma_c^2 \gamma^2 - \sigma_c \gamma \varepsilon_{t+1} + w \varepsilon_{t+1}\...$$` | Talleriini interpreted σ c -w = σ c γ as the market price of risk. In section 14.8, we shall instead interpret σ c in th | tagged |  | 602 |

## Section 14.7.3: Twisted probability distributions

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 75 | — | `$$\phi(\varepsilon_{t+1}) = \frac{1}{\sqrt{2\pi}} \exp\left(\frac{-\varepsilon_{t+1}^2}{2}\right) \sim \mathcal{N}(0, 1)$$` | Under model (14 . 6 . 3) for log consumption growth, the distribution of the i.i.d. innovation ε t +1 is | untagged_plausible |  | 603 |
| 76 | — | `$$\hat{\phi}(\varepsilon_{t+1}) = \frac{1}{\sqrt{2\pi}} \exp\left(\frac{-(\varepsilon_{t+1} - w)^2}{2}\right) \sim \mat...$$` | Under model (14 . 6 . 3) for log consumption growth, the distribution of the i.i.d. innovation ε t +1 is | untagged_plausible |  | 603 |
| 77 | 14.7.24 | `$$\varepsilon_{t+1} - c_t = (\mu + \beta_c w) + \sigma_c \tilde{\varepsilon}_{t+1}$$` | It follows that the twisted probability model for c t +1 -c t is | tagged |  | 603 |
| 78 | 14.7.25 | `$$\tilde{E}_t \beta \left( \frac{C_t}{C_{t+1}} \right) R_{t+1} = 1$$` | In an environment in which the original model (14 . 6 . 3) governs log consumption growth, Tallarini's stochastic discou | tagged |  | 603 |

## Section 14.8.2: Recursive representation of probability distortions

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 79 | 14.8.1 | `$$F_{t+1}\left(s^{t+1}\right) = f_{t+1}\left(s_{t+1} \| s^t\right) F_t\left(s^t\right), \quad t \geq 1$$` | It is convenient to use the following notation similar to some used in chapter 8. Let s t = c t -c t -1 and s t = s t ,  | tagged |  | 605 |
| 80 | 14.8.2 | `$$\hat{F}_t\left(s^t\right) = G_t\left(s^t\right) F_t\left(s^t\right)$$` | It is convenient to use the following notation similar to some used in chapter 8. Let s t = c t -c t -1 and s t = s t ,  | tagged |  | 605 |
| 81 | 14.8.3 | `$$G_{t+1}\left(s^{t+1}\right) = g_{t+1}\left(s_{t+1} \| s^t\right) G_t\left(s^t\right), \quad t \geq 1$$` | We can factor the likelihood ratio G t +1 ( s t +1 ) in a way analogous to the factorization of F t +1 ( s t +1 ) in (14 | tagged |  | 605 |
| 82 | — | `$$g_{t+1}\left(s_{t+1} \| s^t\right) = \frac{\hat{f}_{t+1}\left(s_{t+1} \| s^t\right)}{f_{t+1}\left(s_{t+1} \| s^t\right)}$$` | We can factor the likelihood ratio G t +1 ( s t +1 ) in a way analogous to the factorization of F t +1 ( s t +1 ) in (14 | untagged_plausible |  | 605 |
| 83 | — | `$$\int g_{t+1}\left(s_{t+1} \| s^t\right) f_{t+1}\left(s_{t+1} \| s^t\right) ds_{t+1} = 1$$` | This in turn implies that under the { F t ( s t ) } ∞ t =0 densities, the likelihood ratio G t ( s t ) is a martingale w | untagged_plausible |  | 605 |
| 84 | — | `$$E\left[G_{t+1}\left(s^{t+1}\right) \| s^t\right] = \left[\int g_{t+1}\left(s_{t+1} \| s^t\right) f_{t+1}\left(s_{t+1} \|...$$` | This in turn implies that under the { F t ( s t ) } ∞ t =0 densities, the likelihood ratio G t ( s t ) is a martingale w | untagged_plausible |  | 605 |

## Section 14.8.3: Entropy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 85 | 14.8.4 | `$$\operatorname{ent}(g_{t+1}) = \int \log\left(g_{t+1}\left(s_{t+1} \| s^t\right)\right) \hat{f}_{t+1}\left(s_{t+1} \| s^...$$` | To measure proximity of two conditional densities ˜ f t +1 ( s t +1 \| s t ) and f t +1 ( s t +1 \| s t ), we use the expe | tagged |  | 606 |
| 86 | — | `$$= \int \log\left(g_{t+1}\left(s_{t+1} \| s^t\right)\right) g_{t+1}\left(s_{t+1} \| s^t\right) f_{t+1}\left(s_{t+1} \| s^...$$` | To measure proximity of two conditional densities ˜ f t +1 ( s t +1 \| s t ) and f t +1 ( s t +1 \| s t ), we use the expe | untagged_plausible |  | 606 |

## Section 14.8.4: Expressing ambiguity aversion

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 87 | 14.8.5 | `$$\mathbf{T}(Z) = \min_{g(\varepsilon) \geq 0} \int Z(\varepsilon) g(\varepsilon) \, \phi(\varepsilon) \, d\varepsilon ...$$` | where 0 &lt; θ ≤ + ∞ and the minimization is subject to ∫ g ( ε ) φ ( ε ) dε = 1, so that g is a likelihood ratio. The m | tagged |  | 607 |
| 88 | — | `$$= \min_{g(\varepsilon) \geq 0} \int \left[ Z(\varepsilon) + \theta \log g(\varepsilon) \right] g(\varepsilon) \, \phi...$$` | where 0 &lt; θ ≤ + ∞ and the minimization is subject to ∫ g ( ε ) φ ( ε ) dε = 1, so that g is a likelihood ratio. The m | untagged_plausible |  | 607 |
| 89 | 14.8.6 | `$$\hat{g}(\varepsilon) = \frac{\exp(-\theta^{-1} Z(\varepsilon))}{E[\exp(-\theta^{-1} Z(\varepsilon))]}$$` | Substituting the minimizer (14 . 8 . 6) into the right side of (14 . 8 . 5) gives the indirect utility function | tagged |  | 607 |
| 90 | 14.8.7 | `$$\mathbf{T}(Z) = -\theta \log E \exp\left(-\theta^{-1} Z(\varepsilon)\right)$$` | Substituting the minimizer (14 . 8 . 6) into the right side of (14 . 8 . 5) gives the indirect utility function | tagged |  | 607 |

## Section 14.8.5: Ambiguity averse preferences

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 91 | — | `$$W_t = c_t + \beta \mathbf{T}_t(W_{t+1})$$` | We return to our representative consumer and use the following recursion to express preferences over consumption streams | untagged_plausible |  | 608 |
| 92 | 14.8.8 | `$$W_t = c_t - \beta \theta \log E_t \left[ \exp\left( \frac{-W_{t+1}}{\theta} \right) \right]$$` | where T t is a conditional version of T . This is equivalent with | tagged |  | 608 |
| 93 | — | `$$\theta = \frac{-1}{(1-\beta)(1-\gamma)}$$` | Recall formula (14 . 7 . 5) that for risk-sensitive preferences defines θ in terms of the elementary parameters β and γ  | untagged_suspect |  | 609 |

## Section 14.8.6: Market price of model uncertainty

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 94 | 14.8.9 | `$$m_{t+1} = \beta \exp(-( \varepsilon_{t+1} - c_t)) \, g(\varepsilon_{t+1})$$` | [NEEDS DESCRIPTION] | tagged |  | 610 |
| 95 | 14.8.10 | `$$\operatorname{std}_t(g) = \|\exp(w'w) - 1\|^{\frac{1}{2}} \equiv \|w\|$$` | [NEEDS DESCRIPTION] | tagged |  | 610 |
| 96 | 14.7.20 | `$$\frac{\sigma(m)}{E(m)} = \{\exp[\sigma_c^2 \gamma^2] - 1\}^{\frac{1}{2}} \approx \sigma_c \gamma$$` | Direct calculations show that the conditional standard deviation of the likelihood ratio g ( ε t +1 ) given by formula ( | tagged |  | 610 |

## Section 14.8.7: Measuring model uncertainty

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 97 | 14.8.11 | `$$c_{t+1} = c_t + (\mu + \beta_c w) + \sigma_c \tilde{\varepsilon}_{t+1}$$` | Anderson, Hansen, and Sargent (2003) took the following approach to measuring plausible amounts of model uncertainty. Th | tagged |  | 611 |

## Section 14.9: Costs of aggregate fluctuations

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 98 | 14.9.1 | `$$C_{t+1}^* = \exp\left(\mu + \frac{1}{2}\sigma^2\right) C_t^*$$` | σ c ε t +1 ) C t . A deterministic 34 process with the same expected growth rate as the process { C t } is evidently | tagged |  | 614 |
| 99 | 14.9.2 | `$$t_i = \frac{\delta}{(1-\beta)} \left[\mu + \frac{\sigma^2(1-\gamma)}{2} + \frac{1}{1+\beta}\sigma^2\right]$$` | Equating a time zero risk-sensitive value function for the deterministic process { C d t } (on the left side) with a tim | tagged |  | 614 |
| 100 | — | `$$\frac{1}{(1-\beta)}\left[\mu + \frac{\sigma^2}{1+\beta}\right] + \frac{1}{(1-\beta)^2}\left[\mu + \frac{\sigma^2}{2}\...$$` | Equating a time zero risk-sensitive value function for the deterministic process { C d t } (on the left side) with a tim | untagged_plausible |  | 614 |
| 101 | 14.9.3 | `$$e_0 - e_0^* = \left(\frac{1}{1-\beta}\right) \frac{\sigma^2}{2}$$` | where c 0 = log C 0 and c d 0 = log C d 0 . Solving for c 0 -c d 0 gives | tagged |  | 614 |

## Section 14.10: Reverse engineered consumption heterogeneity

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 102 | 14.10.1 | `$$E_t m_t R_{j,t+1} = 1$$` | Let R j,t +1 , j = 1 , . . . , J be a list of returns on assets and let m t +1 ≥ 0 be a stochastic discount factor for w | tagged |  | 616 |
| 103 | — | `$$E_t m_{t,1}^i R_{j,t+1} = 1, \quad j = 1, \ldots, J;$$` | 1. For each i , the personal stochastic discount factor m i t +1 satisfies | untagged_plausible |  | 616 |
| 104 | 14.10.2 | `$$m_{t+1}^i = \beta \left(\frac{C_{t+1}^i}{C_t^i}\right)^{-\gamma}$$` | 2. Where { C i t } ∞ t =0 is consumer i 's consumption process, consumer i 's personal stochastic discount factor m i t  | tagged |  | 617 |
| 105 | — | `$$E_t \left(\frac{m_{t+1}}{\beta\left(\frac{C_{t+1}}{C_t}\right)^{-\gamma}}\right) \beta \left(\frac{C_{t+1}}{C_t}\righ...$$` | Here is how Constantinides and Duffie reverse engineered an intertemporal pattern of volatility in the cross-section of  | untagged_suspect |  | 617 |
| 106 | 14.10.3 | `$$E_t \left(\frac{m_{t+1}}{\beta\left(\frac{C_{t+1}}{C_t}\right)^{-\gamma}}\right) \beta \left(\frac{C_{t+1}}{C_t}\righ...$$` | Here is how Constantinides and Duffie reverse engineered an intertemporal pattern of volatility in the cross-section of  | tagged |  | 617 |
| 107 | 14.10.4 | `$$\delta_t^i = \exp\left[\eta_{t+1}^i \eta_{t+1} - \frac{\eta_{t+1}^2}{2}\right] \delta_t^i$$` | Constantinides and Duffie assumed that the consumption share process δ i t obeys | tagged |  | 618 |
| 108 | 14.10.5 | `$$E_t \beta \left(\frac{C_{t+1}}{C_t}\right)^{-\gamma} R_{j,t+1} = 1$$` | where η i t +1 ∼ N (0 , 1) is independently and identically distributed across individuals i and y 2 t +1 is the conditi | tagged |  | 618 |
| 109 | — | `$$\left(\frac{m_{t+1}}{\beta\left(\frac{C_{t+1}}{C_t}\right)^{-\gamma}}\right) \left(\frac{\delta_{t+1}^i}{\delta_t^i}\...$$` | for all i and j = 1 , . . . , J . To get this, they needed that the term | untagged_plausible |  | 618 |
| 110 | 14.10.6 | `$$E\left[\exp\left(-\gamma\left(\eta_{t+1}^i \eta_{t+1} - \frac{\eta_{t+1}^2}{2}\right)\right) \Big\| \eta_{t+1}^2\right...$$` | for all i and j = 1 , . . . , J . To get this, they needed that the term | tagged |  | 618 |
| 111 | — | `$$E \exp\left(-\gamma\left(\eta_{t+1}^i \eta_{t+1} - \frac{\eta_{t+1}^2}{2}\right)\right) \Big\| \eta_{t+1}^2 = \exp\lef...$$` | have mean 1, where the expectation is with respect to the distribution of ( δ i t +1 δ i t ) . To get this outcome, they | untagged_plausible |  | 618 |
| 112 | — | `$$\exp\left(\frac{\gamma(\gamma+1)}{2} \eta_{t+1}^2\right) = \frac{m_{t+1}}{\beta} \left(\frac{C_{t+1}}{C_t}\right)^{\g...$$` | Epstein-Zin non-expected utility recursion: | untagged_plausible |  | 618 |
| 113 | 14.10.7 | `$$\eta_{t+1}^2 = \frac{2}{\gamma(\gamma+1)} \left[\log m_{t+1} - \log \beta + \gamma \log\left(\frac{C_{t+1}}{C_t}\righ...$$` | Epstein-Zin non-expected utility recursion: | tagged |  | 619 |
| 114 | 14.10.8 | `$$y_{t+1}^i = a + b \log\left(\frac{C_{t+1}}{C_t}\right)$$` | To illustrate key forces, Constantinides and Duffie consider the following model for the dependence of cross-section con | tagged |  | 619 |
| 115 | 14.10.9 | `$$E_t\left[R_{j,t+1} \beta\left(\frac{C_{t+1}}{C_t}\right)^{-\gamma}\right] = 1$$` | Then it follows directly from C i t +1 C i = exp η i t +1 y t +1 y 2 t +1 2 C t +1 C t | tagged |  | 620 |
| 116 | 14.10.10a | `$$\log \tilde{\beta} = \log \beta + \frac{\gamma(\gamma+1)}{2} a$$` | Epstein-Zin non-expected utility recursion: | tagged |  | 620 |
| 117 | 14.10.10b | `$$\tilde{\gamma} = \gamma - \frac{\gamma(\gamma+1)}{2} b$$` | Epstein-Zin non-expected utility recursion: | tagged |  | 620 |
| 118 | — | `$$m_{t+1} = \exp\left(-r_t - \frac{1}{2}\sigma_t^2 \gamma^2 - \gamma \sigma_t \varepsilon_{t+1}\right)$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 620 |
| 119 | — | `$$r_t = \rho + \gamma \mu - \frac{1}{2}\gamma^2 \sigma^2$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 620 |

## Section 14.11: Affine risk prices

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 120 | 14.11.1 | `$$z_{t+1} = \mu + \phi z_t + C \varepsilon_{t+1}$$` | This section describes another response to the empirical problems encountered by the theory E ( m t +1 R j,t +1 ) = 1 un | tagged |  | 620 |
| 121 | 14.11.2 | `$$r_t = \delta_0 + \delta_1' z_t$$` | This section describes another response to the empirical problems encountered by the theory E ( m t +1 R j,t +1 ) = 1 un | tagged |  | 620 |
| 122 | 14.11.3 | `$$\lambda_t = \lambda_0 + \lambda_1 z_t$$` | The model has two components. The first is a vector autoregression that describes underlying risks ε t +1 and the evolut | tagged |  | 621 |
| 123 | 14.11.4 | `$$\log(m_{t+1}) = -r_t - \frac{1}{2} \lambda_t' \lambda_t - \lambda_t' \varepsilon_{t+1}$$` | The model has two components. The first is a vector autoregression that describes underlying risks ε t +1 and the evolut | tagged |  | 621 |
| 124 | 14.11.5 | `$$E_t(m_{t+1}) = \exp(-\delta_0 - \delta_1' z_t) = \exp(-r_t)$$` | where φ is a stable m × m matrix, C is an m × m matrix, ε t +1 ∼ N (0 , I ) is an i.i.d. m × 1 random vector, and z t is | tagged |  | 621 |
| 125 | 14.11.6 | `$$\text{std}_t(m_{t+1}) = E_t(m_{t+1}) \left(\exp(\lambda_t' \lambda_t) - 1\right)^{1/2} \approx \|\lambda_t\|$$` | where φ is a stable m × m matrix, C is an m × m matrix, ε t +1 ∼ N (0 , I ) is an i.i.d. m × 1 random vector, and z t is | tagged |  | 621 |
| 126 | 14.11.7 | `$$E_t(m_{t+1} R_{j,t+1}) = 1$$` | Here λ 0 is m × 1 and λ z is m × m . The entries of λ t that multiply corresponding entries of the risks ε t +1 are call | tagged |  | 621 |
| 127 | 14.11.8 | `$$R_{j,t+1} = \exp\left(\nu(j) - \frac{1}{2} \alpha_0(j)' \alpha_0(j) + \alpha(j)' \varepsilon_{t+1}\right)$$` | Here λ 0 is m × 1 and λ z is m × m . The entries of λ t that multiply corresponding entries of the risks ε t +1 are call | tagged |  | 621 |

## Section 14.11.1: An application

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 128 | — | `$$\log R_{j,t+1} \sim \mathcal{N}\left(\nu(j) - \frac{1}{2} \alpha_0(j)' \alpha_0(j), \, \alpha_0(j)' \alpha_0(j)\right)$$` | We gather insights by using the stochastic discount factor (14 . 11 . 4) to restrict a risky one-period gross return R j | untagged_plausible |  | 622 |
| 129 | 14.11.9 | `$$\alpha(j) = \alpha_0(j) + \alpha_1(j) \, z_t$$` | We gather insights by using the stochastic discount factor (14 . 11 . 4) to restrict a risky one-period gross return R j | tagged |  | 622 |
| 130 | — | `$$E_t R_{j,t+1} = \exp(\nu_0(j))$$` | where ν t ( j ) is a function of z t that makes (14 . 11 . 7) become satisfied and | untagged_plausible |  | 622 |
| 131 | 14.11.10 | `$$\nu_0(j) = r_t + \alpha_0(j)' \lambda_t$$` | where ν t ( j ) is a function of z t that makes (14 . 11 . 7) become satisfied and | tagged |  | 622 |
| 132 | 14.11.11 | `$$p_t(n+1) = E_t(m_{t+1} p_{t+1}(n))$$` | where α 0 ( j ) is an m × 1 vector and α z ( j ) is an m × m matrix. In (14 . 11 . 8), the components of the loading vec | tagged |  | 622 |

## Section 14.11.2: Affine term structure of yields

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 133 | 14.11.12 | `$$p_t(1) = E_t(m_{t+1}) = \exp(-\delta_0 - \delta_1' z_t) = \exp(-r_t)$$` | A good example of an exponential quadratic model of a stochastic discount factors is the model of the term structure of  | tagged |  | 623 |
| 134 | 14.11.13 | `$$p_t(n) = \exp(\bar{A}_n + \bar{B}_n z_t)$$` | [NEEDS DESCRIPTION] | tagged |  | 623 |
| 135 | 14.11.14 | `$$\bar{A}_{n+1} = \bar{A}_n + \bar{E}_n(\mu - C\lambda_0) + \frac{1}{2}\bar{B}_n' C C' \bar{B}_n - \delta_0$$` | From (14 . 11 . 11) and (14 . 11 . 12), it follows that | tagged |  | 623 |
| 136 | 14.11.15 | `$$\bar{B}_{n+1} = \bar{B}_n'(\phi - C\lambda_1) - \delta_1'$$` | where ( ¯ A n , ¯ B n ) solve the system of difference equations | tagged |  | 623 |
| 137 | 14.11.16 | `$$y_t(n) = -\frac{\log(p_t(n))}{n}$$` | where ( ¯ A n , ¯ B n ) solve the system of difference equations | tagged |  | 623 |
| 138 | 14.11.17 | `$$y_t(n) = A_n + B_n' z_t$$` | The yield to maturity on an n period pure discount bond is defined as | tagged |  | 623 |
| 139 | — | `$$\bar{A}_1 = -\delta_0, \quad \bar{B}_1 = -\delta_1$$` | which is equivalent with p t ( n ) = exp ( -ny t ( n )). Evidently, | untagged_plausible |  | 623 |

## Section 14.12: Risk-neutral probabilities

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 140 | 14.12.1 | `$$\frac{\xi_{t+1}^Q}{\xi_t^Q} = \exp\left(-\frac{1}{2}\lambda_t' \lambda_t - \lambda_t' \varepsilon_{t+1}\right)$$` | We return to the section 14.11 vector autoregression and short-rate equation (14 . 11 . 1)-(14 . 11 . 2), which for conv | tagged |  | 624 |
| 141 | 14.12.2 | `$$z_{t+1} \sim \mathcal{N}\left(\mu - C\lambda_0 + (\phi - C\lambda_1) z_t, CC'\right)$$` | where ε ∼ N (0 , I ). We suppose that this structure describes the data generating mechanism. Finance economists call th | tagged |  | 624 |
| 142 | — | `$$z_{t+1} = \mu + \phi z_t + C \varepsilon_{t+1}$$` | Evidently, ξ Q t +1 ξ Q t is a log normal random variable with mean unity. Therefore, ξ Q t +1 ξ Q t is a likelihood rat | untagged_suspect |  | 624 |

## Section 14.12.1: Asset pricing in a nutshell

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 143 | — | `$$m_{t+1} = \frac{\xi_{t+1}^Q}{\xi_t^Q} \exp(-r_t)$$` | Let E P denote an expectation under the physical measure that nature uses to generate the data. Our key asset pricing eq | untagged_plausible |  | 625 |
| 144 | — | `$$E_t^Q R_{j,t+1} = \exp(r_t)$$` | where remember that r t is the risk-free net short rate. Then the condition E P t m t +1 R j,t +1 = 1 is equivalent with | untagged_plausible |  | 625 |

## Section 14.13: Distorted beliefs

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 145 | 14.13.1 | `$$\hat{z}_{t+1} = \hat{\mu} + \hat{\phi} z_t + \hat{\varepsilon}_{t+1}$$` | Piazzesi, Salomao, and Schneider (2015) assemble survey evidence that suggests that economic experts' forecasts are syst | tagged |  | 625 |
| 146 | 14.13.2 | `$$\frac{\xi_{t+1}^S}{\xi_t^S} = \exp\left(-\frac{1}{2}\kappa_t' \kappa_t - \kappa_t' \varepsilon_{t+1}\right)$$` | To organize the evidence about how the experts' subjective beliefs are systematically distorted relative to the physical | tagged |  | 626 |
| 147 | — | `$$z_{t+1} \sim \mathcal{N}\left(\mu - C\kappa_0 + (\phi - C\kappa_1) z_t, CC'\right)$$` | Multiplying the conditional distribution of z t +1 under the physical measure by the likelihood ratio ξ S t +1 ξ S t tra | untagged_suspect |  | 626 |
| 148 | 14.13.3 | `$$E_t^S m_{t+1}^S R_{j,t+1} = 1$$` | Piazzesi, Salomao, and Schneider explore the hypothesis that a representative agent with these distorted beliefs prices  | tagged |  | 626 |
| 149 | — | `$$m_{t+1}^S = \exp(-r_t^*) \exp\left(-\lambda_t^{*\prime} \varepsilon_{t+1} - \frac{\lambda_t^{*\prime} \lambda_t^*}{2}...$$` | where E S t is a conditional expectation with respect to the subjective S measure rather than the physical measure and m | untagged_plausible |  | 626 |
| 150 | — | `$$E^S \exp\left(-r_t^*\right) \exp\left(-\lambda_{t+1}^{*\prime} - \frac{\lambda_t^{*\prime} \lambda_t^*}{2}\right) \ex...$$` | where r ∗ t is now the short rate and λ ∗ t is the agent's vector of risk prices. Consequently Piazzesi, Salomao, and Sc | untagged_plausible |  | 627 |
| 151 | 14.13.4 | `$$E^P \exp(-r_t) \exp\left(-\lambda_t' \varepsilon_{t+1} - \frac{(\lambda_t^* + \kappa_t)'(\lambda_t^* + \kappa_t)}{2}\...$$` | [NEEDS DESCRIPTION] | tagged |  | 627 |
| 152 | — | `$$E^P \exp(-r_t) \exp\left(-\lambda_t' \varepsilon_{t+1} - \frac{\lambda_t' \lambda_t}{2}\right) R_{j,t+1} = 1$$` | where r t = r ∗ t -λ ∗′ t κ t . 47 If we compare equation (14 . 13 . 4) with the rational expectations econometrician's | untagged_plausible |  | 627 |

## Section 14.14: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 153 | 14.A.1 | `$$\phi(x) = E(yx)$$` | Theorem 14.A.1. (Riesz representation) Let φ be a continuous linear functional φ : X → I R . There exists a unique eleme | tagged |  | 628 |
| 154 | — | `$$N(\phi) = \{x \in X : \phi(x) = 0\}$$` | N ( φ ) is a closed linear subspace of X . If N = X , then evidently φ ( x ) = 0 for all x ∈ X . If X = N ( φ ), then th | untagged_plausible |  | 628 |
| 155 | 14.A.2 | `$$y = \frac{\phi(x_1)}{\langle x_1, x_1 \rangle} x_1$$` | We propose the following scaled version of the basis vector x 1 as our candidate for the vector y in representation (14  | tagged |  | 629 |
| 156 | 14.A.3 | `$$x = ay + (x - ay)$$` | Evidently, y ∈ N ⊥ . By computing a population linear least squares regression of x ∈ X on y ∈ X , we can represent x as | tagged |  | 629 |
| 157 | 14.A.4 | `$$a = \frac{\langle x, y \rangle}{\langle y, y \rangle}$$` | where a is the scalar regression coefficient | tagged |  | 629 |
| 158 | — | `$$\phi(x) = a\phi(y)$$` | Both ay ∈ N ⊥ and ( x -ay ) ∈ N are unique in representation (14 .A. 4). In (14 .A. 3), ay ∈ N ⊥ and ( x -ay ) ∈ N becau | untagged_plausible |  | 629 |
| 159 | — | `$$\phi(x) = E(\tilde{y}x)$$` | Remark: Suppose that x ∈ M where M is a closed linear subspace of X . Then a corollary of Theorem 14.A.1 asserts that th | untagged_plausible |  | 629 |
| 160 | — | `$$U_t = \log C_t + \beta E_t U_{t+1}$$` | This appendix sketches how to evaluate stochastic discount factors for ordinary time-separable preferences and for the r | untagged_plausible |  | 630 |
| 161 | — | `$$U(x_t) = \log C(x_t) + \beta \sum_{j=1}^{n} P_{tj} U(x_j)$$` | This appendix sketches how to evaluate stochastic discount factors for ordinary time-separable preferences and for the r | untagged_plausible |  | 630 |
| 162 | — | `$$\frac{\partial U_t}{\partial C_t} = \frac{1}{C_t}$$` | Let C t +1 ,j = C ( x j ) be consumption next period in state j . Compute | untagged_plausible |  | 630 |
| 163 | — | `$$\frac{\partial U_t}{\partial C_{t+1,j}} = \beta \frac{1}{C_{t+1,j}} P_{tj}$$` | Epstein-Zin non-expected utility recursion: | untagged_plausible |  | 630 |
| 164 | — | `$$\frac{\frac{\partial U_t}{\partial C_{t+1,j}}}{\frac{\partial U_t}{\partial C_t}} = \beta \left(\frac{C_t}{C_{t+1,j}}...$$` | Then the marginal rate of substitution of C t for C t +1 ,j is | untagged_plausible |  | 630 |
| 165 | — | `$$U(x_t) = \log C(x_t) - \beta\theta \log \sum_{j=1}^{n} P_{tj} \exp\left(-\theta^{-1} U(x_j)\right)$$` | Dividing by the conditional probability P ij gives the stochastic discount factor m t +1 ,j = β ( C t C t +1 ,j ) . Now  | untagged_plausible |  | 630 |
| 166 | — | `$$\frac{\partial U_t}{\partial C_{t+1,j}} = \frac{\exp\left(-\theta^{-1} U(x_j)\right)}{\sum_{k=1}^{n} \exp\left(-\thet...$$` | In this case, | untagged_plausible |  | 630 |
| 167 | — | `$$\frac{\frac{\partial U_t}{\partial C_{t+1,j}}}{\frac{\partial U_t}{\partial C_t}} = \beta \left(\frac{C_t}{C_{t+1,j}}...$$` | It follows that | untagged_plausible |  | 631 |
| 168 | — | `$$m_{t+1,j} = \beta \left(\frac{C_t}{C_{t+1,j}}\right) \frac{\exp\left(-\theta^{-1} U(x_j)\right)}{\sum_{k=1}^{n} \exp\...$$` | Dividing the right side by the conditional probability P ij implies that the stochastic discount factor is or | untagged_plausible |  | 631 |
| 169 | — | `$$\log m_{t+1} = \log \beta + \log C_t - \log C_{t+1} + (-\theta^{-1}) U(x_{t+1}) - \log \sum_k \exp\left(-\theta^{-1} ...$$` | Dividing the right side by the conditional probability P ij implies that the stochastic discount factor is or | untagged_plausible |  | 631 |
| 170 | — | `$$\log m_{t+1} = \log \beta - (\log C_{t+1} - \log C_t) + (-\theta^{-1}) V_{t+1} - \log E_t \exp\left(-\theta^{-1} V_{t...$$` | Following Backus and Zin (1994), we study the following log normal bond pricing model that is a special case of the affi | untagged_plausible |  | 631 |
| 171 | — | `$$\log m_{t+1} = \log \beta - \Delta c_{t+1} + (\theta^{-1} - 1)(v_{t+1} - E_t v_{t+1}) + (\theta^{-1} - 1)^2 \frac{\si...$$` | Following Backus and Zin (1994), we study the following log normal bond pricing model that is a special case of the affi | untagged_plausible |  | 631 |
| 172 | special model settings | `$$\{\mu, \phi, C, \lambda_0, \lambda_1\} = \{0, C, \delta_0, \delta_1\}$$` | This can be viewed as a special case of the section 14.11.2 model with the following settings mapping the general model  | tagged |  | 632 |
| 173 | implied | `$$\delta_0 + \frac{1}{2} \lambda_0' \lambda_0 = \delta$$` | Then formulas (14 . 11 . 14) and (14 . 11 . 15) can be applied to compute the coefficients ¯ A n , ¯ B n that appear in  | tagged |  | 632 |
| 174 | — | `$$y_t(n) = A_n + B_n' z_t$$` | Applying the properties of the log normal distribution to the conditional distribution of m t +1 induced by (14 .C. 1) g | untagged_suspect |  | 632 |
| 175 | 14.C.2 | `$$\log E_t m_{t+1} = -\delta - e_1 A_1 z_t \equiv \frac{e_1 C C' e_1'}{2} \sigma^2$$` | The distribution of log m t +1 + · · · +log m t + n conditional on z t is thus N ( µ nt , σ 2 n ), where | tagged |  | 632 |
| 176 | — | `$$-\{\log(m_{t+1}) + \cdots + \log(m_{t+n})\} = n\delta + e_1'(A_1 + A_1^2 + \cdots + A_1^n) z_t$$` | The distribution of log m t +1 + · · · +log m t + n conditional on z t is thus N ( µ nt , σ 2 n ), where | untagged_plausible |  | 632 |
| 177 | — | `$$+ e_1' C_1 m_{t+1} + e_1'(C_1 + A_1 C_1) m_{t+2} \cdots$$` | [NEEDS DESCRIPTION] | untagged_suspect |  | 632 |
| 178 | 14.C.3 | `$$+ e_1'(C_1 + A_1 C_1 + \cdots + A_1^{n-1} C_1) m_{t+n}$$` | [NEEDS DESCRIPTION] | tagged |  | 632 |
| 179 | 14.C.4a | `$$\mu_{nt} = -\left[n\delta + e_1'(A_1 + \cdots + A_1^n) z_t\right]$$` | over time. Applying (14 . 11 . 16) or y t ( n ) = -n -1 log E t [ m t +1 · · · m t + n ] and the formula for the log of  | tagged |  | 633 |
| 180 | 14.C.4b | `$$\sigma_1^2 = e_1 C_1 C_1' e_1'$$` | The vector y t = [ y 1 t y 2 t · · · y nt ] ′ is called the term structure of nominal interest rates at time t . A speci | tagged |  | 633 |
| 181 | 14.C.4c | `$$\sigma_n^2 = \sigma_{n-1}^2 + e_1'\left[I + \cdots + A_1^{n-1}\right] C_1 C_1'\left[I + \cdots + A_1^{n-1}\right]' e_1'$$` | Returning to the log normal bond pricing model, we evidently have the following compact state-space representation for t | tagged |  | 633 |
| 182 | 14.C.5 | `$$y_t(n) = \left(\delta - \frac{\sigma_n^2}{2n}\right) + n^{-1} e_1'(A_1 + \cdots + A_1^n) z_t$$` | Returning to the log normal bond pricing model, we evidently have the following compact state-space representation for t | tagged |  | 633 |
| 183 | 14.C.6 | `$$y_t(n) = \delta + n^{-1} e_1'(A_1 + \cdots + A_1^n) z_t$$` | [NEEDS DESCRIPTION] | tagged |  | 633 |
| 184 | 14.C.7a | `$$X_{t+1} = A_s X_t + C m_{t+1}$$` | [NEEDS DESCRIPTION] | tagged |  | 633 |
| 185 | 14.C.7b | `$$Y_t \equiv \begin{bmatrix} y_t \\ \log(m_t) \end{bmatrix} = G X_t$$` | From (14 .C. 7), it follows immediately that the unconditional mean of the term structure is | tagged |  | 634 |
| 186 | — | `$$X_t = \begin{bmatrix} 1 \\ z_t \end{bmatrix}, \quad A_s = \begin{bmatrix} 1 & 0 \\ 0 & A_1 \end{bmatrix}, \quad C = \...$$` | so that the term structure on average rises with horizon only if σ 2 j /j falls as j increases. By interpreting our form | untagged_plausible |  | 634 |
| 187 | — | `$$G = \begin{bmatrix} \delta - \frac{\sigma_1^2}{2} & e_1' A_1 \\ \delta - \frac{\sigma_2^2}{2 \cdot 2} & 2^{-1} e_1'(A...$$` | where var t denotes a variance conditioned on time t information z t . Notice, for example, that | untagged_plausible |  | 634 |
| 188 | 14.C.8 | `$$\sigma_j^2 = \text{var}_t\left(\log m_{t+1} + \cdots + \log m_{t+j}\right)$$` | For a specification of A z , C z , δ for which the eigenvalues of A z are all less than unity, we can use the formulas p | tagged |  | 634 |
| 189 | 14.C.9a | `$$\sigma(L) = 1 - \sigma_1 L - \sigma_2 L^2$$` | where w t +1 is a scalar Gaussian white noise with Ew 2 t +1 = 1 and | tagged |  | 635 |
| 190 | 14.C.9b | `$$\theta(L) = 1 + \theta_1 L + \theta_2 L^2 + \theta_3 L^3$$` | where w t +1 is a scalar Gaussian white noise with Ew 2 t +1 = 1 and | tagged |  | 635 |
| 191 | — | `$$z_t = \begin{bmatrix} \log m_t & \log m_{t-1} & w_t & w_{t-1} & w_{t-2} \end{bmatrix}$$` | Backus and Zin specified parameter values that imply that all of the zeros of both φ ( L ) and θ ( L ) exceed unity in m | untagged_plausible |  | 635 |
| 192 | — | `$$A_z = \begin{bmatrix} \sigma_1 & \sigma_2 & \theta_1 \sigma & \theta_2 \sigma & \theta_3 \sigma \\ 1 & 0 & 0 & 0 & 0 ...$$` | and and C z = [ σ 0 1 0 0 ] ′ where σ &gt; 0 is the standard deviation of the innovation to log m t +1 and e z = [ 1 0 0 | untagged_plausible |  | 635 |
| 193 | — | `$$-\log m_{t+1} \approx \hat{\delta} + \sigma w_{t+1}$$` | Backus and Zin use time series data on y t together with the restrictions implied by the log normal bond pricing model t | untagged_plausible |  | 635 |
| 194 | — | `$$C_{t+1} = C_t \exp[\alpha_0 - \alpha_1 s_t + \epsilon_{t+1}]$$` | Consider a pure exchange economy in which the stochastic process for per capita consumption is given by | untagged_plausible |  | 640 |
| 195 | — | `$$\text{Prob}\{s_{t+1} = 1 \| s_t = 1\} = \pi(1), \\ \text{Prob}\{s_{t+1} = 0 \| s_t = 0\} = \pi(0)$$` | - { 0 , 1 } . The transition probability matrix is completely summarized by | untagged_plausible |  | 640 |
| 196 | — | `$$U = E \sum_{t=0}^{\infty} \beta^t u(C_t)$$` | - { 0 , 1 } . The transition probability matrix is completely summarized by | untagged_plausible |  | 640 |
| 197 | — | `$$\log(C_{t+1}) - \log(C_t) = \alpha_0 - \alpha_1 s_t + \epsilon_{t+1}$$` | There is a large number of identical individuals, each a representative agent, with the following utility function | untagged_plausible |  | 640 |
| 198 | — | `$$\log(C_{t+1}) - \log(C_t) = \alpha_0 - \alpha_1 s_t + \epsilon_{t+1}$$` | - c. Note that the log of the rate of growth of consumption is given by | untagged_plausible |  | 641 |
| 199 | — | `$$U = E \sum_{t=0}^{\infty} \beta^t u(C_t)$$` | Preferences over stochastic processes for consumption are given by | untagged_plausible |  | 641 |
| 200 | — | `$$\sum_{t=0}^{\infty} \beta^t u(C_t)$$` | Consider an economy populated by a large number of identical households. The (common) utility function is where 0 &lt; β | untagged_plausible |  | 642 |
| 201 | — | `$$C_{t+1} = C^\varphi C_t^\varphi \varepsilon_{t+1}$$` | Consider an economy populated by a large number of identical households. The (common) utility function is where 0 &lt; β | untagged_plausible |  | 642 |
| 202 | 1 | `$$U_t = c_t - \beta \theta \log E_t \left[ \exp\left( \frac{-U_{t+1}}{\theta} \right) \right]$$` | Consider the recursion (14 . 7 . 6), namely, | tagged |  | 643 |
| 203 | 2 | `$$c_{t+1} = c_t + \mu + \sigma_c \varepsilon_{t+1}$$` | where c t = log C t , β ∈ (0 , 1), and 0 &lt; θ . Let c t follow the stochastic process | tagged |  | 643 |
| 204 | 3 | `$$U_t = c_t + \beta E_t U_{t+1} - \frac{\beta}{2} \sigma_c^2 \text{var}_t\left(U_{t+1}\right)$$` | - b. Using the formulas for k 0 , k 1 that you have derived, verify that when c t obeys (2), another way to express recu | tagged |  | 643 |
| 205 | — | `$$\frac{\partial U_t}{\partial C_t} = \frac{k_1}{C_t}, \qquad \frac{\partial U_t}{\partial C_{t+1}} = \beta \left( \fra...$$` | - c. For recursion (1), verify in detail that | untagged_plausible |  | 643 |
| 206 | — | `$$g(\varepsilon_{t+1}) \equiv \frac{\exp\left((1-\beta)(1-\gamma)U_{t+1}\right)}{E_t \exp\left((1-\beta)(1-\gamma)U_{t+...$$` | - d. Explicitly verify that the likelihood ratio defined as g satisfies | untagged_plausible |  | 644 |
| 207 | — | `$$w = \frac{\sigma}{\theta(1-\beta)}$$` | where w is given by | untagged_plausible |  | 644 |
| 208 | — | `$$z_{t+1} = \mu + \phi z_t + C \varepsilon_{t+1}$$` | Consider an exponential affine model of a stochastic discount factor driven by the following vector autoregression for z | untagged_suspect |  | 644 |
| 209 | — | `$$r_t = \delta_0 + \delta_1' z_t$$` | where φ is a stable n × n matrix, C is an n × n matrix, ε t +1 ∼ N (0 , I ) is an i.i.d. n × 1 random vector, and z t is | untagged_suspect |  | 644 |
| 210 | — | `$$\Lambda_t = \Lambda_0 + \Lambda_1 z_t \\ \log(m_{t+1}) = -r_t - \frac{1}{2} \Lambda_t' \Lambda_t - \Lambda_t' \vareps...$$` | Let the gross risky return R j,t +1 on an asset be | untagged_plausible |  | 644 |
| 211 | 1 | `$$R_{j,t+1} = \exp\left( \nu_j(j) - \frac{1}{2} \alpha_\nu(j)^T \alpha_\nu(j) + \alpha_\nu(j)^T \varepsilon_{t+1} \right)$$` | - a. Show that (1) implies | tagged |  | 644 |
| 212 | — | `$$E_t R_{j,t+1} = \exp(\nu_t(j))$$` | - b. Prove that E t ( m t +1 R j,t +1 ) = 1 implies that | untagged_plausible |  | 645 |
| 213 | 2 | `$$\nu_t(j) = r_t + \alpha_\nu(j)^T \Lambda_t$$` | Consumption C t follows the stochastic process | tagged |  | 645 |
| 214 | — | `$$C_{t+1} = \exp(\mu + \sigma_c \varepsilon_{t+1}) C_t$$` | where ε t +1 ∼ N (0 , 1) is an i.i.d. scalar random process, µ &gt; 0, and C 0 is an initial condition. The consumer ran | untagged_suspect |  | 645 |
| 215 | 1 | `$$U_0 = E_0 \sum_{t=0}^{\infty} \beta^t \left( \frac{C_t^{(1-\gamma)}}{1-\gamma} \right)$$` | - b. Describe a recursion | tagged |  | 645 |
| 216 | — | `$$U_t = \frac{C_t^{(1-\gamma)}}{1-\gamma} + \beta E_t U_{t+1}$$` | Epstein-Zin non-expected utility recursion: | untagged_plausible |  | 645 |
| 217 | 1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t \log C_t$$` | There is one asset, a tree that yields dividends y t at time t , which are governed by a two-state Markov chain P with s | tagged |  | 646 |
| 218 | — | `$$y_t = \begin{cases} y_H, & \text{if } s_t = 0, \\ y_L, & \text{if } s_t = 1, \end{cases}$$` | Consider the following pure exchange economy with one representative consumer and an exogenous consumption process. Cons | untagged_plausible |  | 647 |
| 219 | — | `$$P = \begin{bmatrix} \pi_0 & 1 - \pi_0 \\ 1 - \pi_0 & \pi_0 \end{bmatrix}$$` | where ε t +1 ∼ N (0 , 1) is an i.i.d. scalar random process, µ &gt; 0, and c 0 , z 0 are initial conditions, ρ ∈ (0 , 1) | untagged_plausible |  | 647 |
| 220 | — | `$$c_{t+1} = \mu + z_t + c_t + \sigma_c \varepsilon_{t+1}$$` | Consider again the recursion (14 . 7 . 6), namely, | untagged_plausible |  | 647 |
| 221 | — | `$$z_{t+1} = \rho z_t + \sigma_z \varepsilon_{t+1}$$` | where c t = log C t , β ∈ (0 , 1), and 0 &lt; θ . Consumption C t = exp( c t ) follows the stochastic process | untagged_plausible |  | 647 |
| 222 | 1 | `$$U_0 = E_0 \sum_{t=0}^{\infty} \beta^t \left( \frac{C_t^{(1-\gamma)}}{1-\gamma} \right)$$` | Consider the following pure exchange economy with one representative consumer and an exogenous consumption process. Cons | tagged |  | 648 |
| 223 | 1 | `$$U_t = c_t - \beta \theta \log E_t \left[ \exp\left( \frac{-U_{t+1}}{\theta} \right) \right]$$` | where ε t +1 ∼ N (0 , 1) is an i.i.d. scalar random process, µ &gt; 0, and c 0 , s 0 are initial conditions, and s t is  | tagged |  | 648 |
| 224 | — | `$$c_{t+1} = \mu + z_t + c_t + \sigma_c \varepsilon_{t+1} \\ z_{t+1} = \rho z_t + \sigma_z \varepsilon_{t+1}$$` | where 0 &lt; σ L &lt; σ H . At time t , the consumer observes c t , s t at time t . The consumer ranks consumption strea | untagged_plausible |  | 648 |
| 225 | — | `$$\sigma_\varepsilon(s_t) = \begin{cases} \sigma_L, & \text{if } s_t = 0, \\ \sigma_H, & \text{if } s_t = 1, \end{cases}$$` | Consider the following pure exchange economy with one representative consumer and an exogenous consumption process. Cons | untagged_plausible |  | 649 |
| 226 | 1 | `$$U_0 = E_0 \sum_{t=0}^{\infty} \beta^t \left( \frac{C_t^{(1-\gamma)}}{1-\gamma} \right)$$` | where ε t +1 ∼ N (0 , 1) is an i.i.d. scalar random process, µ &gt; 0, and c 0 is an initial condition. The consumer ran | tagged |  | 649 |
| 227 | — | `$$c_{t+1} = \mu + c_t + \sigma_\varepsilon(s_t) \varepsilon_{t+1}$$` | Consider the following pure exchange economy with one representative consumer and an exogenous consumption process. Cons | untagged_plausible |  | 649 |
| 228 | 1 | `$$U_0 = E_0 \sum_{t=0}^{\infty} \beta^t \log(C_t)$$` | where ε t +1 ∼ N (0 , 1) is an i.i.d. scalar random process, µ &gt; 0, and c 0 , z 0 are initial conditions, ρ ∈ (0 , 1) | tagged |  | 650 |
| 229 | — | `$$c_{t+1} = \mu + z_t + c_t + \sigma_c \varepsilon_{t+1}$$` | Recall the affine term structure model of section 14.11. | untagged_plausible |  | 650 |
| 230 | — | `$$z_{t+1} = \rho z_t + \sigma_z \varepsilon_{t+1}$$` | Please verify that ( ¯ A n , ¯ B n ) can be computed recursively from | untagged_plausible |  | 650 |
| 231 | 0 | `$$c_{t+1} - c_t = \mu + \sigma_c \varepsilon_{t+1}$$` | An econometrician has discovered that the logarithm of consumption c t is well described by a stochastic process | tagged |  | 650 |
| 232 | 1 | `$$\log m_{t+1} = -\delta - (c_{t+1} - c_t) + w \varepsilon_{t+1} - \frac{\gamma}{2} \sigma^2$$` | where ε t +1 ∼ N (0 , 1) is an iid scalar stochastic process. The econometrician has also discovered a stochastic discou | tagged |  | 651 |
| 233 | — | `$$E_t\left(R_{j,t+1} m_{t+1}\right) = 1$$` | where δ &gt; 0 , w = σ c (1 -γ ) , γ ≥ 1. The stochastic discount factor works well in the sense that for a set of asset | untagged_plausible |  | 651 |
| 234 | 3 | `$$\log(R_{j,t+1}) = \eta_0 + \alpha_{0j} \varepsilon_{t+1} + \alpha_{1j} u_{j,t+1} - \left(\frac{1}{2}\right)(\alpha_0^...$$` | are satisfied to a good approximation. In addition, the econometrician has found that the gross return R j,t +1 on asset | tagged |  | 651 |
| 235 | 1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t U\left(C_t^i\right)$$` | Consider the following incomplete-markets, pure exchange, two-person economy. Consumer i , i = 1 , 2, orders consumption | tagged |  | 651 |
| 236 | — | `$$\log Y_{t+1}^i = \log Y_t^i + \mu + \sigma \epsilon_{t+1}^i$$` | where U ( C ) = C 1 -γ 1 -γ , γ &gt; 0, and β ∈ (0 , 1). Consumer i has a stochastic endowment of the consumption good d | untagged_plausible |  | 652 |
| 237 | 2 | `$$C_t^i + R_t^{-1} N_{t+1}^i \leq Y_t^i + N_t^i, \quad t \geq 0$$` | where /epsilon1 i t +1 ∼ N (0 , 1) for i = 1 , 2, and Y i 0 is given for i = 1 , 2. The consumers trade a single asset:  | tagged |  | 652 |
| 238 | — | `$$\log Y_{t+1}^i = \log Y_t^i + \mu + x_t + \sigma \epsilon_{t+1}^i$$` | Consider a version of the economy described in exercise 14.16 but in which the endowment processes for the two consumers | untagged_plausible |  | 652 |
| 239 | — | `$$x_{t+1} = \lambda x_t + \sigma_x u_{t+1}$$` | Consider a version of the economy described in exercise 14.16 but in which the endowment processes for the two consumers | untagged_plausible |  | 652 |
| 240 | — | `$$r_s = \mu + \gamma(\mu + x_s) - \frac{1}{2} \sigma^2 \gamma^2$$` | - a. Show that equilibrium objects are now C i t = Y i t , b i t +1 = 0 and | untagged_plausible |  | 652 |
| 241 | — | `$$\log Y_{t+1}^i = \log Y_t^i + \mu + \sigma_\varepsilon \epsilon_{t+1}^i$$` | Consider a version of the economy described in exercise 14.16 in which the endowment processes for the two consumers are | untagged_plausible |  | 653 |
| 242 | — | `$$\log \sigma_{t+1}^i = \log \sigma_t^i + \sigma_u u_{t+1}$$` | - a. Verify that { x t } ∞ t =0 has a vector autoregressive representation | untagged_plausible |  | 653 |
| 243 | — | `$$x_{t+1} = \mu + \phi x_t + C \varepsilon_{t+1}$$` | b. Let λ t = λ 0 + λ ′ 1 x t . Verify that conditional on x t , | untagged_plausible |  | 653 |
| 244 | — | `$$\frac{\xi_{t+1}}{\xi_t} = \exp\left(-\Lambda' \varepsilon_{t+1} - \frac{\Lambda' \Lambda}{2}\right), \quad t \geq 0$$` | Let { ε t +1 } ∞ t =0 be a sequence of i.i.d. random vectors where ε t +1 ∼ N (0 , I ). Assume that a likelihood process | untagged_plausible |  | 654 |
| 245 | — | `$$\xi_t = \exp\left(-\Lambda'(\varepsilon_1 + \cdots + \varepsilon_t) - t\frac{\Lambda' \Lambda}{2}\right) \xi_0$$` | a. Verify that | untagged_plausible |  | 654 |
| 246 | 1 | `$$c_{t+1} - c_t = \mu + \sigma_c \varepsilon_{t+1}, \quad t \geq 0$$` | A representative agent with 'distorted beliefs' prices assets. The 'physical measure' that governs the log of consumptio | tagged |  | 655 |
| 247 | — | `$$m_{t+1}^S = \exp(-\rho) \exp(-(c_{t+1} - c_t))$$` | where ε t +1 ∼ N (0 , 1). However, the representative agent believes that the disturbance ε t +1 in equation (1) actuall | untagged_plausible |  | 655 |
| 248 | 3 | `$$E_t^S m_{t+1}^S R_{j,t+1} = 1$$` | so he acts as if he has time separable preferences with CRRA preferences and coefficient of risk aversion equal to 1. As | tagged |  | 655 |
| 249 | — | `$$E_t^P m_{t+1} R_{j,t+1} = 1$$` | - b. A macroeconomist from Minnesota always imposes rational expectations, and so, instead of fitting equation (2) to th | untagged_plausible |  | 655 |
| 250 | 1 | `$$C_{t+1} = \exp(\mu + \sigma_c \varepsilon_{t+1}) C_t$$` | Nature or 'the physical measure' makes the level of consumption C t = exp( c t ) obey | tagged |  | 656 |
| 251 | 2 | `$$U_t^P = \log C_t + \beta E_t^P U_{t+1}^P$$` | - b. A consumer of type P evaluates consumption plans according to the utility recursion | tagged |  | 656 |
| 252 | 3 | `$$U_t^S = \log C_t + \beta E_t^S U_{t+1}^S$$` | - c. A consumer of type S believes that consumption growth is governed by equation (1) where /epsilon1 t +1 ∼ N ( w, 1), | tagged |  | 656 |
| 253 | 4 | `$$C_{t+1}^{d,P} = \exp(g^P) C_t^{d,P}$$` | - d. Please find a deterministic consumption process { C d,P t } ∞ t =0 process with same expected growth rate as the pr | tagged |  | 656 |
| 254 | 5 | `$$C_{t+1}^{d,S} = \exp(g^S) C_t^{d,S}$$` | - e. Please find a deterministic consumption process { C d,S t } ∞ t =0 process with same expected growth rate as the pr | tagged |  | 657 |
| 255 | 1 | `$$Q(X_t, X_{t+1}) = \frac{1}{\sigma_\varepsilon \sqrt{2\pi}} \exp\left(-\rho - \gamma(\varepsilon_{t+1} - x_s) + \frac{...$$` | Consider a setting with complete markets in one-period ahead Arrow securities. The state at t is X t ∈ R + . Let x t = l | tagged |  | 657 |
| 256 | — | `$$\int_{\mathcal{A}} Q(X_t, X_{t+1}) \, dX_{t+1}$$` | Here ρ &gt; 0 , µ &gt; 0 , σ x &gt; 0. In this economy, the price at time t of one unit of consumption at date t +1 cont | untagged_plausible |  | 657 |
| 257 | 14.10 | `$$\lambda_t = \lambda_0 + \Lambda_1 z_t$$` | Suppose that the following exponential quadratic stochastic discount factor correctly prices all returns: | tagged |  | 658 |
| 258 | — | `$$\log(m_{t+1}) = -r_t - \frac{1}{2} \Lambda_t' \Lambda_t - \Lambda_t' \varepsilon_{t+1}$$` | where the risk vector ε t +1 ∼ N (0 , I ) is an i.i.d. vector that appears in the first-order vector autoregression | untagged_plausible |  | 658 |
| 259 | — | `$$z_{t+1} = \mu + \phi z_t + C \varepsilon_{t+1}$$` | Let u t +1 ∼ N (0 , I ) be another i.i.d. vector shock that is orthogonal to ε s +1 for all t and all s . Let a gross re | untagged_suspect |  | 658 |
| 260 | — | `$$r_t = \delta_0 + \delta_1' z_t$$` | [NEEDS DESCRIPTION] | untagged_suspect |  | 658 |

## Flagged for Review (11 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 609, 617, 624, 626, 632, 644–645, 658

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 609,617,624,626,632,644,645,658
```
