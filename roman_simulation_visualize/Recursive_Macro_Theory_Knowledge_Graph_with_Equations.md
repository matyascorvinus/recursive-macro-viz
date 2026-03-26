# 🧠 Recursive Macroeconomic Theory — Knowledge Graph & Equation Atlas
### Ljungqvist & Sargent (4th Edition, 2018) — From Beginner to Central Planner Excellence

---

## The Master Knowledge Graph

The following Mermaid diagram maps the **entire intellectual architecture** of the book — from foundational tools through to the most advanced recursive contract and monetary theory. Read it **top-to-bottom** as a journey from apprentice to master planner.

```mermaid
graph TD
    classDef foundation fill:#1a1a2e,stroke:#e94560,color:#eee,stroke-width:2px
    classDef tools fill:#16213e,stroke:#0f3460,color:#eee,stroke-width:2px
    classDef equilibria fill:#0f3460,stroke:#53a8b6,color:#eee,stroke-width:2px
    classDef applications fill:#533483,stroke:#e94560,color:#eee,stroke-width:2px
    classDef incomplete fill:#5b2c6f,stroke:#f4d03f,color:#eee,stroke-width:2px
    classDef contracts fill:#922b21,stroke:#f39c12,color:#eee,stroke-width:2px
    classDef monetary fill:#1b4f72,stroke:#85c1e9,color:#eee,stroke-width:2px
    classDef labor fill:#0e6655,stroke:#58d68d,color:#eee,stroke-width:2px
    classDef meta fill:#7d3c98,stroke:#f5b7b1,color:#fff,stroke-width:3px
    classDef level fill:#2c3e50,stroke:#ecf0f1,color:#ecf0f1,stroke-width:2px,stroke-dasharray:5

    %% ══════════════════════════════════════════════
    %% LEVEL 0 — PHILOSOPHICAL FOUNDATION
    %% ══════════════════════════════════════════════
    L0["🏛️ LEVEL 0: THE ORIGIN — Ch. 1"]:::meta
    ANCESTOR["Common Ancestor:<br/>Fisher–Friedman Consumption<br/>Euler Equation"]:::foundation
    MICRO["Microfoundations Philosophy:<br/>Coherent models where<br/>you can 'see the agents'"]:::foundation
    RECURSIVE_IDEA["Core Idea: Recursive Methods<br/>Tradeoff: utility today vs.<br/>continuation value tomorrow"]:::foundation

    L0 --> ANCESTOR
    L0 --> MICRO
    L0 --> RECURSIVE_IDEA

    %% ══════════════════════════════════════════════
    %% LEVEL 1 — MATHEMATICAL TOOLKIT
    %% ══════════════════════════════════════════════
    L1["🔧 LEVEL 1: TOOLS — Part II"]:::meta

    CH2["Ch. 2: Time Series<br/>• Markov Chains<br/>• Linear Difference Eqs<br/>• Kalman Filter"]:::tools
    CH3["Ch. 3: Dynamic Programming<br/>• Bellman Equation<br/>• Euler Equation<br/>• Benveniste-Scheinkman"]:::tools
    CH4["Ch. 4: Numerical DP<br/>• Discrete-State DP<br/>• Chebyshev Polynomials<br/>• Value Function Approx"]:::tools
    CH5["Ch. 5: Linear Quadratic DP<br/>• Optimal Linear Regulator<br/>• Certainty Equivalence<br/>• Riccati Equation"]:::tools
    CH6["Ch. 6: Search & Unemployment<br/>• McCall Search Model<br/>• Reservation Wage<br/>• Jovanovic Matching"]:::tools

    L1 --> CH2
    L1 --> CH3
    L1 --> CH4
    L1 --> CH5
    L1 --> CH6

    ANCESTOR --> CH2
    RECURSIVE_IDEA --> CH3

    CH2 --> CH3
    CH3 --> CH4
    CH3 --> CH5
    CH2 --> CH5
    CH5 --> CH6
    CH3 --> CH6

    %% ══════════════════════════════════════════════
    %% LEVEL 2 — COMPETITIVE EQUILIBRIA
    %% ══════════════════════════════════════════════
    L2["⚖️ LEVEL 2: COMPETITIVE EQUILIBRIA — Part III"]:::meta

    CH7["Ch. 7: Recursive Competitive<br/>Equilibrium I<br/>• Big K, little k trick<br/>• Rational Expectations Eq<br/>• Markov Perfect Eq"]:::equilibria
    CH8["Ch. 8: Complete Markets<br/>• Arrow-Debreu Securities<br/>• Time-0 vs Sequential Trading<br/>• Pareto Optimality<br/>• Risk Sharing"]:::equilibria
    CH9["Ch. 9: Overlapping Generations<br/>• Monetary & Fiscal Policy<br/>• Social Security<br/>• Gift-Giving Equilibria"]:::equilibria
    CH10["Ch. 10: Ricardian Equivalence<br/>• Borrowing Constraints<br/>• Bequest Motives<br/>• Timing of Taxes"]:::equilibria
    CH11["Ch. 11: Fiscal Policy<br/>in Growth Models<br/>• Distorting Taxes<br/>• Shooting Algorithm<br/>• Term Structure"]:::equilibria
    CH12["Ch. 12: Recursive Competitive<br/>Equilibrium II<br/>• Stochastic Growth Model<br/>• Endogenous Aggregate State<br/>• Arrow Securities"]:::equilibria

    L2 --> CH7
    L2 --> CH8
    L2 --> CH9
    L2 --> CH10
    L2 --> CH11
    L2 --> CH12

    CH5 --> CH7
    CH6 --> CH7
    CH7 --> CH8
    CH8 --> CH9
    CH9 --> CH10
    CH8 --> CH11
    CH11 --> CH12
    CH7 --> CH12

    %% ══════════════════════════════════════════════
    %% LEVEL 3 — ASSET PRICING & GROWTH
    %% ══════════════════════════════════════════════
    L3["📈 LEVEL 3: ASSET PRICING & GROWTH — Part IV"]:::meta

    CH13["Ch. 13: Asset Pricing Theory<br/>• Euler Equations for Assets<br/>• Equivalent Martingale Measure<br/>• Modigliani-Miller<br/>• Term Structure"]:::applications
    CH14["Ch. 14: Asset Pricing Empirics<br/>• Equity Premium Puzzle<br/>• Hansen-Jagannathan Bounds<br/>• Non-Expected Utility<br/>• Robustness"]:::applications
    CH15["Ch. 15: Economic Growth<br/>• Balanced Growth<br/>• Endogenous Growth<br/>• Technology Specification"]:::applications
    CH16["Ch. 16: Optimal Taxation<br/>• Ramsey Problem<br/>• Zero Capital Tax (long run)<br/>• Mechanism Design Intro<br/>• Primal Approach"]:::applications

    L3 --> CH13
    L3 --> CH14
    L3 --> CH15
    L3 --> CH16

    CH8 --> CH13
    CH12 --> CH13
    CH13 --> CH14
    CH12 --> CH15
    CH11 --> CH16
    CH8 --> CH16

    %% ══════════════════════════════════════════════
    %% LEVEL 4 — INCOMPLETE MARKETS
    %% ══════════════════════════════════════════════
    L4["🔓 LEVEL 4: INCOMPLETE MARKETS"]:::meta

    CH17["Ch. 17: Self-Insurance<br/>• Savings Problem<br/>• Precautionary Savings<br/>• Supermartingale<br/>Convergence"]:::incomplete
    CH18["Ch. 18: Incomplete Markets<br/>Economies<br/>• Bewley Models<br/>• Heterogeneous Agents<br/>• Aiyagari Model<br/>• Krusell-Smith"]:::incomplete

    L4 --> CH17
    L4 --> CH18

    CH6 --> CH17
    CH10 --> CH17
    CH17 --> CH18
    CH8 --> CH18

    %% ══════════════════════════════════════════════
    %% LEVEL 5 — RECURSIVE CONTRACTS (DP SQUARED)
    %% ══════════════════════════════════════════════
    L5["🔥 LEVEL 5: RECURSIVE CONTRACTS — Part V"]:::meta

    CH19["Ch. 19: Dynamic Stackelberg<br/>• DP Squared<br/>• History Dependence<br/>• Bellman inside Bellman<br/>• Time Inconsistency"]:::contracts
    CH20["Ch. 20: Ramsey Problems<br/>Revisited<br/>• Lucas-Stokey Taxation<br/>• AMSS Model<br/>• Two Value Functions"]:::contracts
    CH21["Ch. 21: Incentives & Insurance<br/>• One-Sided Commitment<br/>• Asymmetric Information<br/>• Promised Values as States<br/>• Endogenous Incompleteness"]:::contracts
    CH22["Ch. 22: Equilibrium w/<br/>Recursive Contracts<br/>• General Equilibrium<br/>• Asset Pricing Implications<br/>• Consumption Dynamics"]:::contracts
    CH23["Ch. 23: Unemployment<br/>Insurance Design<br/>• Optimal UI with Moral Hazard<br/>• Worker Compensation<br/>• Hopenhayn-Nicolini"]:::contracts
    CH24["Ch. 24: Credible Government<br/>Policies I<br/>• Sustainable Plans<br/>• APS Algorithm<br/>• Reputation<br/>• SPE Values"]:::contracts
    CH25["Ch. 25: Credible Government<br/>Policies II<br/>• Chang's Formulation<br/>• History-Dependent Policy<br/>• Two Forward-Looking States"]:::contracts
    CH26["Ch. 26: International Trade<br/>• Moral Hazard in Trade<br/>• Gradualism in Tariffs<br/>• Repeated Tariff Games"]:::contracts

    L5 --> CH19
    L5 --> CH20
    L5 --> CH21
    L5 --> CH22
    L5 --> CH23
    L5 --> CH24
    L5 --> CH25
    L5 --> CH26

    CH5 --> CH19
    CH16 --> CH19
    CH19 --> CH20
    CH16 --> CH20
    CH19 --> CH21
    CH18 --> CH21
    CH21 --> CH22
    CH13 --> CH22
    CH21 --> CH23
    CH6 --> CH23
    CH19 --> CH24
    CH24 --> CH25
    CH20 --> CH25
    CH21 --> CH26

    %% ══════════════════════════════════════════════
    %% LEVEL 6 — MONETARY & LABOR ECONOMICS
    %% ══════════════════════════════════════════════
    L6["💰 LEVEL 6: MONETARY & LABOR — Part VI"]:::meta

    CH27["Ch. 27: Fiscal-Monetary<br/>Inflation Theory<br/>• 10 Monetary Doctrines<br/>• Quantity Theory<br/>• Friedman Rule<br/>• Fiscal Theory of Price Level"]:::monetary
    CH28["Ch. 28: Models of Money<br/>• Townsend Turnpike<br/>• Inside vs Outside Money<br/>• Real Bills Doctrine"]:::monetary
    CH29["Ch. 29: Search & Matching<br/>• Multiple Agent Search<br/>• Layoff Taxes<br/>• Money in Search Model"]:::labor
    CH30["Ch. 30: Matching Model<br/>Mechanics<br/>• Shimer Puzzle<br/>• Fundamental Surplus<br/>• Directed Search<br/>• Block Recursive Eq"]:::labor
    CH31["Ch. 31: Employment Lotteries<br/>vs Time-Averaging<br/>• Aggregate Labor Supply<br/>• Indivisible Labor"]:::labor

    L6 --> CH27
    L6 --> CH28
    L6 --> CH29
    L6 --> CH30
    L6 --> CH31

    CH9 --> CH27
    CH25 --> CH27
    CH18 --> CH28
    CH6 --> CH29
    CH29 --> CH30
    CH18 --> CH29
    CH30 --> CH31

    %% ══════════════════════════════════════════════
    %% CROSS-CUTTING CONCEPTUAL THREADS
    %% ══════════════════════════════════════════════
    CH14 -.->|"Puzzles motivate"| CH18
    CH14 -.->|"Puzzles motivate"| CH21
    CH18 -.->|"Foundation recovered"| CH21
    CH16 -.->|"Commitment assumed"| CH24
    CH24 -.->|"No commitment"| CH27

    %% LEVEL LABELS
    L0 --- L1
    L1 --- L2
    L2 --- L3
    L3 --- L4
    L4 --- L5
    L5 --- L6

    linkStyle 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70 stroke-width:1.5px
```

