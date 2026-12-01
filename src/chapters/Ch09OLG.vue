<script setup lang="ts">
/**
 * Chapter 9: Overlapping Generations
 * Visualizations:
 *   1. Diamond OLG Phase Diagram — k_{t+1} = s(w(k_t), r(k_t)), animated dynamics (flagship)
 *   2. Dynamic Efficiency — Golden Rule vs OLG steady state, c = f(k) - δk
 */

import { ref, computed, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { useAnimation } from '@/composables/useAnimation'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ═══════════════════════════════════════════════════════════════
// PARAMETERS
// ═══════════════════════════════════════════════════════════════

const alpha = ref(0.33)
const beta  = ref(0.96)
const sigma = ref(1.5)
const delta = ref(0.08)
const k0    = ref(0.10)

// ═══════════════════════════════════════════════════════════════
// SECTION 1: PHASE DIAGRAM
// ═══════════════════════════════════════════════════════════════

function wage(k: number, a: number): number {
  return (1 - a) * Math.pow(Math.max(k, 1e-9), a)
}
function interest(k: number, a: number, d: number): number {
  return a * Math.pow(Math.max(k, 1e-9), a - 1) - d
}
function optSave(w: number, r: number, b: number, s: number): number {
  if (w <= 0) return 0
  const br = Math.pow(Math.max(b, 1e-9), -1 / s)
  const rr = Math.pow(Math.max(1 + r, 1e-9), (s - 1) / s)
  return Math.max(w / (1 + br * rr), 0)
}
function kNext(k: number, a: number, b: number, s: number, d: number): number {
  return optSave(wage(k, a), interest(k, a, d), b, s)
}

const kStar = computed(() => {
  const a = alpha.value, b = beta.value, s = sigma.value, d = delta.value
  let lo = 1e-6, hi = 5.0
  for (let i = 0; i < 60; i++) {
    const mid = (lo + hi) / 2
    if (kNext(mid, a, b, s, d) > mid) lo = mid; else hi = mid
  }
  return (lo + hi) / 2
})

const pdMargin = { top: 24, right: 24, bottom: 48, left: 56 }
const pdW = 480, pdH = 400
const pdIW = pdW - pdMargin.left - pdMargin.right
const pdIH = pdH - pdMargin.top  - pdMargin.bottom

const kMax = computed(() => Math.max(kStar.value * 2.5, 0.5))
const xSc = computed(() => d3.scaleLinear([0, kMax.value], [0, pdIW]))
const ySc = computed(() => d3.scaleLinear([0, kMax.value], [pdIH, 0]))
const xTicks = computed(() => xSc.value.ticks(5))
const yTicks = computed(() => ySc.value.ticks(5))

const kNextPath = computed(() => {
  const a = alpha.value, b = beta.value, s = sigma.value, d = delta.value
  return Array.from({ length: 121 }, (_, i) => i / 120 * kMax.value * 0.98).map((k, i) => {
    const kp = kNext(k, a, b, s, d)
    return `${i === 0 ? 'M' : 'L'}${xSc.value(k)},${ySc.value(Math.min(kp, kMax.value))}`
  }).join(' ')
})

const diagPath = computed(() =>
  `M${xSc.value(0)},${ySc.value(0)} L${xSc.value(kMax.value)},${ySc.value(kMax.value)}`
)

// Animation state managed by useAnimation
const kPath = ref<number[]>([k0.value])
const MAX_ITER = 30

const anim = useAnimation({
  maxIter: MAX_ITER,
  frameMs: 220,
  onStep: () => {
    const last = kPath.value[kPath.value.length - 1]
    const next = kNext(last, alpha.value, beta.value, sigma.value, delta.value)
    kPath.value = [...kPath.value, Math.min(next, kMax.value * 0.99)]
  },
})

onUnmounted(() => anim.reset())

function onReset() {
  anim.reset()
  kPath.value = [k0.value]
}

const cobwebPath = computed(() => {
  const pts = kPath.value
  if (pts.length < 2) return ''
  const segs: string[] = []
  for (let i = 0; i < pts.length - 1; i++) {
    const k = pts[i], kp = pts[i + 1]
    segs.push(`M${xSc.value(k)},${ySc.value(k)} L${xSc.value(k)},${ySc.value(kp)}`)
    segs.push(`L${xSc.value(kp)},${ySc.value(kp)}`)
  }
  return segs.join(' ')
})

const kStarX = computed(() => xSc.value(kStar.value))
const kStarY = computed(() => ySc.value(kStar.value))

// ═══════════════════════════════════════════════════════════════
// SECTION 2: DYNAMIC EFFICIENCY / GOLDEN RULE
// ═══════════════════════════════════════════════════════════════

const kGR = computed(() => Math.pow(alpha.value / delta.value, 1 / (1 - alpha.value)))

const grMargin = { top: 24, right: 24, bottom: 48, left: 60 }
const grW = 420, grH = 320
const grIW = grW - grMargin.left - grMargin.right
const grIH = grH - grMargin.top  - grMargin.bottom

const grKMax = computed(() => Math.max(kGR.value * 2, kStar.value * 1.5, 1.0))
const grCMax = computed(() => {
  let maxC = 0
  for (let i = 1; i <= 100; i++) {
    const k = (i / 100) * grKMax.value
    const c = Math.pow(k, alpha.value) - delta.value * k
    if (c > maxC) maxC = c
  }
  return maxC * 1.2
})

const grXSc = computed(() => d3.scaleLinear([0, grKMax.value], [0, grIW]))
const grYSc = computed(() => d3.scaleLinear([0, Math.max(grCMax.value, 0.01)], [grIH, 0]))
const grXTicks = computed(() => grXSc.value.ticks(5))
const grYTicks = computed(() => grYSc.value.ticks(5))

const grCPath = computed(() => {
  return Array.from({ length: 120 }, (_, i) => (i + 1) / 120 * grKMax.value * 0.98).map((k, i) => {
    const c = Math.pow(k, alpha.value) - delta.value * k
    return `${i === 0 ? 'M' : 'L'}${grXSc.value(k)},${grYSc.value(Math.max(c, 0))}`
  }).join(' ')
})

const cStar = computed(() => Math.max(Math.pow(kStar.value, alpha.value) - delta.value * kStar.value, 0))
const cGR   = computed(() => Math.max(Math.pow(kGR.value,   alpha.value) - delta.value * kGR.value,   0))
const isInefficient = computed(() => kStar.value > kGR.value)

const grKStarX = computed(() => grXSc.value(Math.min(kStar.value, grKMax.value * 0.99)))
const grKGRX   = computed(() => grXSc.value(Math.min(kGR.value,   grKMax.value * 0.99)))
const grCStar  = computed(() => grYSc.value(cStar.value))
const grCGR    = computed(() => grYSc.value(cGR.value))

const inefPath = computed(() => {
  if (!isInefficient.value) return ''
  const klo = kStar.value, khi = Math.min(kGR.value, grKMax.value)
  const N = 40
  const top: string[] = []
  const bot: string[] = []
  for (let i = 0; i <= N; i++) {
    const k = klo + (i / N) * (khi - klo)
    const c = Math.pow(k, alpha.value) - delta.value * k
    top.push(`${i === 0 ? 'M' : 'L'}${grXSc.value(k)},${grYSc.value(Math.max(c, 0))}`)
    bot.unshift(`${grXSc.value(k)},${grYSc.value(0)}`)
  }
  return top.join(' ') + ' L' + bot.join(' L') + ' Z'
})

// ═══════════════════════════════════════════════════════════════
// SECTION 3: FIAT MONEY & THE SEIGNIORAGE LAFFER CURVE (§9.5)
// Log utility u = ln c, endowment (w1, w2) ⇒ saving f(R) = ½(w1 − w2/R)
// ═══════════════════════════════════════════════════════════════

const w1 = ref(1.0)
const w2 = ref(0.2)
const deficit = ref(0.05)
const R0 = ref(0.6)

const fSave = (R: number) => 0.5 * (w1.value - w2.value / R)
const Rmin = computed(() => w2.value / w1.value)
const Rpeak = computed(() => Math.sqrt(w2.value / w1.value))
const dMax = computed(() => 0.5 * (Math.sqrt(w1.value) - Math.sqrt(w2.value)) ** 2)

// f(R)(1−R) = d  ⇔  w1 R² − (w1 + w2 − 2d) R + w2 = 0
const stationaryR = computed(() => {
  const b = w1.value + w2.value - 2 * deficit.value
  const disc = b * b - 4 * w1.value * w2.value
  if (disc < 0) return null
  const sq = Math.sqrt(disc)
  return { lo: (b - sq) / (2 * w1.value), hi: (b + sq) / (2 * w1.value), b, disc }
})

const lafferSeries = computed(() => {
  const pts: [number, number][] = []
  const lo = Rmin.value, N = 160
  for (let i = 0; i <= N; i++) {
    const R = lo + (1 - lo) * (i / N)
    pts.push([R, fSave(R) * (1 - R)])
  }
  return [{ name: 'seigniorage f(R)(1−R)', points: pts, color: colors.accent }]
})
const lafferMarkers = computed(() => {
  const s = stationaryR.value
  const out: PlotMarker[] = [{ x: Rpeak.value, y: dMax.value, label: 'max', color: colors.muted, r: 4 }]
  if (s) {
    out.push({ x: s.lo, y: deficit.value, label: 'R_lo', color: colors.magenta, r: 5.5 })
    out.push({ x: s.hi, y: deficit.value, label: 'R_hi', color: colors.green, r: 5.5 })
  }
  return out
})

// Law of motion (9.5.4a): f(R_t) = f(R_{t−1}) R_{t−1} + d  ⇒  R_t = w2 / (w1 − 2[f(R_{t−1})R_{t−1} + d])
function nextR(Rprev: number): number {
  const x = fSave(Rprev) * Rprev + deficit.value
  const den = w1.value - 2 * x
  return den > 0 ? w2.value / den : NaN
}
const rMapSeries = computed(() => {
  const pts: [number, number][] = []
  const lo = Rmin.value, N = 160
  for (let i = 0; i <= N; i++) {
    const R = lo + (1 - lo) * (i / N)
    const n = nextR(R)
    pts.push([R, n >= lo && n <= 1.05 ? n : NaN])
  }
  const path: [number, number][] = []
  let R = R0.value
  for (let t = 0; t < 25 && Number.isFinite(R) && R > lo && R < 1.05; t++) {
    const n = nextR(R)
    if (!Number.isFinite(n)) break
    path.push([R, R], [R, n])
    R = n
  }
  return [
    { name: 'R_t = φ(R_{t−1})', points: pts, color: colors.accent },
    { name: 'path from R_0', points: path, color: colors.cyan, width: 1.4 },
  ]
})

// ── Worked example 1: Diamond steady state with log utility
const exAlpha = ref(0.3)
const exBeta = ref(0.9)
const exDelta = ref(0.1)
const diamondSteps = computed((): ExampleStep[] => {
  const a = exAlpha.value, b = exBeta.value, d = exDelta.value
  const sRate = b / (1 + b)
  const kss = Math.pow(sRate * (1 - a), 1 / (1 - a))
  const kgr = Math.pow(a / d, 1 / (1 - a))
  const rss = a * Math.pow(kss, a - 1) - d
  return [
    { title: 'Saving rule', text: 'With $\\sigma = 1$ (log utility) the young save a constant share of the wage, whatever the return:', latex: `s_t = \\frac{\\beta}{1+\\beta}\\,w_t = \\frac{${fmt(b, 2)}}{${fmt(1 + b, 2)}}\\,w_t = ${fmt(sRate, 4)}\\,w_t` },
    { title: 'Law of motion', text: 'Substitute the competitive wage $w_t = (1-\\alpha)k_t^{\\alpha}$ into $k_{t+1} = s_t$:', latex: `k_{t+1} = ${fmt(sRate, 4)} \\times ${fmt(1 - a, 2)}\\, k_t^{${fmt(a, 2)}} = ${fmt(sRate * (1 - a), 4)}\\, k_t^{${fmt(a, 2)}}` },
    { title: 'Steady state', text: 'Set $k_{t+1} = k_t = k^*$ and solve:', latex: `k^* = \\left[\\frac{\\beta(1-\\alpha)}{1+\\beta}\\right]^{1/(1-\\alpha)} = ${fmt(sRate * (1 - a), 4)}^{\\,${fmt(1 / (1 - a), 3)}}`, result: `k^* = ${fmt(kss, 4)}` },
    { title: 'Golden Rule', text: 'Compare with the consumption-maximising capital stock:', latex: `k_{GR} = \\left(\\frac{\\alpha}{\\delta}\\right)^{1/(1-\\alpha)} = ${fmt(a / d, 3)}^{\\,${fmt(1 / (1 - a), 3)}}`, result: `k_{GR} = ${fmt(kgr, 4)}` },
    { title: 'Verdict', text: `The net return at the steady state is $r(k^*) = \\alpha k^{*\\,\\alpha-1} - \\delta = ${fmt(rss, 4)}$. ${kss > kgr ? 'It is **negative**: $k^* > k_{GR}$, so this economy over-accumulates capital and is **dynamically inefficient**.' : 'It is **positive**: $k^* < k_{GR}$, so this economy is **dynamically efficient**.'}` },
  ]
})

// ── Worked example 2: solving the Laffer quadratic
const lafferSteps = computed((): ExampleStep[] => {
  const W1 = w1.value, W2 = w2.value, d = deficit.value
  const s = stationaryR.value
  const steps: ExampleStep[] = [
    { title: 'Saving function', text: 'With $u = \\ln c$, the young choose $s$ to maximise $\\ln(w_1 - s) + \\ln(w_2 + Rs)$. The first-order condition gives', latex: `f(R) = \\tfrac12\\left(w_1 - \\frac{w_2}{R}\\right) = \\tfrac12\\left(${fmt(W1, 2)} - \\frac{${fmt(W2, 2)}}{R}\\right)` },
    { title: 'Stationary condition (9.5.5a)', text: 'Substitute into $f(R)(1-R) = d$ and multiply through by $2R$:', latex: `w_1R^2 - (w_1 + w_2 - 2d)R + w_2 = 0 \\;\\Longrightarrow\\; ${fmt(W1, 2)}R^2 - ${fmt(W1 + W2 - 2 * d, 3)}R + ${fmt(W2, 2)} = 0` },
  ]
  if (!s) {
    steps.push({ title: 'No stationary equilibrium', text: `The discriminant is negative: the deficit $d = ${fmt(d, 3)}$ exceeds the top of the Laffer curve $d_{\\max} = \\tfrac12(\\sqrt{w_1}-\\sqrt{w_2})^2 = ${fmt(dMax.value, 4)}$. No constant inflation rate can finance it.` })
    return steps
  }
  steps.push(
    { title: 'Quadratic formula', text: 'Discriminant and roots:', latex: `\\Delta = ${fmt(s.b, 3)}^2 - 4(${fmt(W1, 2)})(${fmt(W2, 2)}) = ${fmt(s.disc, 4)}, \\qquad R = \\frac{${fmt(s.b, 3)} \\pm ${fmt(Math.sqrt(s.disc), 4)}}{${fmt(2 * W1, 2)}}` },
    { title: 'Two equilibria', text: `Gross inflation is $p_{t+1}/p_t = 1/R$.`, latex: `R_{hi} = ${fmt(s.hi, 4)}\\;(\\pi = ${fmt((1 / s.hi - 1) * 100, 1)}\\%), \\qquad R_{lo} = ${fmt(s.lo, 4)}\\;(\\pi = ${fmt((1 / s.lo - 1) * 100, 1)}\\%)` },
  )
  return steps
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 9</div>
      <h1 class="ch-title">Overlapping Generations</h1>
      <p class="ch-subtitle">Diamond OLG equilibrium, savings dynamics, dynamic efficiency, golden rule</p>
    </header>

    <ChapterIntro
      overview="The overlapping generations (OLG) model places two cohorts — young workers and old retirees — in each period. Unlike the infinitely-lived representative agent, OLG economies can be dynamically inefficient: the capital stock may exceed the Golden Rule level, with everyone made better off by transferring resources from old to young. This is the theoretical foundation for Social Security and intergenerational redistribution."
      :keyIdeas="[
        'Young agents earn wage w(k_t), save s_t, and consume when old. Capital market clearing k_{t+1} = s_t gives the law of motion. The OLG steady state k* solves k = s(w(k)) — it can lie above or below the Golden Rule.',
        'The Golden Rule capital stock k_GR maximizes steady-state consumption: f\'(k_GR) = δ (or n+δ with growth). If k* > k_GR, the economy is dynamically inefficient — investing less would increase consumption for all generations.',
        'Dynamic inefficiency is possible in OLG because there is no bequest motive connecting generations. Each generation saves \'too much\' since they can\'t leave assets to future generations that they care about.',
        'Social Security (pay-as-you-go transfers from young to old) can improve welfare in a dynamically inefficient economy by effectively reducing over-saving — but in an efficient economy it crowds out capital.'
      ]"
    />

    <!-- SECTION 1: PHASE DIAGRAM -->
    <section class="section">
      <h2 class="section-title">
        Diamond OLG: Phase Diagram &amp; Capital Dynamics
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Young agents work, earn wage w(k<sub>t</sub>), and save optimally under CRRA preferences.
        Capital market clearing requires k<sub>t+1</sub> = s<sub>t</sub>. The phase diagram shows
        the law of motion — the crossing with the 45° line is the OLG steady state k*.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="U^i(c^i) = u(c_i^i) + u(c_{i+1}^i), \quad i \geq 1"
          label="9.1.1a — OLG preferences"
          tag="9.1.1a"
          description="Agent i lives for two periods: young (period i) and old (period i+1)"
          purpose="Defines lifetime utility for generation i: they care only about consumption when young and when old."
          intuition="The two-period structure is what makes OLG different from the Ramsey model. Agents don't care about future generations' welfare (no bequest motive), so they save 'just enough' for their own retirement — potentially too much from a social standpoint."
          notation="U^i — lifetime utility of generation i; c_i^i — consumption when young; c_{i+1}^i — consumption when old; u(·) — period utility function"
        />
        <EquationCard
          latex="c_i^i + \frac{m_i^i}{p_i} \leq y_i^i \qquad c_{i+1}^i \leq \frac{m_i^i}{p_{i+1}} + y_{i+1}^i"
          label="9.4.1–9.4.2 — OLG budget with money"
          tag="9.4.1"
          description="Young saves in currency; old decumulates — fiat money valued in OLG when r < n"
          :color="colors.cyan"
          purpose="The young save by holding money; the old redeem money for goods. Money is the only store of value."
          intuition="Money has value in OLG because the young are willing to hold it in exchange for goods from the old next period. This works as an equilibrium because the chain never ends — but there is also an equilibrium where money has no value (sunspot)."
          notation="m_i^i — money held by generation i when young; p_i — price level; y_i^i — young-period endowment; y_{i+1}^i — old-period endowment"
        />
        <EquationCard
          latex="f(R)(1-R) = d"
          label="9.5.5a — Seigniorage Laffer curve"
          tag="9.5.5a"
          description="Steady-state deficit d financed by inflation tax; two solutions R_lo < 1 < R_hi"
          :highlight="true"
          :color="colors.yellow"
          purpose="Relates government revenue from money creation to the inflation rate — a Laffer curve with a revenue-maximizing peak."
          intuition="Higher inflation reduces real money demand f(R), so even though each unit is taxed more, there are fewer units. Revenue first rises then falls with inflation. The peak gives the maximum feasible seigniorage."
          notation="f(R) — real money demand as function of gross inflation R; d — government deficit; R — gross inflation rate (R = 1+π)"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          :latex="'s_t = \\dfrac{w_t}{1 + \\beta^{-1/\\sigma}(1+r_{t+1})^{(\\sigma-1)/\\sigma}}'"
          label="Optimal saving (Euler)"
          purpose="Gives the closed-form saving rate when preferences are CRRA and factor prices follow from Cobb-Douglas production."
          intuition="The saving rate s_t = w_t/(1 + β^{-1/σ}(1+r_{t+1})^{(σ-1)/σ}) depends on the expected return r_{t+1} in a way controlled by σ. When σ = 1 (log utility), the denominator simplifies to 1+1/β — a constant saving rate."
          notation="s_t — savings of generation t; w_t — wage income when young; β — discount factor; σ — CRRA coefficient; r_{t+1} — return to capital when old"
        />
        <EquationCard
          :latex="'k_{t+1} = s\\bigl(w(k_t),\\, r(k_t)\\bigr)'"
          label="Law of motion"
          :highlight="true"
          :color="colors.accent"
          purpose="Closes the OLG model: all saving by the young becomes next period's capital stock."
          intuition="Because the old dissave completely and there is no other asset, capital equals the savings of the young. This simple equation contains the entire dynamics of the model — given k_t, wages and returns are determined, saving follows, and k_{t+1} is pinned down."
          notation="k_{t+1} — capital per worker next period; s(·,·) — saving function; w(k_t) — competitive wage; r(k_t) — competitive return"
        />
        <EquationCard
          :latex="'w(k)=(1-\\alpha)k^\\alpha,\\quad r(k)=\\alpha k^{\\alpha-1}-\\delta'"
          label="Factor prices"
          :color="colors.cyan"
          purpose="Gives the competitive wage and net return on capital that link the young's saving decision to the inherited capital stock."
          intuition="Firms pay each factor its marginal product of f(k) = k^α. A higher k_t raises the wage, so the young earn and save more, but lowers the return they will receive, which is the feedback that bends the law of motion k_{t+1} = s(w(k_t), r(k_t)). The wage is labour's share (1 − α) of output and goes entirely to the young; capital income goes to the old who own k_t. Raising α shifts income toward the old and lowers the wage, which cuts saving and the steady-state k*."
          notation="w(k) — wage per worker (marginal product of labour); r(k) — rental rate of capital net of depreciation; k — capital per worker; \alpha — capital share; \delta — depreciation rate"
        />
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="alpha" :min="0.20" :max="0.50" :step="0.01" label="\alpha" />
          <SliderControl v-model="beta"  :min="0.80" :max="0.99" :step="0.01" label="\beta" />
          <SliderControl v-model="sigma" :min="0.50" :max="4.00" :step="0.10" label="\sigma" />
          <SliderControl v-model="delta" :min="0.02" :max="0.15" :step="0.01" label="\delta" />
          <SliderControl v-model="k0"   :min="0.01" :max="1.00" :step="0.01" label="k_0" />
        </div>
        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">Steady-state k*</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ kStar.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">w(k*)</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ wage(kStar, alpha).toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">r(k*)</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ interest(kStar, alpha, delta).toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Step</div>
            <div class="stat-val" :style="{ color: colors.muted }">{{ anim.iter.value }} / {{ MAX_ITER }}</div>
          </div>
        </div>
      </div>

      <StepAnimator
        :state="anim.state.value"
        :iter="anim.iter.value"
        :max-iter="MAX_ITER"
        @play="anim.play"
        @pause="anim.pause"
        @step="anim.step"
        @reset="onReset"
      />

      <div class="chart-center">
        <svg viewBox="0 0 480 400" style="width:100%;height:auto;overflow:visible">
          <g :transform="`translate(${pdMargin.left},${pdMargin.top})`">
            <line v-for="t in xTicks" :key="'gx'+t" :x1="xSc(t)" y1="0" :x2="xSc(t)" :y2="pdIH" stroke="#333" stroke-width="0.5" />
            <line v-for="t in yTicks" :key="'gy'+t" x1="0" :y1="ySc(t)" :x2="pdIW" :y2="ySc(t)" stroke="#333" stroke-width="0.5" />
            <path :d="diagPath" fill="none" :stroke="colors.muted" stroke-width="1.5" stroke-dasharray="6,4" />
            <path :d="kNextPath" fill="none" :stroke="colors.accent" stroke-width="2.5" />
            <path :d="cobwebPath" fill="none" :stroke="colors.cyan" stroke-width="1.5" stroke-opacity="0.85" />
            <circle :cx="kStarX" :cy="kStarY" r="7" :fill="colors.yellow" stroke="#0d0d0d" stroke-width="1.5" />
            <text :x="kStarX + 10" :y="kStarY - 8" fill="#e0e0e0" font-size="12" font-family="monospace">k* = {{ kStar.toFixed(3) }}</text>
            <circle v-if="kPath.length > 0" :cx="xSc(kPath[0])" :cy="ySc(kPath[0])" r="5" :fill="colors.magenta" stroke="#0d0d0d" stroke-width="1" />
            <line x1="0" :y1="pdIH" :x2="pdIW" :y2="pdIH" stroke="#888" stroke-width="1.5" />
            <line x1="0" y1="0" x2="0" :y2="pdIH" stroke="#888" stroke-width="1.5" />
            <g v-for="t in xTicks" :key="'xl'+t" :transform="`translate(${xSc(t)},${pdIH})`">
              <line y2="5" stroke="#888" />
              <text y="18" text-anchor="middle" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <g v-for="t in yTicks" :key="'yl'+t" :transform="`translate(0,${ySc(t)})`">
              <line x2="-5" stroke="#888" />
              <text x="-10" dy="4" text-anchor="end" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <text :x="pdIW/2" :y="pdIH+40" text-anchor="middle" fill="#bbb" font-size="13">k_t (current capital)</text>
            <text :x="-42" :y="pdIH/2" text-anchor="middle" fill="#bbb" font-size="13" :transform="`rotate(-90,-42,${pdIH/2})`">k_{t+1}</text>
            <g transform="translate(10,8)">
              <line x1="0" y1="8" x2="22" y2="8" :stroke="colors.accent" stroke-width="2.5" />
              <text x="26" y="12" fill="#bbb" font-size="11">k' = s(w(k), r(k))</text>
              <line x1="0" y1="24" x2="22" y2="24" :stroke="colors.muted" stroke-width="1.5" stroke-dasharray="6,4" />
              <text x="26" y="28" fill="#bbb" font-size="11">45° line</text>
              <line x1="0" y1="40" x2="22" y2="40" :stroke="colors.cyan" stroke-width="1.5" />
              <text x="26" y="44" fill="#bbb" font-size="11">Cobweb dynamics</text>
            </g>
          </g>
        </svg>
      </div>
    </section>

    <!-- SECTION 2: DYNAMIC EFFICIENCY -->
    <section class="section">
      <h2 class="section-title">Dynamic Efficiency &amp; the Golden Rule</h2>
      <p class="section-desc">
        The Golden Rule maximises steady-state consumption c = f(k) − δk, giving k<sub>GR</sub> = (α/δ)<sup>1/(1−α)</sup>.
        If k* &gt; k<sub>GR</sub> the OLG economy is dynamically inefficient. The shaded region shows the
        consumption gain available through Pareto-improving intergenerational transfers.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="\frac{u'(c_{i+1}^i)}{u'(c_i^i)} = \alpha_i"
          label="9.2.5b — Offer curve condition"
          tag="9.2.5b"
          description="Optimal trade-off between young and old consumption; traces the offer curve"
          purpose="The young household's first-order condition; together with the budget line (9.2.5a), varying α_i traces out the offer curve e(c_i^i, c_{i+1}^i) = 0."
          intuition="Preferences u(c_i^i) + u(c_{i+1}^i) have no discounting, so the household equates the ratio of marginal utilities to the relative price α_i of old-age consumption. At α_i = 1 it consumes equally in both periods, as in the high-interest-rate equilibrium H with c = 0.5. Autarky (equilibrium L) needs α = u'(ε)/u'(1 − ε) > 1: the gross interest rate 1/α must fall below 1 to kill all trade. Each α_i is the slope of a budget line through the endowment point, and the tangency it picks out is one point on the offer curve."
          notation="u'(c_{i+1}^i) — marginal utility of the generation born at i when old; u'(c_i^i) — marginal utility of that generation when young; \alpha_i — q⁰ᵢ₊₁/q⁰ᵢ, price of a time i+1 good in time i goods (reciprocal of the gross one-period interest rate)"
          :color="colors.muted"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          :latex="'c = k^\\alpha - \\delta k'"
          label="Steady-state consumption"
          purpose="Steady-state aggregate consumption per worker: output minus the investment needed to replace depreciated capital, with no population growth."
          intuition="In a steady state the capital stock is constant, so gross investment only covers depreciation δk and everything else is eaten by the young and the old together. Consumption is hump-shaped in k: it rises while the marginal product αk^{α−1} exceeds δ and falls after that. This is the orange curve in the chart, and the competitive k* is the cyan marker on it."
          notation="c — steady-state consumption per worker (young plus old); k — steady-state capital per worker; \alpha — capital share; \delta — depreciation rate"
        />
        <EquationCard
          :latex="'k_{GR} = \\left(\\frac{\\alpha}{\\delta}\\right)^{\\!1/(1-\\alpha)}'"
          label="Golden Rule"
          :highlight="true"
          :color="colors.yellow"
          purpose="The capital stock that maximises steady-state consumption, found by setting dc/dk = αk^{α−1} − δ = 0."
          intuition="At k_GR the net return on capital r(k) = αk^{α−1} − δ equals the population growth rate, which is zero here. It depends only on technology (α, δ), not on preferences: β and σ move the competitive k* but leave k_GR where it is. A higher α raises k_GR and a higher δ lowers it."
          notation="k_{GR} — Golden Rule capital per worker; \alpha — capital share; \delta — depreciation rate"
        />
        <EquationCard
          :latex="'k^* > k_{GR} \\Rightarrow \\text{Inefficient}'"
          label="Efficiency test"
          :color="isInefficient ? colors.magenta : colors.green"
          purpose="Diamond's (1965) test for dynamic inefficiency: a competitive steady state with more capital than the Golden Rule is Pareto-inefficient."
          intuition="k* > k_GR is the same as r(k*) < 0: the return on capital is below the economy's growth rate. Cutting capital toward k_GR then frees resources that raise consumption at every date, including for the current old, so everyone gains. Unbacked government debt or fiat money can deliver that transfer, which is why chapter 9 finds valued currency only in low-interest-rate economies. This matches the Balasko-Shell criterion (9.7.18): with a constant negative net rate, the sum of compounded gross interest rates stays finite, so the allocation is not optimal."
          notation="k^* — competitive steady-state capital per worker; k_{GR} — Golden Rule capital per worker"
        />
      </div>

      <div class="chart-center" style="display:flex;gap:32px;align-items:flex-start;flex-wrap:wrap">
        <svg viewBox="0 0 420 320" style="width:100%;height:auto;overflow:visible">
          <g :transform="`translate(${grMargin.left},${grMargin.top})`">
            <line v-for="t in grXTicks" :key="'grx'+t" :x1="grXSc(t)" y1="0" :x2="grXSc(t)" :y2="grIH" stroke="#333" stroke-width="0.5" />
            <line v-for="t in grYTicks" :key="'gry'+t" x1="0" :y1="grYSc(t)" :x2="grIW" :y2="grYSc(t)" stroke="#333" stroke-width="0.5" />
            <path :d="inefPath" fill="#f59e42" fill-opacity="0.18" />
            <path :d="grCPath" fill="none" :stroke="colors.accent" stroke-width="2.5" />
            <line v-if="grKStarX < grIW * 1.02" :x1="grKStarX" y1="0" :x2="grKStarX" :y2="grIH" :stroke="colors.cyan" stroke-width="1.5" stroke-dasharray="5,3" />
            <circle v-if="grKStarX < grIW * 1.02" :cx="grKStarX" :cy="grCStar" r="6" :fill="colors.cyan" stroke="#0d0d0d" stroke-width="1.5" />
            <line v-if="grKGRX < grIW * 1.02" :x1="grKGRX" y1="0" :x2="grKGRX" :y2="grIH" :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="5,3" />
            <circle v-if="grKGRX < grIW * 1.02" :cx="grKGRX" :cy="grCGR" r="6" :fill="colors.yellow" stroke="#0d0d0d" stroke-width="1.5" />
            <line x1="0" :y1="grIH" :x2="grIW" :y2="grIH" stroke="#888" stroke-width="1.5" />
            <line x1="0" y1="0" x2="0" :y2="grIH" stroke="#888" stroke-width="1.5" />
            <g v-for="t in grXTicks" :key="'grxl'+t" :transform="`translate(${grXSc(t)},${grIH})`">
              <line y2="5" stroke="#888" />
              <text y="18" text-anchor="middle" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <g v-for="t in grYTicks" :key="'gryl'+t" :transform="`translate(0,${grYSc(t)})`">
              <line x2="-5" stroke="#888" />
              <text x="-10" dy="4" text-anchor="end" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <text :x="grIW/2" :y="grIH+40" text-anchor="middle" fill="#bbb" font-size="13">k (capital)</text>
            <text :x="-40" :y="grIH/2" text-anchor="middle" fill="#bbb" font-size="13" :transform="`rotate(-90,-40,${grIH/2})`">c = f(k) − δk</text>
            <g :transform="`translate(${grIW - 130}, 8)`">
              <circle cx="8" cy="8" r="5" :fill="colors.cyan" />
              <text x="18" y="12" fill="#bbb" font-size="10">k* = {{ kStar.toFixed(3) }}</text>
              <circle cx="8" cy="24" r="5" :fill="colors.yellow" />
              <text x="18" y="28" fill="#bbb" font-size="10">k_GR = {{ kGR.toFixed(3) }}</text>
            </g>
          </g>
        </svg>

        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">k*</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ kStar.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">k_GR</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ kGR.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">c* (OLG SS)</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ cStar.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">c_GR (Golden Rule)</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ cGR.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Efficiency</div>
            <div class="stat-val" :style="{ color: isInefficient ? colors.magenta : colors.green }">
              {{ isInefficient ? 'INEFFICIENT' : 'EFFICIENT' }}
            </div>
          </div>
        </div>
      </div>
    </section>


    <!-- SECTION 3: SEIGNIORAGE LAFFER CURVE -->
    <section class="section">
      <h2 class="section-title">Fiat Money &amp; the Seigniorage Laffer Curve <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        In the Samuelson economy of §9.5 the government finances a real deficit d by printing money. With log utility the young
        save f(R) = ½(w<sub>1</sub> − w<sub>2</sub>/R) in currency, where R = p<sub>t</sub>/p<sub>t+1</sub> is the return on money.
        Stationary equilibria solve f(R)(1 − R) = d, so there are two of them; the law of motion (9.5.4a) shows which one is stable.
      </p>
      <div class="eq-row">
        <EquationCard :latex="'f(R_t) = f(R_{t-1})R_{t-1} + d'" label="9.5.4a — Law of motion for real balances" tag="9.5.4a"
          purpose="Real saving today equals last period's real balances times their return, plus newly printed money that finances the deficit."
          intuition="Solve it for R_t given R_{t−1} and you get a one-dimensional map φ. Its fixed points are the stationary equilibria. Near R_hi the map is steeper than 45°, so paths starting close to R_hi drift away from it toward the high-inflation R_lo."
          notation="f(R) — real money demand (saving); R_t — gross return on currency p_t/p_{t+1}; d — real deficit" />
        <EquationCard :latex="'d_{\\max} = \\tfrac12\\bigl(\\sqrt{w_1}-\\sqrt{w_2}\\bigr)^2 \\;\\text{at}\\; R = \\sqrt{w_2/w_1}'" label="Peak of the Laffer curve (log utility)" :color="colors.yellow"
          purpose="The largest deficit that any stationary inflation rate can finance."
          intuition="Differentiate ½(w₁ − w₂/R)(1 − R) with respect to R and set the result to zero. If the deficit is above the peak, no constant inflation rate can finance it."
          notation="w_1, w_2 — endowments when young and old; R — return on currency" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="w1" :min="0.5" :max="2" :step="0.05" label="w_1" />
          <SliderControl v-model="w2" :min="0.02" :max="0.45" :step="0.01" label="w_2" />
          <SliderControl v-model="deficit" :min="0" :max="0.3" :step="0.005" label="d" />
          <SliderControl v-model="R0" :min="0.05" :max="1" :step="0.01" label="R_0" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">d_max (peak seigniorage)</div><div class="stat-val" :style="{ color: colors.yellow }">{{ fmt(dMax, 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">R_hi (low inflation)</div><div class="stat-val" :style="{ color: colors.green }">{{ stationaryR ? fmt(stationaryR.hi, 4) : 'none' }}</div></div>
          <div class="stat-card"><div class="stat-label">R_lo (high inflation)</div><div class="stat-val" :style="{ color: colors.magenta }">{{ stationaryR ? fmt(stationaryR.lo, 4) : 'none' }}</div></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="lafferSeries" :markers="lafferMarkers" :hlines="[{ value: deficit, label: 'd', color: colors.cyan }]"
          x-label="R = p_t / p_{t+1} (return on money)" y-label="real seigniorage"
          title="Laffer curve f(R)(1 − R)" :x-domain="[Rmin, 1]" legend="none" />
        <PlotXY :series="rMapSeries" diagonal :x-domain="[Rmin, 1]" :y-domain="[Rmin, 1]"
          :markers="stationaryR ? [{ x: stationaryR.lo, y: stationaryR.lo, label: 'R_lo (stable)', color: colors.magenta }, { x: stationaryR.hi, y: stationaryR.hi, label: 'R_hi (unstable)', color: colors.green }] : []"
          x-label="R_{t−1}" y-label="R_t" title="Dynamics (9.5.4a)" legend="bottom-right" />
      </div>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Diamond steady state with log utility" reference="§9.1–9.3"
        problem="Young agents have $u(c) = \ln c$, technology is Cobb-Douglas $f(k) = k^{\alpha}$, and capital depreciates at rate $\delta$. Find the competitive steady state $k^*$, compare it with the Golden Rule, and decide whether the economy is dynamically efficient. Move the sliders to redo the calculation."
        :steps="diamondSteps"
        conclusion="Preferences ($\beta$) move $k^*$, but the Golden Rule depends only on technology ($\alpha, \delta$). A model period is a whole generation (about 30 years), so depreciation is nearly complete. Set $\delta = 1$: then $k_{GR} = \alpha^{1/(1-\alpha)}$ and the economy is inefficient exactly when $\beta(1-\alpha)/(1+\beta) > \alpha$, i.e. $\beta > \alpha/(1-2\alpha)$. For $\alpha = 0.3$ that threshold is $\beta > 0.75$.">
        <SliderControl v-model="exAlpha" :min="0.2" :max="0.5" :step="0.01" label="\alpha" />
        <SliderControl v-model="exBeta" :min="0.5" :max="0.99" :step="0.01" label="\beta" />
        <SliderControl v-model="exDelta" :min="0.02" :max="1" :step="0.01" label="\delta" />
      </WorkedExample>
      <WorkedExample title="Which inflation rates finance the deficit?" reference="§9.5"
        problem="Using the endowments and deficit set by the sliders in the Laffer-curve section above, find the stationary returns on currency that solve $f(R)(1-R) = d$."
        :steps="lafferSteps"
        conclusion="The same deficit can be financed at a low inflation rate or a high one. Only $R_{lo}$ is stable under the law of motion (9.5.4a). Most initial price levels lead the economy to the high-inflation, low-real-balance equilibrium, which is the 'wrong side' of the Laffer curve." />
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="9.A" title="Steady-state capital" difficulty="easy"
        prompt="In the Diamond model with log utility, $\alpha = 0.3$ and $\beta = 0.9$, compute the steady-state capital stock $k^* = [\beta(1-\alpha)/(1+\beta)]^{1/(1-\alpha)}$."
        :answer="Math.pow(0.9 * 0.7 / 1.9, 1 / 0.7)" answer-label="$k^* =$"
        :hints="['First compute $\\beta(1-\\alpha)/(1+\\beta) = 0.63/1.9$.', 'Raise the result to the power $1/0.7 \\approx 1.4286$.']"
        :solution="['$\\beta(1-\\alpha)/(1+\\beta) = 0.63/1.9 = 0.33158$.', '$k^* = 0.33158^{1.4286} = e^{1.4286 \\ln 0.33158} = e^{-1.5774} \\approx 0.2065$.']" />
      <ExerciseCard number="9.B" title="Golden Rule capital" difficulty="easy"
        prompt="With $\alpha = 1/3$ and $\delta = 0.1$ and no population growth, compute the Golden Rule capital stock $k_{GR}$ that maximises $c = k^{\alpha} - \delta k$."
        :answer="Math.pow((1 / 3) / 0.1, 1.5)" answer-label="$k_{GR} =$"
        :hints="['Set $dc/dk = \\alpha k^{\\alpha-1} - \\delta = 0$.', '$k_{GR} = (\\alpha/\\delta)^{1/(1-\\alpha)} = (10/3)^{3/2}$.']"
        :solution="['The first-order condition $\\alpha k^{\\alpha - 1} = \\delta$ gives $k_{GR} = (\\alpha/\\delta)^{1/(1-\\alpha)}$.', '$(1/3)/0.1 = 3.3333$ and $1/(1-1/3) = 1.5$, so $k_{GR} = 3.3333^{1.5} \\approx 6.086$.']" />
      <ExerciseCard number="9.C" title="The low-inflation equilibrium" difficulty="medium" reference="eq. 9.5.5a"
        prompt="Log utility, endowments $w_1 = 1$, $w_2 = 0.2$, deficit $d = 0.05$. Compute the **larger** stationary return on currency $R_{hi}$ solving $f(R)(1 - R) = d$ with $f(R) = \tfrac12(w_1 - w_2/R)$."
        :answer="(1.1 + Math.sqrt(0.41)) / 2" answer-label="$R_{hi} =$"
        :hints="['Multiply by $2R$: $w_1R^2 - (w_1 + w_2 - 2d)R + w_2 = 0$.', 'That is $R^2 - 1.1R + 0.2 = 0$.']"
        :solution="['The quadratic is $R^2 - 1.1R + 0.2 = 0$, with discriminant $1.21 - 0.8 = 0.41$.', '$R_{hi} = (1.1 + \\sqrt{0.41})/2 = (1.1 + 0.6403)/2 \\approx 0.8702$, which is an inflation rate of $1/0.8702 - 1 \\approx 14.9\\%$. The other root is $R_{lo} \\approx 0.2298$.']" />
      <ExerciseCard number="9.D" title="Maximum seigniorage" difficulty="medium"
        prompt="Same economy ($w_1 = 1$, $w_2 = 0.2$). What is the largest deficit $d_{\max}$ that a stationary inflation rate can finance?"
        :answer="0.5 * Math.pow(1 - Math.sqrt(0.2), 2)" answer-label="$d_{\max} =$"
        :hints="['Maximise $\\tfrac12(w_1 - w_2/R)(1-R)$ over $R$. The derivative vanishes at $R^2 = w_2/w_1$.']"
        :solution="['$\\frac{d}{dR}\\,\\tfrac12(w_1 - w_1R - w_2/R + w_2) = \\tfrac12(-w_1 + w_2/R^2) = 0$ gives $R^* = \\sqrt{w_2/w_1} = 0.4472$.', 'Then $d_{\\max} = \\tfrac12(\\sqrt{w_1} - \\sqrt{w_2})^2 = \\tfrac12(1 - 0.4472)^2 \\approx 0.1528$.']" />
      <ExerciseCard number="9.E" title="Diagnosing dynamic inefficiency" difficulty="easy"
        prompt="A competitive OLG steady state with zero population growth has net marginal product of capital $f'(k^*) - \delta = -0.01$. Which statement is correct?"
        :choices="['The economy is dynamically efficient because consumption is positive.', 'Lowering the capital stock permanently can raise consumption at every date, so the allocation is Pareto-inefficient.', 'Only the initial old can gain from reducing capital.', 'Fiat money can never be valued in this economy.']"
        :correct-choice="1"
        :solution="['A negative net return means $k^* > k_{GR}$: the economy sits on the downward-sloping part of $c = f(k) - \\delta k$.', 'Cutting $k$ toward $k_{GR}$ frees resources at the transition date and raises steady-state consumption afterwards, so every generation can gain. This is also the situation in which valued fiat money or unbacked debt can exist (option D is wrong).']" />
    </section>

  <EquationDrawer :chapter="9" />
  </div>
</template>

<style scoped>
.ch-header { margin-bottom: 40px; }
.ch-num { color: #666; font-size: 13px; margin-bottom: 6px; }
.ch-title { font-size: 28px; font-weight: 700; color: #e0e0e0; margin: 0 0 8px; }
.ch-subtitle { color: #888; font-size: 15px; margin: 0; }
.section { margin-bottom: 56px; }
.section-title { font-size: 18px; font-weight: 600; color: #ccc; margin-bottom: 10px; display: flex; align-items: center; gap: 12px; flex-wrap: wrap; }
.section-badge { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; }
.section-desc { color: #888; font-size: 14px; line-height: 1.6; margin-bottom: 20px; max-width: 760px; }
.eq-row { display: flex; gap: 12px; flex-wrap: wrap; margin-bottom: 20px; }
.eq-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); gap: 12px; margin-bottom: 16px; }
.controls-row { display: flex; gap: 32px; align-items: flex-start; margin-bottom: 20px; flex-wrap: wrap; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; min-width: 280px; }
.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 200px; }
.stat-card { background: #111; border: 1px solid #222; border-radius: 8px; padding: 10px 14px; }
.stat-label { font-size: 11px; color: #666; margin-bottom: 4px; }
.stat-val { font-size: 18px; font-family: monospace; font-weight: 600; }
.chart-center { display: flex; justify-content: center; margin-top: 16px; }
.mono { font-family: monospace; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
</style>