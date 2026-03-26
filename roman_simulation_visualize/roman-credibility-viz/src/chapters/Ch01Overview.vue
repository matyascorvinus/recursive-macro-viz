<script setup lang="ts">
import { computed } from 'vue'
import * as d3 from 'd3'
import ChapterIntro from '@/components/ChapterIntro.vue'
import EquationCard from '@/components/EquationCard.vue'
import { FINENESS_DATA, REGIME_BANDS, DYNASTY_BETAS } from '@/data/debasement'

// ── Mini timeline chart ────────────────────────────────────────────────────────
const W = 680, H = 180
const m = { t: 20, r: 16, b: 36, l: 52 }
const iW = W - m.l - m.r
const iH = H - m.t - m.b

const xScale = computed(() =>
  d3.scaleLinear().domain([-27, 305]).range([0, iW])
)
const yScale = computed(() =>
  d3.scaleLinear().domain([0, 105]).range([iH, 0])
)

const REGIME_COLOR: Record<string, string> = {
  stable:   'var(--stable)',
  erosion:  'var(--erosion)',
  collapse: 'var(--collapse)',
  recommit: 'var(--recommit)',
}

const linePath = computed(() => {
  const line = d3.line<typeof FINENESS_DATA[0]>()
    .x(d => xScale.value(d.year))
    .y(d => yScale.value(d.fineness))
    .curve(d3.curveCatmullRom.alpha(0.5))
  return line(FINENESS_DATA) ?? ''
})

const bandRects = computed(() =>
  REGIME_BANDS.map(b => ({
    x: xScale.value(b.start),
    width: xScale.value(b.end) - xScale.value(b.start),
    regime: b.regime,
  }))
)

const xTicks = computed(() => {
  const ticks = []
  for (let y = -27; y <= 305; y += 50) ticks.push(y)
  return ticks
})

// ── Research questions ────────────────────────────────────────────────────────
const researchQuestions = [
  { q: 'Why did monetary credibility survive for 90 years under the Julio-Claudians?', answer: 'High β: the dynasty valued the future sufficiently to sustain the Ramsey equilibrium.' },
  { q: 'What triggered the irreversible collapse of the 260s CE?', answer: 'Military expenditure shocks pushed g above S_max; β fell below the threshold for any sustainable equilibrium.' },
  { q: 'Can partial recommitment (Aurelian, Diocletian) restore credibility?', answer: 'Only if β recovers enough — our calibration suggests their β ≈ 0.35 was insufficient for the Ramsey outcome.' },
]
</script>

