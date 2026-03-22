# Chapter 6: Search and Unemployment

**Lines**: 4558–5932 | **Pages**: 190–256 | **Equations**: 60 tagged, 61 untagged plausible, 11 untagged suspect | **Viz keys**: 0


## Section 6.2.1: Nonnegative random variables

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 6.2.1 | `$$Ep = \int_0^B p \, dF(p)$$` | The mean of p , Ep , is defined by | tagged |  | 190 |
| 2 | — | `$$\int_0^B [1 - F(p)] \, dp = \int_0^B p \, dF(p)$$` | Let u = 1 -F ( p ) and v = p and use the integration-by-parts formula ∫ b a u dv = uv ∣ ∣ ∣ b a -∫ b a v du, to verify t | untagged_plausible |  | 190 |
| 3 | 6.2.2 | `$$Ep = \int_0^B [1 - F(p)] \, dp = B - \int_0^B F(p) \, dp$$` | Thus, we have the following formula for the mean of a nonnegative random variable: | tagged |  | 190 |
| 4 | 6.2.3 | `$$E \max(p_1, p_2) = B - \int_0^B F(p)^2 \, dp$$` | Similarly, if p 1 , p 2 , . . . , p n are n independent random variables drawn from F , we have Prob { max( p 1 , p 2 ,  | tagged |  | 191 |
| 5 | 6.2.4 | `$$M_n \equiv E \max(p_1, p_2, \ldots, p_n) = B - \int_0^B F(p)^n \, dp$$` | Similarly, if p 1 , p 2 , . . . , p n are n independent random variables drawn from F , we have Prob { max( p 1 , p 2 ,  | tagged |  | 191 |

## Section 6.2.2: Mean-preserving spreads

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 6 | 6.2.5 | `$$Ep = B - \int_0^B F(p, r) \, dp$$` | From equation (6 . 2 . 2), we have | tagged |  | 191 |
| 7 | — | `$$\int_0^B [F(\theta, r_1) - F(\theta, r_2)] \, d\theta = 0$$` | From equation (6 . 2 . 2), we have | untagged_plausible |  | 191 |
| 8 | — | `$$F(\theta, r_2) - F(\theta, r_1) \leq 0 \; (\geq 0) \quad \text{when} \quad \theta \geq (\leq) \; \hat{\theta}$$` | Two distributions r 1 , r 2 are said to satisfy the single-crossing property if there exists a ˆ θ with 0 &lt; ˆ θ &lt;  | untagged_plausible |  | 191 |
| 9 | — | `$$\int_0^y [F(\theta, r_2) - F(\theta, r_1)] \, d\theta \geq 0, \quad 0 \leq y \leq B$$` | Properties (i) and (ii) imply the following property: | untagged_plausible |  | 192 |
| 10 | — | `$$\int_0^B F_r(\theta, r) \, d\theta = 0$$` | For infinitesimal changes in r , Diamond and Stiglitz use the differential versions of properties (i) and (iii) to rank  | untagged_plausible |  | 193 |
| 11 | — | `$$\int_0^y F_r(\theta, r) \, d\theta \geq 0, \quad 0 \leq y \leq B$$` | For infinitesimal changes in r , Diamond and Stiglitz use the differential versions of properties (i) and (iii) to rank  | untagged_plausible |  | 193 |

## Section 6.3: McCall's model of intertemporal job search

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 12 | 6.3.1 | `$$v(w) = \max_{\text{accept, reject}} \left\{ \frac{w}{1 - \beta}, \, c + \beta \int_0^B v(w') \, dF(w') \right\}$$` | McCall search model — Bellman equation: | tagged |  | 193 |
| 13 | 6.3.2 | `$$v(w) = \begin{cases} \dfrac{\overline{w}}{1 - \beta} = c + \beta \displaystyle\int_0^B v(w') \, dF(w') & \text{if } w...$$` | the offer, receive c this period, and draw a new offer w ′ from distribution F next period. The value of accepting the o | tagged |  | 194 |
| 14 | — | `$$\frac{\overline{w}}{1 - \beta} = c + \beta \int_0^{\overline{w}} \frac{\overline{w}}{1 - \beta} \, dF(w') + \beta \in...$$` | Reservation wage $\bar{w}$ satisfies: | untagged_plausible |  | 195 |
| 15 | 6.3.3 | `$$\overline{w} - c = \frac{\beta}{1 - \beta} \int_{\overline{w}}^B (w' - \overline{w}) \, dF(w')$$` | Reservation wage $\bar{w}$ satisfies: | tagged |  | 195 |

## Section 6.3.1: Characterizing reservation wage

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 16 | 6.3.4 | `$$h(w) = \frac{\beta}{1 - \beta} \int_w^B (w' - w) \, dF(w')$$` | Reservation wage $\bar{w}$ satisfies: | tagged |  | 195 |
| 17 | — | `$$h'(w) = -\frac{\beta}{1 - \beta} [1 - F(w)] < 0$$` | Reservation wage $\bar{w}$ satisfies: | untagged_plausible |  | 195 |
| 18 | — | `$$h''(w) = \frac{\beta}{1 - \beta} F'(w) > 0$$` | We also have | untagged_plausible |  | 196 |
| 19 | — | `$$\phi'(t) = f[\beta(t), t] \, \beta'(t) - f[\alpha(t), t] \, \alpha'(t) + \int_{\alpha(t)}^{\beta(t)} f_t(x, t) \, dx$$` | Then Leibniz's rule asserts that φ ( t ) is differentiable on [ c, d ] and | untagged_plausible |  | 196 |
| 20 | — | `$$\begin{aligned} \overline{w} - c &= \frac{\beta}{1 - \beta} \int_0^{\overline{w}} (w' - \overline{w}) \, dF(w') + \fr...$$` | Reservation wage $\bar{w}$ satisfies: | untagged_plausible |  | 197 |
| 21 | 6.3.5 | `$$\overline{w} - c = \beta(Ew - c) + \beta \int_{\overline{w}}^B F(w') \, dw'$$` | Reservation wage $\bar{w}$ satisfies: | tagged |  | 197 |
| 22 | 6.3.6 | `$$g(s) = \int_s^B F(p) \, dp$$` | At this point it is useful to define the function | tagged |  | 197 |

## Section 6.3.3: Allowing quits

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 23 | 6.3.7 | `$$v(\overline{w}) = \frac{\overline{w}}{1-\beta} = c + \beta \int v(w') \, dF(w')$$` | Reservation wage $\bar{w}$ satisfies: | tagged |  | 199 |
| 24 | — | `$$\frac{w}{1-\beta}$$` | - A1. Accept the wage and keep the job forever: | untagged_suspect |  | 199 |
| 25 | — | `$$\frac{w - \beta^t w}{1-\beta} + \beta^t \left( c + \beta \int v(w') \, dF(w') \right) = \frac{w}{1-\beta} - \beta^t \...$$` | Reservation wage $\bar{w}$ satisfies: | untagged_plausible |  | 199 |
| 26 | — | `$$c + \beta \int v(w') \, dF(w') = \frac{\overline{w}}{1-\beta}$$` | Reservation wage $\bar{w}$ satisfies: | untagged_plausible |  | 199 |
| 27 | — | `$$A1 < A2 < A3$$` | We conclude that if w &lt; w , and if w &gt; w , | untagged_suspect |  | 199 |
| 28 | — | `$$A1 > A2 > A3$$` | [NEEDS DESCRIPTION] | untagged_suspect |  | 199 |

## Section 6.3.4: Waiting times

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 29 | — | `$$\bar{N} = \sum_{j=1}^{\infty} j \cdot \text{Prob}\{N = j\} = \sum_{j=1}^{\infty} j \, (1-\lambda) \, \lambda^{j-1} = ...$$` | It is straightforward to derive the probability distribution of the waiting time until a job offer is accepted. Let N be | untagged_plausible |  | 200 |
| 30 | — | `$$\bar{N} = (1-\lambda) \cdot 1 + \lambda \cdot (1 + \bar{N}) \implies \bar{N} = (1-\lambda)^{-1}$$` | case, the worker will have suffered one period of unemployment and will face a remaining mean waiting time of ¯ N period | untagged_plausible |  | 201 |

## Section 6.3.5: Firing

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 31 | — | `$$\hat{v}(w) = w + \beta \, (1-\alpha) \, \hat{v}(w) + \beta \alpha \left[ c + \beta \int \hat{v}(w') \, dF(w') \right]$$` | Let ˆ v ( w ) be the expected present value of income of a previously unemployed worker who has offer w in hand and who  | untagged_plausible |  | 201 |
| 32 | — | `$$\hat{v}(w) = \max_{\text{accept, reject}} \left\{ w + \beta(1-\alpha) \, \hat{v}(w) + \beta \alpha [c + \beta E\hat{v...$$` | Thus, the Bellman equation becomes | untagged_plausible |  | 202 |
| 33 | — | `$$\hat{v}(w) = \begin{cases} \frac{w + \beta \alpha [c + \beta E\hat{v}]}{1 - \beta(1-\alpha)}, & \text{if } w \geq \ov...$$` | where w solves | untagged_plausible |  | 202 |
| 34 | — | `$$\frac{\overline{w} + \beta \alpha [c + \beta E\hat{v}]}{1 - \beta(1-\alpha)} = c + \beta E\hat{v}$$` | where w solves | untagged_plausible |  | 202 |
| 35 | 6.3.8 | `$$\frac{\overline{w}}{1-\beta} = c + \beta \int \hat{v}(w') \, dF(w')$$` | Reservation wage $\bar{w}$ satisfies: | tagged |  | 202 |
| 36 | — | `$$\hat{v}(w) = \max_{\text{accept, reject}} \left\{ w + \beta(1-\alpha) \hat{v}(w) + \beta \alpha \left[ \int \hat{v}(w...$$` | 5 If a worker who is fired at the beginning of a period were to have the opportunity to draw a new offer that same perio | untagged_plausible |  | 202 |

## Section 6.4: Alake model

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 37 | — | `$$U_{t+1} = \alpha \, (1-U_t) + F(\overline{w}) \, U_t$$` | Consider an economy consisting of a continuum of ex ante identical workers living in the environment described in the pr | untagged_plausible |  | 203 |
| 38 | 6.4.1 | `$$U = \frac{\alpha}{\alpha + 1 - F(\overline{w})} \implies U = \frac{\frac{1}{1-F(\overline{w})}}{\frac{1}{1-F(\overlin...$$` | where α is the hazard rate of escaping employment and [1 -F ( w )] is the hazard rate of escaping unemployment. Solving  | tagged |  | 203 |

## Section 6.5: Amodel of career choice

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 39 | 6.5.1 | `$$v(\theta, \epsilon) = \max \left\{ \theta + \epsilon + \beta v(\theta, \epsilon), \; \theta + \int \left[ \epsilon' +...$$` | McCall search model — Bellman equation: | tagged |  | 205 |
| 40 | 6.5.2 | `$$\frac{\theta + \epsilon}{1-\beta} \geq \max\left\{ C(\theta), \, Q \right\}$$` | When the career-job pair ( θ, /epsilon1 ) is such that the worker chooses to stay put, the value function in (6 . 5 . 1) | tagged |  | 206 |
| 41 | — | `$$Q \equiv \int \int \left[ \theta' + \epsilon' + \beta v(\theta', \epsilon') \right] dF(\theta') \, dG(\epsilon')$$` | where Q is the value of drawing both a new job and a new career, | untagged_plausible |  | 207 |
| 42 | — | `$$C(\theta) = \theta + \int \left[ \epsilon' + \beta v(\theta, \epsilon') \right] dG(\epsilon')$$` | and C ( θ ) is the value of keeping θ but drawing a new job /epsilon1 ′ : | untagged_plausible |  | 207 |
| 43 | — | `$$\gamma(\theta) = \max\left\{ (1-\beta) \, C(\theta) - \theta, \, (1-\beta) \, Q - \theta \right\}$$` | For a given career θ , a job /epsilon1 ( θ ) makes equation (6 . 5 . 2) hold with equality. Evidently, /epsilon1 ( θ ) s | untagged_plausible |  | 207 |
| 44 | 6.5.3 | `$$C(\theta) \geq Q$$` | The decision to stay put is optimal for any career-job pair ( θ, /epsilon1 ) that satisfies /epsilon1 ≥ /epsilon1 ( θ ). | tagged |  | 207 |
| 45 | 6.5.4 | `$$C(\bar{\theta}) = Q$$` | We can solve (6 . 5 . 3) for the critical career value θ satisfying | tagged |  | 208 |
| 46 | — | `$$C(\theta) = \frac{\theta}{1-\beta} + \int J(\epsilon') \, d\mathcal{Z}(\epsilon')$$` | Thus, independently of /epsilon1 , the worker will never abandon any career θ ≥ θ . The decision rule for accepting the  | untagged_plausible |  | 208 |
| 47 | 6.5.5 | `$$J(\epsilon) = \max \left\{ \frac{\epsilon}{1-\beta}, \, \epsilon + \beta \int J(\epsilon') \, d\mathcal{Z}(\epsilon')...$$` | McCall search model — Bellman equation: | tagged |  | 208 |

## Section 6.6: Offer distribution unknown

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 48 | — | `$$\pi_t = \frac{\pi_{t-1} f(w_t)}{\pi_{t-1} f(w_t) + (1-\pi_{t-1}) \, g(w_t)}$$` | that the density is f ( w ) is | untagged_plausible |  | 210 |
| 49 | 6.6.1 | `$$\pi_j = \frac{\pi_{t-1} f(w_j) / g(w_j)}{\pi_{t-1} f(w_j) / g(w_j) + (1-\pi_{t-1})}$$` | More generally, after observing w t for the t th draw, the worker believes that the probability that w t +1 is to be dra | tagged |  | 210 |
| 50 | 6.6.2 | `$$h(w_{t+1} \mid \pi_t) = \pi_t f(w_{t+1}) + (1-\pi_t) \, g(w_{t+1})$$` | and that the density of w t +1 is | tagged |  | 210 |
| 51 | — | `$$E(\pi_t \| \pi_{t-1}) = \int \left\{ \frac{\pi_{t-1} f(w)}{\pi_{t-1} f(w) + (1-\pi_{t-1}) g(w)} \right\} [\pi_{t-1} f(...$$` | Notice that | untagged_plausible |  | 210 |
| 52 | 6.6.3 | `$$v(w, \pi_t) = \max_{\text{accept, reject}} \left\{ \frac{w}{1-\beta}, \, c + \beta \int v(w', \pi_{t+1}(w')) \, h(w' ...$$` | McCall search model — Bellman equation: | tagged |  | 211 |

## Section 6.7.2: Consumer problem with noisy search

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 53 | 6.7.1 | `$$H(p) = q \, G(p) + (1-q) \left( 1 - (1-G(p))^2 \right)$$` | search'. In particular, at a cost of c &gt; 0 per search round, with probability q ∈ (0 , 1) a buyer receives one offer  | tagged |  | 216 |
| 54 | 6.7.2 | `$$v(p) = \min_{\text{accept, reject}} \left\{ p, c + \int v(p') \, dH(p') \right\}$$` | Let v ( p ) be the expected price including future search costs of a consumer who has already paid c , has offer p in ha | tagged |  | 216 |
| 55 | 6.7.3 | `$$c = \int_0^{\hat{p}} H(p) \, dp$$` | Let v ( p ) be the expected price including future search costs of a consumer who has already paid c , has offer p in ha | tagged |  | 216 |
| 56 | — | `$$\hat{p} = c + Ep$$` | Combining equation (6 . 7 . 3) with the formula Ep = ∫ ˜ p p (1 -H ( p )) dp for the mean of a nonnegative random variab | untagged_plausible |  | 216 |

## Section 6.7.3: Firms

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 57 | 6.7.4 | `$$\hat{q} = \frac{\nu}{2(1-q)\nu + \nu} = \frac{1}{2-q}$$` | For simplicity and to focus our attention entirely on the search problem, we assume that the good costs firms nothing to | tagged |  | 217 |
| 58 | 6.7.5 | `$$Q(p) = \hat{q} + (1-\hat{q})(1-G(p))$$` | fraction of consumers whose other offer exceeds p ; so a fraction G ( p ) of two-offer customers who receive offer p wil | tagged |  | 218 |

## Section 6.7.4: Equilibrium

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 59 | 6.7.6 | `$$\underline{p} = \hat{q} \hat{p}$$` | We confirm an equilibrium by using a guess-and-verify method. Make the following guess for an equilibrium c.d.f. G ( p ) | tagged |  | 218 |
| 60 | 6.7.7 | `$$G(p) = \begin{cases} 0 & \text{if } p \leq \underline{p} \\ 1 - \frac{\hat{q}}{1-\hat{q}} \frac{\hat{p} - p}{p} & \te...$$` | We confirm an equilibrium by using a guess-and-verify method. Make the following guess for an equilibrium c.d.f. G ( p ) | tagged |  | 218 |
| 61 | — | `$$Q(p) = \frac{\hat{q} \hat{p}}{p}, \quad \forall p \in [\underline{p}, \, \hat{p}]$$` | Under this guess, Q ( p ) becomes | untagged_plausible |  | 218 |
| 62 | 6.7.8 | `$$p Q(p) = \hat{q} \hat{p}$$` | Therefore, the expected profit per customer for a firm that sets price p ∈ [ p, ˜ p ] is | tagged |  | 219 |

## Section 6.8: Jovanovic's matching model

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 63 | 6.8.1 | `$$\theta \sim N(\mu, \sigma_\theta^2), \quad u \sim N(0, \sigma_u^2)$$` | In the first period, after drawing a θ , the worker and firm both observe the noise-ridden version of θ , y = θ + u . Bo | tagged |  | 222 |
| 64 | 6.8.2 | `$$\begin{aligned} m_0 &= E(\theta \| y) = E(\theta) + \frac{\text{cov}(\theta, y)}{\text{var}(y)} [y - E(y)] \\ &= \mu +...$$` | In the first period, after drawing a θ , the worker and firm both observe the noise-ridden version of θ , y = θ + u . Bo | tagged |  | 222 |
| 65 | 6.8.3 | `$$m_0 \sim N\left(\mu, \, K_0 \sigma_\theta^2 \right)$$` | From equation (6 . 8 . 2) and the property that the random variable y -µ = θ + u -µ is normal, with mean zero and varian | tagged |  | 222 |

## Section 6.8.1: Recursive formulation and solution

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 66 | 6.8.4 | `$$J(\theta) = \begin{cases} \theta + \beta J(\theta) = \frac{\theta}{1-\beta} & \text{for } \theta \geq \overline{\thet...$$` | The worker seeks to maximize the expected present value of wages. We now proceed to solve the worker's problem by workin | tagged |  | 223 |
| 67 | 6.8.5 | `$$\frac{\overline{\theta}}{1-\beta} = \beta Q$$` | The optimal policy is a reservation wage policy: accept offers θ ≥ θ , and reject offers θ ≤ θ , where θ satisfies | tagged |  | 223 |
| 68 | 6.8.6 | `$$V(m_0) = \max \left\{ m_0 + \beta \int J(\theta') \, dF\left(\theta' \| m_0, \sigma_1^2\right), \, \beta Q \right\}$$` | Jovanovic matching model — Bellman equation with learning (Kalman filter updates the match quality belief): | tagged |  | 224 |
| 69 | 6.8.7 | `$$V(m_0) = \begin{cases} m_0 + \beta \int J(\theta') \, dF\left(\theta' \| m_0, \sigma_1^2\right) & \text{for } m_0 \geq...$$` | Note that both m 0 and β ∫ J ( θ ′ ) dF ( θ ′ \| m 0 , σ 2 1 ) are increasing in m 0 , whereas βQ is a constant. For this | tagged |  | 224 |
| 70 | 6.8.8 | `$$V(\overline{m}_0) = \overline{m}_0 + \beta \int J(\theta') \, dF\left(\theta' \| \overline{m}_0, \sigma_1^2\right) = \...$$` | If we use equation (6 . 8 . 7), an implicit equation for the reservation wage m 0 is then | tagged |  | 224 |
| 71 | — | `$$\overline{m}_0 + \beta \frac{\overline{\theta}}{1-\beta} \int_{\overline{\theta}}^{\infty} dF\left(\theta' \| \overlin...$$` | or equivalently: | untagged_plausible |  | 225 |
| 72 | 6.8.9 | `$$\overline{\theta} \int_{-\infty}^{\overline{\theta}} dF\left(\theta' \| \overline{m}_0, \sigma_1^2\right) - \overline{...$$` | or equivalently: | tagged |  | 225 |
| 73 | 6.8.10 | `$$\overline{\theta} = \int_{-\infty}^{\overline{\theta}} \theta \, dF\left(\theta' \| \overline{m}_0, \sigma_1^2\right) ...$$` | or equivalently: | tagged |  | 225 |
| 74 | 6.8.11 | `$$\overline{\theta} - \overline{m}_0 = \frac{\beta}{1-\beta} \int_{\overline{\theta}}^{\infty} (\theta' - \overline{\th...$$` | or equivalently: | tagged |  | 225 |
| 75 | 6.8.12 | `$$\overline{\theta} > \overline{m}_0$$` | The right side of equation (6 . 8 . 11) is positive. The left side is therefore also positive, so that we have establish | tagged |  | 225 |
| 76 | 6.8.13 | `$$Q = \int V(m_0) \, dG\left(m_0 \| \mu, K_0 \sigma_\theta^2\right)$$` | Now turning briefly to stage 1, we have defined Q as the predraw expected present value of wages of a worker who was une | tagged |  | 226 |
| 77 | 6.8.14 | `$$J(\theta) = \begin{cases} \theta + \beta J(\theta) = \frac{\theta}{1-\beta} & \text{for } \theta \geq \overline{\thet...$$` | Collecting some of the equations, we see that the worker's optimal policy is determined by | tagged |  | 226 |
| 78 | — | `$$V(m_0) = \begin{cases} m_0 + \beta \int J(\theta') \, dF\left(\theta' \| m_0, \sigma_1^2\right) & \text{for } m_0 \geq...$$` | Collecting some of the equations, we see that the worker's optimal policy is determined by | untagged_plausible |  | 226 |
| 79 | 6.8.16 | `$$\overline{\theta} - \overline{m}_0 = \frac{\beta}{1-\beta} \int_{\overline{\theta}}^{\infty} (\theta' - \overline{\th...$$` | or equivalently: | tagged |  | 226 |
| 80 | 6.8.17 | `$$Q = \int V(m_0) \, dG\left(m_0 \| \mu, K_0 \sigma_\theta^2\right)$$` | [NEEDS DESCRIPTION] | tagged |  | 226 |
| 81 | — | `$$V(m_0) = \max \left\{ m_0 + \beta \int \max \left\{ \frac{\theta}{1-\beta}, \, \beta \int V(m_0') \, dG\left(m_0' \| \...$$` | McCall search model — Bellman equation: | untagged_plausible |  | 226 |

## Section 6.8.2: Endogenous statistics

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 82 | — | `$$\text{Prob}(\theta \leq s) = F(s)$$` | The probability that a previously unemployed worker accepts an offer and then quits the second period is given by | untagged_plausible |  | 227 |
| 83 | — | `$$y = \theta + u$$` | The probability that a previously unemployed worker accepts an offer and then quits the second period is given by | untagged_suspect |  | 227 |
| 84 | — | `$$\operatorname{Prob}(\theta \geq \bar{\theta}) \cap (m_0 \geq \bar{m})) = \int_{\bar{m}_0} \int_{\bar{\theta}} dF(\the...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 227 |
| 85 | 6.8.18 | `$$\bar{w}_1 = \frac{\int_{\bar{m}_0} m_0 \, dG(m_0 \| \mu, K_0 \sigma_c^2)}{\int_{\bar{m}_0} dG(m_0 \| \mu, K_0 \sigma_c^2)}$$` | The mean wage of those employed the first period is given by whereas the mean wage of those workers who are in the secon | tagged |  | 227 |
| 86 | 6.8.19 | `$$\bar{w}_2 = \frac{\int_{\bar{m}_0} \int_{\bar{\theta}} \theta \, dF(\theta \| m_0, \sigma_e^2) \, dG(m_0 \| \mu, K_0 \s...$$` | The mean wage of those employed the first period is given by whereas the mean wage of those workers who are in the secon | tagged |  | 227 |
| 87 | — | `$$E[\theta \| (\theta + u)]$$` | We shall now prove that w 2 &gt; w 1 , so that wages rise with tenure. After substituting m 0 ≡ ∫ θdF ( θ \| m 0 , σ 2 1  | untagged_suspect |  | 228 |
| 88 | — | `$$\theta' + u'$$` | The model also accounts for observation 3, namely, that the probability of a subsequent quit is negatively correlated wi | untagged_suspect |  | 228 |

## Section 6.9: Alonger horizon version of Jovanovic's model

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 89 | 6.8.1 | `$$\theta \sim N\left(\mu, \sigma_\theta^2\right), \quad u \sim N\left(0, \sigma_u^2\right)$$` | A firm-worker pair jointly draws a match parameter θ at the start of the match, which we call the beginning of period 0. | tagged |  | 229 |
| 90 | 6.8.4 | `$$J(\theta) = \begin{cases} \theta + \beta J(\theta) = \dfrac{\theta}{1-\beta} & \text{for } \theta \geq \bar{\theta} \...$$` | [NEEDS DESCRIPTION] | tagged |  | 230 |
| 91 | 6.8.5 | `$$\frac{\bar{\theta}}{1-\beta} = \beta Q$$` | [NEEDS DESCRIPTION] | tagged |  | 230 |

## Section 6.9.1: The Bellman equations

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 92 | — | `$$\theta + \beta J(\theta) = \frac{\theta}{1 - \beta}$$` | For t ≥ 0, let v t ( m t ) be the value of the worker's problem at the beginning of period t for a worker who optimally  | untagged_plausible |  | 230 |
| 93 | — | `$$J(\theta) = \max\{\theta + \beta J(\theta), \beta Q\}$$` | For t ≥ 0, let v t ( m t ) be the value of the worker's problem at the beginning of period t for a worker who optimally  | untagged_plausible |  | 230 |
| 94 | 6.8.4 | `$$J(\theta) = \begin{cases} \theta + \beta J(\theta) = \frac{\theta}{1-\beta} & \text{for } \theta \geq \overline{\thet...$$` | [NEEDS DESCRIPTION] | tagged |  | 230 |
| 95 | 6.8.5 | `$$\frac{\overline{\theta}}{1 - \beta} = \beta Q$$` | [NEEDS DESCRIPTION] | tagged |  | 230 |
| 96 | — | `$$m_0 = E[\theta \| (\theta + u)]$$` | with K t and Σ t from the Kalman filter. Starting from v T +1 and reasoning backward, it is evident that the worker's op | untagged_suspect |  | 230 |
| 97 | 6.8.6 | `$$V(m_0) = \max\left\{m_0 + \beta \int J(\theta')\, dF(\theta'\|m_0, \sigma_1^2),\; \beta Q\right\}$$` | Jovanovic matching model — Bellman equation with learning (Kalman filter updates the match quality belief): | tagged |  | 231 |
| 98 | 6.8.7 | `$$V(m_0) = \begin{cases} m_0 + \beta \int J(\theta')\, dF(\theta'\|m_0, \sigma_1^2) & \text{for } m_0 \geq \overline{m}_...$$` | We now turn to the case where the true θ is never revealed by nature, that is, T = ∞ . Note that (Σ t +1 ) -1 = ( σ 2 u  | tagged |  | 231 |

## Section 6.10: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 99 | 6.8.13 | `$$Q = \int V(m_0)\, dG\left(m_0\|\mu, K_0\sigma_u^2\right)$$` | An unemployed worker wants to maximize E 0 ∑ ∞ t =0 β t y t where y t = w if the worker is employed at wage w , y t = 0  | tagged |  | 233 |
| 100 | 6.8.14 | `$$J(\theta) = \begin{cases} \theta + \beta J(\theta) = \dfrac{\theta}{1-\beta} & \text{for } \theta \geq \bar{\theta} \...$$` | Once he accepts an offer, the worker works forever at the accepted wage. There is no firing or quitting. Let v be an ( n | tagged |  | 233 |
| 101 | 6.8.15 | `$$V(m_0) = \begin{cases} m_0 + \beta \int J(\theta')\, dF(\theta'\|m_0, \sigma_1^2) & \text{for } m_0 \geq \overline{m}_...$$` | Once he accepts an offer, the worker works forever at the accepted wage. There is no firing or quitting. Let v be an ( n | tagged |  | 233 |
| 102 | 6.8.18 | `$$\overline{W}_1 = \frac{\displaystyle\int_{\overline{m}_0}^{\infty} m_0\, dG\left(m_0\|\mu, K_0\sigma_u^2\right)}{\disp...$$` | Here is a simplified version of the search model of Jovanovic (1979a). A newly unemployed worker draws a job offer from  | tagged |  | 234 |
| 103 | 6.8.19 | `$$\overline{W}_2 = \frac{\displaystyle\int_{\overline{m}_0}^{\infty}\int_{-\infty}^{\infty} \theta\, dF\left(\theta\|m_0...$$` | for t = 1 , . . . , T . We assume that for times t &gt; T , the transition matrices P t = I , so that after T a job's wa | tagged |  | 234 |
| 104 | — | `$$V = TV$$` | where q ∈ (0 , 1) . In the following numerical examples, we use a slightly more general form of transition matrix in whi | untagged_suspect |  | 234 |
| 105 | — | `$$\text{Prob}(m_0 \geq \overline{m}_0) = \int_{\overline{m}_0}^{\infty} dG\left(m_0 \,\|\, \mu, K_0 \sigma_u^2\right)$$` | At the beginning of each period, a previously matched worker is exposed with probability λ ∈ (0 , 1) to the event that t | untagged_plausible |  | 234 |
| 106 | — | `$$\text{Prob}\left(\theta \leq \overline{\theta}\right) \cap \left(m_0 \geq \overline{m}_0\right) = \int_{\overline{m}_...$$` | At the beginning of each period, a previously matched worker is exposed with probability λ ∈ (0 , 1) to the event that t | untagged_plausible |  | 234 |
| 107 | — | `$$\text{Prob}\left(\theta \geq \overline{\theta}\right) \cap \left(m_0 \geq \overline{m}\right) = \int_{\overline{m}_0}...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 234 |
| 108 | — | `$$\overline{W}_1 = \frac{\displaystyle\int_{\overline{m}_0}^{\infty} \left\{\int_{-\infty}^{\infty} \theta\, dF(\theta\|...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 235 |
| 109 | — | `$$= \frac{1}{\displaystyle\int_{\overline{m}_0}^{\infty} dG} \left\{\int_{\overline{m}_0}^{\infty}\int_{-\infty}^{\inft...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 235 |
| 110 | — | `$$\left. + \overline{W}_2 \int_{\overline{m}_0}^{\infty}\int_{\bar{\theta}}^{\infty} dF\left(\theta\|m_0, \sigma_1^2\rig...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 235 |
| 111 | — | `$$< \frac{\displaystyle\int_{\overline{m}_0}^{\infty}\left\{\bar{\theta}\, F\left(\bar{\theta}\|m_0, \sigma_1^2\right) +...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 235 |
| 112 | — | `$$< \overline{W}_2$$` | [NEEDS DESCRIPTION] | untagged_suspect |  | 235 |
| 113 | — | `$$m_0 \equiv \int \theta \, dF(\theta \,\|\, m_0, \sigma_1^2)$$` | For i ≥ ρ (2), define | untagged_plausible |  | 235 |
| 114 | — | `$$\overline{W}_1 = \frac{\displaystyle\int_{\overline{m}_0}^{\infty} \int_{-\infty}^{\infty} \theta \, dF\left(\theta \...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 235 |
| 115 | — | `$$= \frac{1}{\displaystyle\int_{\overline{m}_0}^{\infty} dG\left(m_0 \,\|\, \mu, K_0 \sigma_u^2\right)} \left\{ \int_{\o...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 235 |
| 116 | — | `$$< \frac{\displaystyle\int_{\overline{m}_0}^{\infty} \left\{ \theta \, F\left(\overline{\theta} \,\|\, m_0, \sigma_1^2\...$$` | Continuing in this way, we can define the wage distributions δ 1 ( i ) , δ 2 ( i ) , δ 3 ( i ) , . . . . The mean wage a | untagged_plausible |  | 235 |
| 117 | — | `$$< \overline{W}_2$$` | Continuing in this way, we can define the wage distributions δ 1 ( i ) , δ 2 ( i ) , δ 3 ( i ) , . . . . The mean wage a | untagged_suspect |  | 235 |
| 118 | — | `$$T + 1$$` | An unemployed worker samples wage offers on the following terms: each period, with probability φ , 1 &gt; φ &gt; 0, she  | untagged_suspect |  | 236 |
| 119 | — | `$$= \pi_{mn}, \quad m = 1, \ldots, N, \quad n = 1, \ldots, N$$` | Prob { Number of offers next period = m \| Number of offers this period = n } | untagged_plausible |  | 239 |
| 120 | — | `$$\sum_{m=1}^{N} \pi_{mn} = 1 \quad \text{for} \quad n = 1, \ldots, N$$` | Prob { Number of offers next period = m \| Number of offers this period = n } | untagged_plausible |  | 239 |
| 121 | — | `$$P_t(i,j) = \operatorname{Prob}(w_{t+1} = \hat{w}_j \mid w_t = \hat{w}_i)$$` | An unemployed worker receives each period a wage offer w drawn from the distribution F ( w ). The worker has to choose w | untagged_plausible |  | 241 |
| 122 | — | `$$P_t = \begin{bmatrix} 1-q^t & q^t & 0 & 0 & \cdots & 0 & 0 \\ q^t & 1-2q^t & q^t & 0 & \cdots & 0 & 0 \\ 0 & q^t & 1-...$$` | The worker's objective function is to maximize | untagged_plausible |  | 241 |
| 123 | — | `$$Q = \mu' v_1 \otimes \mathbf{1}$$` | Consider a worker who draws every period a job offer to work forever at wage w . Successive offers are independently and | untagged_plausible |  | 242 |
| 124 | — | `$$Q(1) = \sum_{i=\rho(1)}^{n} \mu_i, \quad Q(j) = \sum_{i=\rho(j)}^{n} \gamma_j(i)$$` | An unemployed worker receives each period a zero offer (or no offer) with probability [1 -π ( e )]. With probability π ( | untagged_plausible |  | 243 |
| 125 | — | `$$[m = 6, \lambda = 0]$$` | agents get a realization of /epsilon1 t , which is independently and identically distributed over time, with distributio | untagged_plausible |  | 244 |
| 126 | — | `$$[m = 10, \lambda = 0]$$` | A previously unemployed worker receives an offer to work forever at wage w , but only if he chooses to do so, where w is | untagged_plausible |  | 244 |
| 127 | — | `$$[m = 10, \lambda = .1]$$` | where c t is consumption and l t is leisure. Assume that u ( c ) is strictly increasing, twice continuously differentiab | untagged_plausible |  | 244 |
| 128 | — | `$$E\sum_{t=0}^{\infty} \beta^t u(y_t, l_t), \quad \text{where} \quad 0 < \beta < 1$$` | Consider the following problem confronting an unemployed worker. The worker wants to maximize | untagged_plausible |  | 246 |
| 129 | — | `$$E\sum_{t=0}^{\infty} \beta^t u(y_t, l_t), \quad \text{where} \quad 0 < \beta < 1$$` | An employed worker in the t th period of tenure on the current job receives a wage w t = x t (1 -φ t -s t ) where x t is | untagged_plausible |  | 248 |
| 130 | — | `$$E\sum_{t=0}^{T} \beta^t y_t, \quad 0 < \beta < 1$$` | Different types of unemployed workers are identical, except that they sample from different wage distributions. Each per | untagged_plausible |  | 249 |
| 131 | — | `$$E_0\sum_{t=0}^{\infty} \beta^t y_t, \quad \beta \in (0,1)$$` | Please write a Matlab or R or C++ program to solve the Bellman equation. Show the optimal policy function and the value  | untagged_plausible |  | 253 |
| 132 | — | `$$E_0\sum_{t=0}^{\infty} \beta^t y_t, \quad 0 < \beta < 1$$` | - a. Show that P has the following structure | untagged_plausible |  | 253 |

## Flagged for Review (11 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 199, 227–228, 230, 234–236

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 199,227,228,230,234,235,236
```
