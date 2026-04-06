<script setup lang="ts">
import { ref, reactive, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import type { FullModelResponse } from '@/types/fullmodel'
import PanelOHA from '@/chapters/panels/PanelOHA.vue'
import PanelLaffer from '@/chapters/panels/PanelLaffer.vue'
import PanelDebAsementArc from '@/chapters/panels/PanelDebAsementArc.vue'
import PanelDynastyPhase from '@/chapters/panels/PanelDynastyPhase.vue'

// ── Simulation state ──────────────────────────────────────────────────────────
const params = reactive({ beta: 0.82, g: 0.056, h_floor: 0.02, delta_trade: 0.0 })
const lastRunParams = ref<typeof params | null>(null)
const result = ref<FullModelResponse | null>(null)
const status = ref<'idle' | 'loading' | 'done' | 'error'>('idle')
const errorMsg = ref('')

const isStale = computed(() =>
  lastRunParams.value !== null &&
  JSON.stringify({ ...params }) !== JSON.stringify(lastRunParams.value)
)

const statusLabel = computed(() => {
  if (status.value === 'loading') return 'Computing…'
  if (status.value === 'error')   return `Error: ${errorMsg.value}`
  if (status.value === 'done' && result.value)
    return `Converged in ${result.value.oha.iterations} iterations`
  return 'Ready'
})

// ── Dynasty presets ───────────────────────────────────────────────────────────
function applyPreset(name: 'augustan' | 'crisis' | 'diocletian') {
  const presets = {
    augustan:   { beta: 0.82, g: 0.056, h_floor: 0.02, delta_trade: 0.00 },
    crisis:     { beta: 0.22, g: 0.208, h_floor: 0.02, delta_trade: 0.05 },
    diocletian: { beta: 0.36, g: 0.167, h_floor: 0.02, delta_trade: 0.03 },
  }
  Object.assign(params, presets[name])
}

// ── Run simulation ────────────────────────────────────────────────────────────
async function runSimulation() {
  status.value = 'loading'
  errorMsg.value = ''
  try {
    const res = await fetch('http://localhost:8080/fullmodel', {
      method:  'POST',
      headers: { 'Content-Type': 'application/json' },
      body:    JSON.stringify({ ...params }),
    })
    if (!res.ok) {
      const err = await res.json()
      throw new Error(err.error ?? `HTTP ${res.status}`)
    }
    result.value = await res.json() as FullModelResponse
    lastRunParams.value = { ...params }
    status.value = 'done'
  } catch (e) {
    status.value = 'error'
    errorMsg.value = String(e)
  }
}

// ── Equation catalog (unchanged from original) ────────────────────────────────
interface Eq {
  latex: string
  tag: string
  label: string
  section: string
  color?: string
  purpose?: string
  intuition?: string
  notation?: string
}

const ALL_EQUATIONS: Eq[] = [
  // ── Cagan Seigniorage (Ch02) ─────────────────────────────────────────────
  {
    tag: '2.1', section: 'Cagan Model',
    label: 'Cagan Money Demand',
    latex: 'm(\\theta) = \\exp(-\\alpha \\theta)',
    purpose: 'Maps the inflation tax rate θ to real money balances. Higher inflation → lower demand.',
    intuition: 'Semi-log demand: a 1-unit rise in θ reduces money holdings by fraction α. Calibrated α ≈ 0.4–0.6 for Rome (Bernholz 2003).',
    notation: 'm — real money balances; θ — inflation tax rate; α — Cagan semi-elasticity',
  },
  {
    tag: '2.2', section: 'Cagan Model',
    label: 'Seigniorage Revenue',
    latex: 'S(\\theta) = \\theta \\cdot \\exp(-\\alpha \\theta)',
    purpose: 'Government revenue from inflation: product of the tax rate θ and the tax base m(θ).',
    intuition: 'Laffer structure: raising θ shrinks the base. The curve peaks at θ* = 1/α then falls.',
    notation: 'S — seigniorage revenue; θ* = 1/α — revenue-maximising rate; S_max = e⁻¹/α',
  },
  {
    tag: '2.3', section: 'Cagan Model',
    label: 'Laffer Peak',
    latex: '\\theta^* = \\frac{1}{\\alpha}, \\qquad S_{\\max} = \\frac{e^{-1}}{\\alpha}',
    color: 'var(--cyan)',
    purpose: 'Closed-form optimum: the inflation rate that maximises seigniorage and the maximum revenue attainable.',
    intuition: 'With α=0.45, θ*=2.22 and S_max=0.816. Any g > 0.816 triggers a financing crisis regardless of β.',
  },
  {
    tag: '2.4', section: 'Cagan Model',
    label: 'Fiscal Feasibility',
    latex: 'g \\leq S_{\\max} \\iff g \\leq \\frac{e^{-1}}{\\alpha}',
    color: 'var(--yellow)',
    purpose: 'Necessary condition for any inflation rate to fund the deficit. Violated → no equilibrium, only hyperinflation.',
    intuition: 'Rome crossed this threshold in the 260s CE — the revenue-maximising rate was insufficient to cover military expenditure.',
  },

  // ── Credibility Theory (Ch01, Ch03) ─────────────────────────────────────
  {
    tag: '1.1', section: 'Credibility Theory',
    label: 'Government Problem',
    latex: 'V(\\beta, g) = \\max_{\\{m_t,\\, w_{t+1}\\}} \\sum_{t=0}^{\\infty} \\beta^t u(m_t)',
    purpose: 'Government maximises the discounted sum of period utilities subject to promise-keeping and incentive constraints.',
    notation: 'β — discount factor; m_t — real balances; u — utility; w_{t+1} — continuation welfare promise',
  },
  {
    tag: '3.1', section: 'Credibility Theory',
    label: 'D(Ω) Operator',
    latex: 'D(\\Omega) = \\left\\{ w : \\exists\\,(m,w\') \\text{ s.t. } w = u(m) + \\beta w\',\\; w\' \\in \\Omega,\\; \\text{IC holds} \\right\\}',
    purpose: 'Maps a set of continuation values Ω to the set of today\'s values that can be credibly supported given those continuations.',
    intuition: 'The incentive constraint (IC) prevents the government from exploiting private-sector expectations. Only self-enforcing policies survive.',
    notation: 'w — today\'s welfare; w\' — continuation; IC — incentive compatibility',
  },
  {
    tag: '3.2', section: 'Credibility Theory',
    label: 'SPE Fixed Point',
    latex: '\\Omega^* = \\bigcap_{n=0}^{\\infty} D^n(\\Omega_0)',
    color: 'var(--cyan)',
    purpose: 'The largest Sustainable Perfect Equilibrium set Ω* is obtained by iterating D to convergence from any sufficiently large Ω₀.',
    intuition: 'D is monotone and a contraction on compact convex sets. Starting large, the set shrinks until it stabilises at Ω*.',
  },
  {
    tag: '7.1', section: 'Credibility Theory',
    label: 'Credibility Threshold',
    latex: '\\beta_{\\rm thresh}(g,\\alpha) \\approx \\left(\\frac{g}{S_{\\max}(\\alpha)}\\right)^{1/4}',
    color: 'var(--yellow)',
    purpose: 'Minimum β for the Ramsey outcome to lie inside the sustainable set Ω*.',
    intuition: 'Empirically calibrated to all 6 Roman dynasty OHA outcomes. As g → S_max, the threshold approaches 1 — near-infinite patience required.',
    notation: 'S_max = e^{-1}/α; calibrated exponent 1/4 matches JC/Fl/NA sustainable, Sev/Crisis/Ill not sustainable',
  },
  {
    tag: '1.2', section: 'Credibility Theory',
    label: 'Credibility Condition',
    latex: '\\beta \\geq \\beta_{\\rm thresh}(g,\\alpha) \\iff \\theta_{\\rm Ramsey} \\in \\Omega^*',
    purpose: 'Compact statement: monetary credibility is an equilibrium outcome if and only if the government is patient enough.',
    intuition: 'The Julio-Claudians and Antonines satisfied this; the Crisis emperors did not — and could not have, regardless of intentions.',
    color: 'var(--accent)',
  },

  // ── OHA & SPE Sets (Ch06) ────────────────────────────────────────────────
  {
    tag: '6.1', section: 'OHA & SPE Sets',
    label: 'Credible Equilibrium Set (CE)',
    latex: '\\text{CE} = \\left\\{(w,\\theta) : \\exists\\,m,w\' \\text{ s.t. } w = u(m)+\\beta w\',\\; w\' \\in \\Omega\\right\\}',
    color: 'var(--cyan)',
    purpose: 'All (welfare, θ) pairs supportable as Nash equilibria in the repeated monetary game.',
    notation: 'w — welfare; θ — competitive equilibrium index; CE contains S as a subset',
  },
  {
    tag: '6.2', section: 'OHA & SPE Sets',
    label: 'Sustainable Set (S)',
    latex: 'S = \\left\\{(w,\\theta) \\in \\text{CE} : w \\geq V_{\\rm dev}(\\theta) \\text{ for all deviations}\\right\\}',
    purpose: 'The CE subset where no single-period deviation is profitable — the self-enforcing equilibria.',
    intuition: 'L&S benchmark: β=0.3 → Ramsey outside S. β=0.8 → Ramsey inside S. The crossover is ~β=0.55 at L&S parameters.',
  },
  {
    tag: '6.3', section: 'OHA & SPE Sets',
    label: 'OHA Hyperplane Update',
    latex: 'C_i^{n+1} = \\max_{a \\in \\mathcal{A}} \\left\\{ H_i \\cdot \\begin{pmatrix} u(a) + \\beta w\' \\\\ \\theta(a) \\end{pmatrix} : H \\cdot \\begin{pmatrix} w\' \\\\ \\theta\' \\end{pmatrix} \\leq C^n \\right\\}',
    color: 'var(--magenta)',
    purpose: 'Each OHA iteration tightens the outer approximation of CE (and S) by optimising in each of the N_g = 50 hyperplane directions.',
    notation: 'H_i — unit direction vector; C^n — support levels at iteration n; a — action (h, m)',
  },
  {
    tag: '6.4', section: 'OHA & SPE Sets',
    label: 'Ramsey Plan (Low-Inflation)',
    latex: '\\theta_{\\rm Ramsey} = \\arg\\min_{\\theta \\in S} \\theta',
    color: 'var(--recommit)',
    purpose: 'The Ramsey plan selects the lowest sustainable inflation rate — the most credible equilibrium inside S.',
    intuition: 'When β is high, θ_Ramsey is small (near the Laffer trough). When β falls below threshold, no point in S corresponds to low inflation.',
  },

  // ── L&S Exact Parameterization ───────────────────────────────────────────
  {
    tag: 'LS.1', section: 'L&S Exact Model',
    label: 'Consumption Utility',
    latex: 'u(c) = \\log(c)',
    purpose: 'Log utility over consumption (c = f(x)). Implies constant relative risk aversion = 1.',
    notation: 'c — consumption; f(x) — output net of tax distortion x',
  },
  {
    tag: 'LS.2', section: 'L&S Exact Model',
    label: 'Real Balance Utility',
    latex: 'v(m) = \\frac{1}{500}\\sqrt{m\\bar{m} - \\tfrac{1}{2}m^2}',
    purpose: 'Utility from holding real money balances. Concave in m, zero at m=0 and m=m̄.',
    intuition: 'The 1/500 scale keeps v small relative to u, ensuring the inflation motive is dominated by consumption in normal times.',
    notation: 'm̄ = 30 (L&S benchmark, Roman calibration differs per dynasty); v peaks at m = m̄/√2',
  },
  {
    tag: 'LS.3', section: 'L&S Exact Model',
    label: 'Output Function',
    latex: 'f(x) = 180 - (0.4x)^2',
    color: 'var(--accent)',
    purpose: 'Output as a function of the tax distortion x. Concave, peaks at x=0 (no inflation tax).',
    notation: 'x = m(h−1) — tax distortion; h — inverse money growth; f(0) = 180 (full output); f(x)=0 at x=±√180/0.4 = ±33.5',
  },
  {
    tag: 'LS.4', section: 'L&S Exact Model',
    label: 'Tax Distortion',
    latex: 'x = m(h - 1)',
    purpose: 'The inflation tax distortion: real balances times the debasement factor (h−1).',
    intuition: 'When h=1 (stable money), x=0 and output is maximised. When h<1 (debasement), balances shrink and x<0 — output falls.',
    notation: 'h ∈ [0.9, 2.0] (low β) or [0.1, 1.25] (high β) for L&S benchmark grids',
  },
  {
    tag: 'LS.5', section: 'L&S Exact Model',
    label: 'CE Index Definition',
    latex: '\\theta = u\'(f(x)) \\cdot (m + x)',
    purpose: 'The competitive equilibrium index θ: the marginal social value of an additional unit of fiscal revenue, promised to the private sector.',
    intuition: 'θ links government promises to household expectations. Higher θ = higher inflation expected = lower real balances.',
    notation: "u'(c) = 1/c; m+x = m·h = inflation-adjusted real balances",
  },
  {
    tag: 'LS.6', section: 'L&S Exact Model',
    label: 'Recursive Government Payoff',
    latex: 'w = u(f(x)) + v(m) + \\beta w\'',
    color: 'var(--accent)',
    purpose: 'The government\'s recursive payoff: flow utility from consumption and real balances, plus discounted continuation value.',
    notation: 'w — welfare promise today; w\' — continuation; f(x) = 180−(0.4x)² — output',
  },
  {
    tag: 'LS.7', section: 'L&S Exact Model',
    label: 'Money Euler Equation',
    latex: 'v\'(m) - u\'(f(x)) + \\beta^{-1} \\frac{m}{m\'} \\cdot u\'(f(x\'))\\,f\'(x\') = 0',
    color: 'var(--cyan)',
    purpose: 'First-order condition equating the marginal cost of holding money today to the discounted marginal return tomorrow.',
    notation: "v'(m) — marginal utility of balances; u'(c) = 1/c; f'(x) = −0.32x; Euler binds interior solutions (m < m̄)",
  },
  {
    tag: 'LS.8', section: 'L&S Exact Model',
    label: 'Marginal Balance Utility',
    latex: 'v\'(m) = \\frac{1}{1000} \\cdot \\frac{\\bar{m} - m}{\\sqrt{m\\bar{m} - \\tfrac{1}{2}m^2}}',
    purpose: 'Marginal utility of holding one more unit of real balances. Decreasing in m, infinite at m=0.',
    notation: 'Ensures interior optimum: v\'(m) = u\'(f(x)) at the money demand equilibrium',
  },

  // ── Roman Calibration ────────────────────────────────────────────────────
  {
    tag: 'RC.1', section: 'Roman Calibration',
    label: 'h_t Proxy (XRF Silver)',
    latex: 'h_t = \\frac{\\mathrm{agNorm}_t}{\\mathrm{agNorm}_{t-1}}',
    purpose: 'Inverse money growth rate from XRF silver measurements. h_t < 1 means debasement; h_t > 1 means recommitment.',
    intuition: 'In commodity money, the monetary base tracks the silver stock. Reducing fineness or weight = expanding M.',
    notation: 'agNorm — silver grams per denarius-equivalent (antoninianus ÷2 since 2-denarius face value)',
    color: 'var(--stable)',
  },
  {
    tag: 'RC.2', section: 'Roman Calibration',
    label: 'Fiscal Pressure g_net',
    latex: 'g_{\\rm net} = \\frac{G_{\\rm annual} - \\mathrm{surplus}}{\\mathrm{GDP}}',
    purpose: 'Seigniorage financing requirement: spending above tax revenue, divided by GDP.',
    notation: 'G — annual spending (M HS); surplus from SURP treasury events; GDP ≈ 10–15B HS (Scheidel–Friesen 2009)',
  },
  {
    tag: 'RC.3', section: 'Roman Calibration',
    label: 'Real Money Ceiling m̄',
    latex: '\\bar{m} = \\frac{\\mathrm{CIRC\\_V}_{\\rm total}}{\\mathrm{GDP}_{\\rm Antonine}} \\cdot \\frac{F_t}{F_{\\rm Antonine}}',
    color: 'var(--yellow)',
    purpose: 'Maximum real money demand: CIRC_V snapshot (20,513 M HS at 150 CE) scaled to each dynasty by fineness ratio.',
    notation: 'CIRC_V — total coin stock; F_t — silver fineness; Antonine base: F=88%, GDP=14,000 M HS → m̄_Antonine=1.37',
  },
  {
    tag: 'RC.4', section: 'Roman Calibration',
    label: 'Dynasty β Range',
    latex: '\\beta_{\\rm mid} \\in \\{0.82, 0.79, 0.72, 0.50, 0.22, 0.36\\}',
    purpose: 'OHA-calibrated discount factors for Julio-Claudian, Flavian, Nerva-Antonine, Severan, Crisis, and Illyrian dynasties.',
    intuition: 'These are model β values inferred from OHA, not naive succession-stability proxies. The Crisis β=0.22 explains why no sustainable equilibrium was possible.',
    color: 'var(--accent)',
  },

  // ── Counterfactuals (Ch05) ────────────────────────────────────────────────
  {
    tag: '5.1', section: 'Counterfactuals',
    label: 'Credibility Cost of Shock',
    latex: '\\Delta\\Omega^* = \\Omega^*(\\beta_0, g_0) \\setminus \\Omega^*(\\beta_1, g_1)',
    color: 'var(--erosion)',
    purpose: 'The credibility cost of a shock (β₀→β₁, g₀→g₁) is the set of previously-sustainable outcomes that become infeasible after the shock.',
    intuition: 'The Antonine Plague raised g and lowered β simultaneously — the credibility set shrank from both directions.',
  },
  {
    tag: '5.2', section: 'Counterfactuals',
    label: 'Counterfactual Inflation Path',
    latex: '\\theta_{\\rm cf}(t) = \\arg\\min_{\\theta}\\left\\{\\theta : S(\\theta) \\geq g_{\\rm cf}(t),\\; \\theta \\in [\\theta_L(\\beta_{\\rm cf}), \\theta_H]\\right\\}',
    color: 'var(--cyan)',
    purpose: 'The optimal (lowest) inflation tax under counterfactual (β, g), selecting the low-inflation equilibrium whenever β supports it.',
    notation: 'θ_L(β_cf) — minimum sustainable θ given counterfactual β; θ_H — high-inflation collapse equilibrium',
  },
  {
    tag: '5.3', section: 'Counterfactuals',
    label: 'β Secular Decline',
    latex: '\\beta_t \\approx 0.82 - 0.0012 \\cdot \\max(0,\\, t - t_0) + \\epsilon_t',
    purpose: 'Stylised secular decline in β over the empire\'s lifespan, used in counterfactual simulations.',
    notation: 't_0 = −27 (Augustus); ε_t — dynasty-specific shocks (plague, civil war); rate calibrated to match DYNASTY_BETAS arc',
  },
]

// ── Filter state ──────────────────────────────────────────────────────────────
const SECTIONS = ['All', 'Cagan Model', 'Credibility Theory', 'OHA & SPE Sets', 'L&S Exact Model', 'Roman Calibration', 'Counterfactuals']
const activeSection = ref('All')
const searchQuery   = ref('')

const filtered = computed(() => {
  let eqs = ALL_EQUATIONS
  if (activeSection.value !== 'All')
    eqs = eqs.filter(e => e.section === activeSection.value)
  if (searchQuery.value.trim()) {
    const q = searchQuery.value.toLowerCase()
    eqs = eqs.filter(e =>
      e.label.toLowerCase().includes(q) ||
      e.tag.toLowerCase().includes(q) ||
      e.purpose?.toLowerCase().includes(q) ||
      e.notation?.toLowerCase().includes(q) ||
      e.section.toLowerCase().includes(q)
    )
  }
  return eqs
})

// Group by section for display
const grouped = computed(() => {
  const order = SECTIONS.slice(1)
  const map: Record<string, Eq[]> = {}
  for (const eq of filtered.value) {
    if (!map[eq.section]) map[eq.section] = []
    map[eq.section].push(eq)
  }
  return order.filter(s => map[s]?.length).map(s => ({ section: s, eqs: map[s] }))
})

const totalCount = computed(() => ALL_EQUATIONS.length)
const filteredCount = computed(() => filtered.value.length)
</script>

<template>
  <div class="chapter">
    <h1 class="ch-title">Full Model — Live Simulation</h1>

    <ChapterIntro
      overview="Run the complete Roman commodity-money model. Adjust parameters and click Run Simulation — the Julia OHA server computes CE/S sets, the Laffer curve, historical calibration paths, and the commodity-money sustainable set, then all panels update simultaneously."
      :keyIdeas="[
        'OHA (Phase Plane): CE and S sets in (w, θ) space — shows which welfare-promise pairs are self-enforcing.',
        'Laffer (Seigniorage): h(1-h)·M curve with fiscal threshold g* — infeasible when g > g*.',
        'Debasement Arc: 330-year fineness data with model h*(t) overlay and regime bands.',
        'Dynasty Phase Plane: 6 dynasties in (β, g) space — sustainable vs. autarky.',
        'Commodity Extension: D(Ω) sustainable set with melt constraint + Gresham\'s Law.',
      ]"
    />

    <!-- ① Parameter panel -->
    <div class="param-panel">
      <div class="sliders-grid">
        <SliderControl v-model="params.beta"        :min="0.10" :max="0.99" :step="0.01"   label="\beta"               :decimals="2" />
        <SliderControl v-model="params.g"           :min="0.02" :max="0.25" :step="0.005"  label="g"                   :decimals="3" />
        <SliderControl v-model="params.h_floor"     :min="0.00" :max="0.15" :step="0.005"  label="h_{\rm floor}"       :decimals="3" />
        <SliderControl v-model="params.delta_trade" :min="0.00" :max="0.10" :step="0.005"  label="\delta_{\rm trade}"  :decimals="3" />
      </div>
      <!-- Variable descriptions -->
      <div class="param-hints">
        <div class="hint">
          <span class="hint-sym">β</span>
          <span class="hint-text"><strong>Discount factor</strong> — government's patience. Low β = myopic ruler who prefers debasement today over credibility tomorrow. Julio-Claudian ≈ 0.82; Crisis dynasty ≈ 0.22.</span>
        </div>
        <div class="hint">
          <span class="hint-sym">g</span>
          <span class="hint-text"><strong>Fiscal pressure</strong> (spending gap ÷ GDP). Seigniorage must cover this; if g &gt; g* no low-inflation equilibrium exists. Antonine era ≈ 0.056; Crisis era ≈ 0.208.</span>
        </div>
        <div class="hint">
          <span class="hint-sym">h<sub>floor</sub></span>
          <span class="hint-text"><strong>Minimum debasement rate</strong> — minting technology floor. Even a credible emperor cannot purify coin below this level; clamps the sustainable commitment range.</span>
        </div>
        <div class="hint">
          <span class="hint-sym">δ<sub>trade</sub></span>
          <span class="hint-text"><strong>Trade-openness premium</strong> — extra benefit from maintaining fineness (foreign merchants accept only high-quality coin). Raises the credibility payoff; expands the sustainable set Ω*.</span>
        </div>
      </div>

      <div class="preset-row">
        <span class="preset-label">Presets:</span>
        <button class="preset-btn stable"   @click="applyPreset('augustan')">Augustan</button>
        <button class="preset-btn collapse" @click="applyPreset('crisis')">Crisis</button>
        <button class="preset-btn recommit" @click="applyPreset('diocletian')">Diocletian</button>
        <span v-if="isStale" class="stale-badge">⟳ Parameters changed</span>
        <button class="run-btn" :disabled="status === 'loading'" @click="runSimulation">
          {{ status === 'loading' ? 'Computing…' : 'Run Simulation' }}
        </button>
      </div>
    </div>

    <!-- ② Status bar -->
    <div class="status-bar" :class="status">
      <span v-if="status === 'loading'" class="spinner" />
      <span class="status-text">{{ statusLabel }}</span>
      <span v-if="status === 'done' && result" class="convergence-badge"
            :class="result.oha.converged ? 'ok' : 'warn'">
        {{ result.oha.converged ? '✓ Converged' : '⚠ Did not converge' }}
      </span>
    </div>

    <!-- Panels: shown only after first successful run -->
    <template v-if="result">

      <!-- ③ CE/S Phase Plane -->
      <PanelOHA :result="result" />

      <!-- ④ Seigniorage Laffer -->
      <PanelLaffer :result="result" />

      <!-- ⑤ 330-year Debasement Arc -->
      <PanelDebAsementArc :result="result" />

      <!-- ⑥ Dynasty Phase Diagram -->
      <PanelDynastyPhase :result="result" :params="params" />

    </template>

    <div v-else class="run-prompt">
      Click <strong>Run Simulation</strong> to compute the full model.
    </div>

    <!-- ⑦ Equation catalog (unchanged) -->
    <div class="eq-catalog-section">
      <h2 class="section-heading">Equation Compendium</h2>

      <!-- Controls bar -->
      <div class="controls-bar">
        <div class="section-tabs">
          <button v-for="s in SECTIONS" :key="s"
            class="sec-tab"
            :class="{ active: activeSection === s }"
            @click="activeSection = s">
            {{ s }}
            <span v-if="s !== 'All'" class="sec-count">
              {{ ALL_EQUATIONS.filter(e => e.section === s).length }}
            </span>
          </button>
        </div>
        <div class="search-wrap">
          <input
            v-model="searchQuery"
            class="search-input"
            placeholder="Search equations…"
            type="text"
          />
          <span class="eq-count">{{ filteredCount }} / {{ totalCount }}</span>
        </div>
      </div>

      <!-- Equation grid grouped by section -->
      <div v-if="filtered.length === 0" class="empty-state">
        No equations match "{{ searchQuery }}"
      </div>

      <div v-for="grp in grouped" :key="grp.section" class="section-group">
        <h2 class="group-title">
          <span class="group-tag">{{ grp.section }}</span>
          <span class="group-bar" />
          <span class="group-count">{{ grp.eqs.length }} equation{{ grp.eqs.length !== 1 ? 's' : '' }}</span>
        </h2>
        <div class="eq-grid">
          <EquationCard
            v-for="eq in grp.eqs"
            :key="eq.tag"
            :latex="eq.latex"
            :tag="eq.tag"
            :label="eq.label"
            :purpose="eq.purpose"
            :intuition="eq.intuition"
            :notation="eq.notation"
            :color="eq.color"
          />
        </div>
      </div>
    </div>

  </div>
