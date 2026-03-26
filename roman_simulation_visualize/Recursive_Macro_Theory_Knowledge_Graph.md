# 🧠 Recursive Macroeconomic Theory — Knowledge Graph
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
