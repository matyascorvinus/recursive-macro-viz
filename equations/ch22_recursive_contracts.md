# Chapter 22: Equilibrium with Recursive Contracts

**Lines**: 21985–23066 | **Pages**: 955–1007 | **Equations**: 77 tagged, 52 untagged plausible, 4 untagged suspect | **Viz keys**: 0


## Section 22.2: Aclosed system

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 22.2.1a | `$$u(c_t) - u(y_t) + \beta E_t \sum_{j=0}^{\infty} \beta^{j-1} [u(c_{t+j}) - u(y_{t+j})] \geq 0$$` | In this setting, an allocation is said to be sustainable 2 if for all t ≥ 0 and for all histories h t | tagged |  | 956 |
| 2 | 22.2.1b | `$$u(1 - c_t) - u(1 - y_t) + \beta E_t \sum_{j=0}^{\infty} \beta^{j-1} [u(1 - c_{t+j}) - u(1 - y_{t+j})] \geq 0$$` | In this setting, an allocation is said to be sustainable 2 if for all t ≥ 0 and for all histories h t | tagged |  | 956 |
| 3 | 22.2.2a | `$$Q(\Delta) = \max_{\{c_t\}} E_{-1} \sum_{t=0}^{\infty} \beta^t \ [u(1 - c_t) - u(1 - y_t)]$$` | [NEEDS DESCRIPTION] | tagged |  | 956 |
| 4 | 22.2.2b | `$$\{c_t\} \in \Gamma$$` | [NEEDS DESCRIPTION] | tagged |  | 956 |
| 5 | 22.2.2c | `$$E_{-1} \sum_{t=0}^{\infty} \beta^t \ [u(c_t) - u(y_t)] \geq \Delta$$` | [NEEDS DESCRIPTION] | tagged |  | 956 |

