# Chapter 20: Two Ramsey Problems Revisited

**Lines**: 20409–20706 | **Pages**: 880–892 | **Equations**: 3 tagged, 33 untagged plausible, 1 untagged suspect, 1 tagged wrong chapter | **Viz keys**: 0


## Section 20.2: The Lucas-Stokey economy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 20.2.1 | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t(s^t)\, u(c_t(s^t), \ell_t(s^t))$$` | We begin with the Lucas-Stokey (1983) economy. Throughout this chapter we assume that s is governed by a finite state Ma | tagged |  | 0 |
| 2 | 20.2.2 | `$$c_t(s^t) + g_t(s_t) = n_t(s^t)$$` | Lucas-Stokey state variable (scaled government debt): | tagged |  | 0 |
| 3 | — | `$$y_t = \begin{bmatrix} z_t \\ x_t \end{bmatrix}$$` | The government faces a sequence of budget constraints whose time t ≥ 0 component is | untagged_plausible |  | 880 |
| 4 | — | `$$r(y, u) = y^\prime R y + u^\prime Q u$$` | where the technology pins down the pre-tax wage rate to unity, p t +1 ( s t +1 \| s t ) is the competitive equilibrium pr | untagged_plausible |  | 880 |
| 5 | — | `$$-\sum_{t=0}^{\infty} \beta^t r(y_t, u_t)$$` | First-order conditions for the household's problem imply | untagged_suspect |  | 880 |
| 6 | — | `$$\begin{bmatrix} I & 0 \\ G_{21} & G_{22} \end{bmatrix} \begin{bmatrix} z_{t+1} \\ x_{t+1} \end{bmatrix} = \begin{bmat...$$` | First-order conditions for the household's problem imply | untagged_plausible |  | 880 |
| 7 | — | `$$\begin{bmatrix} z_{t+1} \\ x_{t+1} \end{bmatrix} = \begin{bmatrix} A_{11} & A_{12} \\ A_{21} & A_{22} \end{bmatrix} \...$$` | The single implementability condition constraining the Ramsey planner's choice of an allocation, equation (16 . 12 . 2), | untagged_plausible |  | 880 |

## Section 20.2.1: Finding the state is an art

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 8 | — | `$$x_t = \phi_0 z_t + \phi_1 x_{t+1} + \phi_0 x_{t+1}$$` | Define the level of government debt scaled by the marginal utility of consumption today as | untagged_plausible |  | 881 |
| 9 | — | `$$x_t = -\phi_{22}^{-1} \phi_{21} z_t$$` | Substituting from (20 . 2 . 5), (20 . 2 . 6), and the feasibility condition (20 . 2 . 2) into (20 . 2 . 4) gives | untagged_plausible |  | 881 |

