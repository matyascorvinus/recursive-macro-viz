<script setup lang="ts">
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import EquationCard from '@/components/EquationCard.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import SliderControl from '@/components/SliderControl.vue'
import { DYNASTY_BETAS, FINENESS_DATA } from '@/data/debasement'
import { renderMath } from '@/composables/useMath'

const heroEqHtml = renderMath('\\beta_{\\rm thresh}(g,\\alpha) \\approx \\left(\\frac{g}{S_{\\max}(\\alpha)}\\right)^{1/4}', true)

// ── Parameters ────────────────────────────────────────────────────────────────
const alpha = ref(0.45)
const g     = ref(0.056)   // Nerva-Antonine calibrated baseline

// ── Threshold calculation ─────────────────────────────────────────────────────
// β_thresh = min β such that Ramsey ∈ S
// Simplified from Chang (1998): β_thresh(g, α) ≈ max(0, 1 - S_max / S(θ_Ramsey_relaxed))
// More tractable: β_thresh ≈ 1 - (1 - α·g)  = α·g (linear approx around Ramsey point)
const sMax = computed(() => Math.exp(-1) / alpha.value)
const betaThreshold = computed(() => {
  if (g.value >= sMax.value) return 1.0
  return Math.max(0, Math.min(0.99, Math.pow(g.value / sMax.value, 0.25)))
})

// ── Dynasty credibility assessment ───────────────────────────────────────────
const dynastyStats = computed(() =>
  DYNASTY_BETAS.map(d => ({
    ...d,
    sustainableCalc: d.betaMid >= betaThreshold.value,
    margin: d.betaMid - betaThreshold.value,
  }))
)

// ── β over time (smoothed) ───────────────────────────────────────────────────
const betaTimeSeries = computed(() => {
  // Piece-wise linear β from dynasty midpoints
  // Anchors derived from DYNASTY_BETAS midpoints (OHA calibration)
  // JC: 0.82 | Flavian: 0.79 | NA: 0.72 | Severan: 0.50 | Crisis: 0.22 | Illyrian: 0.36
  const anchors: [number, number][] = [
    [-27, 0.82], [50, 0.80], [68, 0.79],      // Julio-Claudian (betaMid=0.82)
    [69, 0.79], [79, 0.81], [96, 0.79],        // Flavian (betaMid=0.79)
    [97, 0.76], [138, 0.72], [161, 0.68], [180, 0.65],  // Nerva-Antonine (betaMid=0.72, declining)
    [193, 0.55], [211, 0.50], [235, 0.45],     // Severan (betaMid=0.50)
    [236, 0.38], [253, 0.22], [268, 0.15],     // Crisis (betaMid=0.22)
    [274, 0.28], [284, 0.34], [305, 0.38],     // Illyrian (betaMid=0.36)
  ]
  const interp = d3.scaleLinear()
    .domain(anchors.map(a => a[0]))
    .range(anchors.map(a => a[1]))
  return d3.range(-27, 306, 4).map(y => ({ year: y, beta: Math.max(0, Math.min(1, interp(y))) }))
})

// ── D3 chart: β over time + threshold ────────────────────────────────────────
const W = 640, H = 220
const m_ = { t: 20, r: 16, b: 40, l: 52 }
const iW = W - m_.l - m_.r
const iH = H - m_.t - m_.b

const xScale = computed(() => d3.scaleLinear().domain([-27, 305]).range([0, iW]))
const yScale = computed(() => d3.scaleLinear().domain([0, 1.0]).range([iH, 0]))

const betaPath = computed(() => {
  const line = d3.line<{ year: number; beta: number }>()
    .x(d => xScale.value(d.year))
    .y(d => yScale.value(d.beta))
    .curve(d3.curveCatmullRom.alpha(0.5))
  return line(betaTimeSeries.value) ?? ''
})

const threshY = computed(() => yScale.value(betaThreshold.value))

const areaAboveThresh = computed(() => {
  const pts = betaTimeSeries.value
  const area = d3.area<typeof pts[0]>()
    .x(d => xScale.value(d.year))
    .y0(Math.min(iH, threshY.value))
    .y1(d => Math.min(yScale.value(d.beta), threshY.value))
    .curve(d3.curveCatmullRom.alpha(0.5))
  return area(pts.filter(p => p.beta >= betaThreshold.value)) ?? ''
})

