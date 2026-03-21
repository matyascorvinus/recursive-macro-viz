<script setup lang="ts">
// Appendix B: Linear Projections and Hidden Markov Models
// Concepts: Linear projections in L2, hidden Markov models, forward algorithm
// Planned visualizations: Projection Geometry, Hidden Markov Filter
import EquationCard from '@/components/EquationCard.vue'
import EquationDrawer from '@/components/EquationDrawer.vue'

// Catalog equations — Appendix B
// Orthogonality principle (projection theorem)
const eqOrthog = 'E[\\hat{Y} - Y | X] = 0 \\quad \\Leftrightarrow \\quad \\text{projection residual} \\perp X'
// OLS formula
const eqOLS = '\\hat{\\beta} = (X\'X)^{-1}X\'Y,\\quad \\hat{Y} = X\\hat{\\beta} = P_X Y'
// Hidden Markov state-space representation
const eqHMM = 'x_{t+1} = P\'x_t + v_{t+1},\\quad y_t = Q\'x_t + u_t'
// Nonlinear filter (Bayes update for hidden Markov)
const eqBayesFilter = '\\mu_t(i) = \\Pr\\{x_t = i \\mid y_1,\\ldots,y_t\\}'
// Recursive Bayesian update
const eqRecursive = '\\hat{\\mu}(t+1) = \\operatorname{diag}(Q_j)\\,P\'\\mu(t),\\quad \\mu(t+1) = \\frac{\\hat{\\mu}(t+1)}{\\langle\\hat{\\mu}(t+1), \\mathbf{1}\\rangle}'
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Appendix B</div>
      <h1 class="ch-title">Linear Projections and Hidden Markov Models</h1>
      <p class="ch-subtitle">Linear projections in L2, hidden Markov models, forward algorithm</p>
    </header>

    <!-- Key Equations section -->
    <section class="section">
      <h2 class="cs-title" style="text-align:left; margin-bottom: 8px;">Key Equations</h2>
      <p class="cs-desc" style="text-align:left; margin-bottom: 12px;">
        Linear projection theory and the recursive Bayesian filter used throughout the
        textbook for Kalman filtering, rational expectations, and hidden-state inference.
      </p>

      <div class="eq-grid">
        <EquationCard
          label="Orthogonality principle (projection theorem)"
          :latex="eqOrthog"
          tag="Proj. thm."
          color="cyan"
          description="The projection Ŷ = P_X Y minimises mean-squared error; residuals are orthogonal to all predictors. Foundation of the Kalman filter and rational expectations."
        />
        <EquationCard
          label="OLS / projection formula"
          :latex="eqOLS"
          tag="OLS"
          color="yellow"
          description="Best linear predictor: β̂ = (X'X)^{-1}X'Y. The hat matrix P_X = X(X'X)^{-1}X' projects Y onto the column space of X."
        />
        <EquationCard
          label="Hidden Markov state-space (B.2)"
          :latex="eqHMM"
          tag="B.2 HMM"
          color="green"
          description="Linear state-space form of a hidden Markov chain: transition noise v_{t+1} and observation noise u_t. Used in Ch. 2 (Kalman) and Ch. 14 (asset pricing with hidden states)."
        />
        <EquationCard
          label="Conditional state distribution"
          :latex="eqBayesFilter"
          tag="Filter"
          description="The hidden-state posterior μ_t(i) = Pr{x_t=i | history} is the quantity the nonlinear filter tracks recursively."
        />
        <EquationCard
          label="Recursive Bayesian update"
          :latex="eqRecursive"
          tag="B.3 update"
          color="magenta"
          description="Forward algorithm: predict (multiply by P') then update (weight by emission Q_j) then normalise. Exact analogue of the Kalman filter for discrete hidden states."
        />
      </div>
    </section>

    <section class="section coming-soon">
      <div class="cs-icon">⏳</div>
      <h2 class="cs-title">Visualizations Coming Soon</h2>
      <p class="cs-desc">Planned for this chapter:</p>
      <ul class="cs-list">
        <li>Projection Geometry</li>
        <li>Hidden Markov Filter</li>
      </ul>
      <p class="cs-ref">
        See <code>Recursive_Visualize_Plan.md</code> for full specification.
      </p>
    </section>

  <EquationDrawer :chapter="33" />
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