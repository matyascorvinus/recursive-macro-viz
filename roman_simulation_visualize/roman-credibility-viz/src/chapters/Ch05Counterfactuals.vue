<script setup lang="ts">
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import { FINENESS_DATA } from '@/data/debasement'
import { renderMath } from '@/composables/useMath'

const heroEqHtml = renderMath('F_{\\rm cf}(t) = 97 \\cdot e^{-\\kappa\\,\\theta_{\\rm cf}(t)}, \\quad \\theta_{\\rm cf} \\in \\{\\theta_L(\\beta),\\,\\theta_H\\}', true)

// ── β baseline: piecewise interpolation from OHA-calibrated dynasty anchors ───
// Same anchors as Ch07. Replaces the inaccurate linear decline (0.0012/yr).
const BETA_ANCHORS: [number, number][] = [
  [-27, 0.82], [50, 0.80], [68, 0.79],
  [69, 0.79], [79, 0.81], [96, 0.79],
  [97, 0.76], [138, 0.72], [161, 0.68], [180, 0.65],
  [193, 0.55], [211, 0.50], [235, 0.45],
  [236, 0.38], [253, 0.22], [268, 0.15],
  [274, 0.28], [284, 0.34], [305, 0.38],
]
const betaBaseline = d3.scaleLinear()
  .domain(BETA_ANCHORS.map(a => a[0]))
  .range(BETA_ANCHORS.map(a => a[1]))
  .clamp(true)

// ── Counterfactual parameters ─────────────────────────────────────────────────
const scenarioId = ref<'plague' | 'no_nero' | 'early_reform' | 'high_beta'>('plague')

const shockYear    = ref(165)   // Antonine Plague start
const shockGDelta  = ref(0.08)  // extra fiscal pressure from plague
const betaDrop     = ref(0.15)  // how much β fell during shock
const recoveryTime = ref(20)    // years to recover β after shock

// ── Scenario definitions ──────────────────────────────────────────────────────
interface Scenario {
  id: 'plague' | 'no_nero' | 'early_reform' | 'high_beta'
  label: string
  description: string
  color: string
}

const SCENARIOS: Scenario[] = [
  {
    id: 'plague',
    label: 'Antonine Plague shock',
    description: 'Simulate the effect of the Antonine Plague (165–180 CE) as an exogenous increase in g and a temporary β drop. Shows how a transitory shock can permanently dislodge the credible equilibrium.',
    color: 'var(--erosion)',
  },
  {
    id: 'no_nero',
    label: 'No Neronian debasement',
    description: 'Counterfactual: Nero maintains 90%+ fineness. The erosion phase never starts, Flavian β stabilises higher, and the Third-Century Crisis arrives much weakened.',
    color: 'var(--stable)',
  },
  {
    id: 'early_reform',
    label: 'Severan reform (215 CE)',
    description: 'What if Caracalla had matched Aurelian\'s reform effort in 215 CE, 60 years earlier? The model predicts a partial recovery to ~20% fineness, but not full recommitment without sufficiently high β.',
    color: 'var(--recommit)',
  },
  {
    id: 'high_beta',
    label: 'High-β succession',
    description: 'A hypothetical dynasty with β = 0.85 throughout 193–305 CE. The model shows the Ramsey equilibrium would remain sustainable even under the Severan fiscal pressures.',
    color: 'var(--cyan)',
  },
]

const currentScenario = computed(() => SCENARIOS.find(s => s.id === scenarioId.value)!)

// ── Counterfactual simulation ─────────────────────────────────────────────────
// Simplified model: fineness tracks the gap between current θ and θ_low(β,g)
// θ_low falls as β drops, fineness ≈ 97 * exp(-κ * θ_low)

const ALPHA_BASE = 0.45
const G_BASE     = 0.056   // Nerva-Antonine calibration: (832−50)/14000 = g_net