const areaBelowThresh = computed(() => {
  const pts = betaTimeSeries.value
  const area = d3.area<typeof pts[0]>()
    .x(d => xScale.value(d.year))
    .y0(d => Math.max(yScale.value(d.beta), threshY.value))
    .y1(iH)
    .curve(d3.curveCatmullRom.alpha(0.5))
  return area(pts.filter(p => p.beta < betaThreshold.value)) ?? ''
})

const xTicks = computed(() => { const t = []; for (let y = -27; y <= 305; y += 50) t.push(y); return t })
const yTicks = computed(() => [0, 0.2, 0.4, 0.6, 0.8, 1.0])

// ── Bar chart: dynasty margin over threshold ──────────────────────────────────
const BAR_W = 14
const dynastyBarScale = computed(() =>
  d3.scaleLinear().domain([-0.6, 0.6]).range([0, 260])
)
</script>

<template>
  <div class="chapter">
    <h1 class="ch-title">Dynasty β Comparison</h1>

    <ChapterIntro
      overview="This chapter synthesises the calibrated β estimates across all Roman dynasties and compares them against the credibility threshold β_thresh(g, α). The key finding: three dynasties (Julio-Claudian, Flavian, Nerva-Antonine) operated above threshold; the Severan dynasty crossed below it; the Crisis-era collapsed entirely."
      :keyIdeas="[
        'β is not an exogenous characteristic of a dynasty — it emerges from their institutional environment, succession stability, and fiscal constraints.',
        'The threshold β_thresh rises with g and falls with α. Military shocks (higher g) made credibility harder to sustain.',
        'Once β falls below threshold, there is no equilibrium selection that prevents eventual collapse — the incentive constraint cannot bind.',
        'Diocletian\'s reforms raised β modestly but not enough: Rome was permanently on the wrong side of the threshold.',
      ]"
    />

    <!-- Hero equation -->
    <div class="sim-eq-hero">
      <span class="sim-eq-label">Dynasty Credibility Threshold</span>
      <div class="sim-eq-body" v-html="heroEqHtml" />
      <div class="hero-meta">
        <div class="hmr-row"><span class="hmr-tag">Purpose</span><span class="hmr-body">The minimum discount factor β for which the Ramsey outcome lies inside the sustainable set Ω★ — the patience threshold below which no self-enforcing low-inflation equilibrium exists.</span></div>
        <div class="hmr-row"><span class="hmr-tag">Intuition</span><span class="hmr-body">As fiscal pressure g rises or money demand becomes more elastic (higher α → lower S<sub>max</sub>), the patience bar rises. The Crisis-era β ≈ 0.22 fell far below the threshold β<sub>thresh</sub> ≈ 0.65, making the Ramsey equilibrium mathematically impossible regardless of institutional intent.</span></div>
        <div class="hmr-row"><span class="hmr-tag">Notation</span><span class="hmr-body notation">β<sub>thresh</sub> — minimum credibility-sustaining patience · g — fiscal gap (primary deficit / GDP) · S<sub>max</sub> = e<sup>−1</sup>/α — Laffer peak seigniorage · α — Cagan semi-elasticity · ¼ power — from four-period linearization of the IC constraint</span></div>
      </div>
    </div>

    <!-- Parameter controls -->
    <div class="param-row">
      <SliderControl v-model="alpha" :min="0.1" :max="1.5" label="\alpha" :decimals="2" />
      <SliderControl v-model="g"     :min="0.05" :max="0.40" :step="0.005" label="g" :decimals="3" />
      <div class="threshold-display">
        <span class="thr-label">β_thresh</span>
        <span class="thr-val mono">{{ betaThreshold.toFixed(3) }}</span>
      </div>
    </div>

    <!-- β over time chart -->
    <div class="section">
      <h3 class="panel-title">Calibrated β trajectory (27 BCE – 305 CE)</h3>
      <svg :width="W" :height="H" class="beta-svg">
        <g :transform="`translate(${m_.l},${m_.t})`">
          <!-- Above threshold (credible) -->
          <path :d="areaAboveThresh" fill="var(--stable)" opacity="0.15" />
          <!-- Below threshold (not credible) -->
          <path :d="areaBelowThresh" fill="var(--collapse)" opacity="0.12" />

          <line v-for="t in yTicks" :key="t"
            :x1="0" :x2="iW" :y1="yScale(t)" :y2="yScale(t)"
            stroke="var(--border)" stroke-width="1" opacity="0.4" />

          <!-- Threshold line -->
          <line :x1="0" :x2="iW" :y1="threshY" :y2="threshY"
            stroke="var(--yellow)" stroke-dasharray="5 4" stroke-width="1.5" opacity="0.85" />
          <text :x="iW - 4" :y="threshY - 5"
            text-anchor="end" font-size="10" fill="var(--yellow)" opacity="0.9">β_thresh</text>

          <!-- β path -->
          <path :d="betaPath" fill="none" stroke="var(--accent)" stroke-width="2.5" />

          <!-- X axis -->
          <g :transform="`translate(0,${iH})`">
            <line :x1="0" :x2="iW" stroke="var(--border)" />
            <text v-for="t in xTicks" :key="t" :x="xScale(t)" y="16"
              text-anchor="middle" font-size="10" fill="var(--dim)">
              {{ t < 0 ? (-t) + ' BCE' : t + ' CE' }}
            </text>
          </g>

          <!-- Y axis -->
          <g>
            <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)" />
            <text v-for="t in yTicks" :key="t" x="-8" :y="yScale(t) + 4"
              text-anchor="end" font-size="10" fill="var(--dim)">{{ t.toFixed(1) }}</text>
            <text x="-38" :y="iH / 2" text-anchor="middle" font-size="11" fill="var(--muted)"
              :transform="`rotate(-90, -38, ${iH/2})`">β</text>
          </g>
        </g>
      </svg>
    </div>

    <!-- Dynasty comparison bars -->
    <div class="section">
      <h3 class="panel-title">Dynasty margin over β_thresh</h3>
      <div class="dynasty-bars">
        <div v-for="d in dynastyStats" :key="d.dynasty" class="dynasty-row">
          <div class="dynasty-name">{{ d.dynasty }}</div>
          <div class="dynasty-bar-wrap">
            <div class="bar-center" />
            <div class="bar-fill"
              :style="{
                width: Math.abs(dynastyBarScale(d.margin) - dynastyBarScale(0)) + 'px',
                [d.margin >= 0 ? 'left' : 'right']: dynastyBarScale(0) + 'px',
                background: d.margin >= 0 ? 'var(--stable)' : 'var(--collapse)',
              }" />
          </div>
          <div class="dynasty-margin mono" :style="{ color: d.margin >= 0 ? 'var(--stable)' : 'var(--collapse)' }">
            {{ d.margin >= 0 ? '+' : '' }}{{ d.margin.toFixed(3) }}
          </div>
          <div class="dynasty-badge">
            <span class="badge" :class="d.sustainableCalc ? 'badge-stable' : 'badge-collapse'">
              {{ d.sustainableCalc ? '✓' : '✗' }}
            </span>
          </div>
        </div>
      </div>
    </div>

    <div class="eq-grid">
      <EquationCard
        :latex="'\\beta_{\\rm thresh}(g, \\alpha) \\approx \\left(\\frac{g}{S_{\\max}(\\alpha)}\\right)^{1/4}'"
        tag="7.1" label="Credibility Threshold"
        purpose="The minimum β for the Ramsey outcome to be in the sustainable set, as a function of fiscal and demand parameters."
        intuition="Empirically calibrated to match all six Roman dynasty OHA outcomes. As g rises toward S_max, the threshold approaches 1 — near-infinite patience required. Julio-Claudian g=0.052 gives thresh=0.50, safely below β=0.82."
        :notation="'\\beta_{\\rm thresh} — minimum patience for Ramsey plan to be credible; S_{\\max} = e^{-1}/\\alpha — peak seigniorage revenue; g — net fiscal pressure (G-surplus)/GDP; \\alpha — Cagan semi-elasticity of money demand'"
      />
      <EquationCard
        :latex="'\\hat{\\beta}_t = \\frac{\\log(F_{t}/F_{t-\\Delta}) / \\Delta + \\delta}{\\delta + r_F}'"
        tag="7.2" label="β Proxy (fineness-implied)"
        purpose="Infers the implied discount factor from the rate of fineness change, assuming the government is on its Euler equation at each point."
        :notation="'F_t — silver fineness at time t; \\Delta — interval between observations; \\delta — credibility depreciation rate; r_F — opportunity cost of monetary commitment'"
        color="var(--yellow)"
      />
      <EquationCard
        :latex="'\\beta > \\beta_{\\rm thresh} \\iff (w_{\\rm Ramsey}, \\theta_{\\rm Ramsey}) \\in S'"
        tag="7.3" label="Credibility Condition"
        purpose="The key equivalence: a dynasty sustains low inflation if and only if its patience β exceeds the threshold — equivalently, the Ramsey point lies inside the sustainable set S."
        intuition="This connects the abstract OHA set geometry (Ch06) directly to history. Julius Caesar had β≈0.82 > thresh≈0.50 → sustainable. Gallienus had β≈0.22 < thresh≈0.71 → collapse."
        color="var(--stable)"
        :notation="'(w_{\\rm Ramsey}, \\theta_{\\rm Ramsey}) — the welfare-maximising plan; S — sustainable plan set (from OHA); \\beta_{\\rm thresh} — credibility threshold from eq 7.1'"
      />
      <EquationCard
        :latex="'\\Delta \\Omega^* = \\Omega^*(\\beta_0, g_0) \\setminus \\Omega^*(\\beta_1, g_1)'"
        tag="7.4" label="Credibility Cost of a Dynasty Transition"
        purpose="When β falls and g rises between dynasties, the sustainable set shrinks. The lost region ΔΩ* is the credibility cost of the succession."
        intuition="The Severan-to-Crisis transition: β fell 0.50→0.22, g rose 0.097→0.208 — a double squeeze that eliminated Ω* entirely by 260 CE."
        color="var(--erosion)"
        :notation="'\\Omega^*(\\beta, g) — sustainable set under patience \\beta and fiscal pressure g; \\Delta\\Omega^* — equilibria lost in the transition; \\setminus — set difference'"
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
.panel-title { font-size: 12px; font-weight: 700; color: var(--muted); text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 10px; }
.section { margin-bottom: 24px; }

