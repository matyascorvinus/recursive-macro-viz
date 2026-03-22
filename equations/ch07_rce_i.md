# Chapter 7: Recursive Competitive Equilibrium I

**Lines**: 5933–6595 | **Pages**: 257–280 | **Equations**: 51 tagged, 29 untagged plausible, 7 untagged suspect | **Viz keys**: 1


## Section 7.2: Example: adjustment costs

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | — | `$$E\sum_{t=0}^{\infty} \beta^t y_t, \quad \text{where} \quad 0 < \beta < 1$$` | This section describes a model of a competitive market with producers who face adjustment costs. 2 In the course of the  | untagged_plausible |  | 257 |
| 2 | — | `$$\alpha \in [0, .5)$$` | This section describes a model of a competitive market with producers who face adjustment costs. 2 In the course of the  | untagged_plausible |  | 257 |
| 3 | — | `$$\sum_{t=0}^{\infty} \beta^t y_t$$` | subject to y 0 being a given initial condition. Here β ∈ (0 , 1) is a discount factor, and d &gt; 0 measures a cost of a | untagged_plausible |  | 257 |
| 4 | — | `$$\beta \in (0, 1)$$` | where A 0 &gt; 0 , A 1 &gt; 0 and Y t is the market-wide level of output, being the sum of output of n identical firms.  | untagged_plausible |  | 257 |
| 5 | — | `$$F(0) = 0$$` | Substituting equation (7 . 2 . 3) into equation (7 . 2 . 2) gives | untagged_suspect |  | 258 |
| 6 | — | `$$F(B) = 1$$` | The firm's incentive to forecast the market price translates into an incentive to forecast the level of market output Y  | untagged_suspect |  | 258 |
| 7 | — | `$$B > 0$$` | where the maximization is subject to the perceived law of motion Y ′ = H ( Y ). Here ′ denotes next period's value of a  | untagged_suspect |  | 258 |
| 8 | — | `$$\sum_{t=0}^{\infty} \beta^t y_t$$` | Noting that for this problem the control is y ′ and applying the BenvenisteScheinkman formula from chapter 3 gives | untagged_plausible |  | 258 |
| 9 | — | `$$\beta \in (0, 1)$$` | Substituting this equation into equation (7 . 2 . 6) gives | untagged_plausible |  | 258 |
| 10 | — | `$$y_t = w$$` | In the process of solving its Bellman equation, the firm sets an output path that satisfies equation (7 . 2 . 7), taking | untagged_suspect | [VIZ: Cobweb / RE Convergence] | 258 |
| 11 | 7.2.9 | `$$y_{t+1} = h(y_t, Y_t)$$` | The firm's optimal policy function is | tagged |  | 259 |
| 12 | 7.2.10 | `$$Y_{t+1} = nh(Y_t/n, Y_t)$$` | Then with n identical firms, setting Y t = ny t makes the actual law of motion for output for the market | tagged |  | 259 |

## Section 7.2.1: A planning problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 13 | 7.2.11 | `$$S_t = S(Y_t, Y_{t+1}) = \int_0^{Y_t} (A_0 - A_1 x) dx - .5d(Y_{t+1} - Y_t)^2$$` | For convenience we set n = 1. To construct a planning problem, we first compute the sum S t of consumer and producer sur | tagged |  | 260 |
| 14 | 7.2.12 | `$$\sum_{t=0}^{\infty} \beta^t S(Y_t, Y_{t+1})$$` | The first term is the area under the demand curve. The planning problem is to choose a production plan to maximize | tagged |  | 260 |
| 15 | 7.2.13 | `$$V(Y) = \max_{Y'} \left\{ A_0 Y - \frac{A_1}{2} Y^2 - .5d(Y' - Y)^2 + \beta V(Y') \right\}$$` | subject to an initial condition Y 0 . The Bellman equation for the planning problem is | tagged |  | 260 |
| 16 | 7.2.14 | `$$-d(Y' - Y) + \beta V'(Y') = 0$$` | The Euler equation is | tagged |  | 260 |
| 17 | 7.2.15 | `$$V'(Y) = \beta A_1 - A_1 Y + d(Y' - Y)$$` | Applying the Benveniste-Scheinkman formula gives | tagged |  | 261 |
| 18 | 7.2.16 | `$$\beta A_0 + dY_t - [\beta A_1 + d(1 + \beta)] Y_{t+1} + dY_{t+2} = 0$$` | Substituting this into equation (7 . 2 . 14) and rearranging gives | tagged |  | 261 |

