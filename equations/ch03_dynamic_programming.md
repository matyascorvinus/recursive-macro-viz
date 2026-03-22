# Chapter 3: Dynamic Programming

**Lines**: 3144–3421 | **Pages**: 139–148 | **Equations**: 9 tagged, 24 untagged plausible, 2 untagged suspect | **Viz keys**: 1


## Section 3.1: Sequential problems

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 3.1.1 | `$$\sum_{t=0}^{\infty} \beta^t r(x_t, u_t)$$` | Value function definition: | tagged |  | 0 |
| 2 | 3.1.2 | `$$\begin{aligned} u_t &= h(x_t) \\ x_{t+1} &= g(x_t, u_t) \end{aligned}$$` | Recursive policy function form: | tagged |  | 0 |
| 3 | 3.1.3 | `$$V(x_0) = \max_{\{u_t\}_{t=0}^{\infty}} \sum_{t=0}^{\infty} \beta^t r(x_t, u_t)$$` | Value function definition: | tagged |  | 0 |
| 4 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t u\left(c_t^i\right)$$` | where again the maximization is subject to x t +1 = g ( x t , u t ), with x 0 given. Of course, we cannot possibly expec | untagged_suspect |  | 139 |
| 5 | — | `$$c_t^i + b_t^i = R^{-1} b_{t+1}^i + y_t^i$$` | Our task has become jointly to solve for V ( x ) , h ( x ), which are linked by the Bellman equation | untagged_plausible |  | 139 |
| 6 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t \left(b_t^i\right)^2 < +\infty$$` | The maximizer of the right side of equation (3 . 1 . 5) is a policy function h ( x ) that satisfies | untagged_plausible |  | 139 |
| 7 | — | `$$b_{t+1}^1(s_t = 0) = b_t^1 - .25$$` | 2. This solution is approached in the limit as j →∞ by iterations on | untagged_plausible |  | 140 |
| 8 | — | `$$b_{t+1}^1(s_t = 1) = b_t^1 + .25$$` | Since the value function is differentiable, the first-order necessary condition for problem (3 . 1 . 4) becomes | untagged_plausible |  | 140 |
| 9 | — | `$$b_{t+1}^2(s_t = 0) = b_t^2 + .25$$` | If we also assume that the policy function h ( x ) is differentiable, differentiation of expression (3 . 1 . 6) yields | untagged_plausible |  | 140 |
| 10 | — | `$$b_{t+1}^2(s_t = 1) = b_t^2 - .25$$` | When the states and controls can be defined in such a way that only u appears in the transition equation, i.e., ˜ x = g  | untagged_plausible |  | 140 |

## Section 3.1.1: Three computational methods

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 11 | — | `$$y_t = \varepsilon_t - \mathcal{Z}\varepsilon_{t-1}$$` | Value function iteration. The first method proceeds by constructing a sequence of value functions and associated policy  | untagged_plausible |  | 141 |
| 12 | — | `$$y_t = a_t - \tilde{Z}a_{t-1}$$` | Euler equation (first-order condition + Benveniste-Scheinkman): | untagged_plausible | [VIZ: Euler Equation Residuals] | 141 |
| 13 | — | `$$y_t = \sum_{j=1}^{\infty} A_j y_{t-j} + a_t$$` | 2. Generate a new policy u = h j +1 ( x ) that solves the two-period problem | untagged_plausible |  | 141 |

## Section 3.1.2: Cobb-Douglas transition, logarithmic preferences

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 14 | — | `$$\sum_{t=0}^{\infty} \beta^t \ln(c_t)$$` | Brock and Mirman (1972) used the following optimal growth example. 7 A planner chooses sequences { c t , k t +1 } ∞ t =0 | untagged_plausible |  | 142 |
| 15 | 3.1.11 | `$$k_{t+1} + c_t = Ak_t^\alpha$$` | Brock-Mirman closed form (log utility + Cobb-Douglas): | tagged |  | 142 |
| 16 | 3.1.12 | `$$v(k) = E + F \ln k$$` | Here is how the guess-and-verify method applies to this problem. Since we already know the answer, we'll guess a functio | tagged |  | 143 |
| 17 | 3.1.13 | `$$\hat{k} = \frac{\beta F}{1 + \beta F} A k^\alpha$$` | Sample Euler equation (Ramsey growth model): | tagged |  | 143 |
| 18 | 3.1.14 | `$$\hat{k} = \beta \alpha A k^\alpha$$` | Brock-Mirman closed form (log utility + Cobb-Douglas): | tagged |  | 143 |

