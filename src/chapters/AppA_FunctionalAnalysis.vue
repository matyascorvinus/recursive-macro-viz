<script setup lang="ts">
// Appendix A: Functional Analysis
// Concepts: Banach spaces, contraction mappings, Blackwell conditions
// Planned visualizations: Contraction Mapping Animation, Blackwell Conditions
import EquationCard from '@/components/EquationCard.vue'
import EquationDrawer from '@/components/EquationDrawer.vue'

// Catalog equations — Appendix A
// Contraction mapping definition: d[f(x),f(y)] ≤ k d(x,y)
const eqContraction = 'd[f(x), f(y)] \\leq k\\, d(x,y) \\quad \\text{for all } x,y \\in X,\\; 0 \\leq k < 1'
// Banach fixed-point theorem (Cauchy estimate)
const eqCauchy = 'd(x_n, x_m) \\leq \\frac{k^m}{1-k}\\, d(x_1, x)'
// Discounted DP Bellman equation (A.2.1)
const eqBellmanDP = 'v(x) = \\max_{u \\in \\mathbb{R}^k}\\{r(x,u) + \\beta v(x\')\\},\\quad x\' \\leq g(x,u),\\quad 0 < \\beta < 1'
// Blackwell conditions: monotonicity + discounting
const eqBlackwell = '(\\text{Blackwell}) \\;\\begin{cases} v \\leq w \\Rightarrow Tv \\leq Tw & \\text{(monotone)} \\\\ T(v+c) = Tv + \\beta c & \\text{(discounts)} \\end{cases}'
// Policy improvement (T_μ)
const eqPolicyImprove = 'v_{\\bar{\\mu}}(x) \\geq v_{\\mu}(x) \\quad \\forall x \\in X \\quad \\text{after one improvement step}'
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Appendix A</div>
      <h1 class="ch-title">Functional Analysis</h1>
      <p class="ch-subtitle">Banach spaces, contraction mappings, Blackwell conditions</p>
    </header>

    <!-- Key Equations section -->
    <section class="section">
      <h2 class="cs-title" style="text-align:left; margin-bottom: 8px;">Key Equations</h2>
      <p class="cs-desc" style="text-align:left; margin-bottom: 12px;">
        The mathematical foundations used throughout the textbook: fixed-point theory,
        Bellman operators, and the policy improvement algorithm.
      </p>

      <div class="eq-grid">
        <EquationCard
          label="Contraction mapping definition"
          :latex="eqContraction"
          tag="Def. A.1.7"
          color="cyan"
          description="A map f on a metric space is a contraction if it shrinks distances uniformly by factor k < 1. By the Banach fixed-point theorem, f has a unique fixed point."
        />
        <EquationCard
          label="Banach fixed-point estimate"
          :latex="eqCauchy"
          tag="Banach"
          color="yellow"
          description="Cauchy convergence bound: iterates x_n = f^n(x) converge geometrically; the gap shrinks at rate k^m as m grows."
        />
        <EquationCard
          label="Discounted DP Bellman equation (A.2.1)"
          :latex="eqBellmanDP"
          tag="A.2.1"
          color="green"
          description="The Bellman operator T is a contraction on the space of bounded continuous functions when β ∈ (0,1) — Blackwell's conditions are sufficient."
        />
        <EquationCard
          label="Blackwell's sufficient conditions"
          :latex="eqBlackwell"
          tag="Blackwell"
          color="magenta"
          description="Monotonicity + discounting ⟹ T is a contraction with modulus β. Used to establish existence and uniqueness of the value function."
        />
        <EquationCard
          label="Policy improvement theorem"
          :latex="eqPolicyImprove"
          tag="Pol. impr."
          description="The policy improvement algorithm produces a weakly better policy at every step; convergence to v* follows from the contraction property of T_μ."
        />
      </div>
    </section>

    <section class="section coming-soon">
      <div class="cs-icon">⏳</div>
      <h2 class="cs-title">Visualizations Coming Soon</h2>
      <p class="cs-desc">Planned for this chapter:</p>
      <ul class="cs-list">
        <li>Contraction Mapping Animation</li>
        <li>Blackwell Conditions</li>
      </ul>
      <p class="cs-ref">
        See <code>Recursive_Visualize_Plan.md</code> for full specification.
      </p>
    </section>

  <EquationDrawer :chapter="32" />
  </div>
</template>

<style scoped>
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.section { display: flex; flex-direction: column; gap: 16px; }
.coming-soon {
  align-items: center;
  text-align: center;
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius-lg);
  padding: 48px 32px;
}
.cs-icon { font-size: 40px; margin-bottom: 8px; }
.cs-title { font-size: 18px; font-weight: 600; color: var(--text); }
.cs-desc { font-size: 13px; color: var(--muted); }
.cs-list {
  list-style: none;
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  justify-content: center;
  margin: 0;
  padding: 0;
}
.cs-list li {
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 4px 10px;
  font-size: 12px;
  color: var(--cyan);
}
.cs-ref { font-size: 11px; color: var(--dim); }
code { font-family: var(--font-mono); color: var(--accent); }
.eq-grid { display: flex; gap: 12px; flex-wrap: wrap; margin: 0.8rem 0; }
</style>