</template>

<style scoped>
.chapter { max-width: 1200px; }
.ch-title { font-size: 22px; font-weight: 700; color: var(--text); margin-bottom: 6px; letter-spacing: -0.02em; }

/* Controls */
.controls-bar {
  display: flex;
  gap: 16px;
  align-items: flex-start;
  flex-wrap: wrap;
  margin-bottom: 28px;
  padding: 14px 16px;
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--radius);
}

.section-tabs { display: flex; gap: 4px; flex-wrap: wrap; flex: 1; }
.sec-tab {
  background: transparent;
  border: 1px solid var(--border);
  color: var(--muted);
  font-size: 11px;
  font-family: var(--font-sans);
  padding: 5px 12px;
  border-radius: 99px;
  cursor: pointer;
  transition: background 0.15s, color 0.15s, border-color 0.15s;
  display: flex;
  align-items: center;
  gap: 5px;
}
.sec-tab:hover { color: var(--text); border-color: var(--muted); }
.sec-tab.active {
  background: var(--accent);
  border-color: var(--accent);
  color: #fff;
  font-weight: 600;
}
.sec-count {
  font-size: 9px;
  background: color-mix(in srgb, currentColor 20%, transparent);
  border-radius: 99px;
  padding: 1px 5px;
}

.search-wrap { display: flex; align-items: center; gap: 10px; }
.search-input {
  background: var(--card);
  border: 1px solid var(--border);
  color: var(--text);
  font-size: 12px;
  font-family: var(--font-sans);
  padding: 6px 12px;
  border-radius: var(--radius);
  width: 200px;
  outline: none;
  transition: border-color 0.15s;
}
.search-input:focus { border-color: var(--accent); }
.search-input::placeholder { color: var(--dim); }
.eq-count { font-size: 11px; color: var(--dim); white-space: nowrap; }

