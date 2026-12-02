<script setup lang="ts">
// Chapter 21: Incentives and Insurance
// Principal-Agent with moral hazard, Thomas-Worrall limited commitment insurance
import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { colors } from '@/theme/anthropic'
import type { AnimationState } from '@/composables/useAnimation'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ── Section 1 Parameters ─────────────────────────────────────────────────────
const sigma = ref(2.0)   // CRRA coefficient
const pH    = ref(0.75)  // P(yH | eH)
const pL    = ref(0.35)  // P(yH | eL)
const uBar  = ref(-1.0)  // reservation utility (negative CRRA)
const gHigh = ref(0.5)   // effort cost g(eH)

// CRRA utility and inverse
function u(w: number, s: number): number {
  if (s === 1) return Math.log(Math.max(w, 1e-6))
  return Math.pow(Math.max(w, 1e-6), 1 - s) / (1 - s)
}
function uInv(val: number, s: number): number {
  if (s === 1) return Math.exp(val)
  const arg = val * (1 - s)
  if (arg <= 0) return 1e-6
  return Math.pow(arg, 1 / (1 - s))
}

// First-best: full insurance w* = uInv(ū + g(eH), σ) (constant wage)
const wStar = computed(() => uInv(uBar.value + gHigh.value, sigma.value))
const wStarUtil = computed(() => u(wStar.value, sigma.value))

// Second-best: solve IC and PC simultaneously
// IC: pH·u(wH) + (1-pH)·u(wL) - g ≥ pL·u(wH) + (1-pL)·u(wL)
//   → (pH - pL)·[u(wH) - u(wL)] ≥ g
// PC: pH·u(wH) + (1-pH)·u(wL) - g = ū  (binding at optimum)
// Minimise: pH·wH + (1-pH)·wL subject to IC (binding), PC (binding)

const secondBest = computed(() => {
  const ph = pH.value, pl = pL.value, g = gHigh.value
  const ub = uBar.value, s = sigma.value
  const dp = ph - pl
  if (dp <= 0) return { wH: wStar.value, wL: wStar.value, valid: false }

  // From IC (binding): u(wH) - u(wL) = g / dp
  // From PC (binding): ph·u(wH) + (1-ph)·u(wL) = ub + g
  // Let x = u(wH), y = u(wL):
  //   x - y = g/dp
  //   ph·x + (1-ph)·y = ub + g
  // → x = ub + g + (1-ph)·g/dp = ub + g·(1 + (1-ph)/dp)
  // → y = x - g/dp
  const uH = ub + g + (1 - ph) * g / dp
  const uL = uH - g / dp
  const wH = uInv(uH, s)
  const wL = uInv(uL, s)
  const valid = wH > 0 && wL > 0 && wH >= wL
  return { wH, wL, uH, uL, valid }
})

const incentiveRent = computed(() => {
  const sb = secondBest.value
  if (!sb.valid) return 0
  return sb.wH - sb.wL
})
const costFB = computed(() => wStar.value)
const costSB = computed(() => {
  const sb = secondBest.value
  if (!sb.valid) return wStar.value
  return pH.value * sb.wH + (1 - pH.value) * sb.wL
})

// ── Section 1: (wL, wH) contract space ───────────────────────────────────────
const S1W = 360, S1H = 300
const mg1 = { top: 20, right: 20, bottom: 44, left: 52 }

const wMax = computed(() => Math.max(wStar.value * 2.5, 3))
const xS1 = computed(() => d3.scaleLinear([0, wMax.value], [mg1.left, S1W - mg1.right]))
const yS1 = computed(() => d3.scaleLinear([0, wMax.value], [S1H - mg1.bottom, mg1.top]))

// 45-degree line (full insurance)
const diagPath = computed(() => {
  const x0 = xS1.value(0), x1 = xS1.value(wMax.value)
  const y0 = yS1.value(0), y1 = yS1.value(wMax.value)
  return `M${x0},${y0} L${x1},${y1}`
})

// IC curve: u(wH) = u(wL) + g/dp  → wH = uInv(u(wL) + g/dp, σ)
const icCurve = computed(() => {
  const dp = pH.value - pL.value, g = gHigh.value, s = sigma.value
  if (dp <= 0) return ''
  const pts = d3.range(0.05, wMax.value * 0.9, wMax.value / 80).map(wl => {
    const wh = uInv(u(wl, s) + g / dp, s)
    return [xS1.value(wl), yS1.value(wh)]
  }).filter(([, y]) => y >= mg1.top && y <= S1H - mg1.bottom)
  return pts.map(([x, y], i) => `${i === 0 ? 'M' : 'L'}${x.toFixed(1)},${y.toFixed(1)}`).join(' ')
})

// PC isoutility curve: ph·u(wH) + (1-ph)·u(wL) - g = ū
// → u(wH) = (ū + g - (1-ph)·u(wL)) / ph
const pcCurve = computed(() => {
  const ph = pH.value, g = gHigh.value, ub = uBar.value, s = sigma.value
  const pts = d3.range(0.05, wMax.value * 0.9, wMax.value / 80).map(wl => {
    const uWh = (ub + g - (1 - ph) * u(wl, s)) / ph
    if (!isFinite(uWh)) return null
    const wh = uInv(uWh, s)
    return [xS1.value(wl), yS1.value(wh)]
  }).filter((p): p is number[] => p !== null && p[1] >= mg1.top && p[1] <= S1H - mg1.bottom)
  return pts.map(([x, y], i) => `${i === 0 ? 'M' : 'L'}${x.toFixed(1)},${y.toFixed(1)}`).join(' ')
})

// First-best point
const fbX = computed(() => xS1.value(wStar.value))
const fbY = computed(() => yS1.value(wStar.value))

// Second-best point
const sbX = computed(() => secondBest.value.valid ? xS1.value(secondBest.value.wL) : fbX.value)
const sbY = computed(() => secondBest.value.valid ? yS1.value(secondBest.value.wH) : fbY.value)

const xTicks1 = computed(() =>
  d3.ticks(0, wMax.value, 5).map(v => ({ v: v.toFixed(1), x: xS1.value(v), y: S1H - mg1.bottom })))
const yTicks1 = computed(() =>
  d3.ticks(0, wMax.value, 5).map(v => ({ v: v.toFixed(1), x: mg1.left, y: yS1.value(v) })))

// ── Section 2 Parameters ─────────────────────────────────────────────────────
const beta2  = ref(0.85)
const yLow   = ref(0.5)
const yHigh  = ref(1.5)
const uOut   = ref(-1.2)  // outside option (autarky utility per period)

// Thomas-Worrall: simulate 50 periods
// Agent utility: log income (s=1 for simplicity in simulation)
// Promised value w_t evolves according to limited commitment
// At each t, if current promise can't be kept → adjust to outside option
const SIM_T = 50