## Section 22.3: Recursive formulation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 6 | 22.3.1a | `$$Q_s(x) = \max_{c, \{\chi_j\}_{j=1}^S} \left\{ u(1 - c) - u(1 - \overline{y}_s) + \beta \sum_{j=1}^{S} \Pi_j Q_j(\chi_...$$` | We choose to study Kocherlakota's model using the approach proposed by Thomas and Worrall. 3 Thomas and Worrall (1988) f | tagged |  | 957 |
| 7 | 22.3.1b | `$$u(c) - u(\overline{y}_s) + \beta \sum_{j=1}^{S} \Pi_j \chi_j \geq x$$` | [NEEDS DESCRIPTION] | tagged |  | 957 |
| 8 | 22.3.1c | `$$\chi_j \geq 0, \qquad j = 1, \ldots, S;$$` | [NEEDS DESCRIPTION] | tagged |  | 957 |
| 9 | 22.3.1d | `$$Q_j(\chi_j) \geq 0, \qquad j = 1, \ldots, S;$$` | [NEEDS DESCRIPTION] | tagged |  | 957 |
| 10 | 22.3.1e | `$$c \in [0, 1]$$` | [NEEDS DESCRIPTION] | tagged |  | 957 |
| 11 | 22.3.1f | `$$\chi_j \in [0, \overline{\tau}_j] \text{ for } j = 1, 2, \ldots, S$$` | Thomas and Worrall prove the existence of a compact interval that contains all permissible continuation values χ j : | tagged |  | 958 |
| 12 | 22.3.2 | `$$Q_s(\overline{\tau}_s) = 0$$` | Thomas and Worrall also show that the Pareto-frontier Q j ( · ) is decreasing, strictly concave, and continuously differ | tagged |  | 958 |
| 13 | 22.3.3a | `$$c: \quad -u'(1 - c) + \mu \, u'(c) = 0$$` | Attach Lagrange multipliers µ , β Π j λ j , and β Π j θ j to expressions (22 . 3 . 1 b ), (22 . 3 . 1 c ), and (22 . 3 . | tagged |  | 958 |
| 14 | 22.3.3b | `$$\chi_j: \quad \beta \Pi_j Q'_j(\chi_j) + \mu \beta \Pi_j \lambda_j + \beta \Pi_j \theta_j Q'_j(\chi_j) = 0$$` | Attach Lagrange multipliers µ , β Π j λ j , and β Π j θ j to expressions (22 . 3 . 1 b ), (22 . 3 . 1 c ), and (22 . 3 . | tagged |  | 958 |
| 15 | 22.3.4 | `$$Q'_s(x) = -\mu$$` | By the envelope theorem, | tagged |  | 958 |
| 16 | 22.3.5a | `$$Q'_s(x) = -\frac{u'(1-c)}{u'(c)}$$` | After substituting (22 . 3 . 4) into (22 . 3 . 3 a ) and (22 . 3 . 3 b ), respectively, the optimal choices of c and χ j | tagged |  | 959 |
| 17 | 22.3.5b | `$$Q'_s(x) = (1 + \theta_j) Q'_j(\chi_j) + \lambda_j$$` | After substituting (22 . 3 . 4) into (22 . 3 . 3 a ) and (22 . 3 . 3 b ), respectively, the optimal choices of c and χ j | tagged |  | 959 |

## Section 22.4.1: Consumption dynamics

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 18 | — | `$$Q'_s(0) = -\frac{u'(1 - c_{\!\!\mathit{lo}})}{u'(c_{\!\!\mathit{lo}})} \qquad \text{and} \qquad Q'_s(\overline{\tau}_...$$` | From equation (22 . 3 . 5 a ), the consumption c of a type 1 agent is an increasing function of the promised value x . T | untagged_plausible |  | 959 |
| 19 | 22.4.1 | `$$c = g(Q'_s(x))$$` | Equation (22 . 3 . 5 a ) can be expressed as | tagged |  | 959 |
| 20 | 22.4.2 | `$$g^{-1}(c) = (1 + \theta_j) g^{-1}(c_j) + \lambda_j$$` | where g is a continuously and strictly decreasing function. By substituting the inverse of that function into equation ( | tagged |  | 959 |
| 21 | — | `$$g^{-1}(c) = g^{-1}(c_j) \quad \Longrightarrow \quad c = c_j$$` | 1. Neither participation constraint binds. When λ j = θ j = 0, the consumption dynamics in (22 . 4 . 2) satisfy | untagged_plausible |  | 960 |
| 22 | — | `$$g^{-1}(c) = g^{-1}(c_j) + \lambda_j \quad \Longrightarrow \quad g^{-1}(c) > g^{-1}(c_j) \quad \Longrightarrow \quad c...$$` | 2. The participation constraint of a type 1 person binds ( λ j &gt; 0), but θ j = 0. Thus, condition (22 . 4 . 2) become | untagged_plausible |  | 960 |
| 23 | — | `$$g^{-1}(c) = (1 + \theta_j) g^{-1}(c_j) \quad \Longrightarrow \quad g^{-1}(c) < g^{-1}(c_j) \quad \Longrightarrow \qua...$$` | 3. The participation constraint of a type 2 person binds ( θ j &gt; 0), but λ j = 0. Thus, condition (22 . 4 . 2) become | untagged_plausible |  | 960 |
| 24 | 22.4.3 | `$$c_j = \begin{cases} \underline{c}_j & \text{if } c < \underline{c}_j \quad (\text{p.c. of type 1 binds}), \\ c & \tex...$$` | We can assemble these results to characterize the contract by arguing that when c &lt; c j , the participation constrain | tagged |  | 961 |

## Section 22.4.2: Consumption intervals cannot contain each other

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 25 | 22.4.4 | `$$\overline{y}_k > \overline{y}_j \quad \Longrightarrow \quad \overline{\tau}_k > \overline{\tau}_j \quad \text{and} \q...$$` | We will show that | tagged |  | 961 |
| 26 | 22.4.5 | `$$Q_k(x + u(\overline{y}_k) - u(\overline{y}_j)) = Q_k(x) + u(1 - \overline{y}_j) - u(1 - \overline{y}_k)$$` | As an intermediate step, it is useful to first verify that the following assertion is correct for any k, q = 1 , 2 , . . | tagged |  | 961 |
| 27 | — | `$$Q_k(x + u(\overline{y}_k) - u(\overline{y}_j)) = \max_{c, \{\chi_j\}_{j=1}^S} \left\{ u(1 - c) - u(1 - \overline{y}_k...$$` | After invoking functional equation (22 . 3 . 1), the left side of (22 . 4 . 5) is equal to | untagged_plausible |  | 962 |
| 28 | — | `$$u(c) - u(\overline{y}_k) + \beta \sum_{j=1}^{S} \Pi_j \chi_j \geq x + u(\overline{y}_k) - u(\overline{y}_j)$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 962 |
| 29 | — | `$$Q_k(x) + u(1 - \overline{y}_j) - u(1 - \overline{y}_k)$$` | and (22 . 3 . 1 c ) - (22 . 3 . 1 e ); and the right side of (22 . 4 . 5) is equal to | untagged_suspect |  | 962 |
| 30 | — | `$$= \max_{c, \{\chi_j\}_{j=1}^S} \left\{ u(1 - c) - u(1 - \overline{y}_k) + \beta \sum_{j=1}^{S} \Pi_j Q_j(\chi_j) \rig...$$` | and (22 . 3 . 1 c ) - (22 . 3 . 1 e ); and the right side of (22 . 4 . 5) is equal to | untagged_plausible |  | 962 |
| 31 | — | `$$u(c) - u(\overline{y}_k) + \beta \sum_{j=1}^{S} \Pi_j \chi_j \geq x$$` | subject to and (22 . 3 . 1 c ) - (22 . 3 . 1 e ). We can then verify (22 . 4 . 5). 6 And after differentiating that expr | untagged_plausible |  | 962 |
| 32 | 22.4.6 | `$$Q'_k(x + u(\overline{y}_k) - u(\overline{y}_j)) = Q'_k(x)$$` | subject to and (22 . 3 . 1 c ) - (22 . 3 . 1 e ). We can then verify (22 . 4 . 5). 6 And after differentiating that expr | tagged |  | 962 |
| 33 | 22.4.7 | `$$Q_k(\overline{\tau}_k + u(\overline{y}_k) - u(\overline{y}_j)) = u(1 - \overline{y}_j) - u(1 - \overline{y}_k) > 0$$` | To show that y k &gt; y q implies c k &gt; c q , set x = x q in expression (22 . 4 . 5), | tagged |  | 962 |
| 34 | — | `$$\overline{\tau}_k > \overline{\tau}_j + u(\overline{y}_k) - u(\overline{y}_j) > 0$$` | To show that y k &gt; y q implies c k &gt; c q , set x = x q in expression (22 . 4 . 5), | untagged_suspect |  | 962 |
| 35 | 22.4.8 | `$$Q'_k(\overline{\tau}_k) < Q'_k(\overline{\tau}_k + u(\overline{y}_k) - u(\overline{y}_j)) = Q'_k(\overline{\tau}_j)$$` | So by the strict concavity of Q k ( · ), we have | tagged |  | 963 |
| 36 | — | `$$\overline{\tau}_k = g(Q'_k(\overline{\tau}_k)) > g(Q'_k(\overline{\tau}_j)) = \overline{\tau}_j$$` | where the equality is given by (22 . 4 . 6). Finally, by using function (22 . 4 . 1) and the present finding that Q ′ k  | untagged_plausible |  | 963 |

## Section 22.4.3: Endowments are contained in the consumption intervals

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 37 | 22.4.9 | `$$\overline{y}_s \in [\underline{c}_s, \overline{c}_s] \quad \forall s; \quad \text{and} \quad \overline{y}_1 = \underl...$$` | We will show that | tagged |  | 963 |
| 38 | 22.4.10 | `$$u(1 - \overline{\tau}_s) - u(1 - \overline{y}_s) + \beta \sum_{j=1}^{S} \Pi_j Q_j(\chi_j) = 0$$` | First, we show that y s ≤ c s for all s ; and y S = c S . Let x = x s in the functional equation (22 . 3 . 1), then c =  | tagged |  | 963 |
| 39 | — | `$$Q'_j(\chi_j) \geq Q'_j(\overline{\tau}_j) \geq Q_s(\overline{\tau}_s)$$` | with { χ j } S j =1 being optimally chosen. Since Q j ( χ j ) ≥ 0, it follows immediately that | untagged_plausible |  | 963 |
| 40 | — | `$$Q'_s(\overline{\tau}_S) = (1 + \theta_j) Q'_j(\chi_j) \quad \text{with} \quad \theta_j > 0, \text{ for } j < S; \quad...$$` | To establish strict equality for s = S , we note that | untagged_plausible |  | 963 |
| 41 | — | `$$\beta \sum_{j=1}^{S} \Pi_j Q_j(\overline{\tau}_j) = 0 \quad \Longrightarrow \quad u(1 - \overline{\tau}_S) - u(1 - \o...$$` | where the first weak inequality follows from the fact that all permissible χ j ≤ x j and Q j ( · ) is strictly concave,  | untagged_plausible |  | 963 |
| 42 | — | `$$0 = \chi_s = u(\overline{y}_s) - u(\overline{y}_k) + \beta \sum_{j=1}^{S} \Pi_j \chi_j$$` | which imply χ j = x j for all j . After also invoking the corresponding expression (22 . 4 . 10) for s = S , we can comp | untagged_plausible |  | 964 |

## Section 22.4.4: All consumption intervals are nondegenerate (unless autarky is the only sustainable allocation)

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 43 | — | `$$0 = Q_k(\chi_k) = u(1 - \overline{y}_k) - u(1 - \overline{y}_k) + \beta \sum_{j=1}^{S} \Pi_j Q_j(\chi_j)$$` | Suppose that the consumption interval associated with endowment realization y k is degenerate, i.e., c k = c k = y k . ( | untagged_plausible |  | 964 |
| 44 | — | `$$\Delta \bigg\|_{\underline{c}_0 = \overline{\tau}_S} = \sum_{j=1}^{S} \Pi_j \chi_j \bigg\|_{\chi_j = \overline{\tau}_j}...$$` | Due to the degenerate range of continuation values associated with endowment realization y k , i.e., χ k ∈ { 0 } , it mu | untagged_plausible |  | 964 |

## Section 22.5: Pareto frontier and ex ante division of the gains

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 45 | — | `$$\Delta \bigg\|_{c_0 = \overline{\tau}_j} = \sum_{j=1}^{S} \Pi_j \chi_j \bigg\|_{\chi_j = \overline{\tau}_j} = \Delta_{\...$$` | We have characterized the optimal consumption dynamics of any efficient contract. The consumption intervals { [ c j , c  | untagged_plausible |  | 965 |
| 46 | — | `$$Q(\Delta) \bigg\|_{c_0 = \underline{c}_0} = Q(0) = \sum_{j=1}^{S} \Pi_j Q_j(0) = \Delta_{\max}$$` | updating rules in (22 . 4 . 3) will then prescribe a first-period consumption level equal to c j if the endowment realiz | untagged_plausible |  | 966 |
| 47 | — | `$$Q(\Delta) \bigg\|_{c_0 = \overline{\tau}_S} = Q(\Delta_{\max}) = \sum_{j=1}^{S} \Pi_j Q_j(\overline{\tau}_j) = 0$$` | For these two endpoints of the interval c /triangle ∈ [ c 1 , c S ] , the ex ante gains attained by the type 2 agent in  | untagged_plausible |  | 966 |
| 48 | 22.6.1a | `$$\overline{\tau}_{\min} = \min\{\overline{\tau}_s\}_{s=1}^S = \overline{\tau}_1$$` | where the equality Q (0) = /triangle max follows from the symmetry of the environment with respect to the type 1 and typ | tagged |  | 966 |

## Section 22.6.1: Asymptotic distribution

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 49 | 22.6.1b | `$$\underline{c}_{\max} = \max\{\underline{c}_s\}_{s=1}^S = \underline{c}_S$$` | The asymptotic consumption distribution depends sensitively on whether there exists a first-best sustainable allocation. | tagged |  | 966 |
| 50 | 22.6.2a | `$$\text{if } c \leq \underline{c}_{\max}, \quad \text{then} \quad c' \in [\min\{c, \overline{\tau}_{\min}\}, \ \underli...$$` | The asymptotic consumption distribution depends sensitively on whether there exists a first-best sustainable allocation. | tagged |  | 966 |
| 51 | 22.6.2b | `$$\text{if } c \geq \overline{\tau}_{\min}, \quad \text{then} \quad c' \in [\overline{\tau}_{\min}, \ \max\{c, \underli...$$` | But what happens if the ex ante division of gains is associated with an implicit initial consumption level outside of th | tagged |  | 967 |
| 52 | — | `$$[\overline{\tau}_{\min}, \underline{c}_{\max}]$$` | But what happens if the ex ante division of gains is associated with an implicit initial consumption level outside of th | untagged_plausible |  | 967 |

## Section 22.6.2: Temporary imperfect risk sharing

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 53 | 22.6.3a | `$$\text{if } c \leq \underline{c}_{\min} \quad \text{then} \quad c' \in [\underline{c}, \underline{c}_{\min}] \quad \te...$$` | We now return to the case that there exist first-best sustainable allocations, c min ≥ c max , but we let the ex ante di | tagged |  | 968 |
| 54 | 22.6.3b | `$$\text{if } c \geq \bar{c}_{\min} \quad \text{then} \quad c' \in (\bar{c}_{\min}, c] \quad \text{and} \quad \lim c_t =...$$` | We now return to the case that there exist first-best sustainable allocations, c min ≥ c max , but we let the ex ante di | tagged |  | 968 |

## Section 22.6.3: Permanent imperfect risk sharing

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 55 | 22.6.4 | `$$\left\{\bar{c}_{\min},\, \underline{c}_{\min}\right\} \bigcap \left\{(\underline{c}_j,\, \bar{c}_j)\right\}_{j=1}^S$$` | If the set of first-best sustainable allocations is empty ( c min &lt; c max ), it breaks the monotone convergence to a  | tagged |  | 969 |

## Section 22.7: Alternative recursive formulation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 56 | 22.7.1a | `$$P(v) = \max_{\{c_s,\, w_s\}_{s=1}^S} \sum_{s=1}^S \Pi_s \left[ u(1 - c_s) + \beta P(w_s) \right]$$` | Kocherlakota (1996b) used an alternative recursive formulation of the contract design problem, one that more closely res | tagged |  | 969 |
| 57 | 22.7.1b | `$$\sum_{s=1}^S \Pi_s [u(c_s) + \beta w_s] \geq v$$` | Kocherlakota (1996b) used an alternative recursive formulation of the contract design problem, one that more closely res | tagged |  | 969 |
| 58 | 22.7.1c | `$$u(c_s) + \beta w_s \geq u(\underline{y}_s) + \beta v_{\text{aut}}, \qquad s = 1, \ldots, S$$` | [NEEDS DESCRIPTION] | tagged |  | 970 |
| 59 | 22.7.1d | `$$u(1 - c_s) + \beta P(w_s) \geq u(1 - \underline{y}_s) + \beta v_{\text{aut}}, \qquad s = 1, \ldots, S$$` | Notice the difference in timing with our presentation, which we have based on Thomas and Worrall's (1988) analysis. Koch | tagged |  | 970 |
| 60 | — | `$$w_s = \sum_{j=1}^S \Pi_j \left[ x_j + u(\underline{y}_j) + \beta v_{\text{aut}} \right] = v_{\text{aut}} + \sum_{j=1}...$$` | where v aut is the ex ante welfare level in autarky as given by (21 . 3 . 2). Similarly, Kocherlakota's upper bound on p | untagged_plausible |  | 970 |

## Section 22.8: Pareto frontier revisited

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 61 | 22.7.1e | `$$c_s \in [0,\, 1]$$` | Given our earlier characterization of the optimal solution, we can map Kocherlakota's promised value v into an implicit  | tagged |  | 971 |
| 62 | 22.7.1f | `$$w_s \in [v_{\text{aut}},\, v_{\max}]$$` | Given our earlier characterization of the optimal solution, we can map Kocherlakota's promised value v into an implicit  | tagged |  | 971 |
| 63 | — | `$$w_s = \sum_{j=1}^S \Pi_j \left[ x_j + u(\underline{y}_j) + \beta v_{\text{aut}} \right] = v_{\text{aut}} + \sum_{j=1}...$$` | For a given value of c /triangle , we define the following three sets that partition the set S of endowment realizations | untagged_plausible |  | 971 |
| 64 | — | `$$v_{\max} = v_{\text{aut}} + \sum_{j=1}^S \Pi_j \bar{x}_j = v_{\text{aut}} + \Delta_{\max}$$` | For a given value of c /triangle , we define the following three sets that partition the set S of endowment realizations | untagged_plausible |  | 971 |
| 65 | 22.8.1a | `$$c_s = c_o + \max\{0,\, \underline{c}_s - c_o\} - \max\{0,\, c_o - \bar{c}_s\}$$` | [NEEDS DESCRIPTION] | tagged |  | 971 |
| 66 | 22.8.1b | `$$w_s = v(c_s)$$` | The continuation value v ( c /triangle ) can then be expressed as | tagged |  | 971 |
| 67 | 22.8.2a | `$$\mathbf{S}^0(c_o) = \left\{ j \in \mathbf{S} : c_o \in (\underline{c}_j, \bar{c}_j) \right\}$$` | [NEEDS DESCRIPTION] | tagged |  | 972 |
| 68 | 22.8.2b | `$$\mathbf{S}^-(c_o) = \left\{ j \in \mathbf{S} : c_o \geq \bar{c}_j \right\}$$` | [NEEDS DESCRIPTION] | tagged |  | 972 |

## Section 22.8.1: Values are continuous in implicit consumption

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 69 | 22.8.2c | `$$\mathbf{S}^+(c_o) = \left\{ j \in \mathbf{S} : c_o \leq \underline{c}_j \right\}$$` | We can choose a sufficiently small /epsilon1 &gt; 0 such that | tagged |  | 972 |
| 70 | 22.8.3 | `$$v(c_o) = \sum_{s \in \mathbf{S}^0(c_o)} \Pi_s \left[ u(c_o) + \beta v(c_o) \right] + \sum_{s \in \mathbf{S}^+(c_o)} \...$$` | Case a: c k = c s for all s ∈ S . Here it follows that the set S + ( c /triangle ) is constant for any implicit consumpt | tagged |  | 973 |
| 71 | 22.8.4 | `$$v(c_o) = \left( 1 - \beta \sum_{s \in \mathbf{S}^0(c_o)} \Pi_s \right)^{-1} \left\{ u(c_o) \sum_{s \in \mathbf{S}^0(c...$$` | Case b: c k = c k + j for some j ≥ 1. Here it follows that the set S + ( c /triangle ) is constant with min { S + ( c /t | tagged |  | 973 |
| 72 | 22.8.5 | `$$P(v(c_o)) = \left( 1 - \beta \sum_{s \in \mathbf{S}^0(c_o)} \Pi_s \right)^{-1} \left\{ u(1 - c_o) \sum_{s \in \mathbf...$$` | [NEEDS DESCRIPTION] | tagged |  | 974 |

## Section 22.8.2: Differentiability of the Pareto frontier

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 73 | — | `$$\left\{\underline{c}_s,\, \bar{c}_s\right\}_{s=1}^S \bigcap \left[ \bar{c}_k - \epsilon,\, \bar{c}_k + \epsilon \righ...$$` | Consider an implicit consumption level c /triangle ∈ [ y 1 , y S ] that falls strictly inside at least one consumption i | untagged_plausible |  | 974 |
| 74 | — | `$$\lim_{c_o \uparrow \bar{c}_k} v(c_o) = \sum_{s \in \mathbf{S}^0(\bar{c}_k)} \Pi_s \left[ u(\bar{c}_k) + \beta v(\bar{...$$` | implies that the set S o ( c /triangle ) is empty. Let y k and y k +1 be the endowment realizations associated with the  | untagged_plausible |  | 975 |
| 75 | 22.8.6 | `$$= \sum_{s \in \mathbf{S}^0(\bar{c}_k) \cup \{k\}} \Pi_s \left[ u(\bar{c}_k) + \beta v(\bar{c}_k) \right] + \sum_{s \i...$$` | According to (22 . 8 . 3), the continuation value for any implicit consumption level c ∈ [ c k , c k +1 ] is then consta | tagged |  | 975 |
| 76 | — | `$$\lim_{c_o \uparrow \bar{c}_k} v(c_o) = \sum_{s=1}^k \Pi_s \left[ u(\bar{c}_k) + \beta v(\bar{c}_k) \right] + \sum_{s=...$$` | By using expression (22 . 8 . 8), we can compute the derivative of the Pareto frontier on the left side and the right si | untagged_plausible |  | 975 |
| 77 | — | `$$+ \sum_{s \in \{k+j\}} \Pi_s \left[ u(\underline{c}_s) + \beta v(\underline{c}_s) \right]$$` | By using expression (22 . 8 . 8), we can compute the derivative of the Pareto frontier on the left side and the right si | untagged_plausible |  | 975 |
| 78 | — | `$$\lim_{c_o \downarrow \bar{c}_k} v(c_o) = \sum_{s=1}^{k+j} \Pi_s \left[ u(\bar{c}_k) + \beta v(\bar{c}_k) \right] + \s...$$` | Since c k &lt; c k +1 , it follows that | untagged_plausible |  | 975 |
| 79 | — | `$$+ \sum_{s \in \{k+j\}} \Pi_s \left[ u(\underline{c}_s) + \beta v(\underline{c}_s) \right]$$` | 8 Kocherlakota (1996b) prematurely assumed that Thomas and Worrall's (1988) demonstration of the differentiability of th | untagged_plausible |  | 975 |

## Section 22.9.1: Asymptotic distribution is nondegenerate for imperfect risk sharing (except when S = 2 )

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 80 | — | `$$\bar{c}_k \geq 1 - \bar{c}_{S+1-k} = \underline{c}_k \quad \text{which is true since } \bar{c}_k > \underline{c}_k \q...$$` | The assumption that the distribution of y t is identical to that of 1 -y t means that | untagged_plausible |  | 976 |
| 81 | — | `$$\bar{c}_k = 1 - \underline{c}_{S+1-k} \geq 1 - \underline{c}_k \quad \text{which is true since } \underline{c}_{S+1-k...$$` | The assumption that the distribution of y t is identical to that of 1 -y t means that | untagged_plausible |  | 976 |
| 82 | — | `$$\underline{c}_S \geq 1 - \bar{c}_{S+1-k} = \underline{c}_k \quad \text{which is true since } \underline{c}_S > \under...$$` | for all j ∈ S . The symmetric environment bestows symmetry on the consumption intervals of section 22. | untagged_plausible |  | 976 |
| 83 | — | `$$\underline{c}_S \geq 1 - \underline{c}_S \quad \text{which is true since } \underline{c}_S > 0.5$$` | for all j ∈ S , and symmetry on the continuation values of the type 1 and type 2 household | untagged_plausible |  | 976 |
| 84 | — | `$$\bar{c}_i \geq 1 - \bar{c}_{S+1-i} = \underline{c}_i \quad \text{for all } i \neq S$$` | As discussed in section 22.6.1, the condition for the nonexistence of firstbest sustainable allocations is that c min &l | untagged_plausible |  | 976 |
| 85 | — | `$$= \sum_{s=k+1}^{k+j} \Pi_s \left[ u(\bar{c}_k) + \beta v(\bar{c}_k) \right] + \sum_{s=1}^k \Pi_s \left[ u(\bar{c}_s) ...$$` | experiencing the highest endowment, say, the type 1 household, exceeds the continuation value of the other agent who is  | untagged_plausible |  | 977 |
| 86 | 22.8.7 | `$$+ \sum_{s \in \{k+j, s \neq k\}} \Pi_s \left[ u(\underline{c}_s) + \beta v(\underline{c}_s) \right] = \lim_{c_o \down...$$` | Given the vector { ˆ c i } S i =1 for next period's consumption, we can use (22 . 8 . 3) to compute the type 1 household | tagged |  | 977 |
| 87 | 22.8.8 | `$$P'(v(c_o)) = \frac{dP(v(c_o))}{dc_o} \bigg/ \frac{dv(c_o)}{dc_o} = -\frac{u'(1 - c_o)}{u'(c_o)}$$` | Next, we are interested in computing the difference between the continuation values of the type 1 and the type 2 househo | tagged |  | 977 |
| 88 | — | `$$\bar{c}_k < c_o < \underline{c}_{k+1}$$` | where the second equality emerges from the symmetric probabilities in (22 . 9 . 1 a ), and the third equality follows fr | untagged_suspect |  | 977 |
| 89 | 22.8.9 | `$$\hat{v} = \sum_{s=1}^S \Pi_s \left[ u(\hat{c}_s) + \beta v(\hat{c}_s) \right]$$` | where the second equality emerges from the symmetric probabilities in (22 . 9 . 1 a ), and the third equality follows fr | tagged |  | 977 |
| 90 | — | `$$\lim_{c_o \downarrow \hat{c}} P'(v) = \lim_{c_o \downarrow \hat{c}} \frac{dP(v(c))}{dv(c)} = -\frac{u'(1 - \bar{c}_k)...$$` | Case a: c i ≤ c S and c S +1 -i ≤ c S . According to (22 . 9 . 1 c ) c S +1 -i = 1 -c i , so inequality (22 . 9 . 5) can | untagged_plausible |  | 978 |
| 91 | — | `$$\lim_{c_o \uparrow \hat{c}} P'(v) = \lim_{c_o \uparrow \hat{c}} \frac{dP(v(c))}{dv(c)} = -\frac{\sqrt{u'(1 - \underli...$$` | Case b: c i ≤ c S and c S +1 -i &gt; c S . According to (22 . 9 . 1 c ) c i = 1 -c S +1 -i , so inequality (22 . 9 . 5)  | untagged_plausible |  | 978 |
| 92 | — | `$$\lim_{c_o \downarrow \hat{c}} P'(v) > \lim_{c_o \uparrow \hat{c}} P'(v)$$` | Case c: c i &gt; c S and c S +1 -i ≤ c S . According to (22 . 9 . 1 c ) c S +1 -i = 1 -c i , so inequality (22 . 9 . 5)  | untagged_suspect |  | 978 |
| 93 | — | `$$\lim_{v \uparrow \overline{v}} \frac{dP(v)}{dv} = -\frac{u'(\overline{c})}{u'(1 - \overline{c})} > -1$$` | Case d: c i &gt; c S and c S +1 -i &gt; c S . The inequality (22 . 9 . 5) can then be written as | untagged_plausible |  | 978 |

## Section 22.10: Atwo-state example: amnesia overwhelms memory

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 94 | — | `$$v_{\text{aut}} = \frac{5}{1 - \beta} \left[ u(\overline{y}) + u(1 - \overline{y}) \right]$$` | face the same ex ante welfare level in autarky, | untagged_plausible |  | 981 |
| 95 | — | `$$v^+ = .5[u(\bar{c}) + \beta v^+] + .5[u(1 - \bar{c}) + \beta v^-]$$` | Before determining the optimal values { 1 -c, c } , we will first verify that any such stationary allocation delivers th | untagged_plausible |  | 981 |
| 96 | — | `$$v^- = .5[u(\bar{c}) + \beta v^-] + .5[u(1 - \bar{c}) + \beta v^-]$$` | and the promise-keeping constraint for v -is | untagged_plausible |  | 981 |
| 97 | 22.10.1 | `$$\overline{v} = \frac{1}{1 - \beta} \left[ u(\bar{c}) + u(1 - \bar{c}) \right]$$` | Notice that the promise-keeping constraints make v + and v -identical. Therefore, there is a unique stationary continuat | tagged |  | 981 |
| 98 | 22.10.2a | `$$\max_{\bar{c}} \; u(1 - \bar{c}) + \beta \overline{v}$$` | efficient allocation, and we know that the associated efficient continuation values are then the same for all agents and | tagged |  | 982 |
| 99 | 22.10.2b | `$$\text{subject to} \quad u(\bar{c}) + \beta \overline{v} - \left[ u(\underline{y}) + \beta v_{\text{aut}} \right] \geq 0$$` | efficient allocation, and we know that the associated efficient continuation values are then the same for all agents and | tagged |  | 982 |

## Section 22.10.1: Pareto frontier

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 100 | 22.10.3a | `$$\hat{v} = .5[u(c^*) + \beta \hat{v}] + .5[u(1 - \bar{c}) + \beta \overline{v}]$$` | It is instructive to find the entire set of sustainable values V . In addition to the value v above associated with a st | tagged |  | 983 |
| 101 | 22.10.3b | `$$P(\hat{v}) = .5[u(1 - c^*) + \beta P(\hat{v})] + .5[u(\bar{c}) + \beta \overline{v}]$$` | It is instructive to find the entire set of sustainable values V . In addition to the value v above associated with a st | tagged |  | 983 |
| 102 | 22.10.4a | `$$u(c^*) + \beta \hat{v} \geq u(\underline{y}) + \beta v_{\text{aut}}$$` | If the type 1 consumer receives the high endowment, sustainability of the allocation requires | tagged |  | 983 |
| 103 | 22.10.4b | `$$u(1 - c^*) + \beta P(\hat{v}) \geq u(1 - \underline{y}) + \beta v_{\text{aut}}$$` | If the type 1 consumer receives the high endowment, sustainability of the allocation requires | tagged |  | 983 |
| 104 | 22.10.5 | `$$u(1 - c^*) + \beta P(\hat{v}) = u(1 - \underline{y}) + \beta v_{\text{aut}}$$` | Let's solve for the highest sustainable initial value of ˆ v , namely, v max . To do so, we must solve the three equatio | tagged |  | 984 |
| 105 | 22.10.6 | `$$P(v_{\max}) = .5[u(1 - \overline{y}) + \beta v_{\text{aut}}] + .5[u(\bar{c}) + \beta \overline{v}]$$` | Equation (22 . 10 . 3 b ) and (22 . 10 . 5) are two equations in ( c + , P ( v max )). After solving them, we can solve  | tagged |  | 984 |
| 106 | — | `$$P(v_{\max}) = v_{\text{aut}}$$` | But from the participation constraint of a high endowment household in a stationary allocation, recall that u ( c ) + βv | untagged_plausible |  | 984 |
| 107 | 22.10.7 | `$$v_{\max} = \frac{1}{2} \frac{1}{1 - \beta} [u(\overline{y}) + u(1 - \overline{y}) + 2\beta \overline{v}]$$` | and therefore by (22 . 10 . 5), c + = y . 10 Solving (22 . 10 . 3 a ) for v max we find | tagged |  | 984 |
| 108 | — | `$$\frac{dP(\hat{v})}{dv} = -\frac{u'(1 - c^*)}{u'(c^*)}$$` | Now let us study what happens when we set v ∈ ( v, v max ) and drive v toward v from above. Totally differentiating (22  | untagged_plausible |  | 984 |
| 109 | — | `$$\lim_{v \uparrow \overline{v}} \frac{dP(v)}{dv} = -\frac{u'(1 - \overline{c})}{u'(\overline{c})} = -1$$` | Now let us study what happens when we set v ∈ ( v, v max ) and drive v toward v from above. Totally differentiating (22  | untagged_plausible |  | 984 |
| 110 | — | `$$\lim_{v \uparrow \overline{v}} \frac{dP(v)}{dv} = -\frac{u'(\overline{c})}{u'(1 - \overline{c})} > -1$$` | By symmetry, | untagged_plausible |  | 985 |

## Section 22.11: Athree-state example

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 111 | 22.11.1 | `$$\left\{\bar{c}_1,\, \underline{c}_3\right\} \bigcap \left\{(\bar{c}_1,\, \underline{c}_2,\, \bar{c}_2,\, \underline{c...$$` | Thus, consider an environment in which S = 3. We assume that the distributions of y t and 1 -y t are identical. In parti | tagged |  | 987 |
| 112 | 22.11.2 | `$$u(\bar{c}) + \beta \hat{v}^+ = u(\underline{y}) + \beta v_{\text{aut}}$$` | When there are no first-best sustainable allocations, the efficient stationary allocation must be such that the particip | tagged |  | 987 |
| 113 | 22.11.3 | `$$u(1 - \hat{c}) + \beta \hat{v}^- \geq u(0.5) + \beta v_{\text{aut}}$$` | The consumption allocation in state 2 depends on the different promised continuation values with which agents enter a pe | tagged |  | 987 |
| 114 | 22.11.4a | `$$\hat{v}^+ = \hat{v}^- = (\Pi/2) \left[ u(\bar{c}) + \beta \hat{v}^+ \right] + (1 - \Pi) \left[ u(\hat{c}) + \beta \ha...$$` | While there can exist four different consumption levels in the efficient stationary allocation, { 1 -c, 1 -ˆ c, ˆ c, c } | tagged |  | 988 |
| 115 | 22.11.4b | `$$\hat{v}^- = \hat{v}^- = (\Pi/2) \left[ u(\bar{c}) + \beta \hat{v}^+ \right] + (1 - \Pi) \left[ u(1 - \hat{c}) + \beta...$$` | As can be seen on the right side of (22 . 11 . 4 a ), the expressions for ¯ w + and ˆ w + are the same, and so ¯ w + = ˆ | tagged |  | 988 |
| 116 | 22.11.5a | `$$w^+ = \left\{ (\Pi/2) [1 + \beta \kappa \Pi/2] [u(\bar{c}) + u(1 - \bar{c})] + (1 - \Pi) u(\hat{c}) + \beta \kappa \P...$$` | As can be seen on the right side of (22 . 11 . 4 a ), the expressions for ¯ w + and ˆ w + are the same, and so ¯ w + = ˆ | tagged |  | 988 |
| 117 | 22.11.5b | `$$w^- = w^+ - \frac{1}{1 - \beta (1 - \Pi)} \left[ u(\hat{c}) - u(1 - \hat{c}) \right]$$` | [NEEDS DESCRIPTION] | tagged |  | 988 |
| 118 | 22.11.6a | `$$\max_{\bar{c},\,\hat{c}} \; u(1 - \bar{c}) + \beta w^+$$` | endowment y 3 = y and we want to maximize the welfare of the type 2 agent subject to the type 1 agent's participation co | tagged |  | 989 |
| 119 | 22.11.6b | `$$\text{subject to} \quad u(\bar{c}) + \beta w^+ - [u(\underline{y}) + \beta v_{\text{aut}}] \geq 0$$` | endowment y 3 = y and we want to maximize the welfare of the type 2 agent subject to the type 1 agent's participation co | tagged |  | 989 |
| 120 | 22.11.6c | `$$u(1 - \hat{c}) + \beta w^- - [u(0.5) + \beta v_{\text{aut}}] \geq 0$$` | [NEEDS DESCRIPTION] | tagged |  | 989 |

## Section 22.11.2: Pareto frontier

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 121 | — | `$$v = \frac{\Pi}{2} \left[ u(1 - \bar{c}) + \beta w^+ \right] + (1 - \Pi) \left\{ u(c_o) + \beta v \right\} + \frac{\Pi...$$` | First, we study the formulas for computing v and P ( v ) in the range c /triangle ∈ [0 . 5 , ˆ c ] : | untagged_plausible |  | 993 |
| 122 | — | `$$v = \frac{\Pi}{2} \left\{ u(1-\overline{e}) + \beta w^1 \right\} + (1-\Pi) \left\{ u(\hat{e}) + \beta w^1 \right\} + ...$$` | We can use updating rules (22 . 4 . 3) to get formulas for computing v and P ( v ) in the range c /triangle ∈ [ c, y ] : | untagged_plausible |  | 994 |
| 123 | — | `$$P(v) = \frac{\Pi}{2} \left\{ u(\overline{e}) + \beta w^2 \right\} + (1-\Pi) \left\{ u(1-\hat{e}) + \beta w^2 \right\}...$$` | We can use updating rules (22 . 4 . 3) to get formulas for computing v and P ( v ) in the range c /triangle ∈ [ c, y ] : | untagged_plausible |  | 994 |

## Section 22.14: Decentralization

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 124 | 22.14.1a | `$$\sum_{t=0}^{\infty} \sum_{h_t} q_t^0(h_t) y_s(h_t) = \sum_{t=0}^{\infty} \sum_{h_t} q_t^0(h_t) y_1$$` | By imposing constraints on each household's budget sets above and beyond those imposed by the standard household's budge | tagged |  | 996 |
| 125 | 22.14.1b | `$$\sum_{t=0}^{\infty} \sum_{h_t} q_t^0(h_t)(1-c_1(h_t)) = \sum_{t=0}^{\infty} \sum_{h_t} q_t^0(h_t)(1-y_1)$$` | Kehoe and Levine augment these standard budget constraints with what were the planner's 'participation constraints' (22  | tagged |  | 996 |

## Section 22.15: Endogenous borrowing constraints

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 126 | 22.15.1 | `$$c + \sum_{X'} Q(X'\|X) a(X') \leq y^i(y) + a$$` | X = [ y A 1 ] ′ . There is a complete set of markets in one-period Arrow securities. In particular, let Q ( X ′ \| X ) be | tagged |  | 998 |
| 127 | 22.15.2 | `$$a(X') \geq B^i(X')$$` | where a ( X ′ ) is the quantity purchased (if positive) or sold (if negative) of Arrow securities that pay one unit of c | tagged |  | 998 |
| 128 | — | `$$V^i(a, X) = \max_{c, \, a(X') \geq B^i(X')} \left\{ u(c) + \beta \sum_{X'} V^i[a(X'), X'] \Pi(X'\|X) \right\}$$` | The Bellman equation for the household in the decentralized economy is | untagged_plausible |  | 998 |
| 129 | 22.15.3 | `$$q(X'\|X) = \max_{i=1,2} \beta \frac{u'(c^i_{+1}, X')}{u'(c^i, X)} \Pi(X'\|X)$$` | It is easy for Alvarez and Jermann to compute the equilibrium pricing kernel from the allocation that solves the plannin | tagged |  | 998 |

## Section 22.16: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 130 | — | `$$E \sum_{t=0}^{\infty} \beta^t u(c_t) = E \sum_{t=0}^{\infty} \beta^t \left( k_t - \frac{1}{2} \right), \quad \text{wi...$$` | Consider an endowment economy populated by a large number of individuals with identical preferences, | untagged_plausible |  | 1002 |
| 131 | — | `$$v = E \sum_{t=0}^{\infty} \beta^t u(c_t), \quad \beta \in (0,1)$$` | A pure endowment economy consists of two ex ante identical consumers each of whom values streams of a single nondurable  | untagged_plausible |  | 1004 |
| 132 | — | `$$q(y'\|y) = \max_{i=1,2} \beta \frac{u'(c^i_{t+1}(y'))}{u'(c^i_t(y))} \sum_{y'}$$` | - i. Alvarez and Jermann showed that, provided that the usual constraints on issuing Arrow securities are tightened enou | untagged_plausible |  | 1005 |
| 133 | — | `$$R(y) = \frac{1}{\sum_{y'} q(y'\|y)}$$` | where q ( y ′ \| y ) is the price of one unit of consumption tomorrow, contingent on tomorrow's endowment of the type 1 p | untagged_plausible |  | 1006 |

## Flagged for Review (4 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 962, 977–978

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 962,977,978
```