---

## 📐 Notable Equations — Chapter by Chapter

Below is the equation atlas for every chapter. These are the equations you should be able to write from memory if you want to truly master this book.

---

### 🏛️ Level 0: The Origin

#### Chapter 1 — Overview

The "common ancestor" of all macroeconomics: the **Consumption Euler Equation** (permanent income theory):

$$E_t \beta \frac{u'(c_{t+1})}{u'(c_t)} R_{t+1} = 1$$

This single equation generates asset pricing, growth theory, optimal taxation, and incomplete markets models — virtually the entire book.

The **stochastic discount factor** (appears everywhere from Ch. 8 onward):

$$m_{t+1,t} = \beta \frac{u'(c_{t+1})}{u'(c_t)}$$

The **asset pricing functional equation** (Lucas 1978):

$$q_t = E_t(m_{t+1,t} \cdot a_{t+1})$$

---

### 🔧 Level 1: The Toolkit

#### Chapter 2 — Time Series

**Markov chain** transition:

$$\text{Prob}(x_{t+1} | x_t, x_{t-1}, \ldots, x_{t-k}) = \text{Prob}(x_{t+1} | x_t)$$

**Stochastic linear difference equation**:

$$s_{t+1} = A s_t + C w_{t+1}$$

**Moment formulas** — unconditional mean and covariance:

$$\mu = (I - A)^{-1} b, \qquad C_x = A C_x A' + C C'$$

**Kalman filter** — state update:

$$\hat{x}_{t+1|t+1} = A \hat{x}_{t|t} + K_{t+1}(y_{t+1} - G A \hat{x}_{t|t})$$

where $K_{t+1}$ is the Kalman gain matrix.

---

#### Chapter 3 — Dynamic Programming

**The Bellman Equation** (the spine of the entire book):

$$V(x) = \max_u \left\{ r(x, u) + \beta V(g(x, u)) \right\}$$

**Value function definition**:

$$V(x_0) = \max_{\{u_t\}_{t=0}^{\infty}} \sum_{t=0}^{\infty} \beta^t r(x_t, u_t)$$

**Recursive policy function** form:

$$u_t = h(x_t), \qquad x_{t+1} = g(x_t, u_t)$$

**Euler equation** (first-order condition + Benveniste-Scheinkman):

$$r_2(x_t, u_t) + \beta r_1(x_{t+1}, u_{t+1}) \cdot g'(u_t) = 0$$

**Benveniste-Scheinkman formula** (derivative of the value function):

$$V'(x) = r_1[x, h(x)]$$

(when $x$ does not appear in the transition equation)

**Sample Euler equation** (Ramsey growth model):

$$1 = \beta \frac{u'(c_{t+1})}{u'(c_t)} f'(k_{t+1})$$

**Brock-Mirman closed form** (log utility + Cobb-Douglas):

$$k_{t+1} = \beta \alpha A k_t^{\alpha}, \qquad c_t = (1 - \beta\alpha) A k_t^{\alpha}$$

---

#### Chapter 4 — Practical Dynamic Programming

**Discrete-state Bellman equation** (on grid $A = [a_1, \ldots, a_n]$, states $[s_1, \ldots, s_m]$):

$$v(a_i, s_j) = \max_{a_h \in A} \left\{ u\left((1+r)a_i + w s_j - a_h\right) + \beta \sum_{l=1}^m P_{jl}\, v(a_h, s_l) \right\}$$

**Value function iteration**:

$$V_{n+1}(x) = \max_u \left\{ r(x,u) + \beta V_n(g(x,u)) \right\}$$

**Risk-sensitive preferences** recursion:

$$V_t = u(c_t) + \beta \frac{-1}{\sigma} \ln E_t \left[ e^{-\sigma V_{t+1}} \right]$$

---

#### Chapter 5 — Linear Quadratic Dynamic Programming

**Optimal linear regulator** objective:

$$-\sum_{t=0}^{\infty} \beta^t \left( x_t' R x_t + u_t' Q u_t \right)$$

subject to $x_{t+1} = A x_t + B u_t$.

**Optimal policy** (linear feedback rule):