## Section 7.3: Recursive competitive equilibrium

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 19 | 7.3.1 | `$$v(x, X, Z) = \max_u \{ R(x, X, Z, u) + \beta v(x', X', Z') \}$$` | Representative agent Bellman equation ("Big K, little k"): | tagged |  | 262 |
| 20 | 7.3.2 | `$$x' = g(x, X, Z, u)$$` | where ′ denotes next period's value, and where the maximization is subject to the restrictions: | tagged |  | 262 |
| 21 | 7.3.3 | `$$X' = G(X, Z)$$` | where ′ denotes next period's value, and where the maximization is subject to the restrictions: | tagged |  | 262 |
| 22 | 7.3.4 | `$$Z' = \zeta(Z)$$` | [NEEDS DESCRIPTION] | tagged |  | 262 |
| 23 | 7.3.5 | `$$u = h(x, X, Z)$$` | Here g describes the impact of the representative agent's controls u on his state x ′ ; G and ζ describe his beliefs abo | tagged |  | 262 |
| 24 | 7.3.6 | `$$X' = G_A(X, Z)$$` | To make the representative agent representative, we impose X = x , but only 'after' we have solved the agent's decision  | tagged |  | 262 |

## Section 7.4.1: Planning problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 25 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t \left\{ f_t + (f_1 + \theta_t) N_t - \frac{f_2}{2} N_t^2 - \frac{d}{2} n_t^2 \right\}$$` | A planner chooses a contingency plan for new entrants n t to maximize | untagged_plausible |  | 263 |
| 26 | 7.4.1 | `$$\begin{aligned} \theta_{t+1} &= \rho \theta_t + \sigma_\theta \epsilon_{t+1} \\ N_{t+1} &= \delta N_t + n_{t-3} \end{...$$` | subject to the laws of motion | tagged |  | 263 |
| 27 | 7.4.2 | `$$\bar{X}_{t+1} = \left( \bar{A} - \bar{B}F \right) \bar{X}_t + C \epsilon_{t+1}$$` | problem is then a law of motion X t +1 = ( A -BF ) X t + C/epsilon1 t +1 and a decision rule n t = -FX t . | tagged |  | 264 |

## Section 7.4.2: Decentralization

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 28 | 7.4.3 | `$$w_t = f_1 - f_2 N_t + \theta_t$$` | A firm and a representative household are price takers in a recursive competitive equilibrium. The firm faces a competit | tagged |  | 264 |
| 29 | 7.4.4 | `$$E_0 \sum_{t=0}^{\infty} \beta^t \left\{ w_t N_t - \frac{d}{2} n_t^2 \right\}$$` | The first-order condition for the firm's problem is | tagged |  | 264 |
| 30 | 7.4.5 | `$$N_{t+j} = \delta^{j-3} N_{t+3} + \delta^{j-4} n_{t+1} + \delta^{j-5} n_{t+1} + \ldots \delta n_{t+j-3} + n_{t+j-4}$$` | A representative household chooses a contingency plan for { n t , N t +4 } ∞ t =0 to maximize subject to (7 . 4 . 1) and | tagged |  | 264 |
| 31 | — | `$$\frac{\partial \sum_{j=0}^{\infty} \beta^j w_{t+j} N_{t+j}}{\partial n_t} = \beta^3 \sum_{j=0}^{\infty} (\beta \delta...$$` | A representative household chooses a contingency plan for { n t , N t +4 } ∞ t =0 to maximize subject to (7 . 4 . 1) and | untagged_plausible |  | 264 |
| 32 | 7.4.6 | `$$n_t = d^{-1} E_t \beta^3 \sum_{j=0}^{\infty} (\beta \delta)^j w_{t+j+3}, \quad t \geq 0$$` | [NEEDS DESCRIPTION] | tagged |  | 264 |
| 33 | — | `$$\bar{X}_{t+1} = \left( \bar{A} - \bar{B}F \right) \bar{X}_t + C \epsilon_{t+1}$$` | It follows that the first-order conditions for maximizing (7 . 4 . 4) subject to (7 . 4 . 1) are | untagged_suspect |  | 265 |
| 34 | — | `$$w_t = S_w \bar{X}_t$$` | To formulate the firm's and household's problems within a recursive competitive equilibrium, we can guess that the shado | untagged_plausible |  | 265 |