## Section 3.1.3: Euler equations

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 19 | — | `$$\sum_{t=0}^{\infty} \beta^t r(x_t, u_t)$$` | Value function definition: | untagged_suspect |  | 144 |

## Section 3.1.4: A sample Euler equation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 20 | — | `$$x_{t+1} = g(x_t, u_t)$$` | Recursive policy function form: | untagged_plausible |  | 144 |
| 21 | — | `$$V(x_0) = \max_{\{u_t, x_{t+1}\}_{t=0}^{\infty}} \sum_{t=0}^{\infty} \beta^t r(x_t, u_t)$$` | Value function definition: | untagged_plausible |  | 144 |
| 22 | — | `$$u_t = h(x_t)$$` | Recursive policy function form: | untagged_plausible |  | 144 |
| 23 | — | `$$1 = \beta \frac{u'(c_{t+1})}{u'(c_t)} f'(k_{t+1})$$` | Sample Euler equation (Ramsey growth model): | untagged_plausible |  | 145 |

## Section 3.2: Stochastic control problems

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 24 | 3.2.1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t r(x_t, u_t), \quad 0 < \beta < 1$$` | Value function definition: | tagged |  | 145 |
| 25 | 3.2.2 | `$$x_{t+1} = g(x_t, u_t, \epsilon_{t+1})$$` | Recursive policy function form: | tagged |  | 145 |
| 26 | — | `$$V_{j+1}(\bar{x}) = \max\{r(\bar{x}, \tilde{x}) + \beta V_j(\tilde{x})\}$$` | The problem is to maximize expression (3 . 2 . 1) subject to equation (3 . 2 . 2) by choice of a 'policy' or 'contingenc | untagged_plausible |  | 146 |
| 27 | — | `$$r_1(x, u) + r_2(x, u) g_2(x, u) = 0$$` | where E { V [ g ( x, u, /epsilon1 )] \| x } = ∫ V [ g ( x, u, /epsilon1 )] dF ( /epsilon1 ) and where V ( x ) is the opti | untagged_plausible |  | 146 |
| 28 | — | `$$V'(x) = r_1[x, h(x)] + r_2[x, h(x)] h'(x)$$` | Benveniste-Scheinkman formula (derivative of the value function): | untagged_plausible |  | 146 |
| 29 | — | `$$+ \beta V'\{g[x, h(x)]\} \cdot h'(x)$$` | ∣ which we obtained simply by differentiating the right side of equation (3 . 2 . 3), passing the differentiation operat | untagged_plausible |  | 146 |
| 30 | — | `$$V'(x) = r_1[x, h(x)]$$` | Benveniste-Scheinkman formula (derivative of the value function): | untagged_plausible |  | 146 |
| 31 | — | `$$V_{j+1}(\bar{x}) = \max\{r(\bar{x}, \tilde{x}) + \beta V_j(\tilde{x})\}$$` | Substituting this formula into the first-order necessary condition for the problem gives the stochastic Euler equation w | untagged_plausible |  | 146 |

## Section 3.3: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 32 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t \ln c_t$$` | Value function definition: | untagged_plausible |  | 147 |
| 33 | — | `$$J_0(k_0, \theta_0) = E_0 \sum_{t=0}^{\infty} \beta^t \ln\left(A k_t^\alpha \theta_t - h_0 A k_t^\alpha \theta_t\right)$$` | Consider the following algorithm. Guess at a policy of the form k t +1 = h 0 ( Ak α t θ t ) for any constant h 0 ∈ (0 ,  | untagged_plausible |  | 147 |
| 34 | — | `$$\ln\left(Ak^\alpha \theta - K'\right) + \beta E J_0\left(K', \theta'\right)$$` | Next choose a new policy h 1 by maximizing | untagged_plausible |  | 147 |
| 35 | — | `$$J_1(k_0, \theta_0) = E_0 \sum_{t=0}^{\infty} \beta^t \ln\left(A k_t^\alpha \theta_t - h_1 A k_t^\alpha \theta_t\right)$$` | where k ′ = h 1 Ak α θ . Then form | untagged_plausible |  | 147 |

## Flagged for Review (2 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 139, 144

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 139,144
```