function computeFineness(year: number, scenario: typeof scenarioId.value): number {
  let beta = betaBaseline(year)  // piecewise from OHA-calibrated dynasty anchors
  let g    = G_BASE + Math.max(0, (year - 100)) * 0.0008   // secular g increase

  if (scenario === 'plague') {
    if (year >= shockYear.value && year < shockYear.value + recoveryTime.value) {
      const t = (year - shockYear.value) / recoveryTime.value
      beta -= betaDrop.value * (1 - t)
      g    += shockGDelta.value * (1 - t)
    }
  } else if (scenario === 'no_nero') {
    // Nero never debases → β stays ~0.05 higher through whole arc
    beta = Math.min(0.99, beta + 0.05)
  } else if (scenario === 'early_reform') {
    if (year >= 215) {
      beta = Math.max(0.30, beta + 0.10)  // partial reform boost
      g    = Math.max(G_BASE, g - 0.04)
    }
  } else if (scenario === 'high_beta') {
    beta = Math.max(beta, 0.85)
  }

  // θ_low: bisect  θ·exp(-α·θ) = g
  const thetaStar = 1 / ALPHA_BASE
  const sMax = Math.exp(-1) / ALPHA_BASE
  if (g >= sMax) return 2.0   // collapsed

  // Bisect for θ_low in [0, thetaStar]
  let lo = 0.001, hi = thetaStar
  for (let i = 0; i < 50; i++) {
    const mid = (lo + hi) / 2
    const s = mid * Math.exp(-ALPHA_BASE * mid) - g
    if (s < 0) lo = mid; else hi = mid
  }
  const thetaLow = (lo + hi) / 2

  // Can beta sustain the low-inflation eq?
  const betaThresh = g >= sMax ? 1.0 : Math.max(0, Math.pow(g / sMax, 0.25))
  if (beta < betaThresh) {
    // Use θ_high instead
    let lo2 = thetaStar, hi2 = 8.0
    for (let i = 0; i < 50; i++) {
      const mid = (lo2 + hi2) / 2
      const s = mid * Math.exp(-ALPHA_BASE * mid) - g
      if (s > 0) lo2 = mid; else hi2 = mid
    }
    const thetaHigh = (lo2 + hi2) / 2
    return Math.max(0, 97 * Math.exp(-0.35 * thetaHigh))
  }

  return Math.max(0, 97 * Math.exp(-0.35 * thetaLow))
}

const YEAR_RANGE = d3.range(-27, 306, 3)

const actualPath = computed(() => {
  // Historical data interpolation
  const interp = d3.scaleLinear()
    .domain(FINENESS_DATA.map(d => d.year))
    .range(FINENESS_DATA.map(d => d.fineness))
  return YEAR_RANGE.map(y => ({ year: y, fineness: Math.max(0, interp(y)) }))
})

const cfPath = computed(() =>
  YEAR_RANGE.map(y => ({ year: y, fineness: computeFineness(y, scenarioId.value) }))
)

// ── D3 chart ──────────────────────────────────────────────────────────────────
const W = 640, H = 280
const m_ = { t: 20, r: 16, b: 44, l: 56 }
const iW = W - m_.l - m_.r
const iH = H - m_.t - m_.b

const xScale = computed(() => d3.scaleLinear().domain([-27, 305]).range([0, iW]))
const yScale = computed(() => d3.scaleLinear().domain([0, 105]).range([iH, 0]))

function makePath(pts: { year: number; fineness: number }[]): string {
  const line = d3.line<{ year: number; fineness: number }>()
    .x(d => xScale.value(d.year))
    .y(d => yScale.value(d.fineness))
    .curve(d3.curveCatmullRom.alpha(0.5))
  return line(pts) ?? ''
}

const actualLinePath = computed(() => makePath(actualPath.value))
const cfLinePath     = computed(() => makePath(cfPath.value))

const xTicks = computed(() => {
  const t = []
  for (let y = -27; y <= 305; y += 50) t.push(y)
  return t
})
const yTicks = computed(() => [0, 20, 40, 60, 80, 100])

// Difference area
const diffAreaPath = computed(() => {
  const area = d3.area<typeof actualPath.value[0]>()
    .x(d => xScale.value(d.year))
    .y0((_, i) => yScale.value(actualPath.value[i].fineness))
    .y1((_, i) => yScale.value(cfPath.value[i].fineness))
    .curve(d3.curveCatmullRom.alpha(0.5))
  return area(actualPath.value) ?? ''
})
</script>