<template>
  <div class="chapter">
    <h1 class="ch-title">Overview: The Lifecycle of Roman Monetary Credibility</h1>

    <ChapterIntro
      overview="This interactive textbook applies Chang's (1998) theory of sustainable government policy to 330 years of Roman monetary history — from Augustus's near-pure denarius to Diocletian's debased coinage. The core insight: monetary credibility is not a primitive but an equilibrium outcome, sustained by a government's time preference β."
      :keyIdeas="[
        'Credibility = equilibrium, not virtue. A government maintains sound money because the long-run benefit of a good reputation (β-weighted future seigniorage) exceeds today\'s temptation to inflate.',
        'The Laffer curve sets a hard ceiling: once g > S_max, no inflation rate can finance the deficit. Rome crossed this in the 260s CE.',
        'Chang\'s D(Ω) operator maps any set of continuation values to its credible subset. The fixed point Ω* is the set of outcomes consistent with self-enforcement.',
        'Dynasty β varies: Julio-Claudians β≈0.82 → Ramsey sustainable; Crisis-era emperors β≈0.22 → only autarky survives.',
      ]"
    />

    <!-- Mini timeline -->
    <div class="section">
      <h2 class="section-title">330-Year Fineness Arc</h2>
      <svg :width="W" :height="H" class="overview-svg">
        <g :transform="`translate(${m.l},${m.t})`">
          <rect v-for="(b, i) in bandRects" :key="i"
            :x="b.x" :y="0" :width="b.width" :height="iH"
            :fill="REGIME_COLOR[b.regime]" opacity="0.1" />
          <path :d="linePath" fill="none" stroke="var(--accent)" stroke-width="2" />
          <g :transform="`translate(0,${iH})`">
            <line :x1="0" :x2="iW" stroke="var(--border)" />
            <text v-for="t in xTicks" :key="t" :x="xScale(t)" y="16"
              text-anchor="middle" font-size="10" fill="var(--dim)">
              {{ t < 0 ? (-t) + ' BCE' : t + ' CE' }}
            </text>
          </g>
          <g>
            <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)" />
            <text v-for="t in [0,25,50,75,100]" :key="t" x="-6" :y="yScale(t) + 4"
              text-anchor="end" font-size="9" fill="var(--dim)">{{ t }}%</text>
          </g>
        </g>
      </svg>
      <div class="regime-legend">
        <span v-for="(color, r) in REGIME_COLOR" :key="r" class="legend-item">
          <span class="legend-dot" :style="{ background: color }" />
          <span>{{ r }}</span>
        </span>
      </div>
    </div>

    <!-- Dynasty β table -->
    <div class="section">
      <h2 class="section-title">Calibrated Dynasty β Values</h2>
      <table class="dynasty-table">
        <thead>
          <tr><th>Dynasty</th><th>Period</th><th>β range</th><th>β mid</th><th>Ramsey sustainable?</th></tr>
        </thead>
        <tbody>
          <tr v-for="d in DYNASTY_BETAS" :key="d.dynasty">
            <td>{{ d.dynasty }}</td>
            <td class="mono">{{ d.years }}</td>
            <td class="mono">{{ d.betaLow.toFixed(2) }}–{{ d.betaHigh.toFixed(2) }}</td>
            <td class="mono">{{ d.betaMid.toFixed(2) }}</td>
            <td>
              <span class="badge" :class="d.ramseySustainable ? 'badge-stable' : 'badge-collapse'">
                {{ d.ramseySustainable ? '✓ Yes' : '✗ No' }}
              </span>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Research questions -->
    <div class="section">
      <h2 class="section-title">Central Research Questions</h2>
      <div class="rq-list">
        <div v-for="(rq, i) in researchQuestions" :key="i" class="rq-item">
          <div class="rq-q">{{ i + 1 }}. {{ rq.q }}</div>
          <div class="rq-a">→ {{ rq.answer }}</div>
        </div>
      </div>
    </div>

    <!-- Theory overview equations -->
    <div class="eq-grid">
      <EquationCard
        :latex="'V(\\beta, g) = \\max_{\\{m_t, w_{t+1}\\}} \\sum_{t=0}^\\infty \\beta^t u(m_t)'"
        tag="1.1" label="Government Problem"
        purpose="Government maximises the discounted sum of period utilities subject to the promise-keeping and incentive constraints."
        intuition="The β weighting is the heart of the model: a high-β government values future seigniorage revenue from a good reputation; a low-β one discounts the future collapse so heavily it prefers to inflate today."
        :notation="'\\beta — discount factor (regime patience); m_t — inflation tax rate chosen each period; u(m_t) — Cagan utility = seigniorage revenue; w_{t+1} — promised continuation payoff'"
      />
      <EquationCard
        :latex="'\\beta_{\\rm thresh}(g, \\alpha) \\approx \\left(\\frac{g}{S_{\\max}(\\alpha)}\\right)^{1/4}'"
        tag="1.2" label="Credibility Threshold"
        purpose="The minimum patience required for the low-inflation Ramsey outcome to lie inside the sustainable set Ω*."
        intuition="If β < β_thresh, no self-enforcing mechanism can prevent eventual debasement — the temptation to inflate today outweighs the discounted cost of losing credibility. As g rises or α rises (elastic demand), the threshold rises too."
        color="var(--yellow)"
        :notation="'\\beta_{\\rm thresh} — minimum credibility-sustaining patience; g — net fiscal pressure (G−surplus)/GDP; S_{\\max} = e^{-1}/\\alpha — peak seigniorage revenue; \\alpha — Cagan demand semi-elasticity'"
      />
      <EquationCard
        :latex="'S(\\theta) = \\theta \\cdot e^{-\\alpha\\theta} \\geq g \\quad\\Leftrightarrow\\quad g \\leq S_{\\max}'"
        tag="1.3" label="Fiscal Feasibility"
        purpose="The hard constraint: seigniorage revenue must cover the fiscal gap g. When g > S_max, no inflation rate can balance the budget — a financing crisis is inevitable regardless of β."
        intuition="Rome crossed this threshold in the 260s CE. Military spending pushed g above e⁻¹/α for the prevailing demand elasticity, making any equilibrium financing impossible. Gallienus and Claudius II faced a mathematical impossibility, not just a political failure."
        :notation="'S(\\theta) — seigniorage revenue (Laffer curve); \\theta — inflation tax rate; \\alpha — semi-elasticity; g — fiscal gap; S_{\\max} = e^{-1}/\\alpha — Laffer peak'"
      />
      <EquationCard
        :latex="'F_t = F_0 \\cdot e^{-\\kappa \\theta_t}, \\qquad \\kappa \\approx 0.35'"
        tag="1.4" label="Fineness–Inflation Link"
        purpose="Connects the model's abstract inflation tax θ to the observable silver fineness F_t recorded in numismatic data (Walker XRF)."
        intuition="This equation is the empirical bridge of the paper. It lets us read θ off historical coins and invert to back out which equilibrium each dynasty was operating in — credible (θ_L) or collapse (θ_H)."
        color="var(--recommit)"
        :notation="'F_t — silver fineness at time t (%; Walker XRF data); F_0 = 97\\% — Augustus benchmark; \\kappa = 0.35 — calibrated debasement coefficient; \\theta_t — implied inflation tax'"
      />
    </div>
  </div>
