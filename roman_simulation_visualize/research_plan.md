# The Dynamics of Credible Monetary Policy in the Roman Empire

## A Quantitative Study of Sustainable Government Policy

**Theoretical Framework:** Ljungqvist & Sargent (2018), *Recursive Macroeconomic Theory*, 4th Edition
**Target Journals:** Journal of Monetary Economics · JEDC · EEH (realistic) | AEJ:Macro · JPE (aspirational, contingent on commodity-money theory results)
**Date:** March 2026 (revised)
**Core theoretical contribution:** Extension of Chang (1998) credible monetary policy framework to commodity money with intrinsic-value floor, Gresham's Law, and open-economy silver drain

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [The Economic Question](#2-the-economic-question)
3. [Theoretical Framework and Notation](#3-theoretical-framework-and-notation)
   - 3.1 Chapter 24: Credible Government Policies I — Static Foundations
   - 3.2 Chapter 25: Credible Government Policies II — Chang's Monetary Model
   - 3.3 Chapter 27: Fiscal-Monetary Theories of Inflation
   - 3.4 Chapter 20: Recursive Formulation of Optimal Taxation
   - 3.5 Mapping Notation to the Roman Application
4. [Model Architecture](#4-model-architecture)
5. [Data and Calibration Strategy](#5-data-and-calibration-strategy)
6. [Reading Plan](#6-reading-plan-ljungqvist--sargent-chapter-guide)
7. [Project Timeline](#7-project-timeline)
8. [Proposed Paper Structure](#8-proposed-paper-structure)
9. [Target Journals and Positioning](#9-target-journals-and-positioning)
10. [Key Risks and Mitigation](#10-key-risks-and-mitigation)
11. [Immediate Next Steps](#11-immediate-next-steps)
12. [Implementation Notes](#12-implementation-notes-scope-triage-and-codebase-assessment)
   - 12.1 Extension Priority (Scope Triage)
   - 12.2 Notation Consistency Flag
   - 12.3 Codebase Assessment: NAWM.jl vs. QuantEcon
   - 12.4 Language Choice — Julia (Decided)
   - 12.5 Computational Feasibility Estimates (Julia)
13. [Julia Implementation Architecture: `RomanCredibility.jl`](#13-julia-implementation-architecture-romancredibilityjl)
   - 13.1 Package Structure
   - 13.2 Key Dependencies
   - 13.3 Core Type Hierarchy
   - 13.4 D(Ω) Operator Pattern
   - 13.5 Dashboard Reactivity Model
   - 13.6 Anthropic Theme
   - 13.7 Phased Build Schedule
14. [Interactive Dashboard Design](#14-interactive-dashboard-design)
   - 14.1 Six-Panel Layout
   - 14.2 Visualization Ambition Reference
   - 14.3 Launch Command

---

## 1. Executive Summary

This research plan outlines a project to build a quantitative macroeconomic model of credible monetary policy applied to the Roman Empire (c. 27 BCE – 305 CE). This is **not** a DSGE model — it is a **recursive credible policy model** in the Chang (1998) / Chari-Kehoe (1990) tradition, where the equilibrium concept is subgame perfection and the key object is the sustainable policy set, not impulse response functions. The core theoretical apparatus comes from Ljungqvist and Sargent (2018), specifically the framework of sustainable/credible government plans (Chapters 24–25), the fiscal-monetary theories of inflation (Chapter 27), and the recursive formulation of optimal taxation (Chapter 20).

The central economic question is not "what did Rome's economy look like?" but rather:

> **What can the complete lifecycle of a credible monetary regime — from establishment through erosion to collapse — teach us about the dynamics of sustainable government policy when the commitment technology itself is endogenous?**

Rome offers what no modern economy can: a complete observed trajectory of a credible monetary regime from birth (Augustus's establishment of stable silver coinage) through gradual erosion (1st–2nd century debasements) to collapse (the 3rd-century crisis) and attempted re-commitment (Diocletian's reforms). This allows us to study how the set of sustainable plans contracts as fiscal fundamentals deteriorate — a quantitative question that modern data, limited to partial episodes, cannot answer.

**Core theoretical contribution:** Extension of Chang (1998) to commodity money, introducing an intrinsic-value floor (melt constraint), Gresham's Law dynamics, and open-economy silver drain. Four conjectured propositions (§4.10.2) characterize how these features change the sustainable set relative to fiat money. The closest predecessor — Sargent and Velde (2002) — studies commodity money but not credibility; we add the credibility dimension.

**Identification strategy (§2.4):** Honest about limits. The model identifies qualitative dynamics (nonlinear collapse, re-commitment asymmetry) not precise parameter values. The Antonine Plague (165 CE) provides the strongest exogenous variation. Pre-committed falsification criteria (§5.5) discipline the exercise.

**Scope discipline (§12.1):** The commodity-money extension is the must-have; silver drain is included; production shocks serve identification; political economy is deferred to a follow-up paper. Phase 3 has monthly gates (§7.1) with an explicit pivot point if the commodity-money theory proves trivial.

---

## 2. The Economic Question

### 2.1. Primary Research Question

Under what fiscal-monetary conditions can a government sustain a credible (non-inflationary) monetary policy, and what are the quantitative dynamics when those conditions erode?

### 2.2. Sub-Questions

1. **Characterizing the sustainable set.** Given plausible estimates of Roman fiscal fundamentals (military expenditure, provincial tax revenue, trade income), what is the set of credible monetary policies available to the government? How does this set depend on the discount factor $\beta$ and the punishment equilibrium?

2. **Dynamics of contraction.** As military costs rise and provincial revenues stagnate (2nd–3rd century CE), how does the sustainable set contract? Is there a critical threshold $g^*$ beyond which no credible non-inflationary policy exists?

3. **The debasement path.** Does the observed historical trajectory of denarius silver content fall inside or outside the set of sustainable plans? If outside, when precisely does credibility break, and what does this tell us about the mechanism?

4. **Re-commitment attempts.** Can the model explain why Diocletian's price edict and currency reform (c. 301 CE) failed as a re-commitment device? What would have been required for it to succeed?

### 2.3. Why This Matters Beyond Rome

This paper speaks to a live debate in macroeconomics about how fiscal sustainability interacts with monetary credibility. The modern literature — Sargent and Wallace's "unpleasant monetarist arithmetic," the fiscal theory of the price level (Leeper 1991, Sims 1994, Cochrane 2001), the time-consistency literature, and the political economy of monetary policy (Alesina and Tabellini 1987) — has developed these ideas theoretically but has limited empirical scope for studying **complete regime collapses**. Rome provides a natural laboratory, though not a clean identification in the modern econometric sense (see §2.4 below). The theory makes qualitative predictions (existence of a tipping point, direction of dynamics) that do not depend on precise calibration, and the Roman data — fragmentary as it is — is sufficient to test whether these predictions align with history.

### 2.4. Identification: What We Can and Cannot Claim

**What Rome identifies:** The qualitative shape of credibility dynamics — whether the sustainable policy set contracts monotonically as fiscal pressure rises, whether a tipping point exists, and whether the post-tipping dynamics match the observed 3rd-century trajectory.

**What Rome does not identify:** Precise parameter values. The model has enough free parameters ($\beta$, functional forms, shock process) that $g^*$ can be placed at various points within the 3rd century by adjusting calibration. We cannot claim to "predict the timing of collapse" with any precision.

**Honest identification strategy:** The model generates a *family* of predictions indexed by parameters. The empirical content lies in:
1. **Direction:** Does the sustainable set contract (not expand) as military costs rise? (Testable against debasement trajectory.)
2. **Nonlinearity:** Is there a threshold effect — gradual erosion followed by rapid collapse — rather than smooth proportional response? (Testable against the sudden acceleration of debasement after ~230 CE.)
3. **Asymmetry:** Does the model predict that re-commitment is harder than initial commitment? (Testable against Diocletian's failed reforms.)
4. **Comparative statics across dynasties:** Does varying $\beta$ (dynasty stability) and $g$ (military pressure) simultaneously generate the cross-dynasty pattern observed in the data?

The strongest exogenous variation available is the **Antonine Plague (165 CE)** — a demographic shock plausibly orthogonal to monetary policy that simultaneously reduced the tax base and increased fiscal pressure. If the model's response to a plague-calibrated shock matches the observed post-165 debasement acceleration, that constitutes genuine (if imperfect) identification.

---

## 3. Theoretical Framework and Notation

This section provides a self-contained reference for all notation used across the four core chapters. All equation references are to Ljungqvist & Sargent (2018), 4th edition. The progression is logical: §3.1 builds the static foundations; §3.2 adds dynamics and monetary policy; §3.3 supplies the fiscal-monetary application; §3.4 provides the recursive optimal taxation toolkit; and §3.5 maps everything to Rome.

---

### 3.1. Chapter 24: Credible Government Policies I — Static Foundations

This chapter establishes the core concepts — Ramsey plans, Nash equilibria, time consistency, and the APS apparatus — in a simple static setting before adding dynamics.

#### 3.1.1. Primitives and Sets

| Symbol | Domain | Definition |
|--------|--------|------------|
| $x$ | $\in X$ | Private sector action (e.g., household labor/consumption choice) |
| $y$ | $\in Y$ | Government action (e.g., tax rate) |
| $\xi$ | $\in X$ | Individual household's action before aggregation |
| $u(x, \xi, y)$ | $\mathbb{R}$ | Household payoff; depends on own action $\xi$, aggregate $x$, and government $y$ |
| $f(x, y)$ | $X$ | Mapping from aggregate state and government action to equilibrium outcome |
| $\delta$ | $(0, 1)$ | Discount factor for the repeated game |
| $C$ | $\subseteq X \times Y$ | Set of competitive equilibria: $C = \{(x,y) \mid x = h(y)\}$ |
| $h(y)$ | $X$ | Mapping from government action $y$ to competitive equilibrium private response $x$ |
| $r(x, y)$ | $\mathbb{R}$ | Government's one-period return function (= $u(x,x,y)$ when benevolent) |
| $H(x)$ | $Y$ | Government's opportunistic best response: $H(x) = \arg\max_y u(x, x, y)$ |

#### 3.1.2. Key Definitions

**Competitive equilibrium.** An $x \in X$ satisfying $x = f(x, y)$, i.e., $x = h(y)$ where $h$ maps the government action to the equilibrium private response. The equilibrium satisfies $u(x, x, y) = \max_{\xi \in X} u(\xi, x, y)$.

**Ramsey problem.** The government maximizes household welfare subject to competitive equilibrium:

$$\max_{y \in Y}\; u[h(y),\, h(y),\, y] \qquad \text{equivalently:}\quad \max_{(x,y) \in C}\; u(x, x, y) \tag{24.Def.3}$$

**Ramsey outcome.** $(y^R, x^R)$ where $y^R$ attains the Ramsey maximum and $x^R = h(y^R)$.

**Time consistency problem.** If the government could reconsider after households set $x = x^R$, it would generally want to deviate: $\exists\, \alpha \neq y^R$ such that $u(x^R, x^R, \alpha) > u(x^R, x^R, y^R)$.

**Nash equilibrium.** The government best-responds to $x$ after it is set. In the one-period economy: the government chooses $y$ to maximize $u(x, x, y)$ taking $x$ as given; households then set $x$ anticipating this. The Nash outcome $(x^N, y^N)$ is typically worse than the Ramsey outcome.

#### 3.1.3. The Infinitely Repeated Economy and SPE

The one-period economy is repeated for $t = 0, 1, 2, \ldots$ A **strategy profile** $\sigma = (\sigma^h, \sigma^g)$ specifies actions for households and government at each date as functions of history. The government's value under strategy $\sigma$ is:

$$V_g(\sigma) = \sum_{t=1}^{\infty} \delta^{t-1}(1 - \delta)\, r(x_t, y_t)$$

**Subgame perfect equilibrium (SPE).** A strategy profile $\sigma$ is an SPE if for all $t$ and all histories: (a) $(x_t, y_t)$ is a competitive equilibrium, and (b) the government prefers to follow $\sigma$ rather than deviate. The APS **Lemma** decomposes this: $\sigma$ is an SPE if and only if (1) every continuation is an SPE, (2) the first-period outcome is a CE, and (3) the incentive constraint holds.

#### 3.1.4. APS Bellman Equation and Reputational Mechanism

A key insight: characterize SPE via **values** rather than strategy profiles. The government's value $v$ is constructed from a first-period CE outcome $(x, y) \in C$ and **two continuation values** $(v_1, v_2)$:

$$v = (1 - \delta)\, r(x, x, y) + \delta\, v_1 \tag{24.4.1a}$$

subject to the **incentive constraint** (where $v_2$ is the value after deviation):

$$v \geq (1 - \delta)\, u[x, x, H(x)] + \delta\, v_2 \qquad \forall \text{ deviations} \tag{24.4.1b}$$

Here $v_1$ is the "reward" continuation value for adhering to the plan, and $v_2$ is the "punishment" continuation value for deviating. The government is deterred from deviating when the punishment $v_2$ is sufficiently low.

#### 3.1.5. The B(W) Operator and Computing the SPE Value Set

| Symbol | Definition |
|--------|------------|
| $V$ | Set of all SPE values: $V = \{V_g(\sigma) \mid \sigma \text{ is an SPE}\}$ |
| $W$ | Candidate set of continuation values ($W \subset \mathbb{R}$) |
| $(x, y, w_1, w_2)$ | **Admissible 4-tuple** w.r.t. $W$: $(x,y) \in C$, $(w_1, w_2) \in W \times W$, and incentive constraint (24.8.2) holds |
| $B(W)$ | Set of values $w = (1-\delta)r(x,y) + \delta w_1$ from admissible 4-tuples. Maps sets of continuation values today into sets of values tomorrow |

**Key properties:**
- **Monotonicity**: $W \subseteq W' \Rightarrow B(W) \subseteq B(W')$
- **Self-generation**: $W \subseteq B(W)$ implies $W \subseteq V$ (Theorem 1)
- **Fixed point**: $V = B(V)$ — the SPE value set is the largest self-generating set
- **Algorithm**: Start with $W_0 \supseteq V$, iterate $W_{j+1} = B(W_j)$ until convergence

#### 3.1.6. Best and Worst SPE Values

The SPE value set is a compact interval $[\underline{v},\, \overline{v}]$. These extremes are linked:

**Worst SPE value** (self-enforcing):
$$\underline{v} = \min_{y \in Y}\; r\{h(y),\, H[h(y)]\} \tag{24.13.1'}$$

**Best SPE value** (self-rewarding): given $\underline{v}$, solve
$$\overline{v} = \max_{y \in Y}\; (1-\delta)\, r[h(y), y] + \delta\, \overline{v} \quad \text{s.t. incentive constraint with } \underline{v} \text{ as punishment}$$

The **best** equilibrium is sustained by threatening reversion to the **worst**. The worst must itself be an equilibrium — this is why multiple equilibria are essential to the theory.

---

### 3.2. Chapter 25: Credible Government Policies II — Chang's Monetary Model

This chapter extends the static framework to a dynamic monetary economy. It is the **theoretical engine** of the Rome project. Chang (1998) studies a government choosing money growth rates while forward-looking households form inflation expectations.

#### 3.2.1. Environment and Primitives

| Symbol | Domain | Definition |
|--------|--------|------------|
| $M_t$ | $\mathbb{R}_+$ | Nominal money supply at beginning of period $t$ |
| $h_t$ | $\Pi \subseteq \mathbb{R}$ | **Inverse money growth rate**: $h_t = M_t / M_{t+1}$. ($h < 1$ = expansion; $h > 1$ = contraction) |
| $q_t$ | $\mathbb{R}_+$ | **Value of money** (reciprocal of price level): $q_t = 1/p_t$ |
| $m_t$ | $\mathbb{R}_+$ | **Real money balances**: $m_t = q_t M_t$ |
| $c_t$ | $\mathbb{R}_+$ | Per capita consumption |
| $x_t$ | $\mathbb{R}$ | Total distortionary tax collections |
| $y_t$ | $\mathbb{R}_+$ | Per capita income: $y_t = f(x_t)$ |
| $\beta$ | $(0, 1)$ | Household discount factor |
| $u(c)$ | $\mathbb{R}$ | Utility from consumption; $u' > 0$, $u'' < 0$, $u'(0) = +\infty$ |
| $v(m)$ | $\mathbb{R}$ | Utility from real balances; $v' > 0$, $v'' < 0$, $v'(m^f) = 0$ |
| $f(x)$ | $\mathbb{R}_+$ | Production function mapping tax revenue to output |
| $\bar{m}$ | $\mathbb{R}_+$ | Exogenous upper bound on real balances ($\bar{m} \geq m^f$) |
| $E$ | $\subseteq \mathbb{R}^3$ | Feasibility set for period-$t$ triple $(m_t, x_t, h_t)$ |
| $\theta_t$ | $\mathbb{R}$ | **Marginal utility of money**: $\theta_t = u'(f(x_t))(m_t + x_t)$ — indexes competitive equilibria |
| $\Omega$ | $\subseteq \mathbb{R}$ | Set of $\theta$ values consistent with competitive equilibria |

#### 3.2.2. Household Problem

The representative household maximizes:

$$\sum_{t=0}^{\infty} \beta^t \left[ u(c_t) + v(q_t M_t) \right] \tag{25.2.1}$$

subject to the budget constraint:

$$q_t M_t \leq [\text{income}] + q_t M_{t-1} - c_t - x_t \tag{25.2.2}$$

and the upper bound on real balances:

$$q_t M_t \leq \bar{m} \tag{25.2.3}$$

The household's **Euler equation** for money holdings makes the value of $m_0$ depend on the entire future sequence $(\vec{h}_1, \vec{m}_1)$ — this is the channel through which future government policy affects current private decisions.

#### 3.2.3. Government Budget Constraint

$$x_t + m_t(1 - h_t) = g_t \tag{25.2.4}$$

The term $m_t(1 - h_t)$ is **seigniorage** — revenue from money creation (debasement in the Roman context). When $h_t < 1$ (money supply expands / silver content falls), seigniorage is positive.

#### 3.2.4. Competitive Equilibrium

**Definition.** $CE = \{(\vec{m}, \vec{x}, \vec{h}) \in E^\infty : \text{budget constraint (25.2.4), household Euler equation (25.2.5), and transversality (25.2.6) are satisfied}\}$

**Key proposition:** A continuation of a competitive equilibrium is a competitive equilibrium. That is, $(\vec{m}, \vec{x}, \vec{h}) \in CE \Rightarrow (\vec{m}_t, \vec{x}_t, \vec{h}_t) \in CE \;\; \forall\, t \geq 1$.

#### 3.2.5. The Set $\Omega$ and the Operator $D$

$$\Omega = \left\{ \theta \in \mathbb{R} \;\middle|\; \theta = u'(f(x_0))(m_0 + x_0) \text{ for some } (\vec{m}, \vec{x}, \vec{h}) \in CE \right\} \tag{25.Def.Ω}$$

$\Omega$ is the set of marginal utilities of money consistent with competitive equilibria. Chang computes $\Omega$ by iterating a **monotone operator** $D$ on an initial guess $\Omega_0 \supseteq \Omega$:
- Start with large $\Omega_0$.
- For each $\theta_1 \in \Omega_0$, find all $(x_0, h_0, m_0)$ that are "admissible with respect to $\Omega_0$."
- Compute implied $\theta_0 = u'(f(x_0))(m_0 + x_0)$ for each admissible triple.
- Set $\Omega_1 = D(\Omega_0) = \{\text{all such } \theta_0\}$.
- Iterate until convergence: $\Omega = D(\Omega)$.

#### 3.2.6. Four Key Objects — Inventory

**Object 1: Recursive Competitive Equilibrium.** Initial $\theta_0$ and four policy functions:

$$h_t = h(\theta_t), \quad m_t = m(\theta_t), \quad x_t = x(\theta_t), \quad \theta_{t+1} = \Psi(\theta_t) \tag{25.5.1}$$

Range and domain of $\Psi(\cdot)$ are both $\Omega$.

**Object 2: Continuation Ramsey Planner (Subproblem 1).** At $t \geq 1$, inherits $\theta$ and solves:

$$J(\theta) = \max_{h, m, x, \theta'} \left\{ u(f(x)) + v(m) + \beta\, J(\theta') \right\} \tag{25.3.3}$$

subject to:

$$m\left[u'(f(x)) - v'(m)\right] \leq \beta\theta', \quad \text{with equality if } m < \bar{m} \tag{25.3.4a}$$

$$\theta = u'(f(x))(m + x) \tag{25.3.4b}$$

$$-x = m(1 - h) \qquad \text{[government budget constraint]} \tag{25.3.4c}$$

$$(m, h, x) \in E, \quad \theta' \in \Omega \tag{25.3.4d{-}e}$$

**Object 3: Ramsey Planner (Subproblem 2).** At $t = 0$, *chooses* $\theta$ (does not inherit it):

$$H = \max_{h, m, x, \theta} \left\{ u(f(x)) + v(m) + \beta\, J(\theta) \right\} \tag{25.3.6}$$

subject to (25.3.4a–e) plus the initial value $\theta_0 = u'(f(x_0))(m_0 + x_0)$.

**Time inconsistency manifests as:** $(x_0, h_0, m_0) \neq (x_1, h_1, m_1)$ — a continuation of a Ramsey plan is not itself a Ramsey plan.

**Object 4: Credible Government Policy.** No time-0 Ramsey planner exists. Instead, a sequence of government decision makers act period by period. A credible plan consists of initial conditions $(w_0, \theta_0)$ and a **five-tuple of functions**:

$$\hat{h}_t = \hat{h}(w_t, \theta_t) \tag{25.5.2a}$$

$$m_t = m(h_t, w_t, \theta_t) \tag{25.5.2b}$$

$$x_t = x(h_t, w_t, \theta_t) \tag{25.5.2c}$$

$$w_{t+1} = \chi(h_t, w_t, \theta_t) \tag{25.5.2d}$$

$$\theta_{t+1} = \Psi(h_t, w_t, \theta_t) \tag{25.5.2e}$$

where $w = \sum_{t=0}^{\infty} \beta^t [u(c_t) + v(q_t M_t)]$ is a continuation value — the government's **reputation**.

#### 3.2.7. The Credibility Constraint

The plan is credible if for **all feasible deviations** $h_t$:

$$u(f(x(\hat{h}, w, \theta))) + v(m(\hat{h}, w, \theta)) + \beta\,\chi(\hat{h}, w, \theta) \;\geq\; u(f(x(h, w, \theta))) + v(m(h, w, \theta)) + \beta\,\chi(h, w, \theta) \tag{25.IC}$$

- **Left side:** payoff from adhering to the prescribed action $\hat{h}$.
- **Right side:** payoff from a one-period deviation $h$, followed by the (potentially worse) continuation value $\chi(h, w, \theta)$.

The Ramsey plan encodes history dependence through $\theta_t$ alone. The credible plan requires **two-dimensional** history dependence through $(w_t, \theta_t)$ — the extra state $w$ captures the government's reputation.

#### 3.2.8. Chang's Example Parameterization

$$u(c) = \log(c), \quad v(m) = \frac{1}{2000}(\bar{m}\,m - 0.5\,m^2)^{0.5}, \quad f(x) = 180 - (0.4x)^2$$

$$\bar{m} = 30, \quad \beta = 0.9, \quad h \in [0.8,\, 1.3]$$

---

### 3.3. Chapter 27: Fiscal-Monetary Theories of Inflation

This chapter provides the **monetary application layer** — the shopping-time economy, seigniorage, the inflation tax, and the ten monetary doctrines. It connects the abstract credibility framework to concrete fiscal-monetary dynamics.

#### 3.3.1. Shopping-Time Monetary Economy

| Symbol | Domain | Definition |
|--------|--------|------------|
| $y$ | $\mathbb{R}_+$ | Constant endowment per period |
| $c_t$ | $\mathbb{R}_+$ | Consumption at $t$ |
| $g_t$ | $\mathbb{R}_+$ | Government purchases at $t$ |
| $\ell_t$ | $[0,1]$ | Leisure at $t$ |
| $s_t$ | $[0,1]$ | Shopping time at $t$ |
| $m_{t+1}/p_t$ | $\mathbb{R}_+$ | Real money balances carried from $t$ to $t+1$ |
| $p_t$ | $\mathbb{R}_{++}$ | Price level at $t$ |
| $b_t$ | $\mathbb{R}$ | Real government bond holdings maturing at $t$ |
| $R_t$ | $\mathbb{R}_{++}$ | Gross real interest rate on bonds ($R = 1/\beta$ in steady state) |
| $R_{mt}$ | $\mathbb{R}_+$ | Real gross return on money: $R_{mt} = p_t/p_{t+1}$ |
| $i_t$ | $\mathbb{R}_+$ | Net nominal interest rate: $1 + i_t = R_t/R_{mt}$ |
| $\tau_t$ | $\mathbb{R}$ | Lump-sum tax at $t$ |
| $B_t$ | $\mathbb{R}$ | Aggregate government debt maturing at $t$ |
| $M_t$ | $\mathbb{R}_+$ | Government money supply outstanding at $t$ |
| $H(c, m/p)$ | $[0,1]$ | Shopping/transaction technology: time cost of purchasing $c$ given real balances $m/p$ |
| $f(R_m)$ | $\mathbb{R}_+$ | Money demand function (from household optimization) |

#### 3.3.2. Feasibility and Transaction Technology

$$c_t + g_t = y \tag{27.2.1}$$

$$1 = \ell_t + s_t \tag{27.2.3}$$

$$s_t = H\!\left(c_t,\, \frac{m_{t+1}}{p_t}\right) \quad \text{where } H_c, H_{cc}, H_{\frac{m}{p},\frac{m}{p}} \geq 0;\;\; H_{\frac{m}{p}}, H_{c,\frac{m}{p}} \leq 0 \tag{27.2.4}$$

Parametric example: $H(c, m/p) = c/(m_{t+1}/p_t)$ — Baumol-Tobin transaction cost.

#### 3.3.3. Household Optimization

**Budget constraint:**

$$c_t + \frac{b_{t+1}}{R_t} + \frac{m_{t+1}}{p_t} = y - \tau_t + b_t + \frac{m_t}{p_t} \tag{27.2.6}$$

**Arbitrage condition** (no-arbitrage between bonds and money):

$$1 - \frac{R_{mt}}{R_t} = \frac{i_t}{1 + i_t} \geq 0 \tag{27.2.8}$$

**First-order conditions:**

$$\lambda_t = u_c(t) - u_\ell(t)\, H_c(t) \quad \text{[shadow price of budget]} \tag{27.2.13}$$

$$R_t = \frac{1}{\beta} \cdot \frac{u_c(t) - u_\ell(t)\,H_c(t)}{u_c(t\!+\!1) - u_\ell(t\!+\!1)\,H_c(t\!+\!1)} \quad \text{[real interest rate]} \tag{27.2.14}$$

$$\frac{R_t - R_{mt}}{R_t}\,\lambda_t = -\mu_t\, H_{m/p}(t) \quad \text{[money demand optimality]} \tag{27.2.15}$$

This implicitly defines the **money demand function**:

$$\frac{m_{t+1}}{p_t} = f\!\left(\frac{R_{mt}}{R_t}\right), \quad \text{increasing in } R_m/R \tag{27.2.17}$$

#### 3.3.4. Government Budget Constraint

$$g_t = \tau_t + \frac{B_{t+1}}{R_t} - B_t + \frac{M_{t+1} - M_t}{p_t} \tag{27.2.18}$$

The last term is seigniorage from money creation.

#### 3.3.5. Stationary Equilibrium

The two key equations, **recursive in $R_m$ then $p_0$**:

$$f(R_m)(1 - R_m) = g - \tau + B(R-1)/R \quad \text{[seigniorage Laffer curve = gross-of-interest deficit]} \tag{27.2.22}$$

$$M_0/p_0 = f(R_m) - (g + B_0 - \tau_0) + B/R \tag{27.2.23}$$

The left side of (27.2.22) is the **seigniorage Laffer curve**: revenue from the inflation tax as a function of the return on money. Multiple $R_m$ solutions may exist — the higher one is on the "good side" of the Laffer curve.

#### 3.3.6. Key Monetary Doctrines (Selection)

- **Quantity theory of money:** Scale $M_0$ by $\lambda > 1$; prices scale by $\lambda$, all real variables unchanged.
- **Sustained deficits cause inflation:** Higher $g - \tau + B(R-1)/R$ → lower $R_m$ → higher inflation.
- **Fiscal prerequisites for zero inflation:** $R_m = 1$ requires $g - \tau + B(R-1)/R = 0$, i.e., zero gross-of-interest deficit.
- **Unpleasant monetarist arithmetic:** An open market sale of bonds (decrease $M_1$, increase $B$) permanently raises inflation because it raises the gross-of-interest deficit.
- **Friedman rule:** Set $R_m = R$ (zero nominal interest rate); satiate the economy with real balances. Welfare-maximizing but requires a fiscal surplus to implement.

#### 3.3.7. Time Consistency of Monetary Policy (§27.6)

The Friedman rule (optimal monetary policy) requires commitment. Without it, the government is always tempted to levy a surprise inflation tax to reduce future distortionary labor taxes. This is exactly the Kydland-Prescott problem applied to money: the Ramsey plan is not time-consistent, and sustaining it requires either a commitment technology or a reputational mechanism (Chapter 24–25).

---

### 3.4. Chapter 20: Recursive Formulation of Optimal Taxation

This chapter provides the **computational toolkit** — how to set up the Ramsey problem recursively using the "continuation Ramsey planner" device, the key state variable $x_t$ (marginal-utility-weighted debt), and the distinction between time-0 and continuation problems.

#### 3.4.1. Key State Variables

| Symbol | Domain | Definition |
|--------|--------|------------|
| $s_t$ | $S$ (finite) | Exogenous Markov state (e.g., government spending shock) |
| $\Pi(s'\mid s)$ | $[0,1]$ | Markov transition probabilities |
| $n_t(s^t)$ | $[0,1]$ | Labor allocation at history $s^t$ |
| $c_t(s^t)$ | $\mathbb{R}_+$ | Consumption at history $s^t$; feasibility: $c_t + g_t(s_t) = n_t$ |
| $\ell_t(s^t)$ | $[0,1]$ | Leisure: $n_t + \ell_t = 1$ |
| $g_t(s_t)$ | $\mathbb{R}_+$ | Government spending (depends on current state only) |
| $b_t(s^t \mid s^{t-1})$ | $\mathbb{R}$ | Government debt at $t$, state $s^t$ |
| $x_t$ | $\mathbb{R}$ | **Marginal-utility-weighted debt**: $x_t = u_c(s^t) \cdot b_t(s^t \mid s^{t-1})$ — the key state variable for $t \geq 1$ |
| $V(x, s)$ | $\mathbb{R}$ | Value function of the **continuation Ramsey planner** ($t \geq 1$) |
| $W(b, s)$ | $\mathbb{R}$ | Value function of the **time-0 Ramsey planner** |
| $\Phi_0$ | $\mathbb{R}$ | Lagrange multiplier on time-0 implementability constraint |
| $\Phi_1$ | $\mathbb{R}$ | Lagrange multiplier on continuation implementability constraint |

#### 3.4.2. Implementability Condition

The single constraint linking a competitive equilibrium allocation to government policy:

$$x = u_c\,[n - g(s)] - u_\ell\, n + \beta \sum_{s' \in S} \Pi(s'|s)\, x'(s') \tag{20.2.10}$$

This expresses today's marginal-utility-weighted debt $x$ in terms of today's allocation $(c, n)$ and tomorrow's continuation $x'(s')$. It has the structure of an **asset pricing equation** — $x$ looks like a forward-looking "price" but is used as a backward-looking state variable.

#### 3.4.3. Continuation Ramsey Bellman ($t \geq 1$)

$$V(x, s) = \max_{n,\, x'(s')} \left\{ u(n - g(s),\, 1 - n) + \beta \sum_{s'} \Pi(s'|s)\, V(x'(s'), s') \right\} \tag{20.2.9}$$

subject to the implementability condition (20.2.10).

#### 3.4.4. Time-0 Ramsey Bellman

$$W(b_0, s_0) = \max_{n_0,\, x'(s_1)} \left\{ u(c_0, \ell_0) + \beta \sum_{s_1} \Pi(s_1|s_0)\, V(x'(s_1), s_1) \right\} \tag{20.2.12}$$

subject to the time-0 implementability condition (involving $b_0$ rather than $x$).

**Critical distinction.** The time-0 planner sees $(b_0, s_0)$; continuation planners see $(x_t, s_t)$. This asymmetry is the device enabling recursive representation despite time inconsistency.

#### 3.4.5. Intertemporal Delegation

The Ramsey plan is implemented by a sequence of continuation Ramsey planners at $t = 1, 2, \ldots$ Each inherits $x_t$ as a **predetermined obligation** and chooses $(n_t, x_{t+1}(s_{t+1}))$ to pass forward. The time-0 planner hands $x_1$ as a function of $s_1$ to the time-1 continuation planner. This is the "intertemporal delegation" device — continuation planners' obligations implement their parts of a Ramsey plan designed once-and-for-all at time 0.

---

### 3.5. Mapping Notation to the Roman Application

The following table translates every abstract symbol into its concrete Roman economic interpretation:

| Symbol | Roman Interpretation | Source |
|--------|---------------------|--------|
| $h_t \in [0.8,\, 1.3]$ | **Inverse debasement rate**: $h = (\text{silver content at } t) / (\text{silver content at } t\!+\!1)$. $h < 1$ means debasement. | Ch. 25 |
| $m_t$ | Real purchasing power of coinage in circulation | Ch. 25 |
| $x_t$ | Tax collections: provincial tributes (*tributum*), customs duties (*portoria*), port taxes | Ch. 25 |
| $g_t$ | Government expenditure: primarily military (legionary pay, *donativa*, frontier defense) | Ch. 27 |
| $m_t(1 - h_t)$ | **Seigniorage from debasement**: the "inflation tax" levied on holders of denarii | Ch. 25 |
| $\theta_t$ | Public's **trust in coinage quality** — the marginal utility of holding denarii | Ch. 25 |
| $w_t$ | Emperor's **reputation**: the continuation welfare promised to citizens | Ch. 25 |
| $\Omega$ | Set of "trust levels" consistent with competitive equilibria — **shrinks as $g$ rises** | Ch. 25 |
| $\beta$ | Effective discount factor; lower for short-lived or contested dynasties (Year of Four Emperors) | Ch. 24 |
| $s_t \in S$ | Exogenous state: war/peace, plague, harvest, barbarian pressure | Ch. 20 |
| $\underline{v}$ (worst SPE) | **Punishment equilibrium**: hyperinflation / complete coinage collapse | Ch. 24 |
| $\overline{v}$ (best SPE) | **Best sustainable outcome**: stable coinage with minimal seigniorage (Augustan ideal) | Ch. 24 |
| $R_m$ | Real return on holding denarii; falls with debasement | Ch. 27 |
| $f(R_m)(1 - R_m)$ | **Seigniorage Laffer curve**: revenue from coinage debasement | Ch. 27 |
| $V(x, s)$ | Value function of continuation Ramsey planner — a successor emperor inheriting fiscal obligations | Ch. 20 |
| $W(b_0, s_0)$ | Value function of a dynasty-founding emperor (Augustus, Diocletian) who can restructure debts | Ch. 20 |
| $g^*$ | **Critical fiscal pressure**: the threshold beyond which no credible non-inflationary plan exists | Model |

> **The key prediction for Rome:** When fiscal pressure $g_t$ rises (military costs, civil wars, plagues), the sustainable set $[\underline{v},\, \overline{v}]$ contracts. At some critical $g^*$, the set collapses — no $(w, \theta)$ satisfies the credibility constraint for non-inflationary $\hat{h}$. This is the moment monetary credibility dies. The question is: does the model-predicted $g^*$ align with the historical timing of the 3rd-century crisis?

---

## 4. Model Architecture

### 4.1. Formal Environment

Adapt Chang's (1998) model from Chapter 25 to a **commodity-money** setting. The government (emperor) controls the silver content of coinage, functioning as the money growth instrument $h_t$. Households form expectations about future debasement. A competitive equilibrium requires household expectations to be confirmed.

### 4.1b. Equilibrium Definition

**Definition (Credible Monetary Equilibrium).** A *credible monetary equilibrium* is a pair of initial conditions $(w_0, \theta_0)$ and a five-tuple of measurable policy functions $\{\hat{h}, m, x, \chi, \Psi\}$ mapping the state $(w_t, \theta_t, s_t)$ to actions and continuations such that:

1. **Competitive equilibrium:** For each $t$, the triple $(m_t, x_t, h_t)$ satisfies the household Euler equation, the government budget constraint (M.2), and the transversality condition.
2. **Sequential rationality (credibility):** At each $(w_t, \theta_t, s_t)$, the prescribed action $\hat{h}_t$ is weakly preferred to any feasible deviation $h_t$ (incentive constraint M.3).
3. **Commodity-money constraint:** $h_t \geq \underline{h}(m_t)$ — debasement cannot push coin value below melt value.
4. **Consistency:** The continuation values $w_{t+1} = \chi(h_t, w_t, \theta_t, s_t)$ and $\theta_{t+1} = \Psi(h_t, w_t, \theta_t, s_t)$ are themselves consistent with a credible monetary equilibrium from $(w_{t+1}, \theta_{t+1}, s_{t+1})$ onward.

The **sustainable set** $\Omega^{cm}$ is the set of initial $\theta_0$ values for which a credible monetary equilibrium exists. The **SPE value set** $[\underline{v}, \overline{v}]$ is the projection of all credible equilibrium payoffs onto the government's value space.

This definition nests Chang (1998) as the special case where condition (3) is dropped (fiat money: no melt constraint).

### 4.2. Household Objective

$$\max \sum_{t=0}^{\infty} \beta^t \left[ u(c_t) + v(m_t) \right] \tag{M.1}$$

where $v(m_t)$ captures the transaction-cost-reducing benefit of high-quality coinage.

### 4.3. Government Budget Constraint

$$g_t(s_t) = x_t + m_t(1 - h_t) \tag{M.2}$$

Government spending $g_t$ (which depends on the exogenous Markov state $s_t$) is financed by a combination of tax revenue $x_t$ and seigniorage $m_t(1 - h_t)$.

### 4.4. Credibility Constraint

Following §25.5, the plan is credible if at every point:

$$u(f(x(\hat{h}, w, \theta, s))) + v(m(\hat{h}, w, \theta, s)) + \beta\,\chi(\hat{h}, w, \theta, s) \;\geq\; u(f(x(h, w, \theta, s))) + v(m(h, w, \theta, s)) + \beta\,\chi(h, w, \theta, s) \quad \forall\, h \tag{M.3}$$

### 4.5. State Space

The model has three types of state variables:
- **$(w_t, \theta_t)$**: Endogenous forward-looking states encoding reputation and competitive equilibrium index.
- **$s_t \in S$**: Exogenous Markov state (war/peace, plague, fiscal pressure).

### 4.6. Policy Functions

$$\hat{h}_t = \hat{h}(w_t, \theta_t, s_t), \quad m_t = m(h_t, w_t, \theta_t, s_t), \quad w_{t+1} = \chi(h_t, w_t, \theta_t, s_t), \quad \theta_{t+1} = \Psi(h_t, w_t, \theta_t, s_t) \tag{M.4}$$

### 4.7. Seigniorage Laffer Curve

$$\text{Seigniorage}(h) = m(h) \cdot (1 - h) \quad \text{where } m'(h) > 0 \tag{M.5}$$

Higher trust (higher $h$, less debasement) → more real balances → larger tax base. But the tax rate $(1-h)$ is lower. Revenue is maximized at an interior $h^*$. When the fiscal gap $g - x$ exceeds the peak of the Laffer curve, no credible non-inflationary plan exists.

### 4.8. Timing Within Each Period

1. Exogenous state $s_t$ realized (war/peace, plague).
2. Government announces intended debasement rate $\hat{h}_t$ (the "credible plan" action).
3. Households choose real balances $m_t$ and consumption $x_t$, forming expectations about future debasement.
4. Government may deviate to actual debasement rate $h_t \neq \hat{h}_t$ (the credibility test).
5. Continuation values update: $w_{t+1} = \chi(h_t, w_t, \theta_t, s_t)$.

### 4.9. Key Adaptations from Chapter 25

- **Money growth → Debasement rate.** The government's action $h$ is the inverse rate of silver content reduction per period. Lower $h$ generates more seigniorage but erodes purchasing power.
- **Shopping-time friction → Transaction cost of debased coinage.** As coinage quality deteriorates, transaction costs rise (merchants require more coins, assaying costs increase), analogous to shoe-leather costs in Chapter 27.
- **Commitment technology → Institutional constraints.** The Augustan system's credibility rested on institutional factors (Senate oversight, mint traditions, political stability). These affect the punishment equilibrium $\underline{v}$ and, through the political economy channel (§4.13), the effective commitment technology.

### 4.10. Commodity-Money Theoretical Challenges (Core Contribution)

The adaptation from fiat to commodity money is **not** a notational relabeling. It introduces structural features absent from Chang (1998) that may qualitatively change the properties of the sustainable set $\Omega$. This section is the theoretical heart of the paper.

#### 4.10.1. Intrinsic Value Floor and Gresham's Law

Unlike fiat money, a debased denarius retains value equal to its metallic content. This creates:

- **A lower bound on $h$**: debasement cannot push the coin's face value below its melt value, because agents will melt coins for bullion. Formally: $h_t \geq \underline{h}(m_t)$ where $\underline{h}$ depends on the bullion-to-face-value ratio.
- **Gresham's Law dynamics**: when old (high-silver) and new (low-silver) coins circulate simultaneously, agents hoard high-silver coins and spend low-silver coins. This accelerates the velocity of debased coins and reduces the effective monetary base of "good" money. The model must track either (a) a single representative coin quality (simpler, less realistic) or (b) at minimum two coin vintages (richer, captures hoarding).
- **Implication for $\Omega$**: The intrinsic value floor likely creates an *asymmetric* sustainable set — the government has less room to debase than to deflate, unlike the fiat case where the action space is symmetric around zero inflation.

**Modeling choice (baseline):** Track a single representative coin quality $h_t$ with an exogenous melt constraint $h_t \geq \underline{h}$. Sensitivity analysis in Phase 5 can explore a two-vintage extension.

**Theoretical question:** Does the melt constraint enlarge or shrink $\Omega$ relative to fiat money? Conjecture: it *shrinks* the sustainable set because the government has fewer instruments, but it also *stabilizes* the lower bound $\underline{v}$ because complete hyperinflation is impossible — the floor prevents it.

#### 4.10.2. Conjectured Propositions

The following are pre-committed theoretical targets for Phase 3. If these cannot be proved (or turn out to be false), the paper's theoretical contribution must be reassessed.

**Conjecture 1 (Bounded punishment).** *Under commodity money with melt constraint $h_t \geq \underline{h}$, the worst SPE value satisfies $\underline{v}^{cm} > \underline{v}^{fiat}$: the punishment equilibrium is less severe than under fiat money because complete hyperinflation is impossible.*

**Conjecture 2 (Smaller sustainable set).** *The commodity-money sustainable set satisfies $\Omega^{cm} \subset \Omega^{fiat}$ for identical fiscal fundamentals: the melt constraint removes government instruments (cannot inflate beyond bullion value), shrinking the set of credible plans.*

**Conjecture 3 (Asymmetric contraction).** *The sustainable set $[\underline{v}^{cm}, \overline{v}^{cm}]$ contracts asymmetrically as $g$ rises: the upper bound $\overline{v}$ falls faster than $\underline{v}$ rises, because the melt floor anchors the punishment but the Gresham's Law dynamics erode the best achievable outcome.*

**Conjecture 4 (Re-commitment difficulty).** *After a period of sustained debasement, the sustainable set for a re-committing government is strictly smaller than the set available to an initial committer at the same fiscal fundamentals: $\Omega^{re\text{-}commit}(g) \subset \Omega^{initial}(g)$. The mechanism is that debasement destroys the stock of "good" coins (Gresham's Law), so the monetary base available for the re-committer is smaller.*

**Status:** All four are conjectures, not theorems. Phase 3 must either prove these (or close variants) or document why they fail. If Conjectures 1–2 fail, the commodity-money extension is theoretically trivial → pivot to EEH as an applied paper. If Conjecture 4 fails, the Diocletian analysis loses its theoretical grounding.

#### 4.10.3. Comparison to Sargent and Velde (2002)

The closest theoretical predecessor is Sargent and Velde, *The Big Problem of Small Change*, which studies commodity money with multiple denominations and the "big problem" of maintaining a stable exchange rate between large and small coins. Key differences:

| Dimension | Sargent-Velde (2002) | This paper |
|-----------|---------------------|------------|
| **Question** | Why was small change chronically short? | When does monetary credibility collapse? |
| **Framework** | Overlapping generations, random matching | Chang (1998) credible plans, APS apparatus |
| **Government** | Follows exogenous minting rules | **Strategic agent** with endogenous commitment |
| **Credibility** | Not modeled — government is a rule-follower | Core object — sustainable set $\Omega$ |
| **Denominations** | Multiple (essential to their story) | Single (denarius baseline) |
| **Historical focus** | Medieval/early modern Europe | Roman Empire (complete lifecycle) |
| **Key result** | Standard formula fails → token coinage needed | $g^*$ threshold → credibility collapse |

**What we borrow:** The insight that commodity money has fundamentally different dynamics than fiat money — the intrinsic value floor matters.

**What we add:** The credibility dimension. Sargent-Velde take the government's minting policy as given (or constrained by a formula). We ask: what minting policies are *credible* when the government has a short-run incentive to debase? This is the Chang/APS layer that Sargent-Velde do not have.

**Risk:** A referee who knows Sargent-Velde well may ask "why not just use their framework?" The answer must be: their framework cannot address credibility because the government is not a strategic player. Ours can.

#### 4.10.4. Multiple Denominations

The Roman monetary system included the gold aureus, silver denarius, and bronze/copper subdivisions, debased at different rates. For the baseline model, we focus on the **denarius** as the primary unit of account and medium of exchange. The aureus serves as a store of value / large-transaction instrument with its own debasement trajectory.

**Baseline simplification:** Single denomination ($h_t$ = denarius silver content ratio). Justified by: (a) the denarius was the workhorse coin of the Roman economy, (b) multi-denomination models add state variables without changing the qualitative sustainability question, (c) the denarius debasement series is the best-documented.

**Extension (Phase 5, if time permits):** Two-denomination model where aureus and denarius have separate debasement rates but a linked government budget constraint.

#### 4.10.5. Decentralized Minting

Multiple mints (Rome, Lugdunum, Antioch, etc.) with imperfect coordination. For a top-5 journal this could matter; for the baseline model, assume centralized control — the emperor set mint policy and provincial mints followed with a lag. Note this as a simplification.

### 4.11. Open-Economy Extension: Silver Drain

Rome was not a closed economy. Silver flowed out to the East — Pliny the Elder (NH 12.84) estimated 100 million sesterces per year to India, Arabia, and China for luxury goods. This is a first-order drain on the monetary base that affects the seigniorage calculus.

#### 4.11.1. Modified Government Budget Constraint

$$g_t(s_t) = x_t + m_t(1 - h_t) - \delta^{trade}_t \tag{M.2'}$$

where $\delta^{trade}_t \geq 0$ is the net silver outflow (trade deficit in metallic terms), which depends on the exogenous state $s_t$ (trade routes, demand for Eastern goods, security of shipping lanes).

#### 4.11.2. Implication

The silver drain increases the fiscal gap that seigniorage must fill: $g_t + \delta^{trade}_t - x_t = m_t(1-h_t)$. Even if $g_t$ is stable, a growing trade deficit pushes the system toward the seigniorage Laffer curve peak. This provides an **additional channel** for credibility erosion that is independent of military spending.

#### 4.11.3. Modeling Choice

Treat $\delta^{trade}_t$ as a component of the exogenous state $s_t$. This keeps the model tractable while capturing the key mechanism. Calibrate using Pliny's estimates and archaeological evidence (Indian hoards of Roman aurei, Red Sea port excavations).

### 4.12. Endogenous Production Shocks

The baseline model takes output as given ($y_t = f(x_t)$). But Roman GDP was not constant:

- The **Antonine Plague** (165–180 CE) killed an estimated 10–30% of the population, reducing both the tax base and output.
- The **Plague of Cyprian** (249–262 CE) compounded 3rd-century fiscal pressures.
- Agricultural productivity varied with climate (see McCormick et al. 2012 on Roman Climate Optimum).

#### 4.12.1. Augmented Exogenous State

Expand $s_t$ to include a **productivity/population component**: $s_t = (s^{fiscal}_t, s^{prod}_t)$ where $s^{prod}_t$ scales the production function:

$$y_t = s^{prod}_t \cdot f(x_t) \tag{M.6}$$

A plague shock reduces $s^{prod}_t$, simultaneously shrinking the tax base (lower $y_t$) and potentially increasing $g_t/y_t$ (fixed military commitments against a smaller economy).

#### 4.12.2. Identification Value

The Antonine Plague is the closest thing to an exogenous shock available in the Roman data. If the model's response to a plague-calibrated shock to $s^{prod}_t$ matches the observed post-165 CE acceleration of debasement, this constitutes the strongest identification in the paper.

### 4.13. Political Economy: Beyond $\beta$

The plan previously mapped political instability to "lower $\beta$ for contested dynasties." This is insufficient. The 3rd-century crisis wasn't just about impatient emperors — usurpers who seized power through military revolt needed to mint debased coinage on Day 1 to pay the troops who elevated them. This is a commitment technology problem, not a patience problem.

#### 4.13.1. Endogenous Commitment via Dynasty Stability

Model the commitment technology as a function of political stability.

**Baseline (Approach A — used in the paper):** The punishment equilibrium $\underline{v}$ depends on dynasty stability. A stable dynasty (Julio-Claudians, Antonines) can credibly threaten worse punishments (longer memory, more institutional inertia), supporting a wider sustainable set. A contested succession weakens the punishment — the new emperor can't credibly commit to punishing deviations from a plan he didn't design. Formally, parameterize as $\underline{v}(r)$ where $r \in \{stable, contested\}$ and $\underline{v}(contested) > \underline{v}(stable)$ (weaker punishment → higher floor → smaller sustainable set). This adds one discrete parameter, not a new state variable.

**Deferred extension (Approach B — follow-up paper):** Introduce a discrete "regime type" $r_t \in \{stable, contested\}$ with Markov transitions. Under $r = stable$, the government solves the standard credibility problem. Under $r = contested$, the government faces a **survival constraint**: must generate minimum seigniorage $\underline{s}(r)$ immediately (to pay the Praetorian Guard / legions), effectively forcing a deviation from any prior credible plan. This makes monetary collapse partially endogenous to political instability. **Deferred because:** this introduces a third endogenous state variable, substantially increasing computational cost (see §12.5) and requiring separate existence/characterization results. It is a natural follow-up paper, not a baseline ingredient.

#### 4.13.2. Why This Matters

Without a political economy channel, the model attributes all credibility erosion to rising $g_t$. But historically, the 3rd-century crisis was driven by *both* rising fiscal pressure *and* political fragmentation (26 emperors in 50 years). The model should be able to decompose the contribution of each.

---

## 5. Data and Calibration Strategy

### 5.1. Hard Data

- **Coinage silver content.** Well-documented metallurgical analyses of denarii from Augustus through Diocletian (Walker 1976, Butcher & Ponting 2014). This is the primary observable — it traces the debasement path $h_t$ directly.
- **Diocletian's Edict on Maximum Prices (301 CE).** A detailed price schedule covering hundreds of goods and services. Provides a snapshot of relative prices and wage rates at one point in time.
- **Egyptian papyrus price records.** Scattered but useful price data from Roman Egypt, providing time series of grain prices and wages over several centuries.

### 5.2. Proxy Data

- **Shipwreck counts.** Proxy for Mediterranean trade volume (Parker 1992, Wilson 2009). Shows a clear peak in the 1st–2nd centuries CE and decline thereafter.
- **Greenland ice-core lead pollution.** Correlates with Roman silver and lead smelting activity. Provides an independent proxy for economic output.
- **Military unit counts and pay scales.** Reasonably well-documented from literary and epigraphic sources. Allows estimation of the government's primary expenditure item $g_t$.

### 5.3. Estimated Magnitudes

- **GDP estimates.** Goldsmith (1984), Temin (2006), Scheidel & Friesen (2009) provide rough estimates. Treat as order-of-magnitude guides, not precise calibration targets.
- **Fiscal ratios.** Hopkins (1980, 2002) and Duncan-Jones (1994) estimate tax-to-GDP ratios and government expenditure shares.

### 5.4. Calibration Approach

Given data limitations, pursue a **disciplined thought experiment** rather than a precise calibration:

1. Set parameters to match consensus fiscal ratios from ancient economic historians for baseline values ($g/Y$, $x/Y$, seigniorage/$Y$).
2. Use the observed debasement path as the **primary target**: the model should reproduce the rough trajectory of silver content decline.
3. Conduct **extensive sensitivity analysis**: show that qualitative conclusions (timing of credibility collapse, existence of tipping point) are robust to wide parameter ranges.
4. Present results as **ranges**, not point estimates, explicitly acknowledging what is and is not known.
5. **Moment-matching discipline:** For each calibrated parameter, state: (a) the point estimate, (b) the source, (c) the plausible range from the historical literature, and (d) which qualitative results survive across the full range. A result that holds only at the point estimate is not robust — it is an artifact.
6. **Functional form sensitivity:** The baseline uses Chang's parameterization (§3.2.8: $u = \log$, $f(x) = 180 - (0.4x)^2$). Phase 5 must verify that Conjectures 1–4 (§4.10.2) hold under at least one alternative specification (e.g., CRRA utility with $\sigma \neq 1$, CES transaction technology). If results depend critically on log utility, state this limitation clearly.

> **Referee objection pre-emption.** Frame the calibration as: "Given what historians believe about the range of Roman fiscal fundamentals, what does the credible policy framework predict about the timing and dynamics of monetary collapse? The answer is robust across this range." This turns a data weakness into a strength — the theory makes qualitative predictions that don't depend on precise parameter values.

> **What "disciplined" means operationally:** Every parameter must have a historical source. Every result must be reported with sensitivity bands. If a qualitative prediction (e.g., "nonlinear collapse") reverses under any combination of parameters within the stated ranges, it is not a result — it is a special case. The paper should contain at most 3–4 robust qualitative predictions, not 10 fragile ones.

### 5.5. Falsification Criteria

A model with enough free parameters can match anything. The following are **pre-committed falsification tests** — if the model fails these, the framework is wrong for Rome:

| # | Prediction | Falsified if... | Data source |
|---|-----------|-----------------|-------------|
| F1 | Sustainable set $[\underline{v}, \overline{v}]$ contracts monotonically as $g/y$ rises | The set expands or is non-monotone in $g/y$ across *all* plausible parameter ranges | Theoretical (model property) |
| F2 | Debasement accelerates nonlinearly — gradual erosion then rapid collapse | The observed silver content series is better fit by a linear trend than by a threshold/regime-switching model | Walker (1976), Butcher & Ponting (2014) |
| F3 | Post-Antonine-Plague debasement is faster than pre-Plague trend | Debasement rate does not change after 165 CE, or decelerates | Same + plague dating |
| F4 | Model predicts re-commitment is harder than initial commitment (asymmetry) | The sustainable set after collapse is *larger* than the initial set, given the same fiscal fundamentals | Theoretical + Diocletian calibration |
| F5 | Cross-dynasty variation: shorter/contested dynasties produce faster debasement | No correlation between dynasty stability proxy and debasement rate | Debasement data + imperial chronology |

**What is NOT a falsification:** The precise timing of $g^*$. Given data uncertainty, we cannot pin the tipping point to a specific decade. The model should predict the *qualitative pattern*, not the exact date.

### 5.6. Comparison to Sargent (1982)

A key precedent is Sargent's "The Ends of Four Big Inflations," which used monthly price-level data for Austria, Hungary, Germany, and Poland. Sargent could identify *exactly* when expectations shifted because he had high-frequency price data. We cannot match this precision. Our data advantages are different: (a) metallurgical data on debasement is *direct* evidence on government policy $h_t$ (Sargent only observed prices, not policy), and (b) we observe the *complete* lifecycle, not just the ending. Frame the contribution as complementary to Sargent, not competitive with it.

---

## 6. Reading Plan: Ljungqvist & Sargent Chapter Guide

### 6.1. Core Theory (Read First — These ARE the Paper)

| Priority | Chapter | What You Learn | Rome Application |
|----------|---------|----------------|------------------|
| **1 (must)** | **Ch. 24: Credible Gov Policies I** | Static Ramsey/Nash; APS apparatus; SPE; continuation values $(v_1, v_2)$; $B(W)$ operator; best/worst SPE computation | Emperor's commitment vs. sequential debasement; punishment equilibrium |
| **2 (must)** | **Ch. 25: Credible Gov Policies II** | Chang's monetary model; $(\theta, w)$ state variables; $\Omega$ computation; recursive credible plans; five-tuple representation | The full dynamic model to adapt: debasement, inflation expectations, credibility |
| **3 (must)** | **Ch. 27: Fiscal-Monetary Inflation** | Shopping-time economy; 10 monetary doctrines; seigniorage Laffer curve; Friedman rule; time consistency of monetary policy | Roman seigniorage via debasement; the inflation tax; fiscal prerequisites for stability |
| **4 (must)** | **Ch. 20: Recursive Optimal Tax** | Ramsey problem recursively; $x_t$ as state; continuation planners; intertemporal delegation; time-0 vs. continuation asymmetry | Setting up the Roman government's recursive problem; dynasty-founding vs. continuation emperors |

### 6.2. Supporting Theory (Read Second — Deepens Understanding)

| Priority | Chapter | What You Learn | Rome Application |
|----------|---------|----------------|------------------|
| 5 | Ch. 19: Dynamic Stackelberg | LQ Stackelberg; history dependence from forward-looking variables; augmented state space | Precursor to Ch. 20/25; why naive DP fails for policy design |
| 6 | Ch. 16 (§16.12–17): Lucas-Stokey | State-contingent debt; implementability constraints; fiscal theory of price level | Government debt as state-contingent claims; maturity structure |
| 7 | Ch. 11: Fiscal in Growth Model | Distorting taxes; shooting algorithm; steady states; transition dynamics | Computational methods for equilibrium paths |
| 8 | Ch. 28 (§28.10): Commodity Money | Commodity money model; virtue of fiat money; Spain 16th-century analogy | Rome used commodity money — directly relevant; §28.10 footnote explicitly references Spain's silver influx |

### 6.3. Tools and Background (Reference as Needed)

| Priority | Chapter | What You Learn | Rome Application |
|----------|---------|----------------|------------------|
| 9 | Ch. 1: Overview | Big picture; consumption Euler equation as common ancestor; philosophy of recursive methods | Read twice: once now for orientation, once after mastering Chs. 24–25 |
| 10 | Ch. 2: Markov Chains | Stationary distributions; forecasting functions | Modeling stochastic shocks to Roman fiscal state $s_t$ |
| 11 | Ch. 3–5: DP Foundations | Bellman equations; contraction mapping; LQ methods | Essential toolkit for solving any recursive problem |
| 12 | Ch. 8: Complete Markets | Arrow-Debreu; risk sharing; competitive equilibrium | Benchmark: what would Roman outcomes look like under complete markets? |
| 13 | Ch. 14 (§14.6–8): Asset Pricing | Equity premium puzzle; robustness; market price of model uncertainty | If incorporating uncertainty about the "true" model of Roman fiscal dynamics |

> **Reading strategy.** Start with Chapter 24 and work through Chapter 25 line by line. These two chapters ARE the paper's theoretical engine. Chapter 27 gives the monetary application. Chapter 28.10 gives the commodity money connection. Budget roughly 2–3 weeks per core chapter, working through exercises. Read Chapter 1 twice — once before and once after, as the authors themselves recommend.

---

## 7. Project Timeline

**Estimated total duration: 24–30 months from commencement to submission.** Previous estimate of 12–18 months was optimistic. Each core chapter requires 3–4 weeks of serious study, Chang (1998) replication is a standalone project, and the commodity-money adaptation is novel theory — not just coding.

| Phase | Activity | Duration | Key Output |
|-------|----------|----------|------------|
| **Phase 1** | Theory mastery: Read Chs. 24, 25, 27, 20, 28. Work through exercises. Replicate Chang (1998) numerically. | 5–7 months | Framework mastery; replication code; working B(W) and D(Ω) implementations |
| **Phase 1b** | Literature survey (overlaps with Phase 1): FTPL (Leeper, Sims, Cochrane), political economy of monetary policy (Alesina-Tabellini), currency substitution (Calvo-Vegh), commodity money theory (Sargent-Velde 2002, Velde-Weber 2000), and ancient economics (Temin, Scheidel). | 2–3 months | Annotated bibliography; positioning document |
| **Phase 2** | Historical research: Compile Roman data. Build debasement dataset. Survey ancient economics literature. Compile military cost estimates with uncertainty ranges. | 2–3 months (overlap with Phase 1) | Calibration dataset with explicit uncertainty bands; historical narrative |
| **Phase 3** | **Commodity-money theory** (the core theoretical contribution): Extend Chang to commodity money with intrinsic-value floor, Gresham's Law constraint, and open-economy silver drain. Prove existence/characterization results for the modified sustainable set. See Phase 3 milestones below. | 5–6 months | Theoretical results; modified D(Ω) operator; propositions on how commodity money changes the sustainable set |
| **Phase 4** | Quantitative analysis: Calibrate to Roman data. Compute contraction of sustainable set. Test falsification criteria (§5.5). Antonine Plague natural experiment. | 2–3 months | Core results and figures; falsification tests |
| **Phase 5** | Robustness and extensions: Sensitivity analysis. Diocletian exercise (with honest scope — see §10.5). Political economy extension. Alternative specifications. | 2–3 months | Robustness tables; sensitivity figures |
| **Phase 6** | Paper writing: Introduction and framing. Literature review (FTPL, political economy, commodity money). Model section. Results. Discussion. | 3–4 months | Complete draft for submission |

### 7.1. Phase 3 Milestones (Monthly Gates)

Phase 3 is the highest-risk phase — novel theory with no guarantee of results. Monthly checkpoints prevent drift.

| Month | Gate | Go/No-Go Criterion | If No-Go |
|-------|------|--------------------|-|
| **Month 1** | Formalize commodity-money D(Ω) operator with melt constraint. Verify it converges on Chang's fiat-money example (melt constraint non-binding). | Code runs and reproduces Chang (1998) Table 1 values to 3 decimal places. | Debug implementation before proceeding. |
| **Month 2** | Activate melt constraint. Compute $\Omega^{cm}$ for Chang's parameterization. Test Conjecture 1 (bounded punishment) and Conjecture 2 (smaller set). | $\Omega^{cm} \neq \Omega^{fiat}$ — the constraint is binding for at least some parameter values. | If $\Omega^{cm} = \Omega^{fiat}$ everywhere, the melt constraint is irrelevant → commodity-money extension is theoretically trivial. **Activate fallback:** pivot to EEH as applied paper. |
| **Month 3** | Add open-economy silver drain (§4.11). Compute $\Omega^{cm}(g, \delta^{trade})$ as a function of both fiscal pressure and trade deficit. Test Conjecture 3 (asymmetric contraction). | Can generate contraction figures showing $\Omega$ shrinks as $g$ and $\delta^{trade}$ rise. | Silver drain channel may be quantitatively small. If so, include as a robustness exercise rather than core result. |
| **Month 4** | Attempt formal proofs (or at least sufficient conditions) for Conjectures 1–3. | At least one conjecture has a proof or clear sufficient conditions. | If no proofs possible, state results as computational findings with intuition. Weaker but still publishable. |
| **Month 5** | Test Conjecture 4 (re-commitment difficulty). Run the "Diocletian experiment": start from a debased state and ask what fiscal adjustment is needed to re-enter $\Omega$. | Re-commitment requires strictly tighter fiscal fundamentals than initial commitment (for at least some parameter range). | If re-commitment is equally easy, Conjecture 4 is false → drop Diocletian analysis from the paper. |
| **Month 6** | Write up model section draft. All key figures generated. Sensitivity to functional forms (§5.4, item 6). | Complete §4 draft + core figures for §6. | Extend Phase 3 by 1 month max, then move to Phase 4 regardless. |

**Hard rule:** If Month 2 gate fails (commodity-money extension is trivially equivalent to fiat), do NOT spend Months 3–6 trying to rescue it. Pivot immediately.

---

## 8. Proposed Paper Structure

**Working title:** *"The Lifecycle of Monetary Credibility: Sustainable Government Policy in the Roman Empire, 27 BCE – 305 CE"*

1. **Introduction** (3–4 pages): The economic question (credibility dynamics, not Roman history). Why complete-lifecycle data matters. Honest statement of identification strengths and limits (§2.4). Preview of results. Contribution statement: commodity-money credibility theory + Roman application.
2. **Related Literature** (3–4 pages): Position relative to five literatures. Each must explain (a) what they do, (b) what we borrow, and (c) what we add:
   - *Time consistency / credible policy*: Kydland-Prescott (1977), Barro-Gordon (1983), Chari-Kehoe (1990), Chang (1998). **Borrow:** The entire credible plans framework. **Add:** Extension to commodity money (melt constraint, Gresham's Law). Must engage with Stokey (1991) on why credibility constraints can bind even with commitment — our model makes this concrete via the melt floor.
   - *Fiscal theory of the price level*: Leeper (1991), Sims (1994), Cochrane (2001, 2023). **Borrow:** The fiscal sustainability channel — government solvency determines price level. **Add:** Our model is a pre-FTPL setting (commodity money), but the mechanism (fiscal pressure → monetary collapse) is related. Must explain: FTPL determines price level via government budget constraint in fiat economies; our model determines the *credibility set* via the same budget constraint in commodity-money economies. These are cousins, not competitors.
   - *Currency substitution / Gresham's Law*: Calvo-Vegh (1992, 1996), Guidotti-Rodriguez (1992), Kareken-Wallace (1981). **Borrow:** The insight that agents substitute away from bad money. **Add:** Endogenous substitution within a credible plans framework — the sustainable set itself shifts as agents switch currencies.
   - *Political economy of monetary policy*: Alesina-Tabellini (1987), Persson-Tabellini (2000), Rogoff (1985). **Borrow:** The channel from political instability to monetary outcomes. **Add:** We parameterize this as endogenous punishment severity (§4.13, Approach A) rather than as a delegation problem (Rogoff) or a partisan model (Alesina).
   - *Historical monetary economics*: Sargent (1982), Sargent-Velde (2002), Velde (2009), Temin (2013), Scheidel (2009). **Borrow:** Sargent's methodology — use historical episodes to identify macro mechanisms. **Add:** Complete lifecycle identification (§2.4). Must compare explicitly with Sargent-Velde (2002) on commodity money (see §4.10.3 comparison table).
3. **Historical Background** (3–4 pages): Roman monetary system. The debasement trajectory. Key fiscal pressures. Written for economists, not classicists. Emphasize the Antonine Plague as a natural experiment.
4. **Model** (8–10 pages): Full formal model. Environment. Commodity-money adaptations (melt constraint, Gresham's Law — §4.10). Open-economy silver drain (§4.11). Competitive equilibrium. Ramsey plan. Credible plans. Recursive representation. Political economy channel (§4.13). Characterization results for the commodity-money sustainable set.
5. **Calibration** (3–4 pages): Data sources with uncertainty bands. Parameter choices. Baseline fiscal scenarios. Sensitivity discussion. Falsification criteria (§5.5).
6. **Results** (6–8 pages): Sustainable plan sets under Augustan-era fundamentals. Contraction under 3rd-century fiscal pressure. Antonine Plague natural experiment. Falsification test results. Decomposition: fiscal pressure vs. political fragmentation. Diocletian re-commitment analysis (scoped per §10.9).
7. **Discussion** (2–3 pages): Lessons for modern monetary credibility. Commodity money vs. fiat money credibility dynamics. The role of institutional commitment technology. Limitations and future work (heterogeneous agents, multi-denomination, full open economy).
8. **Conclusion** (1–2 pages).

---

## 9. Target Journals and Positioning

### 9.1. Realistic Primary Targets

- **Journal of Monetary Economics.** Natural home for monetary credibility papers. Values theoretical rigor applied to monetary questions. The commodity-money extension of Chang is a genuine theoretical contribution in JME's wheelhouse.
- **Journal of Economic Dynamics and Control.** If the computational methods (commodity-money B(W)/D(Ω) operators, open-economy sustainable sets) are a significant part of the contribution.
- **Explorations in Economic History.** Top field journal. Lead with Rome; the theory is the tool, not the contribution. Strong fit if the model genuinely illuminates Roman monetary history.

### 9.2. Aspirational Targets (if commodity-money theory yields strong new results)

- **AEJ: Macroeconomics.** Strong fit *only if* the commodity-money adaptation generates genuinely new theoretical insights about the sustainable set (e.g., new properties absent from fiat money). Lead with the economic theory. Rome is the identification strategy, not the object of interest.
- **Journal of Political Economy.** Requires the paper to be exceptional — either a striking quantitative result or a theoretical insight that changes how people think about monetary credibility. Do not target JPE unless Phase 3 produces genuine novelty.
- **Review of Economic Studies.** Values methodological innovation. Possible if the commodity-money extension yields new characterization theorems.

### 9.3. Framing by Journal Type

**For macro/monetary journals (JME, AEJ:Macro, JEDC):** Open with the credible policy problem, not with Roman history. The introduction should make a reader think "this is a macro theory paper" for the first two pages, then reveal Rome as the identification. Engage explicitly with FTPL and political economy literatures.

**For economic history journals (EEH, JEH):** Open with Rome. The theory is the tool. Emphasize what we learn about the Roman economy and institutional design. Engage with Temin, Scheidel, Lo Cascio.

### 9.4. Honest Assessment

A first paper applying an existing framework (even with extensions) to ancient history faces steep odds at JPE or ReStud (~40 papers/year each). The commodity-money theoretical contribution must stand on its own — it cannot rely solely on the Rome application to carry it. Plan for JME/JEDC/EEH as the landing spot; be pleasantly surprised by anything higher.

---

## 10. Key Risks and Mitigation

### 10.1. "The data is too thin"

**Mitigation:** Frame as a disciplined thought experiment. Show robustness across wide parameter ranges. Emphasize that the theory makes qualitative predictions (existence of tipping point, direction of dynamics) that do not depend on precise calibration. Pre-committed falsification criteria (§5.5) discipline the exercise.

### 10.2. "Why not use modern data?"

**Mitigation:** Explicitly argue that modern data cannot identify complete regime collapse dynamics. No modern advanced economy has experienced a full monetary credibility lifecycle. Rome provides a natural laboratory (though not clean identification — see §2.4). Acknowledge the tradeoff honestly: richer dynamics but weaker data.

### 10.3. "The model is too stylized for Rome"

**Mitigation:** Stylization is a feature: the point is to show that a standard macro framework, extended to commodity money (§4.10), can explain the broad trajectory of Roman monetary history. If it can, that validates both the theory and the historical interpretation. The commodity-money extension (Gresham's Law, melt constraint, open-economy drain) adds Rome-specific structure without abandoning tractability.

### 10.4. "This is just a simulation, not empirical work"

**Mitigation:** Position alongside the quantitative macro tradition (Kydland and Prescott 1982). The comparison of model-predicted dynamics to observed historical data IS the empirical content. Pre-committed falsification criteria (§5.5) make this testable, not just illustrative.

### 10.5. "You can calibrate g* to hit any date"

**Risk level: HIGH.** This is the most dangerous referee objection. With enough free parameters, the tipping point $g^*$ can be placed anywhere in the 3rd century.

**Mitigation:** (a) Pre-commit to falsification criteria that do not depend on $g^*$'s location (F2, F3, F5 in §5.5). (b) Report results as parameter-indexed *families* of predictions, not point estimates. (c) Show that the *qualitative shape* (gradual then rapid) is invariant to calibration — only the timing shifts. (d) Use the Antonine Plague as a natural experiment (§4.12.2) where timing is fixed exogenously.

### 10.6. "This ignores the open economy / trade"

**Mitigation:** The model includes an open-economy silver drain channel (§4.11). Calibrate using Pliny's estimates and archaeological evidence. Acknowledge that a full open-economy model with endogenous trade is beyond scope — the silver drain is modeled as an exogenous fiscal wedge.

### 10.7. "The representative agent is unrealistic for Rome"

**Mitigation:** Acknowledge explicitly. The representative agent is a modeling device, not a claim about Roman social structure. The key variable ($\theta_t$ = trust in coinage) is best interpreted as the *marginal* agent's trust — the merchant or soldier whose transactions set coin velocity. Future work could extend to heterogeneous agents (elite savers vs. soldier-spenders), but the baseline model's qualitative predictions about $\Omega$ contraction should be robust to this.

### 10.8. Commodity-money adaptation fails to generate new theory

**Risk level: MEDIUM.** If the melt constraint and Gresham's Law dynamics don't qualitatively change the sustainable set's properties relative to fiat money, the paper's theoretical contribution is thin.

**Mitigation:** This is an open research question to be resolved in Phase 3. If the commodity-money extension turns out to be theoretically trivial, pivot the contribution toward the empirical/quantitative side and target EEH/JME rather than AEJ:Macro/JPE. Know the fallback before starting.

### 10.9. Diocletian analysis scope

**Risk:** The plan previously implied the model could "explain why Diocletian's reforms failed." In reality, Diocletian's reforms involved currency replacement (argenteus, follis), price controls (Edict on Maximum Prices), tax reform (capitatio-iugatio), and administrative restructuring (tetrarchy). The Chang framework can analyze the *monetary re-commitment* component but not the other three.

**Mitigation:** Scope the Diocletian exercise honestly: "Given the fiscal fundamentals of c. 300 CE, was monetary re-commitment feasible *within the model*? If not, what fiscal adjustment would have been required?" Do not claim to explain the full reform package.

---

## 11. Immediate Next Steps

### 11.1. Theory (Phase 1)

1. **Begin reading Chapter 24** of Ljungqvist-Sargent (Credible Government Policies: I). Work through all exercises, especially the taxation example (§24.3.1) and the numerical SPE computation (§24.14.4).

2. **Read Chang (1998)** "Credible Monetary Policy in an Infinite Horizon Model: Recursive Approaches" in the original *Journal of Economic Theory* article, alongside Chapter 25.

3. **Read Chapter 28 §28.10** (Commodity Money) carefully — this is the bridge section. Note what changes when money has intrinsic value.

### 11.2. Literature Survey (Phase 1b — start early)

4. **Fiscal Theory of the Price Level:** Leeper (1991) "Equilibria under 'active' and 'passive' monetary and fiscal policies"; Sims (1994) "A simple model for study of the determination of the price level"; Cochrane (2001) "Long-term debt and optimal policy in the fiscal theory of the price level." Understand how FTPL relates to your seigniorage/sustainability mechanism.

5. **Political economy of monetary policy:** Alesina and Tabellini (1987) "Rules and discretion with noncoordinated monetary and fiscal policies"; Persson and Tabellini (2000) *Political Economics*. These inform §4.13.

6. **Currency substitution / dollarization:** Calvo and Vegh (1992, 1996) on inflation stabilization and currency substitution. Relevant because as denarii debased, agents shifted to barter and alternative stores of value.

7. **Commodity money theory:** Sargent and Velde (2002) *The Big Problem of Small Change*; Velde and Weber (2000) "A model of bimetallism." These are the closest theoretical precedents for commodity-money credibility models.

8. **Historical macro precedents:** Sargent (1982) "The Ends of Four Big Inflations"; Velde (2009) on French monetary experiments. Study what made these papers work — especially Sargent's identification strategy and its data requirements vs. yours.

### 11.3. Data (Phase 2)

9. **Compile the Roman debasement dataset** from metallurgical studies: Walker (1976) *The Metrology of the Roman Silver Coinage*; Butcher and Ponting (2014) *The Metallurgy of Roman Silver Coinage*. Record uncertainty ranges, not just point estimates.

10. **Survey the ancient economics literature:** Temin (2013) *The Roman Market Economy*; Scheidel, Morris & Saller (2007) *The Cambridge Economic History of the Greco-Roman World*; Lo Cascio (2009) on Roman monetary and fiscal policy. Focus on: military cost estimates (with ranges), GDP estimates (with ranges), and trade deficit estimates.

11. **Compile a dynasty stability index:** For each emperor/dynasty, record: (a) how they came to power (hereditary / adopted / military coup), (b) reign length, (c) whether they were deposed violently. This is the empirical proxy for the political economy channel (§4.13) and falsification criterion F5.

---

## 12. Implementation Notes: Scope Triage and Codebase Assessment

### 12.1. Extension Priority (Scope Triage)

The model now has four extensions (§4.10–4.13). Not all need to be in the paper at full depth. Triage to avoid scope creep:

| Extension | Role in paper | Priority | Phase |
|-----------|---------------|----------|-------|
| **§4.10 Commodity money** (melt constraint, Gresham's Law) | **Core theoretical contribution** — this IS the paper's novelty | Must-have | Phase 3 |
| **§4.11 Silver drain** (open-economy) | Simple additive term $\delta^{trade}_t$ in budget constraint — easy, high value | Include | Phase 3 |
| **§4.12 Production shocks** (Antonine Plague) | Needed for strongest identification exercise | Include (reduced form via $s^{prod}_t$) | Phase 4 |
| **§4.13 Political economy** (endogenous commitment) | Rich but could be a separate paper. Risk of Phase 3 ballooning. | **Phase 5 extension only** — do not invest heavily until §4.10 results are clear | Phase 5 |

**Rule:** If Phase 3 is taking longer than 6 months, cut §4.13 entirely and save for a follow-up paper.

### 12.2. Notation Consistency Flag

Section 3 (formal notation reference) was written before §4.10–4.13 were added. The following are **not yet integrated** into the notation tables:

- Modified budget constraint (M.2') from §4.11 with $\delta^{trade}_t$
- Melt constraint $h_t \geq \underline{h}(m_t)$ from §4.10.1
- Production shock (M.6) $y_t = s^{prod}_t \cdot f(x_t)$ from §4.12
- Political economy state $r_t \in \{stable, contested\}$ from §4.13

**Action:** Update §3.5 notation mapping table during Phase 3 when the theory solidifies. Do not treat §3 as complete until then.

### 12.3. Codebase Assessment: NAWM.jl vs. QuantEcon

**NAWM.jl is NOT needed for this project.** It is a standard New Keynesian DSGE (gensys log-linearization, Taylor rule, Calvo pricing). It has:
- ✗ No time-consistency / credibility machinery (no APS, no $B(W)$, no Chang)
- ✗ No commodity money or seigniorage modeling
- ✗ No set-valued iteration
- ✗ Solution method (QZ-based gensys around steady state) is wrong for this problem — we need set-valued fixed-point iteration, not linearization

The only potentially reusable piece is the gensys solver pattern, but that's irrelevant for a credible-plans model.

**QuantEcon.py provides ~70% of the computational infrastructure needed:**

| Component | Available? | QuantEcon module | Build effort |
|-----------|-----------|-----------------|-------------|
| Fixed-point iteration backbone | ✅ Yes | `_compute_fp.py` → `compute_fixed_point()` | Use as-is |
| Root finding for incentive constraints | ✅ Yes | `optimize/root_finding.py` → `brentq()`, `newton()` | Use as-is |
| Scalar optimization for planner | ✅ Yes | `optimize/scalar_maximization.py` → `brent_max()` | Use as-is |
| LP for extremal SPE values | ✅ Yes | `optimize/linprog_simplex.py` | Use as-is |
| 2-player SPE payoff sets | ✅ Yes | `game_theory/repeated_game.py` → `RepeatedGame` (Abreu-Sannikov) | Adapt lightly |
| Stage game encoding | ✅ Yes | `game_theory/normal_form_game.py` → `NormalFormGame` | Use as-is |
| Markov discretization for shocks | ✅ Yes | `markov/approximation.py` → `tauchen()`, `rouwenhorst()` | Use as-is |
| Nested operator pattern | ✅ Yes | `_robustlq.py` → `d_operator()`, `b_operator()` structure | Use as template |
| **$D(\Omega)$ operator** | ❌ No | — | **Build from scratch** (~300–500 hrs) |
| **$B(W)$ admissibility wrapper** | ⚠️ Partial | `RepeatedGame` skeleton | Adapt (~50–100 hrs) |
| **Commodity-money mechanics** | ❌ No | — | **Build from scratch** (~100–150 hrs) |
| **Master solver + calibration** | ❌ No | — | **Build from scratch** (~200–300 hrs) |

**Conclusion:** The current codebase (QuantEcon.py/QuantEcon.jl) is sufficient. The missing pieces — $D(\Omega)$ operator, commodity-money constraints, and the integrating solver — are the research contribution itself and must be custom-built. Expected output: a self-contained module (~2,000–3,000 lines) that accepts fiscal parameters and returns the sustainable set and credible debasement paths.

### 12.4. Language Choice — Julia + Vue 3 (Decided)

**Decision (March 2026, revised):** Hybrid stack. Julia for computation; Vue 3 for interactive visualization.

| Layer | Technology | Purpose |
|-------|-----------|---------|
| **Computation** | Julia (`RomanCredibility.jl`) | D(Ω) operator, OHA algorithm, publication figures |
| **Interactive frontend** | Vue 3 + TypeScript + D3 + KaTeX | Web-based chapter visualizations (no Julia runtime needed) |
| **Data bridge** | JSON export scripts | Julia pre-computes heavy results → JSON → loaded by Vue |

**Rationale:**
- Julia remains the only viable language for the computationally heavy parts (OHA, sensitivity grids)
- Vue 3/D3/KaTeX provides a far richer interactive experience than GLMakie: browser-native, shareable, mobile-friendly, KaTeX equations inline with prose
- The `recursive-macro-viz` gold standard (33 chapters, 3,226 equations) is the exact template to follow
- Simpler computations (Laffer curve, D(Ω) with coarse grid) are reimplemented in TypeScript for live-reactive sliders
- Heavy results (OHA CE/S sets, sensitivity heatmaps) are pre-computed by Julia → exported as JSON → loaded by Vue on demand

**Implementation:**
- `RomanCredibility.jl/` — computational engine + publication figures (unchanged)
- `roman-credibility-viz/` — Vue 3 app following the exact recursive-macro-viz architecture (§15)
- Data bridge: `RomanCredibility.jl/scripts/export_viz_data.jl` outputs JSON for the Vue app

### 12.5. Computational Feasibility Estimates (Julia)

Set-valued iteration is computationally expensive. The D(Ω) operator requires, at each iteration, solving an inner optimization problem for every candidate $\theta$ on a grid. Julia-native estimates (no Numba overhead, no GIL):

| Model variant | State dims | Grid size | Inner problem | Estimated time per D(Ω) iteration (Julia) | Iterations to convergence |
|---------------|-----------|-----------|---------------|-------------------------------------------|--------------------------|
| **Chang (1998) baseline** (fiat, no shocks) | 1 ($\theta$) | 200–500 points | 1D root-finding per point | < 0.5 sec | 20–50 |
| **Commodity-money baseline** (melt constraint, no shocks) | 1 ($\theta$) | 200–500 points | Constrained 1D optimization | ~1–3 sec | 30–80 |
| **With exogenous Markov state** $s_t$ (3 states) | 1 ($\theta$) × 3 ($s$) | 500 × 3 = 1,500 points | 1D per ($\theta$, $s$) pair | ~5–15 sec | 30–80 |
| **Full credible plan** $(w, \theta, s)$ | 2 + discrete | 100 × 100 × 3 = 30,000 points | 2D optimization per point | ~2–10 min | 50–100+ |
| **With political economy** $(w, \theta, s, r)$ | 2 + 2 discrete | 100 × 100 × 3 × 2 = 60,000 points | 2D optimization per point | ~5–20 min | 50–100+ |

**Key bottleneck:** The full credible plan with $(w, \theta, s)$ — the baseline paper model — requires ~2–15 hours of total compute for one parameter configuration in Julia (roughly 2× faster than Python/Numba). Sensitivity analysis across 20–50 parameter combinations → ~40–750 hours. Feasible on a single workstation over weeks, with:

1. **Native Julia compilation** — no JIT warm-up issues, type-stable inner loops
2. **Coarse-to-fine grid strategy:** Start with 50×50 grid to locate the sustainable set boundary, then refine to 200×200 near the boundary
3. **`Threads.@threads` parallelization** across grid points within each D(Ω) step + independent parameter configurations
4. **Checkpointing:** Save intermediate $\Omega_k$ via `JSON3.write()` at each iteration; parameter sweeps can be restarted

**Phase 1 deliverable:** Profile the Chang (1998) replication in Julia to get exact timing on this machine.

**Why §4.13 Approach B is deferred:** Adding a third endogenous state variable ($r_t$ with Markov transitions) roughly doubles the grid and makes the inner optimization 3D, pushing compute to ~10–40 hours per parameter configuration. This is feasible but would consume Phase 3 entirely on computation alone, leaving no time for proofs.

---

## 13. Julia Implementation Architecture: `RomanCredibility.jl`

**Design document:** `docs/plans/2026-03-23-roman-credibility-jl-design.md`

The entire computational engine, interactive dashboard, and publication figure pipeline live in a single Julia package: `RomanCredibility.jl/` inside `roman_simulation_visualize/`.

### 13.1. Package Structure

```
RomanCredibility.jl/
├── Project.toml                    # Single package, all deps
├── src/
│   ├── RomanCredibility.jl         # Module entry, exports
│   ├── core/                       # Layer 1: Computational engine
│   │   ├── types.jl                #   ChangModel, CommodityMoneyModel, OmegaSet, CrediblePlan, etc.
│   │   ├── seigniorage.jl          #   Laffer curve, fiscal threshold g*, h_min/h_max
│   │   ├── domega_operator.jl      #   D(Ω) set-valued fixed-point iteration
│   │   ├── bw_operator.jl          #   B(W) APS apparatus (SPE value sets)
│   │   ├── chang_baseline.jl       #   Chang (1998) fiat-money D(Ω) replication
│   │   ├── commodity_money.jl      #   Melt constraint, Gresham's Law (Phase 3)
│   │   ├── silver_drain.jl         #   Open-economy δ^trade (Phase 3)
│   │   ├── plague_shock.jl         #   Antonine Plague natural experiment (Phase 4)
│   │   ├── calibration.jl          #   Roman parameter sets, dynasty configs
│   │   └── utils.jl                #   Grid construction, convergence, I/O
│   ├── dashboard/                  # Layer 2: Interactive Makie dashboard
│   │   ├── app.jl                  #   Main dashboard entry (GLMakie)
│   │   ├── theme.jl                #   Anthropic warm dark palette
│   │   ├── panels/                 #   6 panels: overview, laffer, omega, debasement, experiments, calibration
│   │   └── widgets/                #   Sliders, equations, convergence monitor, dynasty timeline
│   └── figures/                    # Layer 3: Publication figures (CairoMakie)
│       ├── fig_laffer.jl           #   Fig 1: Seigniorage Laffer
│       ├── fig_omega_contraction.jl #  Fig 2: Ω contraction
│       ├── fig_debasement_path.jl  #   Fig 3: Model vs data
│       ├── fig_plague_experiment.jl #   Fig 4: Plague counterfactual
│       ├── fig_dynasty_comparison.jl #  Fig 5: Cross-dynasty variation
│       ├── fig_sensitivity.jl      #   Fig 6: Sensitivity heatmaps
│       ├── fig_commodity_vs_fiat.jl #   Fig 7: Ω^cm vs Ω^fiat
│       └── generate_all.jl         #   One-shot paper figure generation
├── test/                           # Test suite (replication gate + property tests)
├── scripts/                        # Phase-aligned runner scripts + benchmarks
├── data/                           # Roman historical data as Julia modules
├── notebooks/                      # Optional Pluto.jl exploration
└── results/                        # Generated figures/ and tables/
```

### 13.2. Key Dependencies

| Package | Purpose | Layer |
|---------|---------|-------|
| `QuantEcon` | `compute_fixed_point`, `MarkovChain`, `tauchen`, Riccati solvers | Core |
| `Optim` | Inner optimization in D(Ω) (Brent 1D, NelderMead 2D) | Core |
| `NLsolve` | Root-finding for incentive constraints | Core |
| `JuMP` + `HiGHS` | LP for extremal SPE values (replaces `linprog_simplex`) | Core |
| `Distributions` | Shock processes, uncertainty bands | Core |
| `GLMakie` | Interactive desktop dashboard (Observables reactivity) | Dashboard |
| `CairoMakie` | Publication PDF/PNG figures | Figures |
| `LaTeXStrings` | Equation rendering in Makie plots | All viz |
| `Colors`, `ColorSchemes` | Anthropic theme, heatmap palettes | Dashboard/Figures |
| `JSON3` | Result serialization, checkpointing | Core |

### 13.3. Core Type Hierarchy

```julia
abstract type AbstractCredibilityModel end

struct ChangFiatModel <: AbstractCredibilityModel
    β::Float64; u::Function; v::Function; f::Function
    θ_grid::Vector{Float64}
end

struct CommodityMoneyModel <: AbstractCredibilityModel
    base::ChangFiatModel
    h_floor::Function      # melt constraint: h ≥ h̲(m)
    gresham::Function      # substitution rate
    δ_trade::Float64       # silver drain rate
end

struct OmegaSet
    θ_grid::Vector{Float64}
    membership::BitVector   # which grid points are in Ω
    iteration::Int
end

struct CrediblePlan
    h_path::Vector{Float64}
    θ_path::Vector{Float64}
    w_path::Vector{Float64}
    g_path::Vector{Float64}
end

struct SPEValueSet
    v_min::Float64
    v_max::Float64
    W::Vector{Tuple{Float64,Float64}}  # (v1, v2) pairs in the value set
end
```

### 13.4. D(Ω) Operator Pattern

```julia
function compute_omega(model::AbstractCredibilityModel;
                       tol=1e-6, maxiter=200, verbose=true)
    Ω = initialize_omega(model)                    # Start with full grid
    for k in 1:maxiter
        Ω_new = domega_step(Ω, model)              # Apply D operator
        if converged(Ω, Ω_new, tol)
            verbose && println("Converged at iteration $k")
            return Ω_new
        end
        Ω = Ω_new
    end
    @warn "D(Ω) did not converge in $maxiter iterations"
    return Ω
end

function domega_step(Ω::OmegaSet, model::ChangFiatModel)
    new_membership = similar(Ω.membership)
    Threads.@threads for i in eachindex(Ω.θ_grid)
        θ = Ω.θ_grid[i]
        new_membership[i] = is_admissible(θ, Ω, model)
    end
    return OmegaSet(Ω.θ_grid, new_membership, Ω.iteration + 1)
end
```

### 13.5. Dashboard Reactivity Model

All six panels share a common `Observable` bank:

```julia
# In app.jl
β_obs      = Observable(0.92)      # Discount factor
g_obs      = Observable(0.35)      # Fiscal pressure
τ_max_obs  = Observable(0.25)      # Max tax revenue
M_obs      = Observable(1.0)       # Real money stock
plague_obs = Observable(0.10)      # Plague shock magnitude
crisis_obs = Observable(0.20)      # 3rd-century crisis shock

# Panels @lift from these observables
laffer_data = @lift compute_laffer($M_obs, $τ_max_obs, $g_obs)
omega_data  = @lift compute_omega(build_model($β_obs, $τ_max_obs, $M_obs))
```

Heavy computations (D(Ω) with >1s runtime) run in a background `Task` with the convergence monitor showing live progress.

### 13.6. Anthropic Theme

```julia
const ANTHROPIC_THEME = Theme(
    backgroundcolor = colorant"#1a1815",
    textcolor = colorant"#e8e6e3",
    Axis = (backgroundcolor = colorant"#242220",
            xgridcolor = colorant"#3a3835", ygridcolor = colorant"#3a3835"),
    palette = (color = [colorant"#C15F3C", colorant"#E8A87C",
                        colorant"#6EC4E8", colorant"#A8E6CF",
                        colorant"#F2D06B", colorant"#E88CC1"],)
)
```

Regime colors: cyan (#6EC4E8) = stable, yellow (#F2D06B) = erosion, magenta (#E88CC1) = collapse, green (#A8E6CF) = recommitment.

### 13.7. Phased Build Schedule

| Research Phase | Julia Deliverables | Test Gate |
|----------------|-------------------|-----------|
| Phase 1 (mo 1–7) | `types.jl`, `seigniorage.jl`, `chang_baseline.jl`, `domega_operator.jl`, `bw_operator.jl` + tests + Laffer panel | Chang Table 1 to 3dp |
| Phase 3 (mo 8–13) | `commodity_money.jl`, `silver_drain.jl` + Ω panel + commodity-vs-fiat figure | Ω^cm ≠ Ω^fiat |
| Phase 4 (mo 14–16) | `calibration.jl`, `plague_shock.jl` + all `fig_*.jl` + debasement/experiments panels | Falsification criteria |
| Phase 5 (mo 17–19) | Sensitivity scripts + calibration panel + heatmaps | Robustness |
| Dashboard (parallel) | Grows incrementally with each phase — Laffer first, then Ω, then data overlay | Each panel standalone |

---

## 14. Vue 3 Interactive Visualization App

### 14.1. Project: `roman-credibility-viz/`

Follows the **exact** `recursive-macro-viz` architecture. Same tech stack, same component contracts, same Anthropic theme. The app tells the story of Roman monetary credibility as a sequence of animated chapters.

```
roman-credibility-viz/
├── src/
│   ├── chapters/           # One Vue component per chapter (7 total)
│   ├── components/         # EquationCard, SliderControl, StepAnimator, ConvergenceMonitor
│   ├── composables/        # useAnimation, useMath, useSeededRNG
│   ├── workers/            # D(Ω) iteration in Web Worker
│   ├── data/
│   │   ├── debasement.ts   # Historical fineness data (from HTML dashboard)
│   │   ├── oha_results.json  # Pre-computed CE/S sets from Julia
│   │   └── sensitivity.json  # β×g heatmap from Julia
│   ├── theme/anthropic.ts  # Same palette as recursive-macro-viz
│   ├── router/index.ts     # Hash-mode routes
│   ├── App.vue             # Collapsible sidebar + RouterView
│   └── style.css
├── package.json
├── vite.config.ts
└── tsconfig.json
```

### 14.2. Chapter Structure (7 Chapters)

| # | File | Textbook Link | Core Visualization |
|---|------|--------------|-------------------|
| 1 | `Ch01Overview.vue` | L&S Ch. 25 intro | Paper narrative, timeline, regime map |
| 2 | `Ch02Seigniorage.vue` | L&S §25.1–25.2 | Laffer curve, fiscal threshold g*, live sliders |
| 3 | `Ch03CredibleSet.vue` | L&S §25.4–25.5 | D(Ω) animated iteration, Ω contraction with g |
| 4 | `Ch04HistoricalData.vue` | Empirical | Denarius fineness, regime bands, model overlay |
| 5 | `Ch05Counterfactuals.vue` | §4 experiments | Plague/no-plague, Diocletian recommitment |
| 6 | `Ch06OHAReplication.vue` | L&S §25.6 | CE and S sets in (w,θ) space — OHA from Julia |
| 7 | `Ch07DynastyBeta.vue` | §4 calibration | Dynasty β comparison, sustainable set lifecycle |

### 14.3. Data Architecture

**Live TypeScript computations** (instant slider response):
- Laffer curve `s(h) = h(1-h)M`
- Fiscal threshold `g* = τ_max + M/4`
- Feasible debasement bounds `h_min, h_max`
- Simplified D(Ω) with 200-point θ-grid (Web Worker)
- Regime classification (stable/erosion/collapse/recommit)

**Pre-computed JSON from Julia** (loaded on tab open):
- `oha_results.json` — CE and S polytope vertices for both L&S examples
- `sensitivity.json` — 10×10 β×g heatmap of Ω size
- Historical data already embedded in `debasement.ts`

### 14.4. Dev Commands

```bash
cd roman_simulation_visualize/roman-credibility-viz/
npm install
npm run dev      # Vite dev server → http://localhost:5173
npm run build    # Production build → dist/
npm run typecheck  # vue-tsc type checking only
```

### 14.5. Julia Data Export

```bash
# Generate JSON data files for Vue app
julia --project=RomanCredibility.jl scripts/export_viz_data.jl
# Outputs: roman-credibility-viz/src/data/oha_results.json
#          roman-credibility-viz/src/data/sensitivity.json
```

---

## 15. Vue 3 Implementation Plan

### 15.1. Bootstrap

Copy from `recursive-macro-viz`: `package.json`, `vite.config.ts`, `tsconfig.json`, `src/components/`, `src/composables/`, `src/style.css`. Update `theme/anthropic.ts` with the same hex palette but Roman-specific chapter metadata.

### 15.2. Chapter Build Order

Build chapters in narrative order so each one is usable as soon as it's done:
1. **Ch02Seigniorage** first — simplest (pure math, no data, no animation). Validates stack.
2. **Ch04HistoricalData** second — renders the denarius timeseries with regime bands.
3. **Ch03CredibleSet** third — D(Ω) Web Worker animation. Validates async computation.
4. **Ch05Counterfactuals** fourth — plague/no-plague comparative D3 chart.
5. **Ch07DynastyBeta** fifth — dynasty β bar chart + Ω size.
6. **Ch06OHAReplication** sixth — load `oha_results.json`, render CE/S polygons.
7. **Ch01Overview** last — summary page linking to all other chapters.

### 15.3. Component Contracts

Identical to `recursive-macro-viz` (see MasteryRecursiveEconomic `CLAUDE.md`). Key props:

```typescript
// EquationCard
interface Props {
  latex: string           // KaTeX string (bound, double-backslash)
  tag?: string            // equation number "25.4.1"
  description?: string
  intuition?: string
  notation?: string
}

// SliderControl
interface Props {
  modelValue: number; min: number; max: number
  step?: number; label: string; latex?: boolean; unit?: string; decimals?: number
}
```

### 15.4. Regime Color Map

Use the same hex values as Julia `theme.jl` and `recursive-macro-viz`:
```typescript
export const regimeColors = {
  stable:   '#6EC4E8',   // cyan    — Pax Romana  (27 BCE – 165 CE)
  erosion:  '#F2D06B',   // yellow  — Antonine    (165–235 CE)
  collapse: '#E88CC1',   // magenta — Crisis       (235–285 CE)
  recommit: '#A8E6CF',   // green   — Diocletian   (285–305 CE)
}
```

### 15.5. D(Ω) TypeScript Implementation

The 1D simplified Chang model runs client-side. The D(Ω) operator:

```typescript
// worker: domega.worker.ts
function isAdmissible(theta: number, omega: boolean[], thetaGrid: number[],
                      beta: number, g: number, tauMax: number, M: number): boolean {
  // For theta to be in D(Omega), there must exist h in [h_min(g,tauMax,M), h_max]
  // such that the CE Euler equation maps into Omega
  const hMinVal = hMin(g, tauMax, M)
  if (hMinVal === null) return false
  const hMaxVal = hMax(g, tauMax, M)!
  // Check: exists h s.t. continuation theta' in Omega
  for (let h = hMinVal; h <= hMaxVal; h += (hMaxVal - hMinVal) / 50) {
    const thetaPrime = eulerContinuation(theta, h, beta, M)
    if (thetaInOmega(thetaPrime, omega, thetaGrid)) return true
  }
  return false
}
```

---

> **Final reminder.** The framing matters, but it cannot substitute for substance. Two things must be true for this paper to work:
>
> 1. **The commodity-money extension of Chang must generate genuinely new theoretical insights** — if the melt constraint and Gresham's Law don't change the properties of $\Omega$, the paper is "Chang applied to Rome" and will not place well. The theory must stand on its own.
> 2. **The empirical exercise must be falsifiable** — pre-committed predictions (§5.5) that the model can fail, not just a calibration exercise that matches by construction.
>
> If both hold: this is a serious paper for JME/AEJ:Macro. If only (1) holds: publish the theory separately. If only (2) holds: target EEH as an applied history paper. If neither holds: rethink the project.
>
> Never lose sight of the economic question. But also never mistake good framing for good economics.