<template>
  <div class="chapter">
    <h1 class="ch-title">Counterfactual Scenarios</h1>

    <ChapterIntro
      overview="What if history had been different? Using the calibrated Chang model, we simulate counterfactual monetary paths — a world without the Antonine Plague shock, without Nero's debasement, with earlier Diocletianic reform, or with a uniformly patient dynasty. The gap between actual and counterfactual paths quantifies the 'credibility cost' of each historical episode."
      :keyIdeas="[
        'The Antonine Plague (165 CE) was not just an epidemiological shock — it permanently shifted the fiscal constraint, pushing g beyond the sustainable seigniorage range.',
        'Early recommitment would have worked only with sufficient β recovery. Without β, stabilising the fineness is temporary.',
        'Nero\'s 64 CE debasement set a dangerous precedent: it lowered the public\'s expectation of future monetary discipline, effectively reducing the equilibrium β.',
        'A uniformly high-β dynasty would have made the Third-Century Crisis impossible — fiscal shocks would have been met with debt or taxation, not inflation.',
      ]"
    />

    <!-- Hero equation -->
    <div class="sim-eq-hero">
      <span class="sim-eq-label">Counterfactual Fineness Path</span>
      <div class="sim-eq-body" v-html="heroEqHtml" />
      <div class="hero-meta">
        <div class="hmr-row"><span class="hmr-tag">Purpose</span><span class="hmr-body">Maps the model's abstract debasement rate θ<sub>cf</sub>(t) back to observable silver fineness F<sub>t</sub>, making counterfactual scenarios directly comparable to numismatic evidence.</span></div>
        <div class="hmr-row"><span class="hmr-tag">Intuition</span><span class="hmr-body">Choosing θ<sub>cf</sub> ∈ {θ<sub>L</sub>(β), θ<sub>H</sub>} switches between the credible low-inflation and collapse high-inflation equilibria. The gap between actual and counterfactual fineness quantifies the credibility cost of each historical shock.</span></div>
        <div class="hmr-row"><span class="hmr-tag">Notation</span><span class="hmr-body notation">F<sub>cf</sub>(t) — counterfactual silver fineness at year t (%) · F₀ = 97% — Augustus benchmark · κ = 0.35 — calibrated debasement coefficient · θ<sub>cf</sub>(t) — implied inflation tax · θ<sub>L</sub>(β) — Ramsey low-inflation rate · θ<sub>H</sub> — collapse high-inflation rate</span></div>
      </div>
    </div>

    <!-- Scenario selector -->
    <div class="scenario-tabs">
      <button v-for="s in SCENARIOS" :key="s.id"
        class="scenario-tab"
        :class="{ active: scenarioId === s.id }"
        :style="scenarioId === s.id ? { borderBottomColor: s.color, color: s.color } : {}"
        @click="scenarioId = s.id">
        {{ s.label }}
      </button>
    </div>

    <div class="scenario-desc">
      <p>{{ currentScenario.description }}</p>
    </div>

    <!-- Plague controls (only visible for plague scenario) -->
    <div v-if="scenarioId === 'plague'" class="plague-controls">
      <SliderControl v-model="shockYear"   :min="140" :max="200" :step="5" label="Shock\;year" :latex="true" :decimals="0" />
      <SliderControl v-model="shockGDelta" :min="0.01" :max="0.20" label="\Delta g\;(shock)" :decimals="3" />
      <SliderControl v-model="betaDrop"    :min="0.01" :max="0.40" label="\Delta\beta\;(drop)" :decimals="2" />
      <SliderControl v-model="recoveryTime" :min="5" :max="60" :step="5" label="Recovery\;(yrs)" :latex="true" :decimals="0" />
    </div>

    <!-- Chart -->
    <div class="chart-wrap">
      <svg :width="W" :height="H" class="cf-svg">
        <g :transform="`translate(${m_.l},${m_.t})`">
          <!-- Difference shading -->
          <path :d="diffAreaPath" :fill="currentScenario.color" opacity="0.12" />

          <!-- Grid -->
          <line v-for="t in yTicks" :key="t"
            :x1="0" :x2="iW" :y1="yScale(t)" :y2="yScale(t)"
            stroke="var(--border)" stroke-width="1" opacity="0.4" />

          <!-- Historical actual -->
          <path :d="actualLinePath" fill="none" stroke="var(--muted)" stroke-width="1.5"
            stroke-dasharray="5 3" opacity="0.7" />

          <!-- Counterfactual -->
          <path :d="cfLinePath" fill="none" :stroke="currentScenario.color" stroke-width="2.5" />

          <!-- X axis -->
          <g :transform="`translate(0,${iH})`">
            <line :x1="0" :x2="iW" stroke="var(--border)" />
            <text v-for="t in xTicks" :key="t" :x="xScale(t)" y="16"
              text-anchor="middle" font-size="10" fill="var(--dim)">
              {{ t < 0 ? (-t) + ' BCE' : t + ' CE' }}
            </text>
            <text :x="iW / 2" y="34" text-anchor="middle" font-size="11" fill="var(--muted)">Year</text>
          </g>

          <!-- Y axis -->
          <g>
            <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)" />
            <text v-for="t in yTicks" :key="t" x="-8" :y="yScale(t) + 4"
              text-anchor="end" font-size="10" fill="var(--dim)">{{ t }}%</text>
            <text x="-42" :y="iH / 2" text-anchor="middle" font-size="11" fill="var(--muted)"
              :transform="`rotate(-90, -42, ${iH/2})`">Silver fineness (%)</text>
          </g>

          <!-- Legend -->
          <g :transform="`translate(${iW - 180}, 8)`">
            <line x1="0" x2="24" y1="0" y2="0" stroke="var(--muted)" stroke-width="1.5" stroke-dasharray="5 3" opacity="0.7" />
            <text x="28" y="4" font-size="10" fill="var(--muted)">Historical</text>
            <line x1="0" x2="24" y1="16" y2="16" :stroke="currentScenario.color" stroke-width="2.5" />
            <text x="28" y="20" font-size="10" :fill="currentScenario.color">Counterfactual</text>
          </g>
        </g>
      </svg>
    </div>

    <div class="eq-grid">
      <EquationCard
        :latex="'\\Delta\\Omega^* = \\Omega^*(\\beta_0, g_0) \\setminus \\Omega^*(\\beta_1, g_1)'"
        tag="5.1" label="Credibility Cost of a Shock"
        purpose="The credibility cost of a shock (β₀→β₁, g₀→g₁) is the set-difference of the SPE sets before and after."
        intuition="When Ω* shrinks after a shock, some previously-sustainable equilibria become infeasible — the inflation rate must rise to compensate. For the Antonine Plague: β fell ~0.15 and g rose ~0.08, shrinking Ω* enough to push θ from θ_L to θ_H."
        color="var(--erosion)"
        :notation="'\\Delta\\Omega^* — lost equilibrium set (credibility cost); \\Omega^*(\\beta, g) — sustainable set at patience \\beta and fiscal pressure g; \\setminus — set difference (equilibria that vanish after shock)'"
      />
      <EquationCard
        :latex="'\\theta_{\\rm cf}(t) = \\arg\\min_{\\theta} \\{ \\theta : S(\\theta) \\geq g_{\\rm cf}(t),\\; \\theta \\in [\\theta_L(\\beta_{\\rm cf}),\\, \\theta_H] \\}'"
        tag="5.2" label="Counterfactual Inflation Path"
        purpose="The lowest feasible inflation tax under counterfactual (β, g), selecting θ_L (credible) when β supports it, otherwise forced to θ_H (collapse)."
        intuition="This is the key selection rule: when β_cf ≥ β_thresh(g_cf), the government can coordinate on θ_L. When β falls below the threshold — as it did after the plague — the economy is trapped on the high-inflation θ_H branch."
        color="var(--cyan)"
        :notation="'\\theta_{\\rm cf} — counterfactual inflation tax; g_{\\rm cf}(t) — counterfactual fiscal pressure; \\theta_L — credible (low-inflation) equilibrium; \\theta_H — collapse (high-inflation) equilibrium; \\beta_{\\rm cf} — counterfactual patience'"
      />
      <EquationCard
        :latex="'g_{\\rm cf}(t) = g_{\\rm base}(t) + \\Delta g \\cdot \\mathbf{1}_{t \\geq t^*}'"
        tag="5.3" label="Counterfactual Fiscal Path"
        purpose="The counterfactual fiscal pressure adds a permanent shock Δg starting at year t*. For plague scenarios, Δg captures extra military and relief spending."
        intuition="The slider Δg (shock) controls this directly. A +0.08 shock represents roughly the spending surge from the Antonine Plague (165–180 CE). The baseline g(t) is held at the dynasty's calibrated value; the shock layered on top tests whether credibility survives."
        :notation="'g_{\\rm cf}(t) — counterfactual fiscal gap; g_{\\rm base}(t) — calibrated baseline from DYNASTY_FISCAL; \\Delta g — fiscal shock size; t^* — shock year (slider); \\mathbf{1}_{t\\geq t^*} — indicator function (1 after shock, 0 before)'"
      />
      <EquationCard
        :latex="'\\beta_{\\rm cf}(t) = \\beta_{\\rm base}(t) - \\Delta\\beta \\cdot \\max\\!\\left(0,\\, 1 - \\tfrac{t - t^*}{\\tau_{\\rm rec}}\\right)'"
        tag="5.4" label="Counterfactual β Trajectory"
        purpose="The counterfactual patience falls by Δβ at the shock and linearly recovers over τ_rec years — capturing the institutional erosion and slow rebuilding of credibility."
        intuition="Even after fiscal pressure normalises, β may not recover: institutions that coordinate on low inflation take decades to re-establish. The recovery time τ_rec slider explores whether 10-year vs 50-year recovery paths change the fineness outcome."
        color="var(--yellow)"
        :notation="'\\beta_{\\rm cf}(t) — counterfactual patience; \\beta_{\\rm base}(t) — OHA-calibrated baseline (piecewise linear over dynasties); \\Delta\\beta — patience drop at shock; \\tau_{\\rm rec} — recovery half-life (years); t^* — shock year'"
      />
    </div>
  </div>