## Section 20.2.4: Subproblem 1: Continuation Ramsey problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 10 | — | `$$\vec{a}_t = [a_t, a_{t+1}, \ldots]$$` | After s t has been realized at time t ≥ 1, the state variables confronting the time t continuation Ramsey planner are (  | untagged_plausible |  | 882 |
| 11 | 20.2.10 | `$$x = u_c [n - g(s)] - u_\ell\, n + \beta \sum_{s' \in S} \Pi(s'\|s)\, x'(s')$$` | where maximization over n and the S elements of x ′ ( s ′ ) is subject to the single implementability condition | tagged |  | 882 |
| 12 | — | `$$\Omega(y_0) = \{(\tilde{y}_t, \tilde{u}_0) : y_{t+1} = Ay_t + Bu_t,\; \forall t \geq 0\}$$` | and one x ′ ( s ′ ) for each s ′ ∈ S . Associated with a value function V ( x, s ) that solves Bellman equation (20 . 2  | untagged_plausible |  | 883 |

## Section 20.2.5: Subproblem 2: Ramsey problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 13 | — | `$$v(y_0) = \max_{(\tilde{y}_t, \tilde{u}_0) \in \Omega(y_0)} -\sum_{t=0}^{\infty} \beta^t r(y_t, u_t)$$` | Let W ( b, s ) be the value of a Ramsey plan at time 0 at b 0 = b and s 0 = s . Let x ′ ( s 1 ) be the value of x next p | untagged_plausible |  | 883 |
| 14 | — | `$$w(z_0) = \max_{z_0} v(y_0)$$` | where maximization over n 0 and the S elements of x ′ ( s 1 ) is subject to the time 0 implementability condition | untagged_plausible |  | 883 |
| 15 | — | `$$\Omega(y_0) = \{ (\vec{y}_1, \vec{u}_0) : y_{t+1} = Ay_t + Bu_t, \; \forall t \geq 0 \}$$` | coming from constraint (16 . 12 . 11) at time 0. Associated with a value function W ( b 0 , s 0 ) that solves Bellman eq | untagged_plausible |  | 883 |

## Section 20.2.6: First-order conditions

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 16 | — | `$$v(y) = \max_{u,\, y^*} \{-r(y, u) + \beta v(y^*)\}$$` | Attach a Lagrange multiplier Φ 1 to constraint (20 . 2 . 10) and a Lagrange multiplier Φ 0 to constraint (20 . 2 . 13).  | untagged_plausible |  | 884 |
| 17 | — | `$$y^* = Ay + Bu$$` | for x ′ ( s ′ ) , s ′ ∈ S , and | untagged_plausible |  | 884 |
| 18 | — | `$$-y^\prime P y = \max_{u,\, y^*} \{-y^\prime R y - u^\prime Q u - \beta y^{*\prime} P y^*\}$$` | for n . Given Φ 1 , equation (20 . 2 . 16) is one equation to be solved for n as a function of s (or of g ( s )). Equati | untagged_plausible |  | 884 |
| 19 | — | `$$P = R + \beta A^\prime P A - \beta^2 A^\prime P B (Q + \beta B^\prime P B)^{-1} B^\prime P A$$` | For the time 0 problem on the right side of the Ramsey planner's Bellman equation (20 . 2 . 12), the first-order conditi | untagged_plausible |  | 884 |
| 20 | — | `$$u_0 = -F y_0$$` | For the time 0 problem on the right side of the Ramsey planner's Bellman equation (20 . 2 . 12), the first-order conditi | untagged_plausible |  | 884 |

## Section 20.2.7: State variable degeneracy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 21 | — | `$$u_0 = -F y_0$$` | Equations (20 . 2 . 17) and (20 . 2 . 18) imply that | untagged_plausible |  | 885 |
| 22 | — | `$$F = \beta(Q + \beta B^\prime P B)^{-1} B^\prime P A$$` | Equations (20 . 2 . 17) and (20 . 2 . 18) imply that | untagged_plausible |  | 885 |

## Section 20.3.1: Recasting state variables

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 23 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t \{p_t(q_t - s_t)\}, \quad \beta \in (0,1)$$` | In the AMSS setting, the government faces a sequence of budget constraints | untagged_plausible |  | 887 |
| 24 | — | `$$i_t = E_t \beta_{t+1} - c^{-1}(q_{t+1} - d) - c^{-1}\beta(A_0 \hat{q}_{t+1} - d)$$` | where R t ( s t ) is the gross risk-free rate of interest between t and t +1 at history s t and T t ( s t ) are nonnegat | untagged_plausible |  | 887 |
| 25 | — | `$$\tilde{I}_t = \bar{q}_{t+1} - \bar{q}_t - \tfrac{1}{\beta}(A_0 \hat{q}_{t+1} - d) - c^{-1}\beta A_1 \hat{q}_{t+1} + c...$$` | As we saw in section 16.15, the household's first-order conditions are u c ( s t ) = βR t ( s t ) E t u c ( s t +1 ) and | untagged_plausible |  | 887 |
| 26 | — | `$$q_{t+1} = \lambda q_t + k_1 \sum_{j=0}^{\infty}(\beta\lambda)^j E_t[A_0 q_{t+j}] + k_2 \sum_{j=0}^{\infty}(\beta\lamb...$$` | As we saw in section 16.15, the household's first-order conditions are u c ( s t ) = βR t ( s t ) E t u c ( s t +1 ) and | untagged_plausible |  | 887 |
| 27 | — | `$$\phi_{t+1} = \lambda q_t + k_1 \sum_{j=0}^{\infty}(\beta\lambda)^j E_t[A_0 q_{t+j}] + k_2 \sum_{j=0}^{\infty}(\beta\l...$$` | For the purpose of posing a recursive version of the Ramsey problem, define | untagged_plausible |  | 887 |
| 28 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t \{p_t(q_t - s_t)\}, \quad \beta \in (0,1)$$` | and represent household budget constraint (20 . 3 . 3) at time t , history s t as | untagged_plausible |  | 887 |

## Section 20.3.2: Measurability constraints

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 29 | — | `$$\begin{bmatrix} 1 & 0 & 0 & 0 & 0 \\ 0 & \rho & 0 & 0 & 0 \\ 0 & 1 & 0 & 1 & 0 \\ 0 & 0 & 0 & 1 & 1 \\ A_0 & -d & 1 &...$$` | Write equation (20 . 3 . 2) as | untagged_plausible |  | 888 |

## Section 20.3.3: Bellman equations

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 30 | — | `$$y_{t+1} = A y_t + B u_t$$` | For t ≥ 1, the value function for a continuation Ramsey planner satisfies the Bellman equation | untagged_plausible |  | 888 |
| 31 | 19.5.6 | `$$\begin{bmatrix} 1 & 0 & 0 & 0 & 0 \\ 0 & 1 & 0 & 0 & 0 \\ 0 & 0 & 1 & 0 & 0 \\ 0 & 0 & 0 & 1 & 0 \\ A_0 - d & 1 & -A_...$$` | subject to the following collection of implementability constraints, one for each s ∈ S : | tagged_wrong_chapter |  | 888 |
| 32 | — | `$$\max_{\{u_t\}} -\sum_{t=0}^{\infty} \beta^t \left\{ p_t Q_t - c Q_t \right\}$$` | Ramsey planner takes ( b 0 , s 0 ) as given and chooses ( n 0 , x 0 ). The Bellman equation for the time t = 0 Ramsey pl | untagged_plausible |  | 889 |
| 33 | — | `$$\max_{\{u_t\}} \sum_{t=0}^{\infty} \beta^t \left\{ y_t^\prime R y_t + u_t^\prime Q u_t \right\}$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 889 |

## Section 20.3.4: Martingale replaces state-variable degeneracy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 34 | — | `$$R = -\begin{bmatrix} 0 & 0 & \frac{A_0 - d}{2} & 0 & 0 \\ 0 & 0 & \frac{1}{2} & -A_1 & -\frac{.5g}{2} & 0 \\ 0 & 0 & ...$$` | Let µ ( s )Π( s \| s -) be a Lagrange multiplier on constraint (20 . 3 . 8) for state s . The continuation Ramsey planner | untagged_plausible |  | 889 |
| 35 | — | `$$Q = \frac{c}{2}$$` | Applying the envelope theorem to Bellman equation (20 . 3 . 7) gives | untagged_plausible |  | 889 |
| 36 | — | `$$y_0' = \begin{bmatrix} 1 & v_1 & Q_t & \tilde{v}_t \end{bmatrix} \text{ and } x_t = i_t$$` | Equations (20 . 3 . 11) and (20 . 3 . 12) imply that | untagged_plausible |  | 889 |
| 37 | — | `$$\max_{\{i_t, p_{t+1}, Q_t = \tilde{v}_{t+1}\}, i_t(v_t)} \sum_{t=0}^{\infty} \beta^t \left\{ p_t Q_t - C_t \right\}$$` | which states that V x ( x, s ) is a 'risk-adjusted martingale', meaning that it is a martingale with respect to the prob | untagged_plausible |  | 889 |
| 38 | — | `$$(1 + \rho(s))(1 - u_l(s)) + \rho(s) n(s) u_{ll}(s) = 0$$` | preferences, u ( c, /lscript ) = c + H ( /lscript ). In this case, V x ( x, s ) ≤ 0 is a non-positive martingale. By the | untagged_plausible |  | 890 |

## Flagged for Review (2 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 880, 888

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 880,888
```