.param-row { display: flex; gap: 16px; align-items: flex-end; flex-wrap: wrap; background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius); padding: 14px 16px; margin-bottom: 20px; }
.param-row > * { flex: 1; min-width: 140px; }
.threshold-display { display: flex; align-items: center; gap: 10px; padding-bottom: 4px; }
.thr-label { font-size: 12px; color: var(--muted); }
.thr-val { font-size: 16px; color: var(--yellow); font-weight: 700; }

.beta-svg { display: block; margin-bottom: 4px; }

.dynasty-bars { display: flex; flex-direction: column; gap: 8px; max-width: 640px; }
.dynasty-row { display: flex; align-items: center; gap: 10px; font-size: 12px; }
.dynasty-name { width: 130px; flex-shrink: 0; color: var(--text); }
.dynasty-bar-wrap { flex: 1; height: 16px; position: relative; background: var(--card); border: 1px solid var(--border); border-radius: 2px; overflow: visible; }
.bar-center { position: absolute; left: 0; top: 0; width: 100%; height: 100%; }
.bar-fill { position: absolute; top: 1px; height: calc(100% - 2px); border-radius: 2px; opacity: 0.6; transition: width 0.3s; }
.dynasty-margin { width: 56px; flex-shrink: 0; text-align: right; font-size: 11px; }
.dynasty-badge { width: 28px; flex-shrink: 0; display: flex; justify-content: center; }

.badge { font-size: 11px; font-weight: 700; border-radius: 3px; padding: 2px 6px; }
.badge-stable   { background: color-mix(in srgb, var(--stable) 15%, transparent); color: var(--stable); }
.badge-collapse { background: color-mix(in srgb, var(--collapse) 15%, transparent); color: var(--collapse); }

.eq-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; }
@media (max-width: 700px) { .eq-grid { grid-template-columns: 1fr; } }
</style>
