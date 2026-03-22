# Chapter 19: Dynamic Stackelberg Problems

**Lines**: 19964–20408 | **Pages**: 863–879 | **Equations**: 20 tagged, 25 untagged plausible, 6 untagged suspect | **Viz keys**: 0


## Section 19.2: The Stackelberg problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 19.2.1 | `$$r(y, u) = y'Ry + u'Qu$$` | Let y t = [ z t x t ] . Let u t be a vector of variables chosen by the Stackelberg leader at t . Define the leader's one | tagged |  | 864 |
| 2 | 19.2.2 | `$$-\sum_{t=0}^{\infty} \beta^t r(y_t, u_t)$$` | Subject to an initial condition for z 0 , but not for x 0 , a Stackelberg leader at time 0 wants to maximize in light of | tagged |  | 864 |
| 3 | 19.2.3 | `$$\begin{bmatrix} I \\ G_{21} & G_{22} \end{bmatrix} \begin{bmatrix} x_{t+1} \\ x_{t+1} \end{bmatrix} = \begin{bmatrix}...$$` | Augmented state transition (leader's problem): | tagged |  | 864 |
| 4 | 19.2.4 | `$$\begin{bmatrix} x_{t+1} \\ x_{t+1} \end{bmatrix} = \begin{bmatrix} \hat{A}_{11} & \hat{A}_{12} \\ \hat{A}_{21} & \hat...$$` | Augmented state transition (leader's problem): | tagged |  | 864 |
| 5 | 19.2.5 | `$$y_{t+1} = Ay_t + Bu_t$$` | Augmented state transition (leader's problem): | tagged |  | 864 |
| 6 | 19.2.6 | `$$x_t = \phi_1 x_t + \phi_2 x_{t+1} + \phi_3 u_t + \phi_4 x_{t+1}$$` | To indicate features of the problem that make x t a vector of forward-looking variables, write the second block of syste | tagged |  | 865 |
| 7 | 19.2.7 | `$$x_t = \sum_{j=0}^{\infty} \phi_0^j [\phi_2 x_{t+j+1} + \phi_3 u_{t+j+1} + \phi_4 u_{t+j}]$$` | Condition A makes equation explosive if 'solved backward' but stable if 'solved forward'. 7 So we solve equation (19 . 2 | tagged |  | 865 |

## Section 19.4.1: Two Bellman equations

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 8 | — | `$$\Omega(y_0) = \{(\tilde{y}_t, \tilde{u}_t) : y_{t+1} = Ay_t + Bu_t, \forall t \geq 0\}$$` | Define a feasible set of ( /vector y 1 , /vector u 0 ) sequences | untagged_plausible |  | 867 |
| 9 | 19.4.1 | `$$v(y_0) = \max_{(\tilde{y}_t, \tilde{u}_t) \in \Omega(y_0)} -\sum_{t=0}^{\infty} \beta^t r(y_t, u_t)$$` | [NEEDS DESCRIPTION] | tagged |  | 867 |
| 10 | 19.4.2 | `$$w(x_0) = \max_{x_0} v(y_0)$$` | [NEEDS DESCRIPTION] | tagged |  | 867 |

## Section 19.4.2: Subproblem 1

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 11 | 19.4.3 | `$$v(y) = \max_u \left[-r(y, u) + \beta v(y')\right]$$` | The value function v ( y ) in subproblem 1 satisfies the Bellman equation | tagged |  | 867 |
| 12 | 19.4.4 | `$$y' = Ay + Bu$$` | where maximization is subject to | tagged |  | 867 |
| 13 | — | `$$-y'Py = \max_{u, y'} \{-y'Ry - u'Qu - \beta y'^T P y'\}$$` | and y ∗ denotes next period's value of y . The problem takes the form of the linear quadratic dynamic programming proble | untagged_plausible |  | 867 |
| 14 | 19.4.5 | `$$P = R + \beta A'PA - \beta^2 A'PB(Q + \beta B'PB)^{-1}B'PA$$` | Riccati equation (matrix): | tagged |  | 867 |
| 15 | — | `$$E\sum_{t=0}^{\infty} \beta^t u(c_s)$$` | and the optimal decision rule | untagged_plausible |  | 868 |
| 16 | — | `$$c_t + k_{t+1} + \tau \leq y + \max(x_t, g)k_t^\alpha, \quad c_t \geq 0, \quad k_{t+1} \geq 0, \quad t \geq 0$$` | and the optimal decision rule | untagged_plausible |  | 868 |

## Section 19.4.3: Subproblem 2

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 17 | — | `$$\lambda(1 - U) = f(U)[1 - F(w)]U$$` | The value function v ( y 0 ) satisfies v ( y ) = -y ′ 0 Py 0 or | untagged_plausible |  | 868 |
| 18 | — | `$$T_{-1} = \frac{M_0}{p}, \quad T_{-1} = \int \tilde{T}_{-1}(i)\,di$$` | Choose x 0 by equating to zero the gradient of v ( y 0 ) with respect to x 0 : | untagged_plausible |  | 868 |
| 19 | — | `$$\mu = f(U)$$` | Choose x 0 by equating to zero the gradient of v ( y 0 ) with respect to x 0 : | untagged_suspect |  | 868 |
| 20 | — | `$$F'(U) < 0, \quad f(0) = 1, \quad f(1) = 0$$` | which implies that | untagged_plausible |  | 868 |
| 21 | — | `$$E \sum_{t=0}^{\infty} \beta^t y_t$$` | Remark: From chapter 5, recall the formula µ t = Py t for the vector of shadow prices µ t = [ µ zt µ xt ] on the transit | untagged_plausible |  | 868 |
| 22 | — | `$$\lambda(1 - U) = f(U)[1 - F(\bar{w})]U$$` | So (19 . 4 . 9) is equivalent with where | untagged_plausible |  | 868 |

## Section 19.5: Large firm facing a competitive fringe

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 23 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t (c_t - h_t)^{1-\theta}$$` | The costs of production are C t = eQ t + . 5 gQ 2 t + . 5 c ( Q t +1 -Q t ) 2 for the large firm and σ t = dq t + . 5 hq | untagged_plausible |  | 870 |
| 24 | — | `$$a_{t+1} = R(a_t + y_t - c_t)$$` | where A 0 , A 1 are both positive and v t is a disturbance to demand governed by | untagged_plausible |  | 870 |

## Section 19.5.1: The competitive fringe

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 25 | — | `$$i \in (0, 1)$$` | The representative competitive firm regards { p t } ∞ t =0 as an exogenous stochastic process and chooses an output plan | untagged_suspect |  | 871 |
| 26 | — | `$$\bar{a}_i(\cdot, 0)$$` | subject to q 0 given, where E t is the mathematical expectation based on time t information. Let i t = q t +1 -q t . We  | untagged_suspect |  | 871 |
| 27 | — | `$$a_0 = \bar{a}_i(\cdot, 0)$$` | for t ≥ 0. We appeal to the certainty equivalence principle stated on page 133 to justify working with a non-stochastic  | untagged_plausible |  | 871 |
| 28 | — | `$$w s_k$$` | Given sufficiently stable sequences { Q t , v t } , we can solve (19 . 5 . 5) and i t = q t +1 -q t to get a second-orde | untagged_suspect |  | 871 |

## Section 19.5.2: The large firm's problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 29 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | The large firm views the competitive firm's sequence of Euler equations as constraints on its own opportunities. They ar | untagged_suspect |  | 872 |
| 30 | — | `$$c_t + a_{t+1} = (1+r)a_t + w s_t$$` | Augmented state transition (leader's problem): | untagged_plausible |  | 872 |
| 31 | — | `$$c_0 + a_1 \leq w s_0 + (1 + r_H)a_0 + \tilde{T}_{-1}(i)$$` | To match our general setup, we partition y t as y ′ t = [ z ′ t x ′ t ] where z ′ t = [ 1 v t Q t q t ] and x t = i t .  | untagged_plausible |  | 873 |
| 32 | — | `$$T_{-1} = \frac{M_0}{p}, \quad T_{-1} = \int \tilde{T}_{-1}(i)\,di$$` | By substituting (19 . 5 . 1) into the above objective function, the large firm's problem can be expressed as | untagged_plausible |  | 873 |
| 33 | 3 | `$$c_t + a_t \leq w a_t + (1 + r_a) a_0 + \bar{T}_{-1}(i)$$` | subject to (19 . 5 . 7). This can be written | tagged |  | 873 |
| 34 | — | `$$a_q(i) = (1 + r_b) a_0(i) + \bar{T}_{-1}(i)$$` | subject to (19 . 5 . 7) where and Q = c 2 . | untagged_plausible |  | 873 |

## Section 19.5.3: Numerical example

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 35 | — | `$$A_{t+1} = A_t + \frac{M_{t+1} - M_t}{p}, \quad t \geq 0$$` | We computed the optimal Stackelberg plan for parameter settings A 0 , A 1 , ρ, C /epsilon1 , c, d, e, g, h, β = 100 , 1  | untagged_plausible |  | 874 |
| 36 | — | `$$A_{t+1} + En(0) = \frac{M_{t+1}}{p}$$` | for t ≥ 0 and | untagged_plausible |  | 874 |

## Section 19.6: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 37 | 1 | `$$m_{t+1} = m_t + u_t$$` | Augmented state transition (leader's problem): | tagged |  | 875 |
| 38 | 2 | `$$m_t - p_t = -\alpha(p_{t+1} - p_t), \quad \alpha > 0$$` | subject to the initial condition m 0 &gt; 0 given. The demand for money is | tagged |  | 875 |
| 39 | 3 | `$$-\sum_{t=0}^{\infty} .95^t \left[ p_t^2 + u_t^2 + .00001\, m_t^2 \right]$$` | At time 0, a monetary authority chooses a possibly history-dependent strategy for setting { u t } ∞ t =0 . (The monetary | tagged |  | 875 |
| 40 | — | `$$L(p_t, m_t, u_t) = p_t^2 + u_t^2 + .00001\, m_t^2$$` | The policy authority in office at time t chooses u t to maximize | untagged_plausible |  | 876 |
| 41 | 1 | `$$-\sum_{j=0}^{\infty} .95^j\, L(p_{t+j}, m_{t+j}, u_{t+j})$$` | The policy authority in office at time t chooses u t to maximize | tagged |  | 876 |
| 42 | — | `$$m_{t+1} = m_t + u_t$$` | Augmented state transition (leader's problem): | untagged_suspect |  | 876 |
| 43 | — | `$$m_{t+1} = (1 + \bar{g})\, m_t$$` | Augmented state transition (leader's problem): | untagged_plausible |  | 876 |
| 44 | 2 | `$$p_t = \bar{h}\, m_t, \quad \text{where } \bar{h} = \frac{(1-\lambda)}{1 - \lambda(1+\bar{g})}$$` | for all t ≥ 0, then to satisfy the difference equation p t = (1 -λ ) m t + λp t +1 , it would act to set the price level | tagged |  | 876 |
| 45 | — | `$$v(m_t) = -\sum_{j=0}^{\infty} .95^j\, L(p_{t+j}, m_{t+j}, u_{t+j})$$` | - b. Consider the value function | untagged_plausible |  | 877 |
| 46 | — | `$$\text{where } \quad p_{t+j} = \bar{h} m_{t+j}, \quad u_{t+j} = \bar{g} m_{t+j}, \quad m_{t+j+1} = m_{t+j} + u_{t+j}$$` | Augmented state transition (leader's problem): | untagged_plausible |  | 877 |
| 47 | 3 | `$$v(m_0) = \max \left\{ -L(p_0, m_0, u_0) + .95\, v(m_1) \right\}$$` | - c. Now please consider the following functional equation: | tagged |  | 877 |
| 48 | — | `$$m_1 = m_0 + u_0$$` | where the maximization is subject to | untagged_plausible |  | 877 |
| 49 | — | `$$p_0 = \lambda \bar{h}[m_0 + u_0] + (1 - \lambda) m_0$$` | where the maximization is subject to | untagged_plausible |  | 877 |
| 50 | 19.1 | `$$p_t = A_0 - A_1(Q_{1t} + Q_{2t}) + v_t$$` | Augmented state transition (leader's problem): | tagged |  | 878 |
| 51 | — | `$$v_{t+1} = \rho v_t$$` | where A 0 , A 1 are both positive and v t is a disturbance to demand governed by | untagged_plausible |  | 878 |

## Flagged for Review (6 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 868, 871–872, 876

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 868,871,872,876
```
