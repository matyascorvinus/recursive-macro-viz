# Chapter 21: Incentives and Insurance

**Lines**: 20707–21984 | **Pages**: 893–954 | **Equations**: 107 tagged, 50 untagged plausible, 1 untagged suspect | **Viz keys**: 0


## Section 21.2: Basic environment

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 21.2.1 | `$$E_{-1} \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | Imagine a village with a large number of ex ante identical households. Each household has preferences over consumption s | tagged |  | 893 |
| 2 | 21.2.2 | `$$v_{\text{pool}} = \sum_{t=0}^{\infty} \beta^t \, u\left(\sum_{s=1}^{S} \Pi_s \overline{y}_s\right) = \frac{1}{1-\beta...$$` | In this setting, if there were a competitive equilibrium with complete markets as described in chapter 8, at date 0 hous | tagged |  | 893 |

## Section 21.3.1: Self-enforcing contract

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 3 | 21.3.1 | `$$P_{-1} = E_{-1} \sum_{t=0}^{\infty} \beta^t (y_t - f_t(h_t))$$` | A moneylender can borrow or lend resources from outside the village but the villagers cannot. A contract is a sequence o | tagged |  | 897 |
| 4 | 21.3.2 | `$$v_{\text{aut}} = E_{-1} \sum_{t=0}^{\infty} \beta^t u(y_t) = \frac{1}{1-\beta} \sum_{s=1}^{S} \Pi_s u(\overline{y}_s)$$` | The contract must be self-enforcing. At any point in time, the household is free to walk away from the contract and ther | tagged |  | 897 |
| 5 | 21.3.3 | `$$u[f_t(h_t)] + \beta E_t \sum_{j=1}^{\infty} \beta^{j-1} u[f_{t+j}(h_{t+j})] \geq u(y_t) + \beta v_{\text{aut}}$$` | At time t , after having observed its current-period endowment, the household can guarantee itself a present value of ut | tagged |  | 897 |

## Section 21.3.2: Recursive formulation and solution

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 6 | — | `$$c_t = g(x_t, y_t)$$` | A difficulty with constraints like equation (21 . 3 . 3) is that there are so many of them: the dimension of the argumen | untagged_plausible |  | 898 |
| 7 | — | `$$x_{t+1} = \ell(x_t, y_t)$$` | A difficulty with constraints like equation (21 . 3 . 3) is that there are so many of them: the dimension of the argumen | untagged_plausible |  | 898 |
| 8 | — | `$$x_t = \omega_t(x_0, y_0, y_1, \ldots, y_t), \quad t \geq 1$$` | Here g and /lscript are time-invariant functions. Notice that by iterating the /lscript ( · ) function t times starting  | untagged_plausible |  | 898 |
| 9 | 21.3.4 | `$$v_t(h_{t-1}) = u(f_t(h_t)) + \beta \sum_{s=1}^{S} \Pi_s v_{t+1}(h_t, \overline{y}_s)$$` | A remarkable fact is that the appropriate state variable x t is a promised expected discounted future value v t = E t -1 | tagged |  | 898 |
| 10 | 21.3.4 | `$$P(v) = \max_{\{c_s, w_s\}} \sum_{s=1}^{S} \Pi_s (\overline{y}_s - c_s) + \beta P(w_s)$$` | One-sided commitment — planner's Bellman equation with promised value $v$ as state: | tagged |  | 899 |
| 11 | 21.3.5 | `$$\sum_{s=1}^{S} \Pi_s [u(c_s) + \beta w_s] \geq v$$` | where the maximization is subject to the constraints | tagged |  | 899 |
| 12 | 21.3.6 | `$$u(c_s) + \beta w_s \geq u(\overline{y}_s) + \beta v_{\text{aut}}, \quad s = 1, \ldots, S$$` | Asymmetric information — add incentive compatibility: | tagged |  | 899 |
| 13 | 21.3.7 | `$$c_s \in [c_{\min}, c_{\max}]$$` | [NEEDS DESCRIPTION] | tagged |  | 899 |
| 14 | 21.3.8 | `$$w_s \in [v_{\min}, \bar{v}]$$` | [NEEDS DESCRIPTION] | tagged |  | 899 |
| 15 | 21.3.9 | `$$L = \sum_{s=1}^{S} \Pi_s (\overline{y}_s - c_s) + \beta P(w_s) + \mu \left\{ \sum_{s=1}^{S} \Pi_s [u(c_s) + \beta w_s...$$` | is strictly concave as will become evident from our characterization of the optimal contract. Form the Lagrangian | tagged |  | 900 |
| 16 | 21.3.10 | `$$(\lambda_s + \mu \Pi_s) u'(c_s) = \Pi_s$$` | For each v and for s = 1 , . . . , S , the first-order conditions for maximizing L with respect to c s , w s , respectiv | tagged |  | 900 |
| 17 | 21.3.11 | `$$\lambda_s + \mu \Pi_s = -\Pi_s P'(w_s)$$` | For each v and for s = 1 , . . . , S , the first-order conditions for maximizing L with respect to c s , w s , respectiv | tagged |  | 900 |
| 18 | 21.3.12 | `$$u'(c_s) = -P'(w_s)^{-1}$$` | Equations (21 . 3 . 10) and (21 . 3 . 11) imply the following relationship between c s and w s : | tagged |  | 900 |
| 19 | 21.3.13 | `$$P'(w_s) = P'(v) - \lambda_s / \Pi_s$$` | Condition (21 . 3 . 11) can be written | tagged |  | 900 |
| 20 | 21.3.14 | `$$u(c_s) + \beta w_s = u(\overline{y}_s) + \beta v_{\text{aut}}$$` | Asymmetric information — add incentive compatibility: | tagged |  | 902 |
| 21 | 21.3.15 | `$$u'(c_s) = -P'(w_s)^{-1}$$` | When λ s &gt; 0, c s and w s solve the two equations | tagged |  | 902 |
| 22 | 21.3.16a | `$$c_s = g_1(\overline{y}_s)$$` | The participation constraint holds with equality. Notice that these equations are independent of v . This property is a  | tagged |  | 902 |
| 23 | 21.3.16b | `$$w_s = \ell_1(\overline{y}_s)$$` | The participation constraint holds with equality. Notice that these equations are independent of v . This property is a  | tagged |  | 902 |
| 24 | 21.3.17a | `$$c_s = g_0(v)$$` | Thus, when the participation constraint does not bind, the moneylender awards | tagged |  | 902 |
| 25 | 21.3.17b | `$$w_s = v$$` | Thus, when the participation constraint does not bind, the moneylender awards | tagged |  | 902 |
| 26 | 21.3.18 | `$$c = \max\{g_1(y), g_0(v)\}$$` | Combining the branches of the policy functions for the cases where the participation constraint does and does not bind,  | tagged |  | 903 |
| 27 | 21.3.19 | `$$w = \max\{\ell_1(y), v\}$$` | Combining the branches of the policy functions for the cases where the participation constraint does and does not bind,  | tagged |  | 903 |
| 28 | — | `$$u'[g_0(v)] = -P'(v)^{-1}$$` | The optimal policy is displayed graphically in Figures 21.3.1 and 21.3.2. To interpret the graphs, it is useful to study | untagged_plausible |  | 903 |
| 29 | 21.3.20 | `$$u[\hat{g}(v)] = u[g_0(v)] + \beta(v - v_{\text{aut}})$$` | and then substitute this value into (21 . 3 . 6) at equality to solve for ¯ y ( v ): | tagged |  | 903 |
| 30 | — | `$$u[g_S(\bar{v})] + \beta \bar{v} = u(\overline{y}_S) + \beta v_{\text{aut}}$$` | Associated with a given level of v t ∈ ( v aut , ¯ v ), there are two numbers g 2 ( v t ), ¯ y ( v t ) such that if y t  | untagged_plausible |  | 904 |

## Section 21.3.3: Recursive computation of contract

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 31 | 21.3.21a | `$$u(\overline{\tau}_S) + \beta \overline{w}_S = u(\overline{y}_S) + \beta v_{\text{aut}}$$` | We can compute the optimal contract recursively by using the fact that the villager will ultimately receive a constant w | tagged |  | 904 |
| 32 | 21.3.21b | `$$\overline{w}_S = \frac{u(\overline{\tau}_S)}{1 - \beta}$$` | We can compute the optimal contract recursively by using the fact that the villager will ultimately receive a constant w | tagged |  | 904 |
| 33 | 21.3.22a | `$$u(\overline{\tau}_j) + \beta \overline{w}_j = u(\overline{y}_j) + \beta v_{\text{aut}}$$` | Working backward for j = S -1 , . . . , 1, compute c j , w j from the two nonlinear equations | tagged |  | 905 |
| 34 | 21.3.22b | `$$\overline{w}_j = [u(\overline{\tau}_j) + \beta \overline{w}_j] \sum_{k=1}^{j} \Pi_k + \sum_{k=j+1}^{S} \Pi_k [u(\over...$$` | Working backward for j = S -1 , . . . , 1, compute c j , w j from the two nonlinear equations | tagged |  | 905 |
| 35 | 21.3.23 | `$$v_0 = \sum_{k=1}^{S} \Pi_k [u(\overline{\tau}_k) + \beta \overline{w}_k] = \sum_{s=1}^{S} \Pi_s [u(\overline{\tau}_S)...$$` | These successive iterations yield the optimal contract characterized by { c s , w s } S s =1 . Ex ante , before the time | tagged |  | 905 |
| 36 | 21.3.24 | `$$\overline{w}_j = \frac{u(\overline{\tau}_j) \sum_{k=1}^{j} \Pi_k + \sum_{k=j+1}^{S} \Pi_k [u(\overline{\tau}_k) + \be...$$` | Some additional manipulations will enable us to express { c j } S j =1 solely in terms of the utility function and the e | tagged |  | 905 |
| 37 | 21.3.25 | `$$u(\overline{\tau}_j) = \left[1 - \beta \sum_{k=1}^{j} \Pi_k\right] u(\overline{y}_j) + \beta v_{\text{aut}} - \beta \...$$` | where we have invoked (21 . 3 . 22 a ) when replacing [ u ( c k ) + βw k ] by [ u ( y k ) + βv aut ] . Next, substitute  | tagged |  | 905 |
| 38 | 21.3.26 | `$$v_0 = \left(\sum_{j=1}^{k} \Pi_j\right) [u(\hat{c}) + \beta v_0] + \sum_{j=k+1}^{S} \Pi_j [u(\overline{\tau}_j) + \be...$$` | The optimal contract promises (˜ c, v 0 ) so long as the maximum y t to date is less than or equal to y k -1 . When the  | tagged |  | 906 |
| 39 | — | `$$v_0 = \sum_{j=1}^{S} \Pi_j \left[u(\hat{c}) + \beta v_0\right] \quad \implies \quad v_0 = \frac{u(\hat{c})}{1 - \beta}$$` | If we want to construct a contract that assigns initial value v 0 ≥ w S , the efficient solution is simply to find the c | untagged_plausible |  | 906 |
| 40 | — | `$$s(t) = \{j : \overline{y}_j = \max\{y_0, y_1, \ldots, y_t\}\}$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 907 |
| 41 | 21.3.27a | `$$c_s = \max\{\hat{c}, \overline{\tau}_{s(t)}\}$$` | The optimal contract has the following features. To deliver promised value v 0 ∈ [ v aut , w S ] to the household, the c | tagged |  | 907 |
| 42 | 21.3.27b | `$$v_{s+1} = \max\{v_0, \overline{w}_{s(t)}\}$$` | The optimal contract has the following features. To deliver promised value v 0 ∈ [ v aut , w S ] to the household, the c | tagged |  | 907 |

## Section 21.3.4: Profits

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 43 | 21.3.28a | `$$P(\overline{w}_S) = \sum_{j=1}^{S} \Pi_j \left(\frac{\overline{y}_j - \overline{\tau}_S}{1 - \beta}\right)$$` | We can use (21 . 3 . 4) to compute expected profits from offering continuation value w j , j = 1 , . . . , S . Starting  | tagged |  | 907 |
| 44 | 21.3.28b | `$$P(\overline{w}_k) = \sum_{j=1}^{k} \Pi_j (\overline{y}_j - \overline{\tau}_k) + \sum_{j=k+1}^{S} \Pi_j (\overline{y}_...$$` | We can use (21 . 3 . 4) to compute expected profits from offering continuation value w j , j = 1 , . . . , S . Starting  | tagged |  | 907 |
| 45 | 21.3.29 | `$$u(\overline{\tau}_j) = \left[1 - \beta \sum_{k=1}^{j} \Pi_k\right] u(\overline{y}_j) + \beta \sum_{k=1}^{j} \Pi_k \ov...$$` | To study the expected profit implications of such a limited obligation for any given y j , we first compute an upper bou | tagged |  | 908 |
| 46 | 21.3.30 | `$$\overline{y}_j - \overline{\tau}_j \geq \overline{y}_j - \left(\left[1 - \beta \sum_{k=1}^{j} \Pi_k\right] \overline{...$$` | where the weak inequality is implied by the strict concavity of the utility function, and evidently the expression holds | tagged |  | 908 |
| 47 | 21.3.29 | `$$\overline{\tau}_j \leq \left[1 - \beta \sum_{k=1}^{j} \Pi_k\right] \overline{y}_j + \beta \sum_{k=1}^{j} \Pi_k \overl...$$` | We can sort out the financial consequences of the limited obligation by looking separately at the first period and then  | tagged |  | 908 |
| 48 | 21.3.31 | `$$\sum_{t=0}^{\infty} \beta^t \left[\sum_{s=1}^{S} \Pi_s\right] \cdot \left[\frac{\sum_{k=1}^{j} \Pi_k \overline{y}_k}{...$$` | does not realize an endowment greater than y j . So the probability that the household remains within the limited obliga | tagged |  | 909 |
| 49 | — | `$$0 = \sum_{j=1}^{k} \Pi_j (\overline{y}_j - \hat{c}) + \sum_{j=k+1}^{S} \Pi_j \left[\overline{y}_j - \overline{\tau}_j...$$` | In exercise 21.2 , you will be asked to compute v 0 such that P ( v 0 ) = 0. Here is a good way to do this. After comput | untagged_plausible |  | 909 |

## Section 21.3.5: P ( v ) is strictly concave and continuously differentiable

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 50 | 21.3.32 | `$$u[\hat{c}(v_0)] = \frac{\left[1 - \beta \sum_{j=1}^{k+1} \Pi_j\right] v_0 - \sum_{k=k+1}^{S} \Pi_j [u(\overline{\tau}...$$` | Consider a promised value v 0 ∈ [ w k -1 , w k ) for 1 &lt; k ≤ S . We can then use equation (21 . 3 . 26) to compute th | tagged |  | 910 |
| 51 | 21.3.33 | `$$\hat{c}(v_0) = u^{-1}\{\Phi_k(v_0)\}$$` | Consider a promised value v 0 ∈ [ w k -1 , w k ) for 1 &lt; k ≤ S . We can then use equation (21 . 3 . 26) to compute th | tagged |  | 910 |
| 52 | 21.3.34a | `$$\hat{c}'(v_0) = \frac{\left[1 - \beta \sum_{j=1}^{k+1} \Pi_j\right]}{\sum_{j=1}^{k} \Pi_j} \, u'^{-1}\{\Phi_k(v_0)\} > 0$$` | Since the utility function is strictly concave, it follows that ˜ c ( v 0 ) is strictly convex in the promised value v 0 | tagged |  | 910 |
| 53 | 21.3.34b | `$$\hat{c}''(v_0) = \frac{\left[1 - \beta \sum_{j=1}^{k+1} \Pi_j\right]^2}{\left[\sum_{j=1}^{k} \Pi_j\right]^2} \, u''^{...$$` | Next, we evaluate the expression for expected profits in (21 . 3 . 4) at the optimal contract, | tagged |  | 910 |
| 54 | — | `$$P(v_0) = \sum_{j=1}^{k} \Pi_j \left[\overline{y}_j - \hat{c}(v_0)\right] + \beta P(v_0) + \sum_{j=k+1}^{S} \Pi_j \lef...$$` | Next, we evaluate the expression for expected profits in (21 . 3 . 4) at the optimal contract, | untagged_plausible |  | 910 |
| 55 | — | `$$P(v_0) = \frac{\sum_{j=1}^{k} \Pi_j \left[\overline{y}_j - \hat{c}(v_0)\right] + \sum_{j=k+1}^{S} \Pi_j \left[\overli...$$` | which can be rewritten as | untagged_plausible |  | 910 |
| 56 | 21.3.35a | `$$P'(v_0) = -\frac{\sum_{j=1}^{k} \Pi_j}{1 - \beta \sum_{j=1}^{k} \Pi_j} \hat{c}'(v_0) = -u'^{-1}\{\Phi_k(v_0)\} < 0$$` | We can now verify that P ( v 0 ) is strictly concave for v 0 ∈ [ w k -1 , w k ), | tagged |  | 910 |
| 57 | 21.3.35b | `$$P''(v_0) = \frac{\sum_{j=1}^{k+1} \Pi_j}{1 - \beta \sum_{j=1}^{k+1} \Pi_j} \cdot \frac{\left[1 - \beta \sum_{j=1}^{k+...$$` | [NEEDS DESCRIPTION] | tagged |  | 911 |
| 58 | 21.3.36 | `$$\lim_{v_0 \to \overline{w}_k} \Phi_k(v_0) = \Phi_k(\overline{w}_k) = \Phi_{k+1}(\overline{w}_k)$$` | To shed light on the properties of the value function P ( v 0 ) around the promised value w k , we can establish that | tagged |  | 911 |

## Section 21.3.6: Many households

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 59 | 21.3.37a | `$$\text{Prob}\{c_0 = \hat{c}\} = \left(\sum_{s=1}^{k} \Pi_s\right)$$` | For a contract that offers initial promised value v 0 ∈ [ v aut , w S ] , constructed as above, we can compute the dynam | tagged |  | 912 |
| 60 | 21.3.37b | `$$\text{Prob}\{c_0 \leq \overline{\tau}_j\} = \left(\sum_{s=1}^{j} \Pi_s\right), \quad j \geq k$$` | For a contract that offers initial promised value v 0 ∈ [ v aut , w S ] , constructed as above, we can compute the dynam | tagged |  | 912 |
| 61 | 21.3.38a | `$$\text{Prob}\{c_t = \hat{c}\} = \left(\sum_{s=1}^{k} \Pi_s\right)^{t+1}$$` | [NEEDS DESCRIPTION] | tagged |  | 912 |
| 62 | 21.3.38b | `$$\text{Prob}\{c_t \leq \overline{\tau}_j\} = \left(\sum_{s=1}^{j} \Pi_s\right)^{t+1}, \quad j \geq k$$` | After t periods, | tagged |  | 912 |
| 63 | 21.3.39 | `$$f_{j,t} = \text{Prob}(c_t = \overline{\tau}_j)$$` | From the cumulative distribution functions (21 . 3 . 37) and (21 . 3 . 38), it is easy to compute the corresponding dens | tagged |  | 912 |
| 64 | 21.3.40 | `$$B_t = \beta^{-1} B_{t-1} + \left(\sum_{s=1}^{S} \Pi_s \overline{y}_s - \sum_{s=1}^{S} f_{s,t} \overline{\tau}_s\right)$$` | where here we set c j = ˜ c for all j &lt; k . These densities allow us to compute the evolution over time of the moneyl | tagged |  | 912 |
| 65 | 21.3.41 | `$$B_t = (1+r) B_{t-1} + E(y) - \overline{\tau}_S$$` | where here we set c j = ˜ c for all j &lt; k . These densities allow us to compute the evolution over time of the moneyl | tagged |  | 912 |
| 66 | 21.3.42 | `$$P(v_0) = \frac{B_t + \beta P(\overline{w}_S)}{(1+r)^t}$$` | A convenient formula links P ( v 0 ) to the tail behavior of B t , in particular, to the behavior of B t after the consu | tagged |  | 913 |
| 67 | — | `$$B_t = \frac{\overline{\tau}_S - E(y)}{\beta^{-1} - 1} \geq 0$$` | Since the term βP ( w S ) / (1 + r ) t in expression (21 . 3 . 42) will vanish in the limit, the expression implies that | untagged_plausible |  | 913 |

## Section 21.3.7: An example

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 68 | — | `$$\text{Prob}(c_0 = \overline{y}_s) = \frac{1 - \lambda}{\lambda} \lambda^{s-1}$$` | Figures 21.3.3 and 21.3.4 summarize aspects of the optimal contract for a version of our economy in which each household | untagged_plausible |  | 914 |

## Section 21.4: ALagrangian method

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 69 | 21.4.1a | `$$u(c_t) + E_t \sum_{j=1}^{\infty} \beta^j u(c_{t+j}) \geq u(y_t) + \beta v_{\text{aut}}, \; \forall t \geq 0$$` | Marcet and Marimon's approach would be to formulate the problem directly in the space of stochastic processes (i.e., ran | tagged |  | 915 |
| 70 | 21.4.1b | `$$E_{-1} \sum_{t=0}^{\infty} \beta^t u(c_t) \geq v$$` | Marcet and Marimon's approach would be to formulate the problem directly in the space of stochastic processes (i.e., ran | tagged |  | 915 |
| 71 | 21.4.2 | `$$J = E_{-1} \sum_{t=0}^{\infty} \beta^t \left\{ (y_t - c_t) + \alpha_t \left[ E_t \sum_{j=0}^{\infty} \beta^j u(c_{t+j...$$` | The moneylender's Lagrangian is | tagged |  | 916 |
| 72 | 21.4.3 | `$$\sum_{t=0}^{\infty} \beta^t \alpha_t \sum_{j=0}^{\infty} \beta^j u(c_{t+j}) = \sum_{t=0}^{\infty} \beta^t \mu_t u(c_t)$$` | where { α t } ∞ t =0 is a stochastic process of nonnegative Lagrange multipliers on the participation constraint of the  | tagged |  | 916 |
| 73 | 21.4.4 | `$$\mu_t = \mu_{t-1} + \alpha_t, \quad \text{with } \mu_{-1} = 0$$` | [NEEDS DESCRIPTION] | tagged |  | 917 |
| 74 | 21.4.5 | `$$J = E_{-1} \sum_{t=0}^{\infty} \beta^t \left[ (y_t - c_t) + (\mu_t + \phi) u(c_t) \right. \left. - (\mu_t - \mu_{t-1}...$$` | Formula (21 . 4 . 3) can be verified directly. If we substitute formula (21 . 4 . 3) into formula (21 . 4 . 2) and use t | tagged |  | 917 |
| 75 | 21.4.6a | `$$u'(c_t) = \frac{1}{\mu_t + \phi}$$` | For a given value v , we seek a saddle point: a maximum with respect to { c t } , a minimum with respect to { µ t } and  | tagged |  | 917 |
| 76 | 21.4.6b | `$$u(c_t) + E_t \sum_{j=1}^{\infty} \beta^j u(c_{t+j}) - [u(y_t) + \beta r_{aut}] \geq 0, \quad = 0 \text{ if } \alpha_t...$$` | which is a version of equation (21 . 3 . 12). Thus, -( µ t + φ ) equals P ′ ( w ) from the previous section, so that the | tagged |  | 917 |
| 77 | 21.4.6c | `$$E_{-1} \sum_{t=0}^{\infty} \beta^t u(c_t) - v = 0$$` | which is a version of equation (21 . 3 . 12). Thus, -( µ t + φ ) equals P ′ ( w ) from the previous section, so that the | tagged |  | 917 |

## Section 21.5: Insurance with asymmetric information

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 78 | 21.5.1 | `$$P(v) = \max_{\{b_s, w_s\}} \sum_{s=1}^{S} \Pi_s [-b_s + \beta P(w_s)]$$` | One-sided commitment — planner's Bellman equation with promised value $v$ as state: | tagged |  | 919 |
| 79 | 21.5.2 | `$$\sum_{s=1}^{S} \Pi_s [u(\overline{y}_s + b_s) + \beta w_s] = v$$` | where the maximization is subject to the constraints | tagged |  | 919 |
| 80 | 21.5.3 | `$$C_{s,k} \equiv u(\overline{y}_s + b_s) + \beta w_s - [u(\overline{y}_k + b_s) + \beta w_k] \geq 0, \quad s, k \in \ma...$$` | Asymmetric information — add incentive compatibility: | tagged |  | 919 |
| 81 | 21.5.4 | `$$b_s \in [\underline{b}, -\overline{y}_s], \; s \in \mathbf{S}$$` | [NEEDS DESCRIPTION] | tagged |  | 919 |
| 82 | 21.5.5 | `$$w_s \in [-\infty, v_{\max}], \; s \in \mathbf{S}$$` | [NEEDS DESCRIPTION] | tagged |  | 919 |
| 83 | 21.5.6 | `$$-\bar{c}/(1-\beta) \leq P(v) \leq \sum_{s=1}^{S} \Pi_s \overline{y}_s - \bar{c}/(1-\beta)$$` | It is instructive to establish bounds on the value function P ( v ). Consider first a contract that pays a constant amou | tagged |  | 920 |

## Section 21.5.1: Efficiency implies b s -1 ≥ b s , w s -1 ≤ w s

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 84 | — | `$$u(\overline{y}_s + b_s) + \beta w_s \geq u(\overline{y}_k + b_s) + \beta w_k$$` | Asymmetric information — add incentive compatibility: | untagged_plausible |  | 921 |

## Section 21.5.2: Local upward and downward constraints are enough

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 85 | 21.5.7 | `$$u(\overline{y}_s + b_s) + \beta w_s \geq u(\overline{y}_k + b_k) + \beta w_k$$` | Asymmetric information — add incentive compatibility: | tagged |  | 922 |
| 86 | 21.5.8 | `$$u(\overline{y}_{s+1} + b_s) - u(\overline{y}_s + b_s) \geq u(\overline{y}_{s+1} + b_{s+1}) - u(\overline{y}_s + b_{s+1})$$` | Asymmetric information — add incentive compatibility: | tagged |  | 922 |
| 87 | — | `$$u(\overline{y}_{s+1} + b_{s+1}) + \beta w_{s+1} \geq u(\overline{y}_{s+1} + b_s) + \beta w_s$$` | Asymmetric information — add incentive compatibility: | untagged_plausible |  | 922 |

## Section 21.5.5: Coinsurance

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 88 | 21.5.9 | `$$u(\overline{y}_s + b_s) + \beta w_s > u(\overline{y}_{s-1} + b_{s-1}) + \beta w_{s-1}$$` | Asymmetric information — add incentive compatibility: | tagged |  | 924 |

## Section 21.5.6: P ′ ( v ) is a martingale

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 89 | 21.5.10 | `$$-b_s + \beta P(w_s) \geq -b_{s-1} + \beta P(w_{s-1})$$` | Asymmetric information — add incentive compatibility: | tagged |  | 925 |
| 90 | 21.5.11 | `$$\Pi_s \left[1 - \lambda u'(\overline{y}_s + b_s)\right] = \mu_s u'(\overline{y}_s + b_s) - \mu_{s+1} u'(\overline{y}_...$$` | If we let λ and µ s , s = 2 , . . . , S , be Lagrange multipliers associated with the constraints (21 . 5 . 2) and C s,s | tagged |  | 925 |
| 91 | 21.5.12 | `$$\Pi_s \left[P'(w_s) + \lambda\right] = \mu_{s+1} - \mu_s$$` | for s ∈ S , where µ 1 = µ S +1 = 0. (There are no constraints corresponding to µ 1 and µ S +1 .) From the envelope condi | tagged |  | 925 |
| 92 | 21.5.13 | `$$P'(v) = -\lambda$$` | Summing equation (21 . 5 . 12) over s ∈ S and using ∑ S s =1 ( µ s +1 -µ s ) = µ S +1 -µ 1 = 0 and equation (21 . 5 . 13 | tagged |  | 925 |

## Section 21.6.1: Feasibility

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 93 | 21.6.1 | `$$K_t = \sum_{h_t} \pi(h_t) b_t(h_t) \leq RK_{t-1}$$` | Anticipating that our characterization of efficient outcomes will be in terms of sequences of quantities, we let the his | tagged |  | 931 |
| 94 | 21.6.2 | `$$c_t(h_t) + k_t(h_t) \leq y_t(h_t) + Rk_{t-1}(h_{t-1}) + b_t(h_t)$$` | We use a household's history h t to index consumption and private storage at time t ; c t ( h t ) ≥ 0 and k t ( h t ) ≥  | tagged |  | 931 |

## Section 21.6.2: Incentive compatibility

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 95 | 21.6.3 | `$$\Gamma(\hat{g}, \hat{k}; b) \equiv \sum_{t=1}^{T} \beta^{t-1} \sum_{h_t} \pi(h_t) \cdot u\Big(y_t(h_t) + Rk_{t-1}(h_{...$$` | Given a transfer scheme b , the expected utility of following reporting and storage strategy (ˆ y, ˆ k ) is | tagged |  | 932 |
| 96 | 21.6.4 | `$$\Gamma(g, s; b) = \max_{(\hat{g}, \hat{k}) \in \Omega^p} \Gamma(\hat{g}, \hat{k}; b)$$` | given k 0 = 0. An allocation is incentive compatible if | tagged |  | 932 |
| 97 | 21.6.5 | `$$k_t^c(h_t) \equiv b_t(h_t) - k_t(h_t) + Rk_{t-1}(h_{t-1})$$` | Proof: We claim that ( c, 0 , b o , K o ) is incentive feasible where | tagged |  | 932 |
| 98 | 21.6.6 | `$$K_t^c \equiv \sum_{h_t} \pi(h_t) k_t(h_t) + K_t$$` | Proof: We claim that ( c, 0 , b o , K o ) is incentive feasible where | tagged |  | 932 |
| 99 | 21.6.7 | `$$\Gamma(\hat{g}, \hat{k}; b^c) > \Gamma(g, 0; b^c) = \Gamma(g, k; b)$$` | Suppose that ( c, 0 , b o , K o ) is not incentive compatible, i.e., that there exists a reporting and storage strategy  | tagged |  | 933 |
| 100 | — | `$$\Gamma(\hat{g}, \hat{k}; b^c) = \sum_{t=1}^{T} \beta^{t-1} \sum_{h_t} \pi(h_t) u\Big(y_t(h_t) + Rk_{t-1}(h_{t-1}) - \...$$` | After invoking expression (21 . 6 . 5) for transfer payment b o t ( ˆ h t ( h t )), the left side of inequality (21 . 6  | untagged_plausible |  | 933 |
| 101 | — | `$$\Gamma(\hat{g}, K^*; b) > \Gamma(g, k; b)$$` | where we have defined k ∗ t ( h t ) ≡ ˆ k t ( h t ) + k t ( ˆ h t ( h t )). Thus, inequality (21 . 6 . 7) implies that | untagged_suspect |  | 933 |

## Section 21.6.3: Efficient allocation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 102 | — | `$$\text{(P1)} \qquad \max_{(c, k, b, K)} \sum_{t=1}^{T} \beta^{t-1} \sum_{h_t} \pi(h_t) u(c_t(h_t))$$` | An incentive feasible allocation that maximizes ex ante utility is called an efficient allocation. It solves the followi | untagged_plausible |  | 933 |
| 103 | — | `$$\Gamma(g, k; b) = \max_{(\hat{g}, \hat{k}) \in \Omega^p} \Gamma(\hat{g}, \hat{k}; b)$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 933 |
| 104 | — | `$$c_t(h_t) + k_t(h_t) = y_t(h_t) + Rk_{t-1}(h_{t-1}) + b_t(h_t), \quad \forall t, h_t$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 933 |
| 105 | — | `$$K_t + \sum_{h_t} \pi(h_t) k_t(h_t) \leq RK_{t-1}, \quad \forall t$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 933 |
| 106 | — | `$$k_t(h_t) \geq 0, \quad \forall t, h_t$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 933 |
| 107 | — | `$$\text{(P2)} \qquad \max_{c} \sum_{t=1}^{T} \beta^{t-1} \sum_{h_t} \pi(h_t) u(c_t(h_t))$$` | Proposition 2: An incentive feasible allocation ( c, k, b, K ) is efficient if and only if c = c ∗ , where c ∗ is the co | untagged_plausible |  | 934 |
| 108 | — | `$$\sum_{h_T} R^{t-1} [y_t(h_T) - c_t^*(h_t(h_T))] \geq 0, \quad \forall h_T$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 934 |
| 109 | 21.6.8 | `$$u'(c_t(h_t)) = \beta R \sum_{s=1}^{S} \Pi_s u'\left(c_{t+1}(\{h_t, \overline{y}_s\})\right), \quad \forall t, h_t$$` | Central to the proof are the first-order conditions of problem (P2), namely, | tagged |  | 934 |
| 110 | 21.6.9 | `$$\sum_{t=1}^{T} R^{t-1} [y_t(h_T) - c_t(h_t(h_T))] = 0, \quad \forall h_T$$` | Central to the proof are the first-order conditions of problem (P2), namely, | tagged |  | 934 |

## Section 21.6.4: The two-period case

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 111 | — | `$$b_T(\overline{y}_s) = b_s, \quad \forall s \in \mathbf{S}$$` | In a finite horizon model, an immediate implication of the incentive constraints is that transfers in the final period T | untagged_plausible |  | 935 |
| 112 | — | `$$b_T(\{\overline{y}_i, \overline{y}_j\}) = e_{ij}, \quad \forall s, j \in \mathbf{S}$$` | Following Cole and Kocherlakota (2001), we will first characterize the solution to the modified planner's problem (P3) s | untagged_plausible |  | 935 |
| 113 | — | `$$\hat{g}_s(\overline{y}_s) \in \{\overline{y}_{s-1}, \overline{y}_s\}, \quad \text{for } s = 2, 3, \ldots, S$$` | Given T = 2, we state problem (P3) as follows. Choose { b s , e s } S s =1 to maximize | untagged_plausible |  | 936 |
| 114 | — | `$$\hat{g}_1(\overline{y}_1) = \overline{y}_1$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 936 |
| 115 | — | `$$\text{(P3)} \qquad \sum_{s=1}^{S} \Pi_s \left[ u(\overline{y}_s + b_s) + \beta \sum_{s'=1}^{S} \Pi_{s'} u(\overline{y...$$` | Next, suppose that condition (ii) is violated, i.e., for some i ∈ S , | untagged_plausible |  | 937 |
| 116 | — | `$$\Gamma(g, 0; b) = \max_{(\hat{g}, \hat{k}) \in \Omega_0^p} \Gamma(\hat{g}, \hat{k}; b)$$` | (The reverse inequality is obviously inconsistent with the incentive constraints since households are free to store good | untagged_plausible |  | 937 |
| 117 | 21.6.12 | `$$u'(\overline{y}_s + b_s) \geq \beta R \sum_{s'=1}^{S} \Pi_{s'} u'(\overline{y}_{s'} + e_s + \epsilon)$$` | [NEEDS DESCRIPTION] | tagged |  | 938 |
| 118 | — | `$$Z(m) \equiv \max_{k} \left[ u(m - k) + \beta E_y u(y + Rk) \right]$$` | Lemma: Let /epsilon1 , δ &gt; 0 satisfy δ &gt; R/epsilon1 , and define | untagged_plausible |  | 938 |
| 119 | — | `$$W(m) \equiv \max_{k} \left[ u(m - k + \epsilon) + \beta E_y u(y + Rk - \delta) \right]$$` | Proof: Let the unique, weakly increasing sequence of maximizers of the savings problems Z and W be denoted k Z ( m ) and | untagged_plausible |  | 938 |
| 120 | — | `$$u'(m_a - k_Z(m_a)) \leq u'(m_a - k_W(m_a) + \epsilon)$$` | The concavity of u implies that 0 ≤ k Z ( m c ) ≤ k W ( m c ) -/epsilon1. The weak monotonicity of k W implies that k W  | untagged_plausible |  | 938 |
| 121 | — | `$$\Pi_s Z(\overline{y}_s + \Psi_s) + \Pi_{s-1} Z(\overline{y}_{s-1} + \Psi_{s-1}) = \Pi_s Z(\overline{y}_s + \Psi) + \P...$$` | Finally, suppose that condition (iii) is violated, i.e., for some i ∈ S , | untagged_plausible |  | 939 |
| 122 | — | `$$\hat{k}_t^*(h_t) = c_t^*(h_t) - y_t(h_t)$$` | Second, we can rule out Ψ s &gt; Ψ s -1 by constructing an alternative incentive feasible allocation that attains a high | untagged_plausible |  | 939 |
| 123 | — | `$$K_t^* = -\sum_{h_t} \pi(h_t) \sum_{\tau=1}^{t} R^{t-\tau} b_\tau^*(h_t(h_t))$$` | By establishing conditions (i)-(iii), we have in effect shown that any solution to (P3) must satisfy equations (21 . 6 . | untagged_plausible |  | 939 |
| 124 | — | `$$\Phi_s \equiv b_s + R^{-1} e_s \neq b_{s-1} + R^{-1} e_{s-1} \equiv \Phi_{s-1}$$` | By establishing conditions (i)-(iii), we have in effect shown that any solution to (P3) must satisfy equations (21 . 6 . | untagged_plausible |  | 939 |

## Section 21.6.6: Decentralization in a closed economy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 125 | 21.6.13 | `$$\sum_{s=1}^{S} \pi(h_t) \sum_{h_T} R^{t-1} [y_t(h_T) - c_t^*(h_t(h_T))] \geq 0, \quad \forall t$$` | Suppose that consumption allocation c ∗ in Proposition 2 satisfies | tagged |  | 941 |
| 126 | 21.6.14 | `$$r_t \equiv R - 1$$` | In the decentralized equilibrium, let a t ( h t ) and k d t ( h t ) denote bond holdings and storage, respectively, of a | tagged |  | 941 |
| 127 | 21.6.15 | `$$k_t^d(h_t) \equiv K_t^*$$` | In the decentralized equilibrium, let a t ( h t ) and k d t ( h t ) denote bond holdings and storage, respectively, of a | tagged |  | 941 |
| 128 | 21.6.16 | `$$a_t(h_t) \equiv y_t(h_t) - c_t^*(h_t) - K_t^* + RK_{t-1}^* + Ra_{t-1}(h_{t-1})$$` | [NEEDS DESCRIPTION] | tagged |  | 941 |
| 129 | — | `$$a_T(h_T) = -k_T^d(h_T) + \sum_{t=1}^{T} R^{T-t} [y_t(h_T) - c_t^*(h_t(h_T))] + R^{T-1}(k_0^d + a_0) = 0$$` | with a 0 = 0. First, we verify that households are behaving optimally. Note that we have chosen the interest rate so tha | untagged_plausible |  | 941 |
| 130 | — | `$$\sum_{h_t} \pi(h_t) a_t(h_t) = \sum_{h_t} \pi(h_t) \Big[ y_t(h_t) - c_t^*(h_t) - k_t^d(h_t) + Rk_{t-1}^d(h_{t-1}) + R...$$` | where the last equality is implied by K ∗ T = K 0 = a 0 = 0 and (21 . 6 . 9). Second, we verify that the bond market cle | untagged_plausible |  | 942 |
| 131 | — | `$$\sum_{h_t} \pi(h_t) a_t(h_t) = -K_t^* + RK_{t-1}^* - \sum_{h_t} \pi(h_t) \Big[ k_t^d(h_t) - Ra_{t-1}(h_{t-1}, h_t) \B...$$` | After invoking (21 . 6 . 15) and the fact that b ∗ t ( h t ) = c ∗ t ( h t ) -y t ( h t ), we can rewrite this expressio | untagged_plausible |  | 942 |

## Section 21.7: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 132 | 21.A.1 | `$$w = \int \left[ b(e(w,q), a(w)) + \beta \hat{w}(w,q) \right] dF(q) a(w)$$` | Let w denote the discounted utility promised to the agent at the beginning of the period. Given w , the principal select | tagged |  | 944 |
| 133 | 21.A.2 | `$$\int \left[ b(e(w,q), a(w)) + \beta \hat{w}(w,q) \right] dF(q) a(w) \geq \int \left[ b(e(w,q), \hat{a}) + \beta \hat{...$$` | [NEEDS DESCRIPTION] | tagged |  | 944 |
| 134 | 21.A.3 | `$$v(w) = \max_{} \left\{ q - c(w,q) + \beta \; v(\hat{w}(w,q)) \right\} dF(q) a(w)$$` | Equation (21 .A. 1) requires the contract to deliver the promised level of discounted utility. Equation (21 .A. 2) is th | tagged |  | 944 |
| 135 | 21.A.4a | `$$\sum_{C \times W} \Pi(a, \hat{q}, c, w') = P(\hat{q}\|\hat{a}) \sum_{Q \times C \times W} \Pi(a, q, c, w')$$` | In various implementations of this approach, a difficulty can be that the constraint set fails to be convex as a consequ | tagged |  | 945 |
| 136 | 21.A.4b | `$$\Pi(a, q, c, w') \geq 0$$` | In various implementations of this approach, a difficulty can be that the constraint set fails to be convex as a consequ | tagged |  | 945 |
| 137 | 21.A.4c | `$$\sum_{A \times Q \times C \times W} \Pi(a, q, c, w') = 1$$` | [NEEDS DESCRIPTION] | tagged |  | 945 |
| 138 | 21.A.5 | `$$v = \sum_{A \times Q \times C \times W} \{u(c, a) + \beta w'\} \ \Pi(a, q, c, w')$$` | Equation (21 .A. 4 a ) simply states that Prob(¯ a, ¯ q ) = Prob(¯ q \| ¯ a )Prob(¯ a ). The remaining pieces of (21 .A.  | tagged |  | 945 |
| 139 | — | `$$\sum_{Q \times C \times W} \{u(c, a) + \beta w'\} \ \Pi(c, w'\|q, a) P(q\|\hat{a}) \geq \sum_{Q \times C \times W} \{u(...$$` | The counterpart to Spear-Srivastava's equation (21 .A. 2) for each a, ˆ a is | untagged_plausible |  | 945 |
| 140 | — | `$$\Pi(c, w'\|q, a) P(q\|\hat{a}) = \Pi(c, w', q\|\hat{a}) \cdot \frac{P(q\|\hat{a})}{P(q\|a)} = \Pi(c, w', q\|\hat{a}) \cdot ...$$` | Here Π( c, w ′ \| q, a ) P ( q \| ˆ a ) is the probability of ( c, w ′ , q ) if the agent claims to be working a but is ac | untagged_plausible |  | 945 |
| 141 | 21.A.6 | `$$\sum_{Q \times C \times W} \{u(c, a) + \beta w'\} \Pi(c, w'\|q, a) P(q\|\hat{a}) \geq \sum_{Q \times C \times W} \{u(c,...$$` | To write the incentive constraint as | tagged |  | 946 |
| 142 | 21.A.7 | `$$v(w) = \max_{\{q, c, w'\}} \{q - c + \beta v(w')\} \Pi(a, q, c, w')$$` | Multiplying both sides by the unconditional probability P ( a ) gives expression (21 .A. 6). | tagged |  | 946 |
| 143 | 21.A.6 | `$$\sum_{Q \times C \times W} \{u(c, a) + \beta w'\} \ \Pi(a, q, c, w') \geq \sum_{Q \times C \times W} \{u(c, \hat{a}) ...$$` | The Bellman equation for the principal's problem is | tagged |  | 946 |
| 144 | — | `$$E \sum_{t=0}^{\infty} \beta^t u(c_t), \qquad \beta \in (0,1)$$` | A household orders sequences { c t } ∞ t =0 by | untagged_plausible |  | 947 |
| 145 | — | `$$\text{Prob}(y_s = \overline{y}_s) = \frac{1 - \lambda}{1 - \lambda^S} \lambda^{s-1}$$` | Consider the model in the text of the village with a moneylender. The village consists of a large number (e.g., a contin | untagged_plausible |  | 948 |
| 146 | — | `$$E \sum_{t=0}^{\infty} \beta^t \ (w_t - \omega_t)$$` | that he supplies inelastically to work either permanently for 'the company' or each period in a new one-period job in th | untagged_plausible |  | 949 |
| 147 | — | `$$v_{\text{spot}} = \frac{Eu(w)}{1 - \beta}$$` | The company's discounted expected profits are | untagged_plausible |  | 949 |
| 148 | — | `$$\text{Prob}(y_s = \overline{y}_s) = \frac{1 - \lambda}{1 - \lambda^S} \lambda^{s-1}$$` | The worker is free to walk away from the company at the start of any period, but must then stay in the spot labor market | untagged_plausible |  | 949 |
| 149 | 1 | `$$P(v) = \max_{\Pi^0(b,w,g)} \sum_{\substack{b \in B, w \in W \\ g \in Y}} \{-b + \beta P(w)\} \ \Pi^0(b, w, g)$$` | One-sided commitment — planner's Bellman equation with promised value $v$ as state: | tagged |  | 950 |
| 150 | 2 | `$$v = \sum_{\substack{b \in B, w \in W \\ g \in Y}} \{u(g + b) + \beta w\} \ \Pi^0(b, w, g)$$` | Discretize the set of transfers B and the set of continuation values W . We assume that the discrete set B ⊂ ( a -y S ,  | tagged |  | 950 |
| 151 | — | `$$\sum_{b \in W} \{u(g + b) + \beta w\} \ \Pi^0(b, w\|g) \geq \sum_{b \in W} \{u(\hat{g} + b) + \beta w\} \ \Pi^0(b, w\|\...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 950 |
| 152 | 3 | `$$\forall (g, \hat{g}) \in Y \times Y$$` | [NEEDS DESCRIPTION] | tagged |  | 950 |
| 153 | 4 | `$$\Pi^0(b, w, g) = \Pi(g) \Pi^0(b, w\|g) \qquad \forall (b, w, g) \in B \times W \times Y$$` | [NEEDS DESCRIPTION] | tagged |  | 950 |
| 154 | 5 | `$$\sum_{b \in W \times Y} \Pi^0(b, w, g) = 1$$` | [NEEDS DESCRIPTION] | tagged |  | 950 |
| 155 | — | `$$\text{Prob}(b, w_{s+1}, y_j \| w_s) \equiv \Pi^{ws}(b, w_{s+1}, y_j)$$` | - c. Notice the following probability laws: | untagged_plausible |  | 951 |
| 156 | — | `$$E_{-1} \sum_{t=0}^{\infty} \beta^t W(T_t), \quad \beta \in (0,1)$$` | W is an increasing, twice continuously differentiable, strictly convex function that satisfies W (0) = 0 , W ′ (0) = 0 , | untagged_plausible |  | 952 |
| 157 | — | `$$v_{\text{aut}} = E \sum_{t=0}^{\infty} \beta^t W(g_t)$$` | where E -1 is the mathematical expectation before g 0 is realized. If it cannot borrow or lend, the government's budget  | untagged_plausible |  | 952 |
| 158 | — | `$$E \sum_{t=0}^{\infty} \beta^t (T_t - g_t)$$` | The IMF itself is able to borrow and lend at a constant risk-free gross rate of interest of R = β -1 . The IMF offers th | untagged_plausible |  | 952 |

## Flagged for Review (1 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 933

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 933
```