## Section 7.5: Equilibrium occupational choice

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 35 | 7.5.1 | `$$Y_t = f_0 + f_1 \begin{bmatrix} U_t \\ S_t \end{bmatrix} - .5 \begin{bmatrix} U_t \\ S_t \end{bmatrix}' f_2 \begin{bm...$$` | Output of a single good is produced via the following production function: | tagged |  | 265 |
| 36 | 7.5.2 | `$$\begin{aligned} U_{t+1} &= \delta_U U_t + n_{Ut} \\ S_{t+1} &= \delta_S S_t + n_{St-2} \end{aligned}$$` | where U t is a stock of skilled labor and S t is a stock of unskilled labor, and f 2 is a positive semi-definite matrix  | tagged |  | 266 |
| 37 | 7.5.3 | `$$n_{Ut} + n_{St} = n_t$$` | where flows into the two types of skills are restricted by | tagged |  | 266 |
| 38 | 7.5.4 | `$$n_{t+1} = \mu_n (1 - \rho) + \rho n_t + \sigma_n \epsilon_{t+1}$$` | where n t is an exogenous flow of new entrants into the labor market governed by the stochastic process | tagged |  | 266 |

## Section 7.5.1: A planning problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 39 | 7.5.5 | `$$E_0 \sum_{t=0}^{\infty} \beta^t \left\{ f_0 + f_1 \begin{bmatrix} U_t \\ S_t \end{bmatrix} - .5 \begin{bmatrix} U_t \...$$` | Let's start with a planning problem, then construct a competitive equilibrium. Given initial conditions ( U 0 , S 0 , n  | tagged |  | 267 |
| 40 | 7.5.6 | `$$X_{t+1} = (A - BF) X_t + C \epsilon_{t+1}$$` | subject to (7 . 5 . 2), (7 . 5 . 3), (7 . 5 . 4). This is a stochastic discounted optimal linear regulator problem. Defi | tagged |  | 267 |
| 41 | 7.5.7 | `$$\begin{bmatrix} w_{Ut} \\ w_{St} \end{bmatrix} = f_1 - f_2 \begin{bmatrix} U_t \\ S_t \end{bmatrix} = \begin{bmatrix}...$$` | Define shadow wages | tagged |  | 267 |
| 42 | — | `$$E_0 \beta \sum_{j=1}^{\infty} (\beta \delta_U)^{j-1} w_{Ut+j} = \beta S_U \left( I - (A - BF) \beta \delta_U \right)^...$$` | where S U and S S are the appropriate selector vectors. The expected present value of entering school to become an unski | untagged_plausible |  | 267 |
| 43 | — | `$$E_0 \beta^3 \sum_{j=3}^{\infty} (\beta \delta_S)^{j-3} w_{St+j} = \beta^3 S_S \left( I - (A - BF) \beta \delta_S \rig...$$` | and the expected present value of entering school at t to become a skilled worker is | untagged_plausible |  | 267 |