/* Groups */
.section-group { margin-bottom: 36px; }
.group-title {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 14px;
}
.group-tag {
  font-size: 11px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.07em;
  color: var(--accent);
  white-space: nowrap;
}
.group-bar {
  flex: 1;
  height: 1px;
  background: var(--border);
}
.group-count {
  font-size: 10px;
  color: var(--dim);
  white-space: nowrap;
}

/* Equation grid */
.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
  gap: 12px;
}

/* Empty state */
.empty-state {
  text-align: center;
  color: var(--dim);
  font-size: 13px;
  padding: 48px 0;
  font-style: italic;
}

@media (max-width: 700px) {
  .eq-grid { grid-template-columns: 1fr; }
  .controls-bar { flex-direction: column; }
  .search-input { width: 100%; }
}

/* Parameter panel */
.param-panel {
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 16px;
  margin-bottom: 16px;
}
.sliders-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
  gap: 12px;
  margin-bottom: 14px;
}
.param-hints {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 8px 16px;
  margin-bottom: 14px;
}
.hint {
  display: flex;
  gap: 8px;
  align-items: baseline;
  background: var(--surface, #1e1c19);
  border-radius: 6px;
  padding: 6px 10px;
  border-left: 2px solid var(--border);
}
.hint-sym {
  font-size: 14px;
  font-weight: 700;
  color: var(--accent);
  min-width: 32px;
  flex-shrink: 0;
  font-family: var(--font-math, serif);
}
.hint-text {
  font-size: 11px;
  color: var(--muted);
  line-height: 1.5;
}
.hint-text strong { color: var(--dim); }

.preset-row {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}
.preset-label { font-size: 11px; color: var(--muted); }
.preset-btn {
  font-size: 11px; padding: 5px 12px; border-radius: 99px;
  border: 1px solid var(--border); background: transparent;
  color: var(--muted); cursor: pointer;
  transition: background 0.15s, color 0.15s;
  font-family: var(--font-sans);
}
.preset-btn.stable:hover   { background: var(--stable);   color: #000; }
.preset-btn.collapse:hover { background: var(--collapse);  color: #fff; }
.preset-btn.recommit:hover { background: var(--recommit);  color: #000; }
.stale-badge {
  font-size: 11px; color: var(--yellow); margin-left: 8px;
}
.run-btn {
  margin-left: auto; padding: 7px 20px;
  background: var(--accent); color: #fff; border: none;
  border-radius: var(--radius); font-size: 13px; font-weight: 600;
  cursor: pointer; font-family: var(--font-sans);
  transition: opacity 0.15s;
}
.run-btn:disabled { opacity: 0.5; cursor: not-allowed; }

/* Status bar */
.status-bar {
  display: flex; align-items: center; gap: 10px;
  padding: 8px 14px; border-radius: var(--radius);
  font-size: 12px; margin-bottom: 20px;
  background: var(--panel); border: 1px solid var(--border);
}
.status-bar.loading { border-color: var(--cyan); }
.status-bar.error   { border-color: #e57373; }
.status-bar.done    { border-color: var(--green, #4caf50); }
.status-text { color: var(--muted); }
.convergence-badge { padding: 2px 8px; border-radius: 99px; font-size: 10px; font-weight: 700; }
.convergence-badge.ok   { background: color-mix(in srgb, #4caf50 20%, transparent); color: #4caf50; }
.convergence-badge.warn { background: color-mix(in srgb, #ff9800 20%, transparent); color: #ff9800; }
.spinner {
  width: 12px; height: 12px; border-radius: 50%;
  border: 2px solid var(--border); border-top-color: var(--cyan);
  animation: spin 0.8s linear infinite;
}
@keyframes spin { to { transform: rotate(360deg); } }

.run-prompt {
  text-align: center; color: var(--dim); font-size: 13px;
  padding: 48px 0; border: 1px dashed var(--border);
  border-radius: var(--radius); margin-bottom: 32px;
}
.panels-placeholder {
  background: var(--panel); border: 1px solid var(--border);
  border-radius: var(--radius); padding: 20px; margin-bottom: 32px;
  font-size: 12px; color: var(--muted);
}
.eq-catalog-section { margin-top: 48px; }
.section-heading {
  font-size: 14px; font-weight: 700; text-transform: uppercase;
  letter-spacing: 0.07em; color: var(--accent);
  margin-bottom: 20px; padding-bottom: 8px;
  border-bottom: 1px solid var(--border);
}
</style>