$$u_t = -F x_t, \qquad F = \beta(Q + \beta B' P B)^{-1} B' P A$$

**Riccati equation** (matrix):

$$P = R + \beta A' P A - \beta^2 A' P B (Q + \beta B' P B)^{-1} B' P A$$

**Certainty equivalence**: The optimal policy $F$ is the same whether or not there are additive shocks $C\varepsilon_{t+1}$.

**Kalman filter = LQ dual**: The algebraic structure of the Kalman filter is mathematically equivalent to the LQ dynamic programming problem.

---

#### Chapter 6 — Search and Unemployment

**McCall search model** — Bellman equation:

$$v(w) = \max\left\{ \frac{w}{1 - \beta},\ c + \beta \int v(w') \, dF(w') \right\}$$

**Reservation wage** $\bar{w}$ satisfies:

$$\frac{\bar{w}}{1 - \beta} = c + \beta \int v(w') \, dF(w')$$

or equivalently:

$$\bar{w} = c + \frac{\beta}{1 - \beta} \int_{\bar{w}}^{\infty} (w' - \bar{w}) \, dF(w')$$

**Jovanovic matching model** — Bellman equation with learning (Kalman filter updates the match quality belief):

$$V(\mu, \sigma^2) = \max\left\{ V_0,\; w(\mu) + \beta \int V(\mu', \sigma'^2) \, d\Phi(\varepsilon) \right\}$$

---

### ⚖️ Level 2: Competitive Equilibria

#### Chapter 7 — Recursive Competitive Equilibrium I

**Representative agent Bellman equation** ("Big K, little k"):

$$v(x, X, Z) = \max_u \left\{ R(x, X, Z, u) + \beta\, v(x', X', Z') \right\}$$

subject to: $x' = g(x, X, Z, u)$, $X' = G(X, Z)$, $Z' = \zeta(Z)$.

**Equilibrium consistency condition**: $x = X$ and $u = h(x, X, Z)$ must satisfy $G(X, Z) = g(X, X, Z, h(X, X, Z))$.

**Markov perfect equilibrium**: simultaneous solution of coupled Bellman equations for oligopolists, yielding Nash equilibrium in policy function space.

---

#### Chapter 8 — Equilibrium with Complete Markets

**Arrow-Debreu pricing** (time-0 price of contingent claim):

$$q_t^0(s^t) = \beta^t \pi_t(s^t) \frac{u'(c_t^i(s^t))}{u'(c_0^i(s^0))}$$

**One-period Arrow security pricing kernel**:

$$Q(s_{t+1} | s_t) = \frac{\beta\, u'(c_{t+1}^i)\, \pi(s_{t+1}|s_t)}{u'(c_t^i)}$$

**Stochastic discount factor** form:

$$1 = E_t\left[m_{t+1}\, R_{t+1}\right], \qquad m_{t+1} \equiv \frac{\beta\, u'(c_{t+1})}{u'(c_t)}$$

**Pareto problem** — optimal risk sharing:

$$\frac{u'(c_t^i(s^t))}{u'(c_t^j(s^t))} = \frac{\alpha_j}{\alpha_i} \quad \forall\, t, s^t$$

(Ratio of marginal utilities is constant across all dates and histories.)

**Natural debt limit**:

$$\bar{A}^i(s) = y^i(s) + \sum_{s'} Q(s'|s)\, \bar{A}^i(s')$$

---

#### Chapter 9 — Overlapping Generations

**Budget constraints** (two-period lived agents):

$$c_t^1 + s_t = w_t, \qquad c_{t+1}^2 = R_{t+1}\, s_t$$

**Monetary equilibrium** condition (fiat money $M$):

$$p_t = \frac{M}{\sum_i s_i(p_t/p_{t+1})}$$

**Balasko-Shell criterion** for Pareto optimality of equilibrium allocations in OLG economies.

---

#### Chapter 10 — Ricardian Equivalence

**Government budget constraint**:

$$b_{t+1} = R_t(b_t + g_t - \tau_t)$$

**Ricardian proposition**: Under infinitely-lived agents (or operative bequests) with natural borrowing limits, the timing of lump-sum taxes is irrelevant — only the present value matters.

**Failure condition**: Ricardian equivalence fails when borrowing constraints bind or bequest motives are non-operative.

---

#### Chapter 11 — Fiscal Policy in a Growth Model

**Household Euler equation with distorting taxes**:

$$u'(c_t) = \beta u'(c_{t+1}) \left[ 1 - \delta + (1 - \tau_t^k)\, f'(k_{t+1}) \right]$$

**User cost of capital**:

$$r_t(1 - \tau_t^k) + 1 - \delta$$

**Term structure**: yield on a $j$-period bond equals the geometric mean of expected short rates (under appropriate risk adjustment).

---

#### Chapter 12 — Recursive Competitive Equilibrium II

**Planning Bellman equation** (stochastic growth model):

$$v(K, A, s) = \max_{C, N, K'} \left\{ u(C, 1-N) + \beta \sum_{s'} \pi(s'|s)\, v(K', A', s') \right\}$$

subject to $K' + C \leq AsF(K, N) + (1-\delta)K$, $A' = As$.

**Planner's first-order conditions**:

$$U_\ell(X) = U_c(X)\, A\, s\, F_n(X)$$

$$1 = \beta \sum_{s'} \frac{U_c(X')}{U_c(X)} \left[ A' s' F_k(X') + 1 - \delta \right] \pi(s'|s)$$

---

### 📈 Level 3: Asset Pricing & Optimal Policy

#### Chapter 13 — Asset Pricing Theory

**Lucas asset pricing equation** (cum-dividend, recursive):

$$a(s_t) = d(s_t) + \beta \sum_{s_{t+1}} \frac{u'(c_{t+1})}{u'(c_t)}\, a(s_{t+1})\, \pi(s_{t+1}|s_t)$$

**Equivalent martingale measure** — twisted probability:

$$\tilde{\pi}(s_{t+1}|s_t) = R_t \cdot \beta \frac{u'(c_{t+1})}{u'(c_t)}\, \pi(s_{t+1}|s_t)$$

Under $\tilde{\pi}$, the interest-adjusted asset price is a **martingale**: $\tilde{E}_t \tilde{a}_{t,t+1} = \tilde{a}_t$.

**$j$-step contingent claim price**:

$$Q_j(s_j | s) = \beta^j \frac{u'(s_j)}{u'(s)}\, f^j(s_j, s)$$

**Modigliani-Miller theorem**: Under complete markets, the value of a firm is independent of its financing structure.

**Ricardian proposition for government debt**: Under complete markets, the maturity structure of government debt is irrelevant.

**Black-Scholes connection**: The European call option price is:

$$Y_t = \tilde{E}_t\left[\frac{(a_T - K)^+}{R_t R_{t+1} \cdots R_{T-1}}\right]$$

---

#### Chapter 14 — Asset Pricing Empirics

**Equity premium puzzle** (Mehra-Prescott): For CRRA utility $u(c) = c^{1-\gamma}/(1-\gamma)$:

$$E[R_e - R_f] \approx \gamma \cdot \text{Cov}(\Delta \ln c, R_e)$$

With plausible $\gamma$, the model cannot match the observed ~6% equity premium.

**Hansen-Jagannathan bound**:

$$\frac{\sigma(m)}{E(m)} \geq \frac{|E(R_e) - R_f|}{\sigma(R_e)}$$

Any valid stochastic discount factor $m$ must have volatility at least as large as the Sharpe ratio.

**Epstein-Zin non-expected utility** recursion:

$$V_t = \left[(1-\beta) c_t^{1-\rho} + \beta \left(E_t V_{t+1}^{1-\gamma}\right)^{\frac{1-\rho}{1-\gamma}}\right]^{\frac{1}{1-\rho}}$$

This separates the **elasticity of intertemporal substitution** ($1/\rho$) from **risk aversion** ($\gamma$).

---

#### Chapter 15 — Economic Growth

**Balanced growth** condition: Along a balanced growth path with technology $A_t = A_0 e^{gt}$:

$$\frac{Y_t}{K_t} = \text{const}, \qquad \frac{C_t}{Y_t} = \text{const}, \qquad \frac{K_{t+1}}{K_t} = e^g$$

**Endogenous growth** (AK model):

$$Y = AK, \qquad g = \beta A - \delta - 1$$

Growth rate depends on parameters — no convergence to steady state.

**Human capital** (Lucas 1988): Output depends on $h_t$ (human capital per worker) that grows through deliberate allocation of time.

---

#### Chapter 16 — Optimal Taxation with Commitment

**Implementability condition** (the single constraint on the Ramsey planner under complete markets):

$$\sum_{t=0}^{\infty} \beta^t \left[ u_c(t)\, c_t + u_\ell(t)\, (1 - n_t) \right] = u_c(0) b_0$$

Equivalently (Lucas-Stokey form):

$$b_0 = E_0 \sum_{t=0}^{\infty} \beta^t \frac{u_c(s^t)}{u_c(s^0)} z(s^t), \quad z(s^t) \equiv u_c(s^t) c_t(s^t) + u_\ell(s^t) (1-n_t(s^t))$$

**Ramsey Lagrangian** (primal approach): Define $V(c,n,\Phi) = u(c, 1-n) + \Phi[u_c\, c - u_\ell\, n]$ and maximize $\sum \beta^t V(c_t, n_t, \Phi)$ subject to resource constraints.

**Chamley-Judd result** — zero capital tax in the long run: At steady state,

$$\tau^k_\infty = 0$$

The optimal limiting tax rate on capital income is zero.

**Incomplete markets (AMSS)** — additional implementability conditions for each $t, s^t$:

$$b_t(s^{t-1}) = E_t \sum_{j=0}^{\infty} \beta^j \frac{u_c(s^{t+j})}{u_c(s^t)} z(s^{t+j})$$

(The right side must be measurable w.r.t. $s^{t-1}$ — a binding restriction when only risk-free debt is available.)

---

### 🔓 Level 4: Incomplete Markets

#### Chapter 17 — Self-Insurance

**Bellman equation** (savings problem with borrowing constraint):

$$v(a, s) = \max_{a' \geq -\phi} \left\{ u((1+r)a + ws - a') + \beta\, E\, v(a', s') \right\}$$

**Euler inequality** (binding at borrowing constraint):

$$u'(c_t) \geq \beta(1+r)\, E_t\, u'(c_{t+1}), \qquad = \text{ if } a_{t+1} > -\phi$$

**Supermartingale convergence**: Define $M_t = \beta^t(1+r)^t u'(c_t)$. Then $E_t(M_{t+1}) \leq M_t$, so $M_t \to \bar{M}$ a.s.

When $\beta(1+r) < 1$: consumption converges to a stationary distribution.

When $\beta(1+r) = 1$: consumption drifts toward $\infty$ (precautionary motive dominates).

When $\beta(1+r) > 1$: $u'(c_t) \to 0$ a.s. (consumption goes to infinity).

---

#### Chapter 18 — Incomplete Markets Economies (Bewley Models)

**Aiyagari's Bellman equation** (single state variable $z_t$):

$$v(z_t, s_t) = \max_{\hat{a}_{t+1} \geq 0} \left\{ u(z_t - \hat{a}_{t+1}) + \beta\, E\, v(z_{t+1}, s_{t+1}) \right\}$$

where $z_t = ws_t + (1+r)\hat{a}_t - r\phi$ (disposable resources).

**Stationary equilibrium condition** (Aiyagari model): Find interest rate $r^*$ such that:

$$\int a \, d\lambda^*(a, s) = K(r^*)$$

where $\lambda^*$ is the stationary distribution over $(a, s)$ and $K(r)$ is the demand for capital.

**Krusell-Smith extension**: Approximate the distribution $\lambda$ by its mean (first moment) as a state variable for forecasting prices.

---

### 🔥 Level 5: Recursive Contracts (DP Squared)

#### Chapter 19 — Dynamic Stackelberg Problems

**The DP Squared idea** — Bellman equation inside a Bellman equation. The leader's state includes the follower's costate/promised value.

**Augmented state** transition (leader's problem):

$$y_{t+1} = \begin{bmatrix} z_{t+1} \\ x_{t+1} \end{bmatrix} = \begin{bmatrix} A_{11} & A_{12} \\ A_{21} & A_{22} \end{bmatrix} \begin{bmatrix} z_t \\ x_t \end{bmatrix} + B u_t$$

where $z_t$ are natural state variables and $x_t$ are forward-looking variables from the follower's Euler equations (**implementability constraints**).

**Two Bellman equations**:

Subproblem 1 (continuation, $t \geq 1$): $\hat{V}(x, z)$ — planner inherits a promise $x$.

Subproblem 2 ($t = 0$): Choose $x_0$ optimally (set initial costate to zero).

**Time inconsistency signature**: The $t=0$ and $t\geq 1$ value functions differ.

---

#### Chapter 20 — Two Ramsey Problems Revisited

**Lucas-Stokey state variable** (scaled government debt):

$$x_t = u_c(s^t)\, b_t(s^t | s^{t-1})$$

This forward-looking variable indexes competitive equilibria with distorting taxes.

**Two distinct Bellman equations** reveal time inconsistency:

Subproblem 1: $\hat{V}(x, s) = \max\left\{ u(n-g, 1-n) + \beta \sum_{s'} \pi(s'|s) \hat{V}(x'(s'), s') \right\}$ subject to implementability.

Subproblem 2 (Ramsey, $t=0$): Solve a different problem with $b_0$ as given.

**State-variable degeneracy** (Lucas-Stokey): Because $V_x(x,s)$ is time-invariant, $x_t$ is an exact function of $s_t$ — the state collapses.

**AMSS model** — no degeneracy: $V_x(x,s)$ follows a **twisted martingale**, so $x_t$ and $s_t$ are both needed.

---

#### Chapter 21 — Incentives and Insurance

**One-sided commitment** — planner's Bellman equation with promised value $v$ as state:

$$P(v) = \max_{c_s, w_s} \left\{ \sum_s \pi_s \left[ y_s - c_s + \beta\, P(w_s) \right] \right\}$$

subject to: **promise keeping**: $\sum_s \pi_s [u(c_s) + \beta w_s] \geq v$

and **participation constraints**: $u(c_s) + \beta w_s \geq u(y_s) + \beta\, v_{\text{aut}}$ for all $s$.

**Asymmetric information** — add **incentive compatibility**:

$$u(c_s) + \beta w_s \geq u(c_{s'}) + \beta w_{s'} \quad \forall\, s, s'$$

**Key insight**: History dependence is captured recursively by updating the promised value $w_s$ — a one-dimensional sufficient statistic for the entire history.

---

#### Chapter 22 — Equilibrium with Recursive Contracts

Extends Ch. 21 to **general equilibrium**: promised values as state variables in a market setting, with implications for equilibrium asset prices and consumption dynamics.

**Endogenous borrowing constraints** emerge from enforcement/information frictions.

---

#### Chapter 23 — Optimal Unemployment Insurance

**Hopenhayn-Nicolini** — Bellman equation:

$$C(V) = \min_{c_e, c_u, V^e, V^u} \left\{ \pi[c_e - w + \beta\, C(V^e)] + (1-\pi)[c_u + \beta\, C(V^u)] \right\}$$

subject to: **promise keeping**, **incentive compatibility** (search effort), and $V \geq V_{\text{aut}}$.

The optimal UI contract features **declining benefits** over the unemployment spell and a **re-employment tax/bonus**.

---

#### Chapter 24 — Credible Government Policies I

**APS (Abreu-Pearce-Stacchetti) operator** — maps sets of continuation values $W$ to current values:

$$v = (1-\delta)\, u[\ell(\tau), \ell(\tau), \tau] + \delta v_1$$

subject to the **sustainability constraint**:

$$v \geq (1-\delta)\, u\{\ell(\tau), \ell(\tau), H[\ell(\tau)]\} + \delta v_2$$

where $(v_1, v_2) \in W \times W$ are continuation values for cooperating vs. deviating.

**SPE value set** $S$: the largest fixed point $W = B(W)$. Computed by iterating $B$ from a large initial set.

---

#### Chapter 25 — Credible Government Policies II

**Chang's formulation** — two forward-looking state variables:

$w_t$ = promised value (from earlier government), $\theta_t$ = variable indexing competitive equilibrium.

**Recursive representation of a sustainable plan**:

$$h_t = h(w_t, \theta_t), \quad m_t = m(h_t), \quad w_{t+1} = \chi(h_t, w_t, \theta_t), \quad \theta_{t+1} = \Psi(h_t, w_t, \theta_t)$$

The set of sustainable $(w, \theta)$ pairs is computed by iterating on a generalized APS operator $\tilde{D}$.

---

#### Chapter 26 — International Trade

**Gradualism in tariffs**: Recursive contracts sustain trade concessions over time. Optimal tariff paths emerge from repeated game with limited commitment.

---

### 💰 Level 6: Monetary & Labor Economics

#### Chapter 27 — Fiscal-Monetary Theories of Inflation

**Government budget constraint** (consolidated, with money):

$$\frac{M_{t+1} - M_t}{p_t} + b_{t+1}q_t = b_t + g_t - \tau_t$$

**Quantity theory of money** (steady state): $p = M/(\text{real money demand})$.

**Unpleasant monetarist arithmetic** (Sargent-Wallace): Tighter monetary policy today (lower $M$ growth) can lead to *higher* inflation later if fiscal policy is unchanged.

**Friedman rule**: The optimal nominal interest rate is zero, i.e., deflation at rate $\beta - 1$:

$$i^* = 0 \implies \text{inflation rate} = \beta - 1 < 0$$

**Fiscal theory of the price level**: $p_0$ is determined by:

$$\frac{B_0}{p_0} = \text{present value of future primary surpluses}$$

---

#### Chapter 28 — Models of Money (Townsend Turnpike)

**Turnpike structure**: Two types of agents alternate between "moving" and "stationary" — fiat money facilitates exchange between agents who never meet twice.

**Inside vs. outside money**: $M_0$ = outside money (inflationary when increased), $M_{t+1} - M_0$ = inside money (backed by IOUs, non-inflationary).

---

#### Chapter 29 — Search and Matching

**Matching function**:

$$m = M(u, v)$$

where $u$ = unemployment, $v$ = vacancies. Constant returns to scale.

**Market tightness**: $\theta = v/u$.

**Job finding rate**: $f(\theta) = M(u,v)/u = M(1, \theta)$. **Job filling rate**: $q(\theta) = M(u,v)/v = M(1/\theta, 1)$.

**Free entry condition** (expected hiring cost = expected value of filled job):

$$\frac{c}{q(\theta)} = \beta\, J$$

where $J$ is the value of a filled job to a firm and $c$ is the flow cost of posting a vacancy.

---

#### Chapter 30 — Matching Model Mechanics

**Shimer puzzle**: Standard matching models with Nash bargaining under-predict unemployment volatility. The resolution involves the **fundamental surplus** — the fraction of output not pinned down by outside options.

**Fundamental surplus**: A small fundamental surplus amplifies productivity shocks into large unemployment fluctuations. All models that resolve the Shimer puzzle share this feature.

**Block recursive equilibrium** (directed search): Value functions and market tightness are independent of the distribution of agents across types.

---

#### Chapter 31 — Employment Lotteries vs. Time-Averaging

**Indivisible labor** (Rogerson/Hansen): With employment lotteries, the aggregate labor supply elasticity is infinite even if individual elasticity is small:

$$\max_\alpha \left\{ \alpha[u(c_e) - v(\bar{h})] + (1-\alpha) u(c_u) \right\}$$

where $\alpha$ = probability of working, $\bar{h}$ = fixed hours if employed.

**Time-averaging alternative**: A worker chooses the fraction of their life spent working. Produces similar aggregate implications but different welfare conclusions.

---

## 📖 Level-by-Level Reading Guide

### 🏛️ Level 0 — The Origin (Chapter 1)

Chapter 1 is both a preview and a retrospective. The authors themselves recommend reading it twice: once before everything else (expecting not to fully understand), and once after mastering the rest of the book. The entire field descends from a "common ancestor" — the Fisher–Friedman consumption Euler equation. Every model in the book is, in some sense, an elaboration, extension, or confrontation with the permanent income hypothesis.

---

### 🔧 Level 1 — The Toolkit (Chapters 2–6)

This is where you build the machinery you will use for the entire book.

**Chapter 2 (Time Series)** gives you two workhorses: Markov chains and linear stochastic difference equations. These are the "language" in which every model's uncertainty will be expressed. The Kalman filter appears here and will reappear in surprising places.

**Chapter 3 (Dynamic Programming)** is the heart of the book. The Bellman equation, the Euler equation, and the Benveniste-Scheinkman formula — these three objects will appear in nearly every subsequent chapter in different guises.

**Chapter 4 (Numerical DP)** moves from theory to computation. Discretization of state spaces and polynomial approximations (Chebyshev) are the bread and butter of applied work.

**Chapter 5 (Linear Quadratic DP)** specializes to a tractable class of problems where everything can be solved in closed form via Riccati equations. The deep connection between the Kalman filter and LQ control is revealed here.

**Chapter 6 (Search)** is your first "real" economic application — McCall's job search model. It teaches you to think about reservation values and optimal stopping, skills that generalize far beyond labor economics.

---

### ⚖️ Level 2 — Competitive Equilibria (Chapters 7–12)

Now you move from single agents to economies with many interacting agents.

**Chapter 7** introduces the "Big K, little k" trick — the workhorse device for making individual optimization consistent with aggregate outcomes. Rational expectations equilibrium and Markov perfect equilibrium are both formulated as fixed points in belief spaces.

**Chapter 8 (Complete Markets)** is the benchmark model for everything that follows. Arrow-Debreu securities, Pareto optimality, and the equivalence between time-0 trading and sequential trading with Arrow securities — understanding this deeply is non-negotiable.

**Chapters 9–10** explore overlapping generations and Ricardian equivalence — models where market structure creates departures from the complete markets benchmark.

**Chapters 11–12** study fiscal policy in growth models and formalize the recursive competitive equilibrium concept with endogenous aggregate state variables.

---

### 📈 Level 3 — Asset Pricing & Optimal Policy (Chapters 13–16)

**Chapters 13–14** develop asset pricing theory and confront it with data. The equity premium puzzle and Hansen-Jagannathan bounds are not just empirical curiosities — they are the motivation for the incomplete markets and recursive contract models that follow.

**Chapter 15** covers growth theory through the lens of recursive methods.

**Chapter 16 (Optimal Taxation)** is a pivotal chapter. The Ramsey problem — finding optimal taxes when lump-sum taxes are unavailable — introduces mechanism design thinking. The striking result that the optimal capital tax rate is zero in the long run is derived here. This chapter assumes the government can commit; removing that assumption motivates Levels 5 and 6.

---

### 🔓 Level 4 — Incomplete Markets (Chapters 17–18)

**Chapter 17** studies a single agent who self-insures by accumulating assets. The supermartingale convergence results here are mathematically beautiful and economically disturbing.

**Chapter 18 (Bewley Models)** is one of the most influential chapters. Heterogeneous agents, idiosyncratic risk, and imperfect insurance create a rich set of outcomes that address the empirical puzzles from Chapter 14. The Aiyagari and Krusell-Smith models are workhorses of modern quantitative macro.

---

### 🔥 Level 5 — Recursive Contracts: DP Squared (Chapters 19–26)

This is where the book reaches its intellectual summit.

**Chapter 19** introduces "dynamic programming squared" — the idea that history dependence can be handled recursively by augmenting the state with forward-looking variables (promised values). A Bellman equation lives *inside* another Bellman equation.

**Chapter 20** revisits optimal taxation recursively, revealing the time-inconsistency of Ramsey plans through the existence of two distinct value functions (one for t=0, another for t≥1).

**Chapter 21 (Incentives & Insurance)** is where incomplete markets become *endogenous*. Information and enforcement frictions generate market incompleteness that resembles the exogenous incompleteness of Chapter 18, but now it is derived from fundamentals.

**Chapters 22–23** extend these ideas to general equilibrium and to the design of optimal unemployment insurance.

**Chapters 24–25** tackle credible government policy — what happens when the government cannot commit. The APS (Abreu-Pearce-Stacchetti) algorithm for computing sets of equilibrium values is a tour de force.

**Chapter 26** applies recursive contracts to international trade — moral hazard in capital flows and gradualism in tariff negotiations.

---

### 💰 Level 6 — Monetary & Labor Economics (Chapters 27–31)

**Chapter 27** unifies ten classical monetary doctrines (quantity theory, fiscal theory of the price level, Friedman rule, unpleasant monetarist arithmetic, etc.) within a single shopping-time framework.

**Chapter 28** presents the Townsend turnpike model — a deeper model of money that connects to the Bewley framework of Chapter 18.

**Chapters 29–31** cover search and matching models, the Shimer puzzle (why matching models under-predict unemployment volatility), the concept of "fundamental surplus," and the comparison between employment lotteries and career time-averaging.

---

## 🗺️ Suggested Study Paths

The authors themselves provide these paths:

| Path | Chapters | Audience |
|------|----------|----------|
| **First-year, one semester** | 2–6, 8, 9, 10 + one of {13, 15, 16} | Beginning PhD students |
| **Second-semester first-year** | Add 8, 12–16, parts of 17–18, all of 21 | Advancing PhD students |
| **Monetary economics** | 9, 24, 25, 26, 27, 28, last section of 29 | Monetary specialists |
| **Second-year macro** | Select from 13–31 | Advanced PhD students |
| **Recursive contracts** | 19–26 (self-contained) | Theory-focused researchers |

---

## 🧭 Tips for Deep Exploration

1. **Read Chapter 1 twice.** Once at the start (skim it), once after you've finished the rest. The authors explicitly recommend this. You will be amazed at how much more you understand the second time.

2. **Master Chapter 3 before anything else.** The Bellman equation is the spine of the book. If you cannot write down, manipulate, and solve Bellman equations fluently, every subsequent chapter will feel like wading through mud.

3. **Chapter 8 is the benchmark — burn it into memory.** Every subsequent model is either an extension of, or a departure from, the complete markets framework. When you encounter an incomplete markets model, ask yourself: "What feature of Chapter 8 is being relaxed, and why?"

4. **Follow the "puzzles drive theory" thread.** The equity premium puzzle (Ch. 14) → motivates Bewley models (Ch. 17–18) → motivates endogenous incompleteness (Ch. 21). Understanding *why* each model was developed matters as much as understanding the math.

5. **Do the exercises — especially the computational ones.** The book references Matlab programs at `tomsargent.com`. Even better, use the modern Python equivalents at **QuantEcon.org** (co-founded by Sargent himself). Nothing builds understanding like coding a model from scratch.

6. **Use QuantEcon as your companion.** The website [quantecon.org](https://quantecon.org) has free Python and Julia lecture notes that mirror many chapters of the book. They provide code, visualizations, and alternative explanations.

7. **Understand the "Big K, little k" trick deeply (Ch. 7, 12).** This is how modern macro reconciles individual optimization with aggregate consistency. It appears everywhere.

8. **When you hit Chapter 19 ("DP Squared"), slow down.** This is where many readers hit a wall. The idea of augmenting the state with promised values is profound but subtle. Re-read the linear-quadratic examples until the mechanics are second nature before moving to the more general settings.

9. **Keep a "state variable diary."** For every model, write down: What is the state? What is the control? What is the transition law? What is the Bellman equation? This discipline will clarify models that initially seem opaque.

10. **Read the book as an intellectual history.** The preface tells you that Kydland, Prescott, and Calvo discovered problems that couldn't be solved recursively — and then the field spent decades learning how to make them recursive. Chapters 19–25 are the payoff of that intellectual journey. You are reading the resolution of a 40-year research program.

---

> *"Measure what you have learned by comparing your understandings after those first and second readings."*
> — Ljungqvist & Sargent, Chapter 1