## Section 7.5.2: Decentralization

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 44 | 7.5.8 | `$$E_0 \sum_{t=0}^{\infty} \beta^t \left\{ f_0 + f_1 \begin{bmatrix} U_t \\ S_t \end{bmatrix} - .5 \begin{bmatrix} U_t \...$$` | We can decentralize the planning problem by finding a recursive competitive equilibrium whose allocation matches that as | tagged |  | 268 |
| 45 | 7.5.9 | `$$E_0 \sum_{t=0}^{\infty} \beta^t \left\{ w_{Ut} U_t + w_{St} S_t - \frac{e}{2} n_{St}^2 \right\}$$` | A representative family faces wages { w St , w Ut } as a price taker and chooses contingency plans for { n St , U t +1 , | tagged |  | 268 |
| 46 | 7.5.10 | `$$\begin{bmatrix} w_{Ut} \\ w_{St} \end{bmatrix} = U_e \hat{X}_t$$` | subject to the perceived law of motion for w Ut , w St | tagged |  | 268 |
| 47 | 7.5.11 | `$$\beta E_t \sum_{j=1}^{\infty} (\beta \delta_U)^j w_{Ut+j} = E_t \beta^3 \sum_{j=3}^{\infty} (\beta \delta_S)^{j-3} w_...$$` | In the spirit of Siow (1984) and Sherwin Rosen, it is interesting to focus on the special case in which e = 0. Here the  | tagged |  | 268 |

## Section 7.6: Markov perfect equilibrium

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 48 | 7.6.1 | `$$R_{it} = p_t y_{it} - .5d(y_{it+1} - y_{it})^2$$` | It is instructive to consider a dynamic model of duopoly. A market has two firms. Each firm recognizes that its output d | tagged |  | 269 |
| 49 | 7.6.2 | `$$p_t = A_0 - A_1 (y_{1t} + y_{2t})$$` | There is a demand curve | tagged |  | 269 |
| 50 | 7.6.3 | `$$R_{it} = A_0 y_{it} - A_1 y_{it}^2 - A_1 y_{it} y_{-i,t} - .5d(y_{it+1} - y_{it})^2$$` | Substituting the demand curve into equation (7 . 6 . 1) lets us express the return as | tagged |  | 269 |
| 51 | — | `$$\sum_{t=0}^{\infty} \beta^t R_{it}$$` | where y -i,t denotes the output of the firm other than i . Firm i chooses a decision rule that sets y it +1 as a functio | untagged_suspect |  | 269 |
| 52 | 7.6.4 | `$$v_i(y_{it}, y_{-i,t}) = \max_{y_{it+1}} \left\{ R_{it} + \beta v_i(y_{it+1}, y_{-i,t+1}) \right\}$$` | Given the function f -i , the Bellman equation of firm i is | tagged |  | 269 |
| 53 | 7.6.5 | `$$y_{-i,t+1} = f_{-i}(y_{-i,t}, y_{it})$$` | where the maximization is subject to the perceived decision rule of the other firm | tagged |  | 270 |

## Section 7.6.1: Computation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 54 | 7.6.6 | `$$v_i^{j+1}(y_{it}, y_{-i,t}) = \max_{y_{it+1}} \left\{ R_{it} + \beta v_i^j(y_{it+1}, y_{-i,t+1}) \right\}$$` | If it exists, a Markov perfect equilibrium can be computed by iterating to convergence on the pair of Bellman equations  | tagged |  | 270 |
| 55 | 7.6.7 | `$$y_{-i,t+1} = f_{-i}^j(y_{-i,t}, y_{it+1}, y_{-i,t+1})$$` | where the maximization is subject to | tagged |  | 270 |

## Section 7.7: Linear Markov perfect equilibria

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 56 | 7.7.1 | `$$x_{t+1} = A_t x_t + B_{1t} u_{1t} + B_{2t} u_{2t}$$` | We now consider the following two-player, linear quadratic dynamic game . An ( n × 1) state vector x t evolves according | tagged |  | 271 |
| 57 | 7.7.2 | `$$- \sum_{t=t_0}^{t_1} \left\{ x_t' R_1 x_t + u_{1t}' Q_1 u_{1t} + u_{1t}' S_1 u_{2t} \right\}$$` | where u jt is a ( k j × 1) vector of controls of player j . We start with a finite horizon formulation, where t 0 is the | tagged |  | 271 |
| 58 | 7.7.3 | `$$- \sum_{t=t_0}^{t_1} \left\{ x_t' R_2 x_t + u_{2t}' Q_2 u_{2t} + u_{2t}' S_2 u_{1t} \right\}$$` | where R 1 and S 1 are positive semidefinite and Q 1 is positive definite. Player 2 maximizes where R 2 and S 2 are posit | tagged |  | 271 |
| 59 | — | `$$u_{jt} = -F_{jt} x_t, \quad t = t_0, \ldots, t_1 - 1$$` | We formulate a Markov perfect equilibrium as follows. Player j employs linear decision rules | untagged_plausible |  | 271 |
| 60 | — | `$$- \sum_{t=t_0}^{t_1} \left\{ x_t' (R_1 + F_{2t}' S_1 F_{2t}) x_t + u_{1t}' Q_1 u_{1t} \right\}$$` | Player 1's problem is to maximize subject to | untagged_plausible |  | 272 |
| 61 | — | `$$x_{t+1} = (A_t - B_{2t} F_{2t}) x_t + B_{1t} u_{1t}$$` | Player 1's problem is to maximize subject to | untagged_plausible |  | 272 |
| 62 | 7.7.4 | `$$F_{1t} = (B_{1t}' P_{1t+1} B_{1t} + Q_1)^{-1} B_{1t}' P_{1t+1} (A_t - B_{2t} F_{2t})$$` | The solution of player 1's problem is given by | tagged |  | 272 |
| 63 | 7.7.5 | `$$\begin{aligned} P_{1t} &= (A_t - B_{2t} F_{2t})' P_{1t+1} (A_t - B_{2t} F_{2t}) + (R_1 + F_{2t}' S_1 F_{2t}) \\ &\qua...$$` | The solution of player 1's problem is given by | tagged |  | 272 |
| 64 | 7.7.6 | `$$F_{2t} = (B_{2t}' P_{2t+1} B_{2t} + Q_2)^{-1} B_{2t}' P_{2t+1} (A_t - B_{1t} F_{1t})$$` | The solution of player 2's problem is | tagged |  | 272 |
| 65 | 7.7.7 | `$$\begin{aligned} P_{2t} &= (A_t - B_{1t} F_{1t})' P_{2t+1} (A_t - B_{1t} F_{1t}) + (R_2 + F_{1t}' S_2 F_{1t}) \\ &\qua...$$` | where P 2 t solves the following matrix Riccati difference equation, with terminal condition P 2 t 1 = 0: | tagged |  | 272 |

## Section 7.7.1: An example

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 66 | — | `$$C_{it} = c_{i1} + c_{i2} I_{it} + .5 c_{i3} I_{it}^2$$` | The firms' cost functions are | untagged_plausible |  | 274 |
| 67 | — | `$$E_{it} = c_{i1} + c_{i2} q_{it} + .5 c_{i3} q_{it}^2$$` | Inventories obey the laws of motion | untagged_plausible |  | 274 |
| 68 | — | `$$I_{i,t+1} = (1 - \delta) I_{it} + q_{it} - S_{it}$$` | Demand is governed by the linear schedule | untagged_plausible |  | 274 |
| 69 | — | `$$S_t = d p_t + B$$` | where S t = [ S 1 t S 2 t ] ′ , d is a (2 × 2) negative definite matrix, and B is a vector of constants. Firm i maximize | untagged_plausible |  | 274 |
| 70 | — | `$$\lim_{T \to \infty} \frac{1}{T} \sum_{t=0}^{T} (p_{it} S_{it} - E_{it} - C_{it})$$` | by choosing a decision rule for price and quantity of the form | untagged_plausible |  | 274 |
| 71 | — | `$$s_{it} = F_{it}$$` | In the web site for the book, we supply a Matlab program nnash.m that computes a Markov perfect equilibrium of the linea | untagged_plausible |  | 274 |
| 72 | — | `$$- \sum_{t=0}^{\infty} \left\{ x_t' r x_t + 2 x_t' w u_{it} + u_{it}' q_{ii} u_{it} + u_{jt}' s_i u_{it} + 2 u_{jt}' m...$$` | subject to the law of motion | untagged_plausible |  | 274 |

## Section 7.8: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 73 | — | `$$x_{t+1} = a x_t + b_1 u_{1t} + b_2 u_{2t}$$` | A competitive firm seeks to maximize | untagged_plausible |  | 275 |
| 74 | 1 | `$$\sum_{t=0}^{\infty} \beta^t R_t$$` | where β ∈ (0 , 1), and time t revenue R t is | tagged |  | 275 |
| 75 | 3 | `$$p_t = A_0 - A_1 Y_t, \quad A_0, A_1 > 0$$` | where p t is the price of output, and y t is the time t output of the firm. Here . 5 d ( y t +1 -y t ) 2 measures the fi | tagged |  | 275 |
| 76 | 4 | `$$Y_{t+1} = H_0 + H_1 Y_t$$` | where Y t is the market level of output, which the firm takes as exogenous, and which the firm believes follows the law  | tagged |  | 276 |
| 77 | 5 | `$$y_{t+1} = h_0 + h_1 y_t + h_2 Y_t$$` | - c. Use the Matlab program olrp.m to solve the firm's problem for the following parameter values: A 0 = 100 , A 1 = . 0 | tagged |  | 276 |
| 78 | 1 | `$$\sum_{t=0}^{\infty} \beta^t S_t$$` | A planner seeks to maximize the welfare criterion | tagged |  | 277 |
| 79 | — | `$$S_t = S(Y_t, Y_{t+1}) = \int_0^{Y_t} (A_0 - A_1 x) dx - .5d(Y_{t+1} - Y_t)^2$$` | where S t is 'consumer surplus plus producer surplus' defined to be | untagged_suspect |  | 277 |
| 80 | 1 | `$$\sum_{t=0}^{\infty} \beta^t R_{it}$$` | An industry consists of two firms that jointly face the industry-wide inverse demand curve p t = A 0 -A 1 Y t , where no | tagged |  | 277 |
| 81 | — | `$$u(c_t) + \delta \sum_{j=1}^{T-t} \beta^j u(c_{t+j})$$` | This is a model of a human who has time inconsistent preferences, of a type proposed by Phelps and Pollak (1968) and use | untagged_plausible |  | 278 |
| 82 | — | `$$k_{t+1} + c_t \leq f(k_t)$$` | where u ( · ) is a twice continuously differentiable, increasing, and strictly concave function of consumption of a sing | untagged_plausible |  | 278 |
| 83 | — | `$$V_{j+1}(k) = \max \left\{ u(c) + \beta W_j(k') \right\}$$` | - b. Argue that the Markov perfect equilibrium can be computed by iterating on the following functional equations: | untagged_plausible |  | 278 |
| 84 | — | `$$W_{j+1}(k) = u[g_{j+1}(k)] + \beta W_j[f(k) - c_{j+1}(k)]$$` | - b. Argue that the Markov perfect equilibrium can be computed by iterating on the following functional equations: | untagged_plausible |  | 278 |
| 85 | — | `$$U' = \lambda (1 - U) + (1 - \phi(U)) U$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 278 |
| 86 | — | `$$w = \begin{cases} w & \text{if employed} \\ c(U) & \text{if unemployed.} \end{cases}$$` | An economy consists of a continuum of ex ante identical workers each of whom is either employed or unemployed. A worker  | untagged_plausible |  | 279 |
| 87 | — | `$$U' = \lambda (1 - U) + (1 - \phi(U)) U$$` | Each period, an unemployed worker draws one and only one offer to work (until fired) at a wage w drawn from a c.d.f. F ( | untagged_plausible |  | 279 |

## Flagged for Review (7 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 258, 265, 269, 277

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 258,265,269,277
```