</template>

<style scoped>
.sim-eq-hero { border-left: 3px solid var(--accent); padding: 8px 20px 14px; margin-bottom: 24px; }
.sim-eq-label { font-size: 10px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.08em; color: var(--accent); display: block; margin-bottom: 10px; }
.sim-eq-body { text-align: center; overflow-x: auto; }
.hero-meta { margin-top: 16px; padding-top: 12px; border-top: 1px solid var(--border); display: flex; flex-direction: column; gap: 5px; }
.hmr-row { display: flex; gap: 10px; align-items: baseline; font-size: 12px; line-height: 1.55; }
.hmr-tag { font-size: 9px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.07em; color: var(--muted); min-width: 62px; padding-top: 2px; flex-shrink: 0; }
.hmr-body { color: var(--text); }
.hmr-body.notation { color: var(--dim); font-size: 11px; }
.chapter { max-width: 1100px; }
.ch-title { font-size: 22px; font-weight: 700; color: var(--text); margin-bottom: 6px; letter-spacing: -0.02em; }

.scenario-tabs { display: flex; gap: 0; border-bottom: 1px solid var(--border); margin-bottom: 0; flex-wrap: wrap; }
.scenario-tab { background: transparent; border: none; border-bottom: 2px solid transparent; color: var(--muted); font-size: 12px; font-family: var(--font-sans); padding: 8px 16px; cursor: pointer; transition: color 0.15s, border-color 0.15s; margin-bottom: -1px; }
.scenario-tab:hover { color: var(--text); }
.scenario-tab.active { font-weight: 600; }

.scenario-desc { background: var(--panel); border: 1px solid var(--border); border-top: none; border-radius: 0 0 var(--radius) var(--radius); padding: 12px 16px; margin-bottom: 16px; }
.scenario-desc p { font-size: 13px; color: var(--text); line-height: 1.65; margin: 0; }

.plague-controls { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius); padding: 14px 16px; margin-bottom: 16px; }

.chart-wrap { margin-bottom: 24px; overflow-x: auto; }
.cf-svg { display: block; }

.eq-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; }
@media (max-width: 700px) { .plague-controls { grid-template-columns: 1fr; } .eq-grid { grid-template-columns: 1fr; } }
</style>
