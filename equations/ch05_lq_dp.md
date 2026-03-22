# Chapter 5: Linear Quadratic Dynamic Programming

**Lines**: 3757–4557 | **Pages**: 163–189 | **Equations**: 28 tagged, 71 untagged plausible, 8 untagged suspect, 3 tagged wrong chapter | **Viz keys**: 1


## Section 5.2: The optimal linear regulator problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | — | `$$C(V) = \min_{c, a} \left\{ c + \beta [1 - p(a)] C(V^u) \right\}$$` | The undiscounted optimal linear regulator problem is to maximize over choice of { u t } ∞ t =0 the criterion | untagged_plausible |  | 163 |
| 2 | — | `$$c, a = \max\{0, V + a - \beta[1 - p(a)] V^u\}$$` | We guess that the value function is quadratic, V ( x ) = -x ′ Px , where P is a positive semidefinite symmetric matrix.  | untagged_plausible |  | 163 |
| 3 | 4.7.1 | `$$C(V) = \min_{c,a} \{ c + \beta [1 - p(a)] C(V^u) \}$$` | The first-order necessary condition for the maximum problem on the right side of equation (5 . 2 . 2) is | tagged_wrong_chapter |  | 163 |
| 4 | 4.7.2 | `$$c = u^{-1} \{ \max(0, V + a - \beta [p(a) V^e + [1 - p(a)] V^u]) \}$$` | which implies the feedback rule for u : | tagged_wrong_chapter |  | 163 |
| 5 | 5.2.5 | `$$F = (Q + B'PB)^{-1} B'PA$$` | which implies the feedback rule for u : | tagged |  | 163 |
| 6 | 5.2.6 | `$$P = R + A'PA - A'PB(Q + B'PB)^{-1}B'PA$$` | Substituting the optimizer (5 . 2 . 4) into the right side of equation (5 . 2 . 2) and rearranging gives | tagged |  | 163 |
| 7 | — | `$$a = \max \left\{ 0, \frac{\log[r/(1-r)]}{\left(\cdot\right)} \right\}$$` | In exercise 5.1 , you are asked to derive the Riccati equation for the case where the return function is modified to | untagged_plausible |  | 164 |

## Section 5.2.1: Value function iteration

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 8 | 4.7.3 | `$$a = \max \left\{ 0, \frac{\log \|c \beta (V^e - V^u)\|}{r} \right\}$$` | Under particular conditions to be discussed in section 5.4.1 about stability, equation (5 . 2 . 6) has a unique positive | tagged_wrong_chapter |  | 164 |
| 9 | 5.2.7b | `$$F_{j+1} = (Q + B'P_jB)^{-1} B'P_jA$$` | starting from P 0 = 0. The policy function associated with P j is | tagged |  | 164 |

## Section 5.2.2: Discounted linear regulator problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 10 | 5.2.8 | `$$-\sum_{t=0}^{\infty} \beta^t (x'_t R x_t + u'_t Q u_t), \quad 0 < \beta < 1$$` | Optimal linear regulator objective: | tagged |  | 164 |
| 11 | 5.2.9 | `$$P_{j+1} = R + \beta A'P_jA - \beta^2 A'P_jB(Q + \beta B'P_jB)^{-1}B'P_jA$$` | Riccati equation (matrix): | tagged |  | 164 |

## Section 5.2.3: Policy improvement algorithm

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 12 | — | `$$T_n(x) = \cos\left(n \cos^{-1} x\right)$$` | The policy improvement algorithm can be applied to solve the discounted optimal linear regulator problem. We discussed a | untagged_plausible |  | 165 |
| 13 | — | `$$C_n(x) = c_0 + \sum_{j=1}^{n} c_j T_j(x)$$` | The policy improvement algorithm can be applied to solve the discounted optimal linear regulator problem. We discussed a | untagged_plausible |  | 165 |
| 14 | — | `$$x_k = \cos\left(\frac{2k-1}{2m}\right), \quad k = 1, \ldots, m$$` | The first equation pins down the matrix for the quadratic form in the value function associated with using a fixed rule  | untagged_plausible |  | 165 |

