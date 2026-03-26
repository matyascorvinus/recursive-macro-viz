<script setup lang="ts">
import { ref, computed, onMounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import { renderMath } from '@/composables/useMath'

const heroEqHtml = renderMath('S = \\bigl\\{(w,\\theta) : \\mathbf{h}_i^\\top(w,\\theta) \\leq C_i,\\; i=1,\\ldots,N_g\\bigr\\}', true)

// ── Pre-computed OHA data (loaded from JSON) ─────────────────────────────────
interface OHAResult {
  beta: number
  ce_vertices: Array<[number, number]>
  s_vertices:  Array<[number, number]>
  ramsey_w: number | null
  ramsey_theta: number | null
  ramsey_sustainable: boolean
  worst_spe: [number, number] | null
  computed: boolean
}

const ohaData = ref<{ beta_03: OHAResult; beta_08: OHAResult } | null>(null)
const loadError = ref<string | null>(null)

onMounted(async () => {
  try {
    const mod = await import('@/data/oha_results.json')
    ohaData.value = mod.default as typeof ohaData.value
  } catch (e) {
    loadError.value = String(e)
  }
})

// ── Display controls ──────────────────────────────────────────────────────────
const showBeta = ref<'03' | '08'>('08')
const showCE   = ref(true)
const showS    = ref(true)

const currentResult = computed<OHAResult | null>(() => {
  if (!ohaData.value) return null
  return showBeta.value === '03' ? ohaData.value.beta_03 : ohaData.value.beta_08
})

const hasRealData = computed(() => currentResult.value?.computed === true)

// ── Fallback: analytical illustration ────────────────────────────────────────
// When Julia JSON not yet available, show a synthetic CE/S illustration
// based on simplified 2D set geometry from Chang (1998) Fig. 4

const beta_val = computed(() => showBeta.value === '03' ? 0.3 : 0.8)

// For illustration: CE set is an ellipse-like polygon, S ⊂ CE
// In (w, θ) space — w ∈ [-2, 4], θ ∈ [0, 2.5]
function makeIllustrationCE(beta: number): Array<[number, number]> {
  const w0 = beta < 0.5 ? -0.5 : 0.5
  const wSpan = beta * 3.5
  const tSpan = beta * 1.8
  const n = 24
  return Array.from({ length: n }, (_, i) => {
    const angle = (2 * Math.PI * i) / n
    const w = w0 + wSpan * Math.cos(angle) * 0.9
    const θ = 1.2 + tSpan * Math.sin(angle) * 0.5
    return [w, Math.max(0, θ)] as [number, number]
  })
}

function makeIllustrationS(beta: number): Array<[number, number]> {
  if (beta < 0.5) return []  // no sustainable set for low β
  const w0 = 0.8
  const wSpan = beta * 2.2
  const tSpan = beta * 1.1
  const n = 20
  return Array.from({ length: n }, (_, i) => {
    const angle = (2 * Math.PI * i) / n
    const w = w0 + wSpan * Math.cos(angle) * 0.7
    const θ = 0.9 + tSpan * Math.sin(angle) * 0.4
    return [w, Math.max(0, θ)] as [number, number]
  })
}

const ceVerts = computed<Array<[number, number]>>(() => {
  if (hasRealData.value && currentResult.value!.ce_vertices.length > 0)
    return currentResult.value!.ce_vertices
  return makeIllustrationCE(beta_val.value)
})

const sVerts = computed<Array<[number, number]>>(() => {
  if (hasRealData.value && currentResult.value!.s_vertices.length > 0)
    return currentResult.value!.s_vertices
  return makeIllustrationS(beta_val.value)
})

// Ramsey point
const ramseyPt = computed<[number, number] | null>(() => {
  if (hasRealData.value && currentResult.value!.ramsey_w !== null)
    return [currentResult.value!.ramsey_w!, currentResult.value!.ramsey_theta!]
  // Illustration: Ramsey at (1/α, ...) = (2.2, 0.45) for high β
  return showBeta.value === '08' ? [2.2, 0.45] : [0.4, 0.45]
})

const ramseyInS = computed(() => {
  if (hasRealData.value) return currentResult.value!.ramsey_sustainable
  return showBeta.value === '08'
})

// ── D3 chart ──────────────────────────────────────────────────────────────────
const W = 540, H = 360
const m_ = { t: 20, r: 24, b: 44, l: 60 }
const iW = W - m_.l - m_.r
const iH = H - m_.t - m_.b

const xExtent = computed(() => {
  const allW = [
    ...ceVerts.value.map(p => p[0]).filter(v => isFinite(v)),
    ...sVerts.value.map(p => p[0]).filter(v => isFinite(v)),
    ...(ramseyPt.value ? [ramseyPt.value[0]] : []),
  ]
  if (allW.length === 0) return [0, 30] as [number, number]
  const wMin = Math.min(...allW)
  const wMax = Math.max(...allW)
  const span = Math.max(wMax - wMin, 0.5)
  return [wMin - span * 0.25, wMax + span * 0.15] as [number, number]
})

const yExtent = computed(() => {
  const allT = [
    ...ceVerts.value.map(p => p[1]).filter(v => isFinite(v)),
    ...sVerts.value.map(p => p[1]).filter(v => isFinite(v)),
    ...(ramseyPt.value ? [ramseyPt.value[1]] : []),
  ]
  if (allT.length === 0) return [0, 2] as [number, number]
  const tMin = Math.min(...allT)
  const tMax = Math.max(...allT)
  const span = Math.max(tMax - tMin, 0.05)
  return [Math.max(0, tMin - span * 0.2), tMax + span * 0.3] as [number, number]
})

const xScale = computed(() => d3.scaleLinear().domain(xExtent.value).range([0, iW]))
const yScale = computed(() => d3.scaleLinear().domain(yExtent.value).range([iH, 0]))

function convexHullPath(pts: Array<[number, number]>): string {
  if (pts.length < 3) return ''
  const hull = d3.polygonHull(pts)
  if (!hull) return ''
  const line = d3.line<[number, number]>()
    .x(p => xScale.value(p[0]))
    .y(p => yScale.value(p[1]))
  return (line(hull) ?? '') + 'Z'
}

const cePath = computed(() => convexHullPath(ceVerts.value))
const sPath  = computed(() => convexHullPath(sVerts.value))

const ramseyScreen = computed(() => ramseyPt.value ? {
  cx: xScale.value(ramseyPt.value[0]),
  cy: yScale.value(ramseyPt.value[1]),
} : null)

const xTicks = computed(() => xScale.value.ticks(5))
const yTicks = computed(() => yScale.value.ticks(5))
</script>

<template>
  <div class="chapter">
    <h1 class="ch-title">OHA Replication: CE and S Sets</h1>

    <ChapterIntro
      overview="The Outer Hyperplane Approximation (OHA) algorithm, developed by Judd, Yeltekin & Conklin (2003) and applied here following L&S Ch.25, computes the Credible Equilibrium (CE) and Sustainable (S) sets in the (w, θ) state space. This chapter visualises the pre-computed Julia results and replicates the key L&S finding: β = 0.8 places the Ramsey outcome inside S; β = 0.3 does not."
      :keyIdeas="[
        'CE set: all (w,θ) pairs supportable as Nash outcomes — includes punishment equilibria.',
        'S set: the subset of CE where the government cannot gain by deviating, given any continuation in S.',
        'L&S benchmark: β = 0.3 → Ramsey point lies OUTSIDE S (β too low for self-enforcement). β = 0.8 → Ramsey INSIDE S.',
        'Julia backend (RomanCredibility.jl) computes OHA using the analytic 2D LP solver. Run scripts/export_viz_data.jl to refresh.',
      ]"
    />

    <!-- Hero equation -->
    <div class="sim-eq-hero">
      <span class="sim-eq-label">Sustainable Set S (OHA Halfplanes)</span>
      <div class="sim-eq-body" v-html="heroEqHtml" />
      <div class="hero-meta">
        <div class="hmr-row"><span class="hmr-tag">Purpose</span><span class="hmr-body">Defines the sustainable set S as the intersection of N<sub>g</sub> halfplanes in (w, θ) space — each supporting halfplane is one constraint of the OHA convex approximation.</span></div>
        <div class="hmr-row"><span class="hmr-tag">Intuition</span><span class="hmr-body">With N<sub>g</sub> = 50 directions, OHA replaces the infinite-dimensional set-membership problem with 50 linear inequalities. If the Ramsey point (w★, θ★) satisfies all 50, the government's plan is self-enforcing. β = 0.8 passes; β = 0.3 fails.</span></div>
        <div class="hmr-row"><span class="hmr-tag">Notation</span><span class="hmr-body notation">h<sub>i</sub> — i-th unit-circle direction vector · C<sub>i</sub> — halfplane intercept (tightened each OHA iteration) · w — continuation value · θ — inflation-tax state · N<sub>g</sub> = 50 — number of supporting halfplanes · (w★, θ★) — Ramsey point being tested</span></div>
      </div>
    </div>

    <!-- Data status -->
    <div v-if="loadError" class="warn-banner">
      JSON load error: {{ loadError }}. Showing illustrative geometry.
    </div>
    <div v-else-if="!hasRealData" class="info-banner">
      Pre-computed OHA data not yet available — showing illustrative geometry.
      Run <code>julia scripts/export_viz_data.jl</code> to generate real data.
    </div>
    <div v-else class="ok-banner">Julia OHA data loaded ✓</div>

    <div class="two-col">
      <!-- Controls -->
      <div class="controls-panel">
        <h3 class="panel-title">Display</h3>

        <div class="beta-switch">
          <button class="beta-btn" :class="{ active: showBeta === '08' }" @click="showBeta = '08'">β = 0.8</button>
          <button class="beta-btn" :class="{ active: showBeta === '03' }" @click="showBeta = '03'">β = 0.3</button>
        </div>

        <label class="toggle-label">
          <input type="checkbox" v-model="showCE" />
          <span class="legend-dot ce-dot" />
          <span>Credible Eq. set (CE)</span>
        </label>
        <label class="toggle-label">
          <input type="checkbox" v-model="showS" />
          <span class="legend-dot s-dot" />
          <span>Sustainable set (S)</span>
        </label>

        <div class="result-card" :class="ramseyInS ? 'result-ok' : 'result-fail'">
          <div class="result-title">Ramsey outcome</div>
          <div class="result-value">
            {{ ramseyInS ? '✓ Inside S — credible' : '✗ Outside S — not self-enforcing' }}
          </div>
          <div class="result-sub">β = {{ beta_val.toFixed(1) }}</div>
        </div>

        <div class="ls-ref">
          <div class="ls-title">L&S Reference</div>
          <p>Figure 25.4.1 — CE and S sets in (w, θ) space for the Chang model. The Ramsey point (★) transitions from outside to inside S as β crosses ≈ 0.55.</p>
        </div>
      </div>

      <!-- Chart -->
      <div class="chart-col">
        <h3 class="panel-title">(w, θ) state space — {{ hasRealData ? 'OHA result' : 'illustrative' }}</h3>
        <svg :width="W" :height="H" class="oha-svg">
          <g :transform="`translate(${m_.l},${m_.t})`">
            <!-- Grid -->
            <line v-for="t in yTicks" :key="t"
              :x1="0" :x2="iW" :y1="yScale(t)" :y2="yScale(t)"
              stroke="var(--border)" stroke-width="1" opacity="0.4" />
            <line v-for="t in xTicks" :key="t"
              :x1="xScale(t)" :x2="xScale(t)" :y1="0" :y2="iH"
              stroke="var(--border)" stroke-width="1" opacity="0.4" />

            <!-- CE set -->
            <path v-if="showCE && cePath"
              :d="cePath"
              fill="var(--cyan)" opacity="0.12"
              stroke="var(--cyan)" stroke-width="1.5" />

            <!-- S set -->
            <path v-if="showS && sPath"
              :d="sPath"
              fill="var(--accent)" opacity="0.18"
              stroke="var(--accent)" stroke-width="2" />

            <!-- Ramsey point -->
            <g v-if="ramseyScreen">
              <circle
                :cx="ramseyScreen.cx" :cy="ramseyScreen.cy" r="8"
                :fill="ramseyInS ? 'var(--recommit)' : 'var(--collapse)'"
                stroke="var(--bg)" stroke-width="2" />
              <text :x="ramseyScreen.cx + 12" :y="ramseyScreen.cy + 4"
                font-size="11" font-weight="700"
                :fill="ramseyInS ? 'var(--recommit)' : 'var(--collapse)'">
                ★ Ramsey
              </text>
            </g>

            <!-- X axis -->
            <g :transform="`translate(0,${iH})`">
              <line :x1="0" :x2="iW" stroke="var(--border)" />
              <text v-for="t in xTicks" :key="t" :x="xScale(t)" y="16"
                text-anchor="middle" font-size="10" fill="var(--dim)">{{ t.toFixed(1) }}</text>
              <text :x="iW / 2" y="34" text-anchor="middle" font-size="11" fill="var(--muted)">w (continuation value)</text>
            </g>

            <!-- Y axis -->
            <g>
              <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)" />
              <text v-for="t in yTicks" :key="t" x="-8" :y="yScale(t) + 4"
                text-anchor="end" font-size="10" fill="var(--dim)">{{ t.toFixed(1) }}</text>
              <text x="-44" :y="iH / 2" text-anchor="middle" font-size="11" fill="var(--muted)"
                :transform="`rotate(-90, -44, ${iH/2})`">θ (inflation tax)</text>
            </g>

            <!-- Legend -->
            <g :transform="`translate(8, 8)`">
              <rect x="0" y="0" width="12" height="12" fill="var(--cyan)" opacity="0.4" stroke="var(--cyan)" stroke-width="1.5" />
              <text x="16" y="10" font-size="10" fill="var(--cyan)">CE set</text>
              <rect x="0" y="18" width="12" height="12" fill="var(--accent)" opacity="0.5" stroke="var(--accent)" stroke-width="2" />
              <text x="16" y="28" font-size="10" fill="var(--accent)">S set</text>
            </g>
          </g>
        </svg>
      </div>
    </div>

    <div class="eq-grid">
      <EquationCard
        :latex="'\\mathrm{CE} = \\{ (w,\\theta) : \\exists\\,(m,w^{\\prime}) \\text{ s.t. } w = u(m) + \\beta w^{\\prime},\\; w^{\\prime} \\in \\Omega \\}'"
        tag="6.1" label="Credible Equilibrium Set (CE)"
        purpose="All (value, state) pairs supportable as Nash equilibria in the repeated monetary game — the feasibility envelope before incentive constraints."
        intuition="CE is large: it includes high-inflation punishment equilibria and low-inflation Ramsey-like outcomes. Any competitive equilibrium path lies inside CE."
        :notation="'w — current continuation value; \\theta — inflation-expectation state; m — real balances chosen; w^{\\prime} — next-period value; \\beta — discount factor; \\Omega — the CE set itself (self-referential)'"
        color="var(--cyan)"
      />
      <EquationCard
        :latex="'S = \\{ (w,\\theta) \\in \\mathrm{CE} : w \\geq V_{\\rm dev}(\\theta) \\}'"
        tag="6.2" label="Sustainable Set (S)"
        purpose="The CE subset where no single-period deviation is profitable — self-enforcing equilibria where the government has no incentive to cheat."
        intuition="S ⊆ CE. The Ramsey plan is in S iff β is large enough (≈0.55 for L&S params). Below that threshold, no patient plan is self-enforcing — Rome debases."
        :highlight="true"
        :color="ramseyInS ? 'var(--recommit)' : 'var(--collapse)'"
        :notation="'V_{\\rm dev}(\\theta) — value of one-shot deviation at state \\theta; S \\subseteq CE — sustainability adds incentive compatibility on top of feasibility'"
      />
      <EquationCard
        :latex="'C^{n+1}_i = \\max_{(m,j) \\in \\mathcal{A}} \\left\\{ H_i \\cdot (w_j, \\theta_j) : w_j^{\\prime} \\in W_n \\right\\}'"
        tag="6.3" label="OHA Hyperplane Update"
        purpose="One iteration of the Outer Hyperplane Approximation: tighten each supporting halfplane by finding the action that maximises in direction H_i, subject to continuations staying inside the current approximation W_n."
        intuition="With N_g=50 directions uniformly on the unit circle, the set is approximated as the intersection of 50 halfplanes. Each iteration cuts off infeasible regions until convergence."
        color="var(--magenta)"
        :notation="'H_i — i-th unit-circle direction vector; C_i — halfplane intercept (contracts each iteration); (m,j) \\in \\mathcal{A} — action grid (8 debasement rates × 35 money levels); W_n — current outer approximation'"
      />
      <EquationCard
        :latex="'(w,\\theta) \\in W \\iff H_i \\cdot (w,\\theta) \\leq C_i \\quad \\forall\\, i = 1,\\ldots,N_g'"
        tag="6.4" label="Set Membership Test"
        purpose="A point (w,θ) is inside the approximated set W if and only if it satisfies all N_g halfplane inequalities simultaneously."
        intuition="This is what the Ramsey point (w★, θ★) is tested against to determine whether the Ramsey plan is credible. β=0.8 passes; β=0.3 fails."
        :notation="'N_g = 50 — number of hyperplane directions; W = \\bigcap_i \\{(w,\\theta): H_i\\cdot(w,\\theta) \\leq C_i\\} — convex polytope approximation'"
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
.panel-title { font-size: 12px; font-weight: 700; color: var(--muted); text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 12px; }