// Inline Mulberry32 seeded RNG (seed=42, fixed sequence)
function makeMulberry32(seed: number) {
  let s = seed
  return function (): number {
    s = (s + 0x6d2b79f5) | 0
    let t = Math.imul(s ^ (s >>> 15), 1 | s)
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

const yPath = computed(() => {
  // Markov: P(yH|yH)=0.7, P(yL|yL)=0.7 — fixed seed so path is deterministic
  const rng = makeMulberry32(42)
  const path: number[] = []
  let state = 0 // 0=low, 1=high
  for (let t = 0; t < SIM_T; t++) {
    path.push(state === 1 ? yHigh.value : yLow.value)
    state = rng() < 0.7 ? state : 1 - state
  }
  return path
})

const wPath = computed(() => {
  const path: number[] = []
  const yl = yLow.value, yh = yHigh.value, b = beta2.value, uo = uOut.value
  const autarkyV = uo / (1 - b) // autarky continuation value
  // Full commitment first-best: constant consumption = (pL·yL + pH·yH)
  const yMean = 0.3 * yl + 0.7 * yh
  const wFB = Math.log(Math.max(yMean, 1e-6)) / (1 - b)

  let w = wFB
  let adjusted: boolean[] = []
  for (let t = 0; t < SIM_T; t++) {
    const yt = yPath.value[t]
    // Agent's autarky value this period = log(yt)/(1-β)  (static — simplified Thomas-Worrall)
    const autarkyNow = Math.log(Math.max(yt, 1e-6)) / (1 - b)
    // If promised value < autarky, agent defects → reset to autarky
    const wasAdjusted = w < autarkyNow
    if (wasAdjusted) w = autarkyNow
    adjusted.push(wasAdjusted)
    // Amnesia: w doesn't drift; stays within [autarkyV, wFB]
    w = Math.max(autarkyV, Math.min(wFB, w))
    path.push(w)
    // Next period: small mean-reversion toward wFB (simplified)
    w = 0.95 * w + 0.05 * wFB
  }
  return { w: path, adjusted }
})

// Animation for Section 2
const simIter = ref(0)
const simRunning = ref(false)
let simTimer: ReturnType<typeof setInterval> | null = null

const simState = computed<AnimationState>(() =>
  simIter.value === 0 ? 'idle'
  : simRunning.value ? 'playing'
  : simIter.value >= SIM_T ? 'done'
  : 'paused')

function simStep() {
  if (simIter.value < SIM_T) simIter.value++
  else stopSim()
}
function startSim() {
  if (simRunning.value) return
  simRunning.value = true
  simTimer = setInterval(simStep, 120)
}
function stopSim() {
  simRunning.value = false
  if (simTimer) { clearInterval(simTimer); simTimer = null }
}
function resetSim() { stopSim(); simIter.value = 0 }
watch([beta2, yLow, yHigh, uOut], resetSim)
onUnmounted(stopSim)

// Section 2 chart
const S2W = 520, S2H = 240
const mg2 = { top: 20, right: 20, bottom: 40, left: 60 }

const visT = computed(() => Math.max(1, simIter.value))
const visW = computed(() => wPath.value.w.slice(0, visT.value))
const visY = computed(() => yPath.value.slice(0, visT.value))

const yExtW = computed(() => {
  const vals = wPath.value.w
  const lo = Math.min(...vals)
  const hi = Math.max(...vals)
  const pad = (hi - lo) * 0.12
  return { lo: lo - pad, hi: hi + pad }
})
const xS2 = computed(() => d3.scaleLinear([0, SIM_T - 1], [mg2.left, S2W - mg2.right]))
const yS2 = computed(() => d3.scaleLinear([yExtW.value.lo, yExtW.value.hi], [S2H - mg2.bottom, mg2.top]))

const wSvgPath = computed(() => {
  if (!visW.value.length) return ''
  return visW.value.map((v, i) =>
    `${i === 0 ? 'M' : 'L'}${xS2.value(i).toFixed(1)},${yS2.value(v).toFixed(1)}`).join(' ')
})

// Income bars (scaled to w chart range for visual overlay)
const incomeScale = computed(() => {
  const ext = yExtW.value
  return d3.scaleLinear([yLow.value, yHigh.value], [ext.lo + (ext.hi - ext.lo) * 0.05, ext.lo + (ext.hi - ext.lo) * 0.3])
})

const xTicks2 = computed(() =>
  d3.ticks(0, SIM_T - 1, 8).map(v => ({ v: Math.round(v), x: xS2.value(v), y: S2H - mg2.bottom })))
const yTicks2 = computed(() =>
  d3.ticks(yExtW.value.lo, yExtW.value.hi, 5).map(v => ({ v: v.toFixed(2), x: mg2.left, y: yS2.value(v) })))

// Adjustment highlight bars: only indices where promise was adjusted, within visible range
const adjHighlights = computed(() =>
  wPath.value.adjusted
    .slice(0, visT.value)
    .map((adj, i) => ({ i, adj }))
    .filter(d => d.adj)
)

// Equations
const eqIC  = 'p_H u(w_H) + (1-p_H)u(w_L) - g(e_H) \\geq p_L u(w_H) + (1-p_L)u(w_L)'
const eqPC  = 'p_H u(w_H) + (1-p_H)u(w_L) - g(e_H) \\geq \\bar{u}'
const eqTW  = 'w_{t+1} = \\max\\bigl(w^{\\text{out}},\\; \\text{promised}(y_t)\\bigr)'
const eqSB  = '\\Delta w \\equiv w_H - w_L = u^{-1}\\!\\left(\\bar{u}+g+\\tfrac{(1-p_H)g}{\\Delta p}\\right) - u^{-1}\\!\\left(\\bar{u}+g+\\tfrac{(1-p_H)g}{\\Delta p}-\\tfrac{g}{\\Delta p}\\right)'
// Additional Ch21 equations from catalog
const eqVPool    = 'v_{\\text{pool}} = \\dfrac{1}{1-\\beta}\\,u\\!\\left(\\sum_{s=1}^S \\Pi_s \\bar{y}_s\\right)'
const eqVAut     = 'v_{\\text{aut}} = \\dfrac{1}{1-\\beta}\\sum_{s=1}^S \\Pi_s u(\\bar{y}_s)'
const eqSEConst  = 'u[f_t(h_t)] + \\beta E_t\\sum_{j=1}^{\\infty}\\beta^{j-1}u[f_{t+j}(h_{t+j})] \\geq u(y_t) + \\beta v_{\\text{aut}}'
const eqPVBell   = 'P(v) = \\max_{\\{c_s,w_s\\}}\\sum_{s=1}^S \\Pi_s\\left[(\\bar{y}_s - c_s) + \\beta P(w_s)\\right]'
const eqPKConst  = '\\sum_{s=1}^S \\Pi_s[u(c_s)+\\beta w_s] \\geq v'
const eqSEBind   = 'u(c_s)+\\beta w_s \\geq u(\\bar{y}_s)+\\beta v_{\\text{aut}}, \\quad s=1,\\ldots,S'
const eqFOCcw    = 'u^\\prime(c_s) = -P^\\prime(w_s)^{-1}'
const eqMemoAmn  = 'c = \\max\\{g_1(y),\\, g_0(v)\\}, \\quad w = \\max\\{\\ell_1(y),\\, v\\}'

// ═══════════════════════════════════════════════════════════════
// SECTION 3: THE EXACT SELF-ENFORCING CONTRACT WITH I.I.D. ENDOWMENTS (§21.3.3–21.3.6)
// S equally likely endowments ȳ_1 < … < ȳ_S, CRRA utility. With A_j = u(ȳ_j) + βv_aut:
//   w̄_j = F_j A_j + Σ_{k>j} Π_k A_k   (21.3.22b with 21.3.22a substituted), F_j = Σ_{k≤j} Π_k
//   u(c̄_j) = A_j − β w̄_j                (21.3.25)
// Contract: c_t = max{c̃, c̄_{s(t)}} (21.3.27a), s(t) = highest endowment so far.
// c̃ is set so that the planner breaks even: E Σ β^t (y_t − c_t) = 0, using Prob{s(t) ≤ j} = F_j^{t+1}.
// ═══════════════════════════════════════════════════════════════

const twBeta = ref(0.6)
const twSigma = ref(1)
const twD = ref(0.6)
const TW_S = 5
const TW_T = 30

const twU = (c: number, s: number) => (s === 1 ? Math.log(c) : Math.pow(c, 1 - s) / (1 - s))
const twUinv = (v: number, s: number) => (s === 1 ? Math.exp(v) : Math.pow(v * (1 - s), 1 / (1 - s)))

interface TWContract {
  y: number[]; P: number[]; F: number[]; A: number[]
  vaut: number; vpool: number; Ey: number
  wbar: number[]; cbar: number[]; ctil: number; k: number   // k = number of states that get the floor c̃
  fullInsurance: boolean
}

function solveTW(beta: number, sig: number, d: number): TWContract {
  const y: number[] = [], P: number[] = [], F: number[] = []
  let cum = 0
  for (let j = 0; j < TW_S; j++) { y.push(1 - d + 2 * d * j / (TW_S - 1)); P.push(1 / TW_S); cum += 1 / TW_S; F.push(Math.min(1, cum)) }
  const Ey = y.reduce((a, v, j) => a + P[j] * v, 0)
  const vaut = y.reduce((a, v, j) => a + P[j] * twU(v, sig), 0) / (1 - beta)        // (21.3.2)
  const vpool = twU(Ey, sig) / (1 - beta)                                             // (21.2.2)
  const A = y.map((v) => twU(v, sig) + beta * vaut)
  const wbar: number[] = [], cbar: number[] = []
  for (let j = 0; j < TW_S; j++) {
    let w = F[j] * A[j]
    for (let kk = j + 1; kk < TW_S; kk++) w += P[kk] * A[kk]
    wbar.push(w)
    cbar.push(twUinv(A[j] - beta * w, sig))
  }
  // Expected PV of consumption for a floor c̃: Σ_j max(c̃, c̄_j)[F_j/(1−βF_j) − F_{j−1}/(1−βF_{j−1})]
  const pvC = (ct: number) => {
    let s = 0
    for (let j = 0; j < TW_S; j++) {
      const Fj = F[j], Fm = j ? F[j - 1] : 0
      s += Math.max(ct, cbar[j]) * (Fj / (1 - beta * Fj) - Fm / (1 - beta * Fm))
    }
    return s
  }
  let lo = 0, hi = y[TW_S - 1] + 1
  for (let i = 0; i < 80; i++) { const m = 0.5 * (lo + hi); if (Ey / (1 - beta) - pvC(m) > 0) lo = m; else hi = m }
  const ctil = 0.5 * (lo + hi)
  let k = cbar.findIndex((c) => c > ctil + 1e-10)
  if (k < 0) k = TW_S
  return { y, P, F, A, vaut, vpool, Ey, wbar, cbar, ctil, k, fullInsurance: k === TW_S }
}

const twRes = computed(() => solveTW(twBeta.value, twSigma.value, twD.value))

const twStateSeries = computed((): PlotSeries[] => {
  const R = twRes.value
  const js = R.y.map((_, j) => j + 1)
  return [
    { name: 'endowment ȳ_j', points: js.map((j, i) => [j, R.y[i]] as [number, number]), color: colors.muted, kind: 'bar', opacity: 0.45 },
    { name: 'c̄_j (constraint binds)', points: js.map((j, i) => [j, R.cbar[i]] as [number, number]), color: colors.cyan, width: 2.2 },
    { name: 'c_j = max{c̃, c̄_j}', points: js.map((j, i) => [j, Math.max(R.ctil, R.cbar[i])] as [number, number]), color: colors.yellow, kind: 'scatter', r: 5 },
  ]
})
const twPathSeries = computed((): PlotSeries[] => {
  const R = twRes.value
  const cols = [colors.accent, colors.cyan, colors.magenta]
  const out: PlotSeries[] = []
  for (let h = 0; h < 3; h++) {
    const rng = makeMulberry32([29, 23, 19][h])      // fixed seeds chosen to show different record dates
    let mx = -1
    const pts: [number, number][] = [], ys: [number, number][] = []
    for (let t = 0; t < TW_T; t++) {
      const j = Math.min(TW_S - 1, Math.floor(rng() * TW_S))
      mx = Math.max(mx, j)
      pts.push([t, Math.max(R.ctil, R.cbar[mx])])                                   // (21.3.27a)
      ys.push([t, R.y[j]])
    }
    out.push({ name: `c_t household ${h + 1}`, points: pts, color: cols[h], kind: 'step', width: 2.2 })
    if (h === 0) out.push({ name: 'y_t household 1', points: ys, color: cols[h], kind: 'step', dashed: true, width: 1, opacity: 0.6 })
  }
  return out
})
const twShareAtFloor = computed(() => {
  const R = twRes.value
  return R.k === 0 ? 0 : Math.pow(R.F[R.k - 1], 11)                                  // (21.3.38a) at t = 10
})

// ── Worked example 1: computing c̄_j and c̃
const twSteps = computed((): ExampleStep[] => {
  const R = twRes.value, b = twBeta.value, sg = twSigma.value
  const S = TW_S - 1
  const jm = Math.max(1, Math.min(S - 1, R.k))   // a middle state to display
  return [
    { title: 'Autarky value (21.3.2)', text: `Five equally likely endowments from $${fmt(R.y[0], 2)}$ to $${fmt(R.y[S], 2)}$; $u$ is CRRA with $\\sigma = ${fmt(sg, 1)}$.`, latex: `v_{\\text{aut}} = \\frac{1}{1-\\beta}\\sum_s \\Pi_s u(\\bar y_s) = ${fmt(R.vaut, 4)}, \\qquad v_{\\text{pool}} = \\frac{u(E y)}{1-\\beta} = ${fmt(R.vpool, 4)}` },
    { title: 'Top state (21.3.21)', text: 'After the highest endowment, consumption is constant forever and the participation constraint binds:', latex: `u(\\bar c_S) = (1-\\beta)\\left[u(\\bar y_S) + \\beta v_{\\text{aut}}\\right] = (1-${fmt(b, 2)})\\times ${fmt(R.A[S], 4)}`, result: `\\bar c_S = ${fmt(R.cbar[S], 4)}` },
    { title: `A middle state, j = ${jm + 1} (21.3.25)`, text: 'Consumption stays at $\\bar c_j$ until a higher endowment arrives. With $A_j = u(\\bar y_j) + \\beta v_{\\text{aut}}$:', latex: `u(\\bar c_j) = \\Bigl[1 - \\beta\\sum_{k\\le j}\\Pi_k\\Bigr]A_j - \\beta\\sum_{k>j}\\Pi_k A_k = ${fmt(twU(R.cbar[jm], sg), 4)}`, result: `\\bar c_{${jm + 1}} = ${fmt(R.cbar[jm], 4)}` },
    { title: 'All states', text: `Repeating for every $j$ gives the increasing schedule $\\bar c = (${R.cbar.map((c) => fmt(c, 3)).join(',\\ ')})$, with $\\bar c_1 = \\bar y_1$.` },
    { title: 'Break-even floor', text: 'The planner breaks even when $E\\sum_t\\beta^t c_t = E y/(1-\\beta)$. Since $\\text{Prob}\\{s(t) \\le j\\} = F_j^{t+1}$, the left side equals $\\sum_j \\max(\\tilde c, \\bar c_j)\\left[\\frac{F_j}{1-\\beta F_j} - \\frac{F_{j-1}}{1-\\beta F_{j-1}}\\right]$. Bisection gives', result: `\\tilde c = ${fmt(R.ctil, 4)}` },
    { title: 'Interpretation', text: R.fullInsurance ? 'Every $\\bar c_j$ is below $\\tilde c = E y$: the participation constraints never bind and full insurance is self-enforcing.' : `States 1 to ${R.k} receive the floor $\\tilde c$; from state ${R.k + 1} up the constraint binds and the household gets $\\bar c_j$. Consumption ratchets up each time a new record endowment arrives and never falls.` },
  ]
})

// ── Worked example 2: the cross-section over time (21.3.37–21.3.38)
const twCrossSteps = computed((): ExampleStep[] => {
  const R = twRes.value, b = twBeta.value
  if (R.fullInsurance) return [{ title: 'Full insurance', text: 'With these parameters everyone consumes $E y$ forever, so the cross-section does not change. Lower $\\beta$ or raise the dispersion to see partial insurance.' }]
  const Fk = R.F[R.k - 1]
  const Ec = (t: number) => {
    let s = 0
    for (let j = 0; j < TW_S; j++) {
      const Fj = R.F[j], Fm = j ? R.F[j - 1] : 0
      s += Math.max(R.ctil, R.cbar[j]) * (Math.pow(Fj, t + 1) - Math.pow(Fm, t + 1))
    }
    return s
  }
  return [
    { title: 'Mass at the floor (21.3.38a)', text: `A household is still at $\\tilde c$ at date $t$ only if all its endowments so far were in states 1 to ${R.k}:`, latex: `\\text{Prob}\\{c_t = \\tilde c\\} = \\Bigl(\\sum_{s<k}\\Pi_s\\Bigr)^{t+1} = ${fmt(Fk, 2)}^{t+1}: \\quad t=0: ${fmt(Fk, 4)},\\quad t=5: ${fmt(Math.pow(Fk, 6), 4)},\\quad t=20: ${fmt(Math.pow(Fk, 21), 4)}` },
    { title: 'Average consumption', text: 'Using $\\text{Prob}\\{c_t \\le \\bar c_j\\} = F_j^{t+1}$ (21.3.38b):', latex: `E c_0 = ${fmt(Ec(0), 4)},\\quad E c_5 = ${fmt(Ec(5), 4)},\\quad E c_{\\infty} = \\bar c_S = ${fmt(R.cbar[TW_S - 1], 4)},\\qquad E y = ${fmt(R.Ey, 4)}` },
    { title: 'Profits over time', text: `Average consumption starts below $E y$ and ends above it, so the planner earns profits early and loses money later. Discounted at $\\beta = ${fmt(b, 2)}$ the two cancel by construction of $\\tilde c$. Equations (21.3.40)–(21.3.42) track the assets the planner accumulates early to pay for the later losses.` },
  ]
})
</script>

<template>
  <div class="ch21-wrap">

    <header class="ch-header">
      <div class="ch-num mono">Chapter 21</div>
      <h1 class="ch-title">Incentives and Insurance</h1>
      <p class="ch-subtitle">Hidden action, adverse selection, revelation principle, Thomas-Worrall self-enforcing contracts</p>
    </header>

    <ChapterIntro
      overview="Chapter 21 studies optimal contracting when one party has private information. The principal-agent problem asks how to design incentive-compatible contracts when the agent's effort or type is unobservable. Key results include the revelation principle (truth-telling can always be implemented), incentive compatibility constraints, and the trade-off between risk sharing and incentives."
      :keyIdeas="[
        'The revelation principle: any equilibrium allocation can be implemented by a direct revelation mechanism where agents truthfully report their private information. This simplifies the design problem enormously — just search over truth-telling mechanisms.',
        'Moral hazard (hidden action): the principal cannot observe effort e. The optimal contract must balance: (1) insurance (risk-averse agent should have smooth consumption) vs. (2) incentives (pay must depend on output to induce effort). Second-best contracts involve imperfect insurance.',
        'Adverse selection (hidden type): the agent knows their productivity θ before signing the contract. The principal offers a menu of contracts designed so each type self-selects correctly. High types get efficiency but low information rents; low types get distorted allocations (\'no distortion at the top\').',
        'The efficiency/rent trade-off: to prevent high types from mimicking low types, the principal must leave high types information rents. Reducing these rents requires distorting low-type allocations downward — the key tension in mechanism design.'
      ]"
    />

    <!-- ══ Section 1: Risk-Sharing vs Incentive Trade-off ═══════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Risk-Sharing vs Incentive Trade-off: The Principal-Agent Contract</h2>
      <p class="section-desc">
        The principal wants to induce high effort but cannot observe it. Full insurance (constant
        wage) destroys incentives — the agent shirks. The second-best contract sacrifices insurance
        for incentive compatibility: w_H &gt; w_L, creating an <em>incentive rent</em>.
        The IC curve shows combinations (w_L, w_H) that make high effort individually rational.
        The PC isoutility curve shows where the agent exactly meets the reservation utility.
        Their intersection is the optimal second-best contract (circle); the first-best is the
        diamond on the 45° line.
      </p>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="\sigma \text{ (CRRA)}" :min="0.5" :max="4" :step="0.1" v-model="sigma" />
          <SliderControl label="p_H \text{ (prob } y_H|e_H\text{)}" :min="0.5" :max="0.99" :step="0.01" v-model="pH" />
          <SliderControl label="p_L \text{ (prob } y_H|e_L\text{)}" :min="0.05" :max="0.45" :step="0.01" v-model="pL" />
          <SliderControl label="\bar{u} \text{ (reservation)}" :min="-3" :max="-0.1" :step="0.1" v-model="uBar" />
          <SliderControl label="g(e_H) \text{ (effort cost)}" :min="0.05" :max="1.5" :step="0.05" v-model="gHigh" />

          <div class="stat-grid">
            <div class="stat-card">
              <span class="stat-label">First-best wage w*</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ wStar.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">SB wage w_H</span>
              <span class="stat-value" :style="{color: colors.accent}">{{ secondBest.valid ? secondBest.wH.toFixed(3) : 'n/a' }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">SB wage w_L</span>
              <span class="stat-value" :style="{color: colors.yellow}">{{ secondBest.valid ? secondBest.wL.toFixed(3) : 'n/a' }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Incentive rent Δw</span>
              <span class="stat-value" :style="{color: colors.magenta}">{{ incentiveRent.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Cost FB</span>
              <span class="stat-value" :style="{color: colors.green}">{{ costFB.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Cost SB</span>
              <span class="stat-value" :style="{color: colors.muted}">{{ costSB.toFixed(3) }}</span>
            </div>
          </div>
        </div>

        <svg viewBox="0 0 360 300" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks1" :key="'gx1'+t.v"
            :x1="t.x" :y1="mg1.top" :x2="t.x" :y2="S1H-mg1.bottom"
            stroke="#1e1e1e" stroke-width="0.8" />
          <line v-for="t in yTicks1" :key="'gy1'+t.v"
            :x1="mg1.left" :y1="t.y" :x2="S1W-mg1.right" :y2="t.y"
            stroke="#1e1e1e" stroke-width="0.8" />
          <!-- 45-degree line -->
          <path :d="diagPath" stroke="#333" stroke-width="1.5" stroke-dasharray="4,3" fill="none" />
          <!-- IC curve -->
          <path :d="icCurve" :stroke="colors.cyan" stroke-width="2.5" fill="none" />
          <!-- PC isoutility curve -->
          <path :d="pcCurve" :stroke="colors.yellow" stroke-width="2" fill="none" stroke-dasharray="7,4" />
          <!-- First-best diamond on 45° -->
          <polygon
            :points="`${fbX},${fbY-9} ${fbX+9},${fbY} ${fbX},${fbY+9} ${fbX-9},${fbY}`"
            :fill="colors.cyan" opacity="0.9" />
          <!-- Second-best circle -->
          <circle v-if="secondBest.valid"
            :cx="sbX" :cy="sbY" r="8" :fill="colors.accent" opacity="0.9" />
          <!-- Dashed lines to axes for SB point -->
          <line v-if="secondBest.valid"
            :x1="sbX" :y1="sbY" :x2="sbX" :y2="S1H-mg1.bottom"
            :stroke="colors.accent" stroke-width="1" stroke-dasharray="4,3" opacity="0.5" />
          <line v-if="secondBest.valid"
            :x1="sbX" :y1="sbY" :x2="mg1.left" :y2="sbY"
            :stroke="colors.accent" stroke-width="1" stroke-dasharray="4,3" opacity="0.5" />
          <!-- Axes -->
          <line :x1="mg1.left" :y1="S1H-mg1.bottom" :x2="S1W-mg1.right" :y2="S1H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <line :x1="mg1.left" :y1="mg1.top" :x2="mg1.left" :y2="S1H-mg1.bottom" stroke="#555" stroke-width="1.5" />
          <!-- Ticks -->
          <g v-for="t in xTicks1" :key="'tx1'+t.v">
            <text :x="t.x" :y="S1H-mg1.bottom+14" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <g v-for="t in yTicks1" :key="'ty1'+t.v">
            <text :x="mg1.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <!-- Labels -->
          <text :x="S1W/2" :y="S1H-4" text-anchor="middle" fill="#aaa" font-size="12">w_L (low-output wage)</text>
          <text :x="14" :y="S1H/2" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,14,${S1H/2})`">w_H (high-output wage)</text>
          <!-- Legend -->
          <line :x1="S1W-mg1.right-80" :y1="mg1.top+8" :x2="S1W-mg1.right-60" :y2="mg1.top+8" :stroke="colors.cyan" stroke-width="2.5" />
          <text :x="S1W-mg1.right-56" :y="mg1.top+12" fill="#aaa" font-size="10">IC binding</text>
          <line :x1="S1W-mg1.right-80" :y1="mg1.top+22" :x2="S1W-mg1.right-60" :y2="mg1.top+22"
            :stroke="colors.yellow" stroke-width="2" stroke-dasharray="7,4" />
          <text :x="S1W-mg1.right-56" :y="mg1.top+26" fill="#aaa" font-size="10">PC binding</text>
          <polygon :points="`${S1W-mg1.right-70},${mg1.top+32} ${S1W-mg1.right-62},${mg1.top+38} ${S1W-mg1.right-70},${mg1.top+44} ${S1W-mg1.right-78},${mg1.top+38}`"
            :fill="colors.cyan" font-size="10" />
          <text :x="S1W-mg1.right-56" :y="mg1.top+42" fill="#aaa" font-size="10">First-best</text>
          <circle :cx="S1W-mg1.right-70" :cy="mg1.top+54" r="6" :fill="colors.accent" />
          <text :x="S1W-mg1.right-56" :y="mg1.top+58" fill="#aaa" font-size="10">Second-best</text>
        </svg>
      </div>

      <div class="eq-row">
        <EquationCard
          label="Incentive Compatibility (IC)"
          :latex="eqIC"
          description="Moral hazard: the wage schedule must make high effort at least as attractive to the agent as shirking."
          purpose="Ensures the agent, whose effort the principal cannot observe, prefers to supply high effort e_H rather than costless low effort, given wages that depend only on observed output."
          intuition="Effort shows up only through the probability of a good outcome: working raises that probability from p_L to p_H at utility cost g(e_H). Rearranging, IC requires (p_H − p_L)[u(w_H) − u(w_L)] ≥ g(e_H), so the agent must be rewarded with a wage spread for the high outcome. Under full insurance (w_H = w_L) the left side is zero and nobody works hard, which is why IC binds at the second best."
          notation="p_H, p_L — probability of the high output when effort is high or low; w_H, w_L — wage paid after high or low output; u(\cdot) — agent's concave utility of the wage; g(e_H) — disutility of high effort (low effort costs nothing)"
        />
        <EquationCard
          label="Participation Constraint (PC)"
          :latex="eqPC"
          description="The agent's expected utility from working hard under the contract must match the outside option."
          purpose="Ensures the agent accepts the contract: expected utility of the wage lottery, net of the effort cost, must be at least the reservation utility ū."
          intuition="The principal wants to pay as little as possible, so PC binds at the optimum: the agent is held exactly to ū. Because the IC forces a risky wage spread, the principal must pay a risk premium on top of the full-insurance wage to keep a risk-averse agent willing to participate — this is the agency cost of unobservable effort."
          notation="p_H — probability of high output under high effort; w_H, w_L — wages after high and low output; u(\cdot) — agent's utility of the wage; g(e_H) — disutility of high effort; \bar{u} — agent's reservation (outside-option) utility"
        />
        <EquationCard
          label="Second-best wage gap"
          :latex="eqSB"
          description="Solving binding IC and PC together gives the spread between the success and failure wage."
          purpose="Quantifies how much output risk the principal must load onto the agent to induce high effort when effort is unobservable."
          intuition="Binding IC forces a utility gap u(w_H) − u(w_L) = g/Δp, and binding PC pins the average utility at ū + g; inverting u gives the two wages. The gap widens when effort is costlier (larger g), when output is a noisier signal of effort (smaller Δp), and when the agent is more risk averse (larger σ makes u⁻¹ more convex). In the contract-space chart this is the vertical distance of the second-best point above the 45° full-insurance line."
          notation="\Delta w — wage spread w_H − w_L; w_H, w_L — wages after high and low output; u^{-1} — inverse utility function; \bar{u} — agent's reservation utility; g — disutility of high effort g(e_H); p_H — probability of high output under high effort; \Delta p — p_H − p_L, informativeness of output about effort"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Full-pooling value"
          :latex="eqVPool"
          tag="21.2.2"
          description="Complete risk sharing: consume average endowment every period"
          purpose="Defines the welfare value of perfect consumption insurance — equal consumption every period regardless of endowment realization."
          intuition="This is the first-best outcome: no consumption volatility, maximum welfare. The equilibrium under a self-enforcing contract must deliver at least the autarky value to be credible, and at most the full-pooling value (which requires full commitment)."
          notation="v_{\text{pool}} — value of full pooling (complete insurance); \Pi_s — probability of endowment state s; \bar{y}_s — endowment in state s; S — number of endowment states; β — discount factor; u(\cdot) — period utility"
        />
        <EquationCard
          label="Autarky value"
          :latex="eqVAut"
          tag="21.3.2"
          description="Outside option: consume own endowment each period forever"
          color="yellow"
          purpose="Defines the outside option value: consuming your own endowment forever without any insurance."
          intuition="Autarky is the threat point in limited-commitment contracting. If a party's utility ever falls below their autarky value, they will defect. The efficient contract must therefore satisfy participation constraints in every state, limiting how much risk can be shared."
          notation="v_{\text{aut}} — ex ante value of autarky; \Pi_s — i.i.d. probability of endowment state s; \bar{y}_s — endowment in state s; β — discount factor; u(\cdot) — period utility"
        />
        <EquationCard
          label="Self-enforcement constraint"
          :latex="eqSEConst"
          tag="21.3.3"
          description="Participation must hold state-by-state at every date-event"
          color="magenta"
          purpose="Requires that, after seeing today's endowment, the household never wants to walk away from the moneylender's contract — at any date and after any history (the moneylender is assumed to commit)."
          intuition="Unlike standard IC in mechanism design, self-enforcement must hold history by history, not just in expectation. Defecting means consuming today's endowment y_t and living in autarky thereafter, so the constraint is tightest after a high y_t. Full risk sharing is generally not achievable: a lucky household must be given more consumption or a higher future promise to keep it in the contract."
          notation="f_t(h_t) — consumption the contract assigns after history h_t; h_t — history of endowments up to t; u(y_t) — utility of consuming today's endowment on defection; v_{\text{aut}} — autarky value from t+1 on; β — discount factor; E_t — expectation conditional on h_t"
        />
        <EquationCard
          label="FOC: inverse Euler"
          :latex="eqFOCcw"
          tag="21.3.12"
          description="At the optimum: ratio of marginal utilities equals slope of profit function"
          color="cyan"
          purpose="Combines the first-order conditions for c_s and w_s (21.3.10–11) into one optimality link between current consumption and the continuation promise."
          intuition="The moneylender can deliver utility either now (through c_s) or later (through w_s); at the optimum the marginal cost of one util is equal across the two channels: 1/u′(c_s) = −P′(w_s). Because P is concave and u′ decreasing, a higher promised continuation value w_s must be paired with higher consumption c_s. This is what ties consumption to the promised-value state and drives the amnesia policy below."
          notation="u'(c_s) — villager's marginal utility of consumption in state s; P'(w_s) — slope of the moneylender's profit function at continuation value w_s; c_s — consumption in endowment state s; w_s — promised continuation value in state s"
        />
      </div>

      <div class="insight-box">
        <strong>Insurance-incentive trade-off:</strong> Full insurance sets w_H = w_L (point on the 45° line) but violates IC.
        The second-best forces w_H &gt; w_L — the agent bears output risk despite being risk-averse.
        The efficiency loss equals the incentive rent Δw, which grows with σ (more risk-aversion),
        falls with Δp = p_H − p_L (better signal), and rises with g(e_H) (costlier effort).
        This is the fundamental trade-off in Ch. 21.
      </div>
    </section>

    <!-- ══ Section 2: Thomas-Worrall Promised Value Dynamics ════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Thomas-Worrall: Promised Value Dynamics under Limited Commitment</h2>
      <p class="section-desc">
        With limited enforcement, neither party can commit beyond their outside option.
        The promised value w_t tracks the agent's continuation utility — adjusted upward
        whenever the current promise falls below autarky. The key result is "amnesia":
        w_t is stationary (bounded between autarky and the full-commitment value), never
        drifting to extremes. Highlighted periods show promise adjustments (credibility constraint binding).
      </p>

      <div class="s2-layout">
        <div class="controls-s2">
          <SliderControl label="\beta \text{ (discount)}" :min="0.7" :max="0.99" :step="0.01" v-model="beta2" />
          <SliderControl label="y_L \text{ (low)}" :min="0.1" :max="0.9" :step="0.05" v-model="yLow" />
          <SliderControl label="y_H \text{ (high)}" :min="1.0" :max="2.5" :step="0.05" v-model="yHigh" />
          <SliderControl label="\bar{u}_{out} \text{ (outside)}" :min="-3" :max="-0.3" :step="0.1" v-model="uOut" />
        </div>
        <StepAnimator
          :state="simState"
          :iter="simIter"
          :max-iter="SIM_T"
          @play="startSim"
          @pause="stopSim"
          @step="simStep"
          @reset="resetSim"
        />
      </div>

      <svg viewBox="0 0 520 240" style="width:100%;height:auto">
        <!-- Income bars (background) -->
        <rect v-for="(yt, i) in visY" :key="'ybar'+i"
          :x="xS2(i) - 3" :y="yS2(incomeScale(yt))"
          width="6"
          :height="(S2H - mg2.bottom) - yS2(incomeScale(yt))"
          :fill="yt > (yLow + yHigh) / 2 ? colors.green : colors.dim"
          opacity="0.25" />
        <!-- Adjustment highlights (promise binding periods) -->
        <rect v-for="d in adjHighlights" :key="'adj'+d.i"
          :x="xS2(d.i) - 6" :y="mg2.top"
          width="12" :height="S2H - mg2.bottom - mg2.top"
          :fill="colors.yellow" opacity="0.08" />
        <!-- Grid -->
        <line v-for="t in xTicks2" :key="'gx2'+t.v"
          :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="S2H-mg2.bottom"
          stroke="#1e1e1e" stroke-width="0.8" />
        <line v-for="t in yTicks2" :key="'gy2'+t.v"
          :x1="mg2.left" :y1="t.y" :x2="S2W-mg2.right" :y2="t.y"
          stroke="#1e1e1e" stroke-width="0.8" />
        <!-- Promised value path -->
        <path :d="wSvgPath" :stroke="colors.accent" stroke-width="2.5" fill="none" stroke-linejoin="round" />
        <!-- Current dot -->
        <circle v-if="visW.length"
          :cx="xS2(visW.length - 1)" :cy="yS2(visW[visW.length-1])"
          r="5" :fill="colors.accent" />
        <!-- Axes -->
        <line :x1="mg2.left" :y1="S2H-mg2.bottom" :x2="S2W-mg2.right" :y2="S2H-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="S2H-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <g v-for="t in xTicks2" :key="'tx2'+t.v">
          <text :x="t.x" :y="S2H-mg2.bottom+13" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicks2" :key="'ty2'+t.v">
          <text :x="mg2.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="S2W/2" :y="S2H-2" text-anchor="middle" fill="#aaa" font-size="11">Period t</text>
        <text :x="mg2.left-46" :y="S2H/2" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg2.left-46},${S2H/2})`">w_t (promised value)</text>
        <!-- Legend -->
        <rect x="300" y="22" width="10" height="10" :fill="colors.yellow" opacity="0.4" />
        <text x="314" y="31" fill="#aaa" font-size="10">Promise adjusted</text>
        <rect x="300" y="38" width="10" height="10" :fill="colors.green" opacity="0.4" />
        <text x="314" y="47" fill="#aaa" font-size="10">High income period</text>
      </svg>

      <div class="eq-row">
        <EquationCard
          label="Promise updating (Thomas-Worrall)"
          :latex="eqTW"
          description="Stylized law of motion for the promised value: keep the old promise unless today's income forces a raise."
          purpose="Summarizes the one-sided limited-commitment contract in one line: the promise is a ratchet that only moves up when a participation constraint binds."
          intuition="If the villager's current income is low enough that walking away is unattractive, the moneylender keeps the promise unchanged and fully insures. When a high income realization makes autarky tempting, the promise must jump to the level that just keeps the villager in the contract, and it then stays there. Promises therefore never fall, and after the highest endowment has been seen the villager receives a constant value forever — the step pattern in the w_t chart."
          notation="w_{t+1} — promised continuation value carried into t+1; w^{\text{out}} — value of the outside option (autarky) floor; \text{promised}(y_t) — minimum promise that makes the villager with income y_t willing to stay; y_t — current endowment"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Planner's Bellman (promised value v as state)"
          :latex="eqPVBell"
          tag="21.3.4"
          description="P(v) = maximum expected profit subject to delivering v to agent"
          color="accent"
          purpose="Makes the moneylender's contract design problem recursive by using the villager's promised expected discounted utility v as the only state variable."
          intuition="Instead of tracking the whole income history, the moneylender only needs to know how much utility he still owes. Each period he collects ȳ_s − c_s and passes a new promise w_s to tomorrow's version of himself, valued at P(w_s). P is decreasing and concave in v: promising more utility costs more resources, at an increasing rate because u is concave."
          notation="P(v) — moneylender's expected discounted profit from promising v; v — promised value to the villager; \Pi_s — probability of endowment state s; \bar{y}_s — endowment in state s; c_s — consumption granted in state s; w_s — continuation promise in state s; \beta — discount factor; S — number of endowment states"
        />
        <EquationCard
          label="Promise-keeping constraint"
          :latex="eqPKConst"
          tag="21.3.5"
          description="Average utility across states must deliver at least promised value v"
          color="green"
          purpose="Requires the contract to deliver, in expectation over today's endowment, at least the utility v that was promised yesterday."
          intuition="This is the moneylender's commitment: he is bound to honor past promises. The constraint binds at the optimum, since giving more than v only lowers profits. Its multiplier μ equals −P′(v), the marginal resource cost of a promised util, which reappears in the optimality condition 21.3.12."
          notation="\Pi_s — probability of state s; u(c_s) — utility of consumption in state s; \beta — discount factor; w_s — continuation promise in state s; v — promised value being delivered"
        />
        <EquationCard
          label="Self-enforcement (binding)"
          :latex="eqSEBind"
          tag="21.3.6"
          description="Each state-specific promise must exceed autarky — the credibility constraint"
          color="cyan"
          purpose="Imposes the villager's participation constraint state by state: after seeing ȳ_s, staying in the contract must be at least as good as consuming ȳ_s today and living in autarky thereafter."
          intuition="The constraint is tightest in high-endowment states, where walking away with ȳ_s is most tempting. When it binds, the moneylender must raise c_s and/or w_s, and the solution (21.3.16) depends only on ȳ_s, not on v — the source of amnesia. Low-endowment states leave it slack, so there the villager is fully insured at the promise-consistent consumption level."
          notation="u(c_s) — utility from contracted consumption in state s; w_s — continuation promise; u(\bar{y}_s) — utility of consuming own endowment; v_{\text{aut}} — autarky value; \beta — discount factor; S — number of endowment states"
        />
        <EquationCard
          label="Optimal policy (amnesia form)"
          :latex="eqMemoAmn"
          tag="21.3.18–19"
          description="Consumption and promise are max of their constrained and unconstrained values"
          color="yellow"
          purpose="Combines the binding (21.3.16) and slack (21.3.17) branches of the policy functions into a single closed-form rule for the optimal contract."
          intuition="If the participation constraint is slack, the promise stays at w = v and the villager consumes g_0(v); if it binds, both jump to g_1(y) and ℓ_1(y), which depend only on current income. Taking the max picks whichever branch is relevant, so consumption and promises are non-decreasing over time. Once a binding state is hit, all prior history is forgotten — Kocherlakota's 'amnesia' — and after the highest endowment occurs consumption is constant forever."
          notation="c — consumption awarded; w — continuation promise; y — current endowment; v — promised value entering the period; g_1(y) — consumption when the participation constraint binds; g_0(v) — consumption when it is slack; \ell_1(y) — promise when the constraint binds"
        />
      </div>

      <div class="insight-box">
        <strong>Amnesia result:</strong> Unlike full commitment where w_t drifts toward extremes
        (immiserization), limited commitment creates a stationary distribution of promised values.
        The range [w_out/(1−β), w_FB] acts as an absorbing set. This stationarity is what makes
        the Thomas-Worrall contract implementable — promises never become incredible.
        Higher β expands the sustainable range; lower outside option gives the principal more
        leverage to smooth consumption.
      </div>

      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 22 Alvarez-Jermann:</strong> The outside option here becomes the autarky value
          in a GE model, determining endogenous debt limits ā(s) that support incentive-compatible
          allocations without explicit contracts.
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 24 APS:</strong> The IC constraint here (promise must exceed autarky) is the
          microfoundation of the B(W) self-generation condition — both require
          continuation values within a sustainable set.
        </div>
      </div>
    </section>


    <!-- ══ Section 3: Exact self-enforcing contract (i.i.d. endowments) ══ -->
    <section class="viz-section">
      <h2 class="section-title">Exact self-enforcing contract with i.i.d. endowments <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        §21.3.3 solves the one-sided limited-commitment problem in closed form when endowments are i.i.d. Here there are five
        equally likely endowments spread evenly over [1 − d, 1 + d]. A risk-neutral planner who can commit insures a household who can walk
        away to autarky at any time. For each endowment j the schedule c̄<sub>j</sub> is the consumption that makes the household just
        willing to stay after its best endowment so far was j. The contract pays c<sub>t</sub> = max{c̃, c̄<sub>s(t)</sub>}, where c̃ is
        set so that the planner breaks even. Consumption never falls and rises only when the household draws a new record endowment.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'u(c_s) + \\beta w_s \\geq u(\\bar y_s) + \\beta v_{\\text{aut}}'" label="21.3.6 — Participation constraint" tag="21.3.6" color="magenta"
          purpose="In every state the household must prefer the contract to taking its endowment and living in autarky from then on."
          intuition="The constraint is hardest to satisfy after a high endowment, because that is when walking away is most attractive. The planner must then raise both current consumption and the promised continuation value."
          notation="c_s — consumption in state s; w_s — continuation value promised; ȳ_s — endowment; v_aut — autarky value" />
        <EquationCard :latex="'u(\\bar c_j) = \\Bigl[1 - \\beta\\sum_{k=1}^{j}\\Pi_k\\Bigr]A_j - \\beta\\sum_{k=j+1}^{S}\\Pi_k A_k,\\quad A_j = u(\\bar y_j) + \\beta v_{\\text{aut}}'" label="21.3.25 — Consumption when the constraint binds" tag="21.3.25" color="cyan"
          purpose="Closed form for the consumption level c̄_j that the household receives once its highest endowment so far is ȳ_j."
          intuition="After the constraint binds in state j, consumption stays at c̄_j until a higher endowment arrives. The value of that plan must equal the autarky value A_j, which pins down c̄_j. For j = 1 the formula gives c̄_1 = ȳ_1."
          notation="c̄_j — consumption after the constraint binds in state j; Π_k — probability of state k; A_j — value of defecting in state j" />
        <EquationCard :latex="'c_t = \\max\\{\\tilde c,\\, \\bar c_{s(t)}\\},\\qquad \\text{Prob}\\{c_t = \\tilde c\\} = \\Bigl(\\sum_{s=1}^{k-1}\\Pi_s\\Bigr)^{t+1}'" label="21.3.27a, 21.3.38a — Contract and cross-section" tag="21.3.27a" color="yellow"
          purpose="The whole contract and the fraction of households still at the initial consumption floor at date t."
          intuition="Only the highest endowment drawn so far matters (amnesia). As time passes more households draw a high endowment, so the share at the floor shrinks geometrically and average consumption rises toward c̄_S."
          notation="c̃ — initial consumption floor; s(t) — index of the highest endowment up to t; k — lowest state with c̄_k > c̃" />
      </div>
      <div class="controls-row tw-controls">
        <div class="tw-sliders">
          <SliderControl v-model="twBeta" :min="0.3" :max="0.95" :step="0.01" label="\beta" />
          <SliderControl v-model="twSigma" :min="1" :max="3" :step="0.1" label="\sigma \text{ (CRRA)}" />
          <SliderControl v-model="twD" :min="0.1" :max="0.8" :step="0.05" label="d \text{ (endowment spread)}" />
        </div>
        <div class="stat-grid tw-stats">
          <div class="stat-card"><span class="stat-label">floor c̃ (break-even)</span><span class="stat-value" :style="{ color: colors.yellow }">{{ fmt(twRes.ctil, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">top consumption c̄_S</span><span class="stat-value" :style="{ color: colors.cyan }">{{ fmt(twRes.cbar[4], 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">states at the floor</span><span class="stat-value" :style="{ color: colors.accent }">{{ twRes.fullInsurance ? 'all (full insurance)' : twRes.k + ' of 5' }}</span></div>
          <div class="stat-card"><span class="stat-label">share at floor at t = 10</span><span class="stat-value" :style="{ color: colors.magenta }">{{ fmt(twShareAtFloor, 4) }}</span></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="twStateSeries" :hlines="[{ value: twRes.ctil, label: 'c̃', color: colors.yellow, dashed: true }]"
          x-label="endowment state j" y-label="consumption / endowment" title="Consumption schedule by highest endowment" :x-decimals="0" legend="top-left"
          :x-domain="[0.5, 5.5]" :y-domain="[0, twRes.y[4] * 1.4]" />
        <PlotXY :series="twPathSeries" x-label="t" y-label="consumption" title="Three households: consumption only ratchets up" :x-decimals="0" legend="bottom-right" />
      </div>
      <div class="insight-box">
        Raising β makes autarky less attractive relative to the contract, lowers the c̄<sub>j</sub> schedule and moves more states onto the floor;
        for β high enough (or a small spread d) every c̄<sub>j</sub> is below E y and full insurance is self-enforcing. Unlike the stylised
        promised-value simulation above, these paths are the exact optimal contract.
      </div>
    </section>

    <!-- ══ Worked examples ══ -->
    <section class="viz-section">
      <h2 class="section-title">Worked Examples</h2>
      <div class="we-stack">
        <WorkedExample title="Building the contract from the participation constraints" reference="§21.3.3"
          problem="Using the sliders above, compute the autarky value, the consumption schedule $\bar c_j$ from (21.3.25), and the floor $\tilde c$ at which the planner breaks even."
          :steps="twSteps"
          conclusion="The contract is computed state by state, starting from the top endowment, without solving a Bellman equation numerically. All the planner needs is the autarky value and the probabilities of the endowments." />
        <WorkedExample title="How the cross-section of consumption evolves" reference="§21.3.6"
          problem="A continuum of households sign the contract at date 0. How many are still at the floor after $t$ periods, and what happens to average consumption?"
          :steps="twCrossSteps"
          conclusion="Consumption inequality first widens as some households draw high endowments, then shrinks as everyone eventually reaches $\bar c_S$. The planner front-loads profits and pays them back later." />
      </div>
    </section>

    <!-- ══ Exercises ══ -->
    <section class="viz-section">
      <h2 class="section-title">Exercises</h2>
      <div class="we-stack">
        <ExerciseCard number="21.A" title="Value of autarky" difficulty="easy" reference="eq. 21.3.2"
          prompt="A household has $u(c) = \ln c$, $\beta = 0.9$ and an i.i.d. endowment equal to 0.5 or 1.5 with probability 1/2 each. Compute $v_{\text{aut}}$."
          :answer="0.5 * (Math.log(0.5) + Math.log(1.5)) / 0.1" answer-label="$v_{\text{aut}} =$"
          :hints="['$v_{\\text{aut}} = \\frac{1}{1-\\beta}\\sum_s \\Pi_s u(\\bar y_s)$.']"
          :solution="['$\\sum_s \\Pi_s \\ln \\bar y_s = 0.5(-0.6931 + 0.4055) = -0.1438$.', '$v_{\\text{aut}} = -0.1438/0.1 \\approx -1.438$. With full pooling the household would get $v_{\\text{pool}} = \\ln(1)/(1-\\beta) = 0$, so insurance is worth 1.438 utils.']" />
        <ExerciseCard number="21.B" title="Is full insurance self-enforcing?" difficulty="medium" reference="eq. 21.3.21"
          prompt="Same household ($\ln c$, $\beta = 0.9$, endowment 0.5 or 1.5 with probability 1/2). Compute $\bar c_2$, the consumption that makes the household just willing to stay after drawing the high endowment: $u(\bar c_2) = (1-\beta)[u(1.5) + \beta v_{\text{aut}}]$."
          :answer="Math.exp(0.1 * (Math.log(1.5) + 0.9 * 0.5 * (Math.log(0.5) + Math.log(1.5)) / 0.1))" answer-label="$\bar c_2 =$"
          :hints="['Use $v_{\\text{aut}} = -1.4384$ from 21.A.', '$u(1.5) + \\beta v_{\\text{aut}} = 0.4055 - 1.2946$.']"
          :solution="['$u(\\bar y_2) + \\beta v_{\\text{aut}} = 0.4055 + 0.9 \\times (-1.4384) = -0.8891$.', '$\\ln \\bar c_2 = 0.1 \\times (-0.8891) = -0.0889$, so $\\bar c_2 = e^{-0.0889} \\approx 0.9149$.', 'Since $\\bar c_2 < E y = 1$, giving everyone $c = 1$ forever satisfies every participation constraint: full insurance is self-enforcing at $\\beta = 0.9$.']" />
        <ExerciseCard number="21.C" title="Households still at the floor" difficulty="easy" reference="eq. 21.3.38a"
          prompt="In the i.i.d. contract, the states below $k$ together have probability $\sum_{s<k}\Pi_s = 0.6$. What fraction of households still consume $\tilde c$ at date $t = 4$?"
          :answer="Math.pow(0.6, 5)" answer-label="share $=$"
          :hints="['A household is at the floor at $t$ only if all $t+1$ endowments $y_0, \\dots, y_t$ were below state $k$.']"
          :solution="['The draws are independent, so the probability is $0.6^{t+1}$.', 'At $t = 4$: $0.6^5 = 0.0778$, about 7.8% of households.']" />
        <ExerciseCard number="21.D" title="Shape of the consumption path" difficulty="easy" reference="eqs. 21.3.18–21.3.19"
          prompt="In the one-sided limited-commitment contract with i.i.d. endowments, which describes an individual household's consumption path?"
          :choices="['It moves up and down with the current endowment, but by less than the endowment.', 'It is nondecreasing: it stays constant except when the household draws a higher endowment than any before, when it jumps up.', 'It drifts down over time (immiseration) because the planner front-loads consumption.', 'It is constant at the mean endowment for all households.']"
          :correct-choice="1"
          :solution="['The contract is $c_t = \\max\\{\\tilde c, \\bar c_{s(t)}\\}$, where $s(t)$ indexes the highest endowment so far. That index can only rise, and $\\bar c_j$ is increasing in $j$, so consumption never falls.', 'Constant consumption for everyone (option D) happens only in the special case where full insurance is self-enforcing. Immiseration (option C) is a feature of the private-information model of §21.5, not of limited commitment.']" />
        <ExerciseCard number="21.E" title="The break-even floor" difficulty="hard" reference="§21.3.3–21.3.4"
          prompt="Now let $\beta = 0.5$ (same $\ln c$ and endowments 0.5 or 1.5 with probability 1/2). The low-endowment household gets $\tilde c$ until it first draws 1.5, after which it gets $\bar c_2$ forever. Find the $\tilde c$ at which the risk-neutral planner breaks even."
          :answer="(2 - Math.exp(0.5 * (Math.log(1.5) + 0.5 * (Math.log(0.5) + Math.log(1.5)))) * (2 - 0.5 / 0.75)) / (0.5 / 0.75)" answer-label="$\tilde c =$"
          :hints="['$v_{\\text{aut}} = 0.5(\\ln 0.5 + \\ln 1.5)/0.5 = -0.2877$ and $\\ln \\bar c_2 = (1-\\beta)[\\ln 1.5 + \\beta v_{\\text{aut}}]$.', 'The household is still at $\\tilde c$ at date $t$ with probability $0.5^{t+1}$, so $E\\sum_t \\beta^t 1\\{c_t = \\tilde c\\} = 0.5/(1 - 0.25) = 2/3$.', 'Break-even: $\\tfrac23\\tilde c + (2 - \\tfrac23)\\bar c_2 = E y/(1-\\beta) = 2$.']"
          :solution="['$\\ln 1.5 + 0.5 \\times (-0.2877) = 0.2616$, so $\\bar c_2 = e^{0.5 \\times 0.2616} = 1.1398$.', 'Discounted expected time at the floor: $\\sum_t 0.5^t 0.5^{t+1} = 0.5/0.75 = 2/3$; at $\\bar c_2$: $1/(1-0.5) - 2/3 = 4/3$.', 'Break-even: $\\tfrac23 \\tilde c + \\tfrac43 \\times 1.1398 = 2$, so $\\tilde c = (2 - 1.5197)/0.6667 \\approx 0.7205$. Check: $\\bar c_1 = 0.5 < \\tilde c < \\bar c_2$, so the low state does get the floor.']" />
      </div>
    </section>

  <EquationDrawer :chapter="21" />

  </div>
</template>

<style scoped>
.ch21-wrap { padding: 1rem 1.5rem; }
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.viz-section {
  background: #111; border: 1px solid #2a2a2a; border-radius: 10px;
  padding: 1.5rem; margin-bottom: 2rem;
}
.section-title { font-size: 1.15rem; font-weight: 600; color: #e8e8e8; margin: 0 0 0.4rem; }
.section-desc  { font-size: 0.88rem; color: #999; margin: 0 0 1.2rem; line-height: 1.55; }

.s1-layout { display: flex; gap: 1.5rem; align-items: flex-start; }
.controls-col { flex: 0 0 220px; display: flex; flex-direction: column; gap: 0.6rem; }

.stat-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 0.4rem; margin-top: 0.4rem; }
.stat-card {
  background: #181818; border: 1px solid #2a2a2a; border-radius: 6px;
  padding: 0.4rem 0.6rem; display: flex; flex-direction: column; gap: 0.1rem;
}
.stat-label { font-size: 0.72rem; color: #666; }
.stat-value { font-size: 0.92rem; font-weight: 700; font-variant-numeric: tabular-nums; }

.s2-layout { display: flex; align-items: center; gap: 1.5rem; margin-bottom: 0.5rem; flex-wrap: wrap; }
.controls-s2 { display: flex; flex-direction: column; gap: 0.5rem; flex: 0 0 220px; }

.eq-row { display: flex; flex-wrap: wrap; gap: 0.6rem; margin: 0.8rem 0; }

.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 0.6rem;
  margin: 0.8rem 0;
}

.insight-box {
  background: #0f1a14; border-left: 3px solid v-bind('colors.green');
  padding: 0.75rem 1rem; font-size: 0.87rem; color: #bbb;
  border-radius: 0 6px 6px 0; line-height: 1.55; margin-bottom: 1rem;
}

.crosslink-card {
  display: flex; gap: 1rem; background: #161620; border: 1px solid #2a2a40;
  border-radius: 8px; padding: 0.9rem 1rem; font-size: 0.85rem; color: #bbb;
  line-height: 1.5; align-items: flex-start;
}
.crosslink-icon { font-size: 1.4rem; color: v-bind('colors.accent'); flex-shrink: 0; }
.crosslink-sep  { width: 1px; background: #333; align-self: stretch; flex-shrink: 0; }
.section-badge { font-size: 10px; font-weight: 700; color: var(--accent); background: color-mix(in srgb, var(--accent) 12%, transparent); border: 1px solid var(--accent); border-radius: 4px; padding: 2px 7px; margin-left: 8px; vertical-align: middle; }
.tw-controls { display: flex; gap: 1.5rem; flex-wrap: wrap; align-items: flex-start; margin: 1rem 0; }
.tw-sliders { display: flex; flex-direction: column; gap: 0.75rem; flex: 1; min-width: 260px; max-width: 420px; }
.tw-stats { flex: 1; min-width: 300px; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin: 12px 0; }
.we-stack { display: flex; flex-direction: column; gap: 16px; }
</style>