## Section 5.3: The stochastic optimal linear regulator problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 15 | — | `$$\hat{C}_i(V^u) \approx c_i + \beta[1 - p(a_i)] C(V^u)$$` | The stochastic discounted linear optimal regulator problem is to choose a decision rule for u t to maximize | untagged_plausible |  | 166 |
| 16 | — | `$$V^u = V^{\min} = V_{\min}$$` | subject to x 0 given, and the law of motion | untagged_plausible |  | 166 |
| 17 | — | `$$C_i(V^r) = c + \beta [1 - p(a)] C_i(V^u)$$` | where /epsilon1 t +1 is an ( n × 1) vector of random variables that is independently and identically distributed accordi | untagged_plausible |  | 166 |
| 18 | — | `$$C_{i+1}(V_m^r) = \min_{V} C_i(V_m)$$` | The value function for this problem is | untagged_plausible |  | 166 |
| 19 | 5.3.5 | `$$d = \beta(1-\beta)^{-1} \operatorname{trace}(PCC')$$` | Optimal policy (linear feedback rule): | tagged |  | 166 |
| 20 | 5.3.6 | `$$F = \beta(Q + \beta B'PB)^{-1} B'PA$$` | Optimal policy (linear feedback rule): | tagged |  | 166 |
| 21 | — | `$$v(x) = \max_u \left\{ -x'Rx - u'Qu - \beta E\left[(Ax + Bu + C\epsilon)' P(Ax + Bu + C\epsilon)\right] - \beta d \rig...$$` | Proof: Substitute guess (5 . 3 . 4) into the Bellman equation to obtain | untagged_plausible |  | 166 |
| 22 | — | `$$\sum_{t=0}^{\infty} \beta^t \left[x_t' R x_t + u_t' Q u_t\right], \quad 0 < \beta < 1$$` | Optimal linear regulator objective: | untagged_plausible |  | 167 |
| 23 | — | `$$x_{t+1} = A x_t + B u_t$$` | Evaluating the expectations inside the braces and using E/epsilon1 \| x = 0 gives | untagged_plausible |  | 167 |
| 24 | — | `$$E \epsilon_t \epsilon_t' = I$$` | The first-order condition for u is | untagged_plausible |  | 167 |
| 25 | — | `$$\sum_{t=0}^{\infty} \beta^t \left[x_t' R x_t + u_t' Q u_t\right], \quad 0 < \beta < 1$$` | Optimal linear regulator objective: | untagged_plausible |  | 167 |
| 26 | — | `$$x_{t+1} = A x_t + B u_t$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 167 |

## Section 5.4: Shadow prices in the linear regulator

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 27 | — | `$$-E_0 \sum_{t=0}^{\infty} \beta^t \left[x_t' R x_t + u_t' Q u_t\right], \quad 0 < \beta < 1$$` | Optimal linear regulator objective: | untagged_plausible |  | 168 |
| 28 | — | `$$x_{t+1} = A x_t + B u_t + C \epsilon_{t+1}$$` | where 2 µ t +1 is a vector of Lagrange multipliers. The first-order necessary conditions for an optimum with respect to  | untagged_plausible |  | 168 |

## Section 5.4.1: Stability

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 29 | — | `$$P_{j+1} = R + A' P_j A - A' P_j B (Q + B' P_j B)^{-1} B' P_j A$$` | Under assumption A.2, R is similar to a triangular matrix R ∗ : | untagged_plausible |  | 170 |

## Section 5.5: ALagrangian formulation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 30 | — | `$$P_j = R + F_j' Q F_j + \beta (A - B F_j)' P_j (A - B F_j)$$` | For the undiscounted optimal linear regulator problem, form the Lagrangian | untagged_plausible |  | 171 |
| 31 | — | `$$F_{j+1} = \beta (Q + \beta B' P_j B)^{-1} B' P_j A$$` | Optimal policy (linear feedback rule): | untagged_plausible |  | 171 |
| 32 | — | `$$P_j = \sum_{k=0}^{\infty} \beta^k (A - BF)^{k'} (R + F'QF)(A - BF)^k$$` | Define µ 0 to be the vector of shadow prices of x 0 and apply an envelope condition to (5 . 5 . 1) to deduce that | untagged_plausible |  | 171 |
| 33 | 5.2.10 | `$$P_j = R + F_j' Q F_j + \beta (A - BF_j)' P_j (A - BF_j)$$` | which is a time t = 0 counterpart to the second equation of system (5 . 5 . 1). Recall from the second equation of (5 .  | tagged |  | 171 |
| 34 | — | `$$-E_0 \sum_{t=0}^{\infty} \beta^t \left[x_t' R x_t + u_t' Q u_t\right], \quad 0 < \beta < 1$$` | Optimal linear regulator objective: | untagged_plausible |  | 172 |
| 35 | — | `$$x_{t+1} = A x_t + B u_t + C \epsilon_{t+1}, \quad t \geq 0$$` | When L is of full rank (i.e., when A is of full rank), we can write this system as where | untagged_plausible |  | 172 |
| 36 | — | `$$E \epsilon_t \epsilon_t' = I$$` | We seek to solve the difference equation system (5 . 5 . 3) for a sequence { x t } ∞ t =0 that satisfies the initial con | untagged_plausible |  | 172 |
| 37 | — | `$$v(x) = -x' P x - d$$` | Definition: A matrix M is called symplectic if | untagged_plausible |  | 172 |
| 38 | — | `$$d = \beta(1-\beta)^{-1} \operatorname{trace}(PCC')$$` | Optimal policy (linear feedback rule): | untagged_suspect |  | 172 |
| 39 | — | `$$F = \beta (Q + \beta B' P B)^{-1} B' P A$$` | Optimal policy (linear feedback rule): | untagged_plausible |  | 172 |
| 40 | — | `$$v(x) = \max_{u} \left\{ -x'Rx - u'Qu - \beta E\left[(Ax + Bu + C\epsilon)'P(Ax + Bu + C\epsilon)\right] - \beta d \ri...$$` | Write equation (5 . 5 . 3) as | untagged_plausible |  | 173 |
| 41 | — | `$$+ x'A'PAx + u'B'PBu + x'A'PBu$$` | where y t = ( x t µ t ) . Consider the following triangularization of M | untagged_suspect |  | 173 |
| 42 | — | `$$+ \beta u'B'PAx + \beta E\epsilon' C'PCe = \beta d$$` | where each block on the right side is ( n × n ), where V is nonsingular, and where W 22 has all its eigenvalues exceedin | untagged_plausible |  | 173 |
| 43 | — | `$$P = R + \beta A' P A - \beta^2 A' P B (Q + \beta B' P B)^{-1} B' P A$$` | Riccati equation (matrix): | untagged_plausible | [VIZ: Riccati Convergence] | 173 |
| 44 | — | `$$d = \beta(1-\beta)^{-1} \operatorname{trace}(PCC')$$` | Optimal policy (linear feedback rule): | untagged_suspect |  | 173 |
| 45 | — | `$$v(x) = \max_u \left\{ -x'Rx - u'Qu - \beta E \left[ x'A'PAx + x'A'PBu \right. \right$$` | Write equation (5 . 5 . 9) as | untagged_plausible |  | 173 |
| 46 | — | `$$\left. \left. + u'B'PAx + u'B'PBu + x'A'PCs \right. \right$$` | where y ∗ t = V -1 y t , and in particular where | untagged_suspect |  | 173 |
| 47 | — | `$$-x'_{t} P x_t = V(x_t)$$` | Because W 22 is an unstable matrix, unless y ∗ 20 = 0, y ∗ t will diverge. Let V ij denote the ( i, j ) piece of the par | untagged_plausible |  | 174 |
| 48 | — | `$$-x'P x = \min_{u_t, x_{t+1}} \max_{x_{t+1}} \left\{ -x'Rx - u'Qu - x'_{t+1}Px_{t+1} \right\}$$` | Because W 22 is an unstable matrix, unless y ∗ 20 = 0, y ∗ t will diverge. Let V ij denote the ( i, j ) piece of the par | untagged_plausible |  | 174 |
| 49 | — | `$$2Q_u + 2B'Px_{t+1} = 0$$` | This equation replicates itself over time in the sense that it implies | untagged_plausible |  | 174 |
| 50 | — | `$$2Px_{t+1} - 2\mu_{t+1} = 0$$` | So we can write and | untagged_suspect |  | 174 |
| 51 | — | `$$-x'_{t} P x_t = \min \max_{x_{t+1}} \left\{-x'Rx - u'Qu\right\}$$` | So we can write and | untagged_plausible |  | 174 |
| 52 | — | `$$F = \beta (Q + \beta B'PB)^{-1} B'PA$$` | Optimal policy (linear feedback rule): | untagged_plausible |  | 174 |
| 53 | — | `$$-x_t' P x_t = V(x_t) = \min_{u_t} \max_{\mu_{t+1}} -\left\{ x_t' R x_t + u_t' Q u_t + x_{t+1}' P x_{t+1} + 2\mu_{t+1}...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 174 |
| 54 | — | `$$2Qu_t + 2B'\mu_{t+1} = 0$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 174 |
| 55 | 5.4.1 | `$$2Px_{t+1} - 2\mu_{t+1} = 0$$` | However, we know from equations (5 . 4 . 1) that µ t = Px t , where P occurs in the matrix that solves the Riccati equat | tagged |  | 174 |

## Section 5.6: The Kalman filter again

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 56 | — | `$$x_{t+1} = (A - BF)x_t$$` | We briefly remind the reader that the setting for the Kalman filter is the following linear state-space system. 14 Given | untagged_plausible |  | 175 |
| 57 | — | `$$x_{t+1} = D\Lambda D^{-1} x_t$$` | We briefly remind the reader that the setting for the Kalman filter is the following linear state-space system. 14 Given | untagged_plausible |  | 175 |
| 58 | — | `$$x_{t+1} = D A D^{-1} x_t$$` | where x t is an ( n × 1) state vector, w t is an i.i.d. sequence Gaussian vector with Ew t w ′ t = I , and v t is an i.i | untagged_plausible |  | 175 |
| 59 | — | `$$R = T^{-1} \begin{pmatrix} R_{11} & 0 \\ 0 & R_{22} \end{pmatrix} T$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 176 |
| 60 | — | `$$\bar{x}_t = T_1 x_t, \quad \bar{x}_t = \begin{pmatrix} T_1 \\ T_2 \end{pmatrix} x_t$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 176 |
| 61 | — | `$$\sum_{t=0}^{\infty} x_t' R x_t \to \infty$$` | Optimal linear regulator objective: | untagged_plausible |  | 176 |
| 62 | — | `$$R = T' \begin{pmatrix} R_{11} & 0 \\ 0 & 0 \end{pmatrix} T$$` | Here Σ t = E ( x t -ˆ x t )( x t -ˆ x t ) ′ , and K t is called the Kalman gain . Sometimes the Kalman filter is written | untagged_plausible |  | 176 |
| 63 | — | `$$x_t' R x_t = x_t^{1\prime} R_{11} x_t^1$$` | where a t ≡ y t -G ˆ x t ≡ y t -E [ y t \| y t -1 ] . The random vector a t is called the innovation in y t , being the p | untagged_plausible |  | 176 |

## Section 5.7: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 64 | — | `$$A'VA + C = V$$` | /negationslash | untagged_plausible |  | 177 |
| 65 | — | `$$A'VD + C = V$$` | to be solved for V is called a discrete Lyapunov equation , and its generalization | untagged_plausible |  | 177 |
| 66 | — | `$$-\sum_{t=0}^{\infty} \beta^t \left\{ x_t' R x_t + u_t' Q u_t + 2 u_t' H x_t \right\}$$` | Optimal linear regulator objective: | untagged_plausible |  | 178 |
| 67 | — | `$$x_{t+1} = A x_t + B u_t$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 178 |
| 68 | — | `$$u_t = -(Q + \beta B'PB)^{-1}(\beta B'PA + H') x_t$$` | Optimal policy (linear feedback rule): | untagged_plausible |  | 178 |
| 69 | 1 | `$$P = R + \beta A'PA - (\beta A'PB + H')(Q + \beta B'PB)^{-1}(\beta B'PA + H)$$` | where P solves the algebraic matrix Riccati equation | tagged |  | 178 |
| 70 | — | `$$-\sum_{t=0}^{\infty} \beta^t \left\{ (c_t - b)^2 + \gamma i_t^2 \right\}$$` | Optimal linear regulator objective: | untagged_plausible |  | 178 |
| 71 | — | `$$\begin{aligned} c_t + i_t &= r a_t + y_t \\ a_{t+1} &= a_t + i_t \\ y_{t+1} &= \rho_1 y_t + \rho_2 y_{t-1} \end{aligned}$$` | Exercise 5.3 A household chooses { c t , a t +1 } ∞ t =0 to maximize | untagged_plausible |  | 178 |
| 72 | — | `$$-\sum_{t=0}^{\infty} \beta^t \left\{ (s_t - b)^2 + \gamma i_t^2 \right\}$$` | Optimal linear regulator objective: | untagged_plausible |  | 179 |
| 73 | — | `$$\begin{aligned} s_t &= \lambda h_t + \pi x_t \\ h_{t+1} &= \delta h_t + \theta x_t \end{aligned}$$` | Here s t measures consumption services that are produced by durables or habits according to | untagged_plausible |  | 179 |
| 74 | — | `$$y_{t+1} = \rho_1 y_t + \rho_2 y_{t-1} + \sigma_e e_{t+1}$$` | 5. Exercise 5.5 A household's labor income follows the stochastic process | untagged_plausible |  | 179 |
| 75 | 1 | `$$E \sum_{t=0}^{\infty} \beta^t \left[ y_t, y^t, w^t \right]$$` | Optimal linear regulator objective: | tagged |  | 180 |
| 76 | — | `$$d_{t+1} = \mu_0 + \mu_1 d_t + \mu_2 d_{t-1} + \sigma_d e_{t+1}$$` | For t ≥ 0, the endowment for a one-good economy d t is governed by the second order stochastic difference equation | untagged_plausible |  | 180 |
| 77 | 1 | `$$v_0 = E_0 \sum_{t=0}^{\infty} \kappa_t d_t$$` | Optimal linear regulator objective: | tagged |  | 180 |
| 78 | 1 | `$$M_t / p_t = \gamma_1 - \gamma_2 p_{t+1} / p_t$$` | The demand for currency in a small country is described by | tagged |  | 180 |
| 79 | 2 | `$$(M_t - M_{t-1}) / p_t = g$$` | Speaking of Cagan, the government is running a permanent real deficit of g per period, measured in goods, all of which i | tagged |  | 181 |
| 80 | 1 | `$$g_t = g_{Tt} + g_{Pt}$$` | Exercise 5.8 A government faces an exogenous stream of government expenditures { g t } that it must finance. Total gover | tagged |  | 182 |
| 81 | 2 | `$$\begin{aligned} g_{Tt+1} &= g_{Tt} + C_1 \epsilon_{1,t+1} \\ g_{Pt+1} &= (1 - \rho) \mu_P + \rho \, g_{Pt} + C_2 \eps...$$` | where g Tt is transitory expenditures and g Pt is permanent expenditures. At the beginning of period t , the government  | tagged |  | 182 |
| 82 | 3 | `$$E \sum_{t=0}^{\infty} \beta^t W(T_t), \quad \beta \in (0,1)$$` | Optimal linear regulator objective: | tagged |  | 182 |
| 83 | 4 | `$$g_t + q \, b_{t+1} = T_t + b_t$$` | The government can purchase or issue one-period risk-free loans at a constant price q . Therefore, it faces a sequence o | tagged |  | 182 |
| 84 | — | `$$\lim_{t \to +\infty} \beta^t W'(T_t) b_{t+1} = 0$$` | Optimal linear regulator objective: | untagged_plausible |  | 182 |
| 85 | — | `$$\tilde{b}_t = b_t + c_3 w_{3t+1}$$` | - e. Now suppose that in addition to his observations on [ T t , g t ], the economist gets an error-ridden time series o | untagged_plausible |  | 183 |
| 86 | — | `$$-\hat{E}_0 \sum_{t=0}^{\infty} \beta^t \left[ (c_t - b_t)^2 + e \, i_t^2 \right]$$` | Optimal linear regulator objective: | untagged_plausible |  | 183 |
| 87 | — | `$$\begin{aligned} c_t + i_t &= r k_t + d_t \\ k_{t+1} &= (1 - \delta) k_t + i_t \end{aligned}$$` | subject to the technology | untagged_plausible |  | 183 |
| 88 | — | `$$\begin{bmatrix} k_t \\ d_t \end{bmatrix} \sim \mathcal{N}(\mu_0, \Sigma_0)$$` | subject to the technology | untagged_suspect |  | 183 |
| 89 | — | `$$\begin{aligned} b_{t+1} &= \mu_b (1 - \rho_b) + \rho_b \, b_t + \sigma_b \, e_{b,t+1} \\ d_{t+1} &= \mu_d (1 - \rho_d...$$` | the laws of motion for the exogenous shock processes | untagged_plausible |  | 184 |
| 90 | — | `$$\begin{bmatrix} k_t \\ d_t \end{bmatrix} \sim \mathcal{N}(\mu_0, \Sigma_0)$$` | the laws of motion for the exogenous shock processes | untagged_suspect |  | 184 |
| 91 | — | `$$-\hat{E}_0 \sum_{t=0}^{\infty} \beta^t \left\{ (c_t - b)^2 + \hat{\delta} \, e_t^2 \right\}, \quad \beta \in (0,1)$$` | Optimal linear regulator objective: | untagged_plausible |  | 184 |
| 92 | — | `$$\begin{aligned} k_{t+1} &= R(k_t + y_t - c_t) \\ y_{t+1} &= (1 - \rho_1 - \rho_2) \mu_y + \rho_1 y_t + \rho_2 y_{t-1}...$$` | - Part II. An econometrician observes a time series { c t , i t } T t =0 for the economy described in part I. (This econ | untagged_plausible |  | 184 |
| 93 | 1 | `$$-\hat{E}_0 \sum_{t=0}^{\infty} \beta^t (c_t - b)^2$$` | Optimal linear regulator objective: | tagged |  | 185 |
| 94 | — | `$$\begin{aligned} k_{t+1} &= R(k_t + y_t - c_t) \\ y_{t+1} &= (1 - \rho_1 - \rho_2) \mu_y + \rho_1 y_t + \rho_2 y_{t-1}...$$` | where β ∈ (0 , 1) and | untagged_plausible |  | 185 |
| 95 | 1 | `$$\sum_{t=0}^{\infty} \beta^t R_t$$` | Optimal linear regulator objective: | tagged |  | 185 |
| 96 | 2 | `$$R_t = p_t y_t - \hat{d}(y_{t+1} - y_t)^2$$` | [NEEDS DESCRIPTION] | tagged |  | 185 |
| 97 | 3 | `$$p_t = A_0 - A_1 Y_t$$` | subject to y 0 being a given initial condition. Here β ∈ (0 , 1) is a discount factor, and d &gt; 0 measures a cost of a | tagged |  | 185 |
| 98 | 4 | `$$Y_{t+1} = H_0 + H_1 Y_t$$` | where A 0 &gt; 0 , A 1 &gt; 0 and Y t is the market-wide level of output, being the sum of output of n identical firms.  | tagged |  | 186 |
| 99 | 1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t R_t$$` | Optimal linear regulator objective: | tagged |  | 186 |
| 100 | 2 | `$$R_t = p_t y_t - \hat{d}(y_{t+1} - y_t)^2$$` | where E 0 denotes a mathematical expectation conditional on time 0 information, | tagged |  | 186 |
| 101 | 3 | `$$p_t = A_0 - A_1 Y_t + u_t$$` | subject to y 0 being a given initial condition. Here β ∈ (0 , 1) is a discount factor, and d &gt; 0 measures a cost of a | tagged |  | 186 |
| 102 | 4 | `$$u_{t+1} = \rho u_t + \sigma_e e_{t+1}$$` | where A 0 &gt; 0 , A 1 &gt; 0 and Y t is the market-wide level of output, being the sum of output of n identical firms.  | tagged |  | 186 |
| 103 | 5 | `$$Y_{t+1} = H_0 + H_1 Y_t + H_2 u_t$$` | where /epsilon1 t +1 is an i.i.d. scalar process with /epsilon1 t +1 ∼ N (0 , 1) and \| ρ \| &lt; 1. The firm believes tha | tagged |  | 186 |
| 104 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t \left\{ -\hat{\delta}(c_t - b)^2 - \hat{\delta} e \, a_t^2 \right\}, \quad \beta \in ...$$` | Optimal linear regulator objective: | untagged_plausible |  | 187 |
| 105 | — | `$$\begin{aligned} a_{t+1} + c_t &= R a_t + y_t \\ y_{t+1} &= (1 - \rho_1 - \rho_2) \mu_y + \rho_1 y_t + \rho_2 y_{t-1} ...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 187 |
| 106 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t \left\{ -\hat{\delta}(c_t - b)^2 - \hat{\delta} e \, a_t^2 \right\}, \quad \beta \in ...$$` | Optimal linear regulator objective: | untagged_plausible |  | 187 |
| 107 | — | `$$\begin{aligned} a_{t+1} + c_t &= R a_t + y_t \\ y_{t+1} &= (1 - \rho_1 - \rho_2) \mu_y + \rho_1 y_t + \rho_2 y_{t-1} ...$$` | A household chooses a process { c t , a t +1 } ∞ t =0 to maximize | untagged_plausible |  | 187 |
| 108 | — | `$$a_{t+1} + c_t = R a_t + y_t$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 188 |
| 109 | — | `$$y_{t+1} = (1 - \rho_1 - \rho_2) \mu_y + \rho_1 y_t + \rho_2 y_{t-1} + \sigma_y e_{t+1}$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 188 |
| 110 | — | `$$A - BF$$` | [NEEDS DESCRIPTION] | untagged_suspect |  | 188 |

## Flagged for Review (11 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 163–164, 172–174, 183–184, 188

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 163,164,172,173,174,183,184,188
```