.warn-banner, .info-banner, .ok-banner { font-size: 12px; border-radius: var(--radius); padding: 8px 14px; margin-bottom: 14px; }
.warn-banner { background: color-mix(in srgb, var(--collapse) 12%, transparent); color: var(--collapse); border: 1px solid color-mix(in srgb, var(--collapse) 30%, transparent); }
.info-banner { background: color-mix(in srgb, var(--erosion) 10%, transparent); color: var(--erosion); border: 1px solid color-mix(in srgb, var(--erosion) 30%, transparent); }
.ok-banner   { background: color-mix(in srgb, var(--recommit) 10%, transparent); color: var(--recommit); border: 1px solid color-mix(in srgb, var(--recommit) 30%, transparent); }

.two-col { display: grid; grid-template-columns: 260px 1fr; gap: 24px; margin-bottom: 32px; align-items: start; }
.controls-panel { display: flex; flex-direction: column; gap: 12px; background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius); padding: 16px; }
.chart-col { display: flex; flex-direction: column; gap: 8px; }

.beta-switch { display: flex; gap: 0; border: 1px solid var(--border); border-radius: var(--radius); overflow: hidden; }
.beta-btn { flex: 1; background: transparent; border: none; color: var(--muted); font-size: 12px; padding: 6px 0; cursor: pointer; transition: background 0.15s, color 0.15s; }
.beta-btn.active { background: var(--accent); color: #fff; font-weight: 600; }

.toggle-label { display: flex; align-items: center; gap: 8px; font-size: 12px; color: var(--muted); cursor: pointer; }
.toggle-label input { accent-color: var(--accent); }
.legend-dot { width: 10px; height: 10px; border-radius: 2px; flex-shrink: 0; }
.ce-dot { background: var(--cyan); opacity: 0.7; }
.s-dot  { background: var(--accent); opacity: 0.8; }

.result-card { border-radius: var(--radius); padding: 10px 12px; border: 1px solid transparent; }
.result-ok   { background: color-mix(in srgb, var(--recommit) 12%, transparent); border-color: color-mix(in srgb, var(--recommit) 35%, transparent); }
.result-fail { background: color-mix(in srgb, var(--collapse) 12%, transparent); border-color: color-mix(in srgb, var(--collapse) 35%, transparent); }
.result-title { font-size: 10px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; color: var(--muted); margin-bottom: 4px; }
.result-value { font-size: 12px; font-weight: 600; }
.result-ok .result-value   { color: var(--recommit); }
.result-fail .result-value { color: var(--collapse); }
.result-sub { font-size: 11px; color: var(--muted); margin-top: 2px; }

.ls-ref { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 12px; }
.ls-title { font-size: 10px; font-weight: 700; color: var(--muted); text-transform: uppercase; letter-spacing: 0.05em; margin-bottom: 6px; }
.ls-ref p { font-size: 11px; color: var(--text); line-height: 1.55; margin: 0; }

.oha-svg { display: block; }
.eq-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 12px; }
@media (max-width: 700px) { .two-col { grid-template-columns: 1fr; } .eq-grid { grid-template-columns: 1fr; } }
</style>