</template>

<style scoped>
.chapter { max-width: 1100px; }
.ch-title { font-size: 22px; font-weight: 700; color: var(--text); margin-bottom: 6px; letter-spacing: -0.02em; }
.section { margin-bottom: 28px; }
.section-title { font-size: 14px; font-weight: 700; color: var(--muted); text-transform: uppercase; letter-spacing: 0.04em; margin-bottom: 12px; }

.overview-svg { display: block; margin-bottom: 8px; }
.regime-legend { display: flex; gap: 14px; flex-wrap: wrap; }
.legend-item { display: flex; align-items: center; gap: 5px; font-size: 11px; color: var(--muted); }
.legend-dot { width: 9px; height: 9px; border-radius: 50%; flex-shrink: 0; }

.dynasty-table { border-collapse: collapse; font-size: 12px; width: 100%; max-width: 680px; }
.dynasty-table th { text-align: left; color: var(--muted); font-weight: 600; padding: 4px 12px 8px 0; border-bottom: 1px solid var(--border); }
.dynasty-table td { padding: 6px 12px 6px 0; color: var(--text); border-bottom: 1px solid color-mix(in srgb, var(--border) 50%, transparent); }

.badge { font-size: 10px; font-weight: 700; border-radius: 3px; padding: 2px 7px; }
.badge-stable   { background: color-mix(in srgb, var(--stable) 15%, transparent); color: var(--stable); }
.badge-collapse { background: color-mix(in srgb, var(--collapse) 15%, transparent); color: var(--collapse); }

.rq-list { display: flex; flex-direction: column; gap: 14px; max-width: 760px; }
.rq-item { background: var(--panel); border: 1px solid var(--border); border-left: 3px solid var(--accent); border-radius: var(--radius); padding: 12px 14px; }
.rq-q { font-size: 13px; color: var(--text); font-weight: 600; margin-bottom: 6px; line-height: 1.5; }
.rq-a { font-size: 12px; color: var(--muted); line-height: 1.55; }

.eq-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; }
@media (max-width: 700px) { .eq-grid { grid-template-columns: 1fr; } }
</style>
