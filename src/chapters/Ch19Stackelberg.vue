<script setup lang="ts">
// Chapter 19: Dynamic Stackelberg Problems
// Barro-Gordon inflation bias + fiscal shock simulation
import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { useSeededRNG } from '@/composables/useSeededRNG'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ── Barro-Gordon parameters ──────────────────────────────────────────────────
const lambda = ref(2.5)     // weight on output stabilization
const kParam = ref(0.4)     // output target wedge (k > 0 creates bias)
const pi_e0  = ref(3.0)     // initial expectation for tatonnement

// ── Barro-Gordon model ────────────────────────────────────────────────────────
// Loss: L(π,π_e) = (1/2)π² + (λ/2)(π - π_e - k)²
// Best Response: BR(π_e) = λ(π_e + k) / (1+λ)
// Nash = λk;  Commit = 0

const brPi = (pi_e: number, lam: number, k: number) =>
  (lam * (pi_e + k)) / (1 + lam)

const piNash   = computed(() => lambda.value * kParam.value)
const piCommit = computed(() => 0)
const piBliss  = computed(() => brPi(0, lambda.value, kParam.value))   // myopic best resp to π_e=0
const inflBias = computed(() => piNash.value - piCommit.value)
const deltaL   = computed(() => 0.5 * lambda.value ** 2 * kParam.value ** 2)

// ── Tatonnement path (cobweb zigzag in (π_e, π) space) ──────────────────────
function buildTatPath(
  lam: number, k: number, pe0: number, nSteps: number
): Array<[number, number]> {
  const pts: Array<[number, number]> = [[pe0, 0]]          // start on x-axis
  let pe = pe0
  for (let i = 0; i < nSteps; i++) {
    const pi = brPi(pe, lam, k)                             // vertical: meet BR curve
    pts.push([pe, pi])
    pe = pi                                                 // horizontal: π_e ← π
    pts.push([pe, pi])
  }
  return pts
}

// Section 1 SVG dims
const SVG_W = 420, SVG_H = 340
const mg = { top: 24, right: 20, bottom: 44, left: 52 }

const piMax = computed(() => Math.max(piNash.value * 1.6, 1.2))
const xScale1 = computed(() =>
  d3.scaleLinear([0, piMax.value], [mg.left, SVG_W - mg.right]))
const yScale1 = computed(() =>
  d3.scaleLinear([0, piMax.value], [SVG_H - mg.bottom, mg.top]))

// BR line: two endpoints
const brLine = computed(() => {
  const x0 = 0, x1 = piMax.value
  return {
    x1: xScale1.value(x0), y1: yScale1.value(brPi(x0, lambda.value, kParam.value)),
    x2: xScale1.value(x1), y2: yScale1.value(brPi(x1, lambda.value, kParam.value)),
  }
})
// 45° line endpoints
const line45 = computed(() => ({
  x1: xScale1.value(0), y1: yScale1.value(0),
  x2: xScale1.value(piMax.value), y2: yScale1.value(piMax.value),
}))

// Tatonnement animation state
const TAT_MAX = 14
const tatIter = ref(0)
const tatRunning = ref(false)
let tatTimer: ReturnType<typeof setInterval> | null = null

const fullTatPath = computed(() =>
  buildTatPath(lambda.value, kParam.value, pi_e0.value, TAT_MAX))

const visibleTatPath = computed(() =>
  fullTatPath.value.slice(0, tatIter.value * 2 + 1))

const tatSvgPath = computed(() => {
  const pts = visibleTatPath.value
  if (!pts.length) return ''
  const xs = xScale1.value, ys = yScale1.value
  return pts.map((p, i) => `${i === 0 ? 'M' : 'L'}${xs(p[0]).toFixed(1)},${ys(p[1]).toFixed(1)}`).join(' ')
})

function tatStep() {
  if (tatIter.value < TAT_MAX) tatIter.value++
  else stopTat()
}
function startTat() {
  if (tatRunning.value) return
  tatRunning.value = true
  tatTimer = setInterval(tatStep, 420)
}
function stopTat() {
  tatRunning.value = false
  if (tatTimer) { clearInterval(tatTimer); tatTimer = null }
}
function resetTat() {
  stopTat()
  tatIter.value = 0
}
watch([lambda, kParam, pi_e0], resetTat)
onUnmounted(stopTat)

// Axis ticks
const xTicks1 = computed(() =>
  d3.ticks(0, piMax.value, 5).map(v => ({ v, x: xScale1.value(v), y: SVG_H - mg.bottom })))
const yTicks1 = computed(() =>
  d3.ticks(0, piMax.value, 5).map(v => ({ v, x: mg.left, y: yScale1.value(v) })))

// ── Section 2: Fiscal shock simulation ───────────────────────────────────────
const SIM_T   = 60
const rhoK    = ref(0.65)
const cheatT  = ref(20)
const beta2   = ref(0.95)
const seedRng = useSeededRNG(42)

// k_t path: AR(1) with shocks
const kPath = computed(() => {
  const shocks = seedRng.normal(SIM_T, 0, 0.18)
  const path = new Array<number>(SIM_T)
  path[0] = kParam.value
  for (let t = 1; t < SIM_T; t++)
    path[t] = (1 - rhoK.value) * kParam.value + rhoK.value * path[t - 1] + shocks[t]
  return path
})

// Three inflation policies
const simPaths = computed(() => {
  const kp = kPath.value
  const lam = lambda.value
  const ct  = Math.min(Math.max(cheatT.value, 1), SIM_T - 2)
  const commit      = new Array<number>(SIM_T).fill(0)
  const discret     = kp.map(k => Math.max(0, lam * k))
  const cheat: number[] = []
  for (let t = 0; t < SIM_T; t++) {
    if (t < ct) cheat.push(0)
    else if (t === ct) cheat.push(brPi(0, lam, kp[t]))   // one-period defect
    else cheat.push(lam * kp[t])                           // revert to Nash
  }
  return { commit, discret, cheat }
})

// Loss function
function loss(pi: number, pi_e: number, k: number, lam: number) {
  return 0.5 * pi * pi + 0.5 * lam * (pi - pi_e - k) * (pi - pi_e - k)
}

// Cumulative discounted losses (π_e = lagged π for commit/discretion/cheat)
const cumLoss = computed(() => {
  const { commit, discret, cheat } = simPaths.value
  const kp = kPath.value
  const lam = lambda.value
  const b = beta2.value
  let Lc = 0, Ld = 0, Lh = 0
  const lc: number[] = [], ld: number[] = [], lh: number[] = []
  for (let t = 0; t < SIM_T; t++) {
    const pe_c = t === 0 ? 0 : commit[t - 1]
    const pe_d = t === 0 ? 0 : discret[t - 1]
    const pe_h = t === 0 ? 0 : cheat[t - 1]
    Lc += b ** t * loss(commit[t], pe_c, kp[t], lam)
    Ld += b ** t * loss(discret[t], pe_d, kp[t], lam)
    Lh += b ** t * loss(cheat[t], pe_h, kp[t], lam)
    lc.push(Lc); ld.push(Ld); lh.push(Lh)
  }
  return { commit: lc, discret: ld, cheat: lh }
})

// Section 2 SVG dims
const SVG_W2 = 560, SVG_H2 = 200
const mg2 = { top: 18, right: 24, bottom: 36, left: 52 }

const xScale2 = computed(() =>
  d3.scaleLinear([0, SIM_T - 1], [mg2.left, SVG_W2 - mg2.right]))

const piMax2 = computed(() => {
  const { discret, cheat } = simPaths.value
  return Math.max(d3.max(discret)!, d3.max(cheat)!, 0.1) * 1.15
})
const yScale2pi = computed(() =>
  d3.scaleLinear([0, piMax2.value], [SVG_H2 - mg2.bottom, mg2.top]))

const lossMax2 = computed(() => {
  const { commit: lc, discret: ld, cheat: lh } = cumLoss.value
  return Math.max(lc[SIM_T - 1], ld[SIM_T - 1], lh[SIM_T - 1]) * 1.1
})
const yScale2L = computed(() =>
  d3.scaleLinear([0, lossMax2.value], [SVG_H2 - mg2.bottom, mg2.top]))

function makeLine2pi(arr: number[]) {
  return arr.map((v, i) =>
    `${i === 0 ? 'M' : 'L'}${xScale2.value(i).toFixed(1)},${yScale2pi.value(v).toFixed(1)}`).join(' ')
}
function makeLine2L(arr: number[]) {
  return arr.map((v, i) =>
    `${i === 0 ? 'M' : 'L'}${xScale2.value(i).toFixed(1)},${yScale2L.value(v).toFixed(1)}`).join(' ')
}

const piPaths2 = computed(() => ({
  commit:  makeLine2pi(simPaths.value.commit),
  discret: makeLine2pi(simPaths.value.discret),
  cheat:   makeLine2pi(simPaths.value.cheat),
}))
const lossPaths2 = computed(() => ({
  commit:  makeLine2L(cumLoss.value.commit),
  discret: makeLine2L(cumLoss.value.discret),
  cheat:   makeLine2L(cumLoss.value.cheat),
}))

const xTicks2 = computed(() =>
  d3.ticks(0, SIM_T - 1, 8).map(v => ({ v: Math.round(v), x: xScale2.value(v), y: SVG_H2 - mg2.bottom })))
const yTicksPi2 = computed(() =>
  d3.ticks(0, piMax2.value, 4).map(v => ({ v: v.toFixed(1), x: mg2.left, y: yScale2pi.value(v) })))
const yTicksL2 = computed(() =>
  d3.ticks(0, lossMax2.value, 4).map(v => ({ v: v.toFixed(1), x: mg2.left, y: yScale2L.value(v) })))

// Cheat-start vertical line
const cheatX = computed(() => xScale2.value(cheatT.value))

// Equations (raw LaTeX for EquationCard :latex prop)
const eqLoss   = 'L(\\pi,\\pi^e) = \\tfrac{1}{2}\\pi^2 + \\tfrac{\\lambda}{2}(\\pi - \\pi^e - k)^2'
const eqBR     = '\\mathrm{BR}(\\pi^e) = \\dfrac{\\lambda(\\pi^e + k)}{1+\\lambda}'
const eqNash   = '\\pi^*_{\\text{disc}} = \\lambda k'
const eqCommit = '\\pi^*_{\\text{commit}} = 0'
const eqBias   = '\\Delta L = \\tfrac{\\lambda^2 k^2}{2}'
// Additional Stackelberg equations
const eqReward     = 'r(y, u) = y^\\prime R y + u^\\prime Q u'
const eqStateEq    = 'y_{t+1} = A y_t + B u_t'
const eqBellman    = 'v(y) = \\max_u \\left[-r(y, u) + \\beta\\, v(y^\\prime)\\right]'
const eqRiccati    = 'P = R + \\beta A^\\prime PA - \\beta^2 A^\\prime PB(Q + \\beta B^\\prime PB)^{-1}B^\\prime PA'
const eqValFn      = 'v(y_0) = \\max_{(\\tilde{y}_t,\\tilde{u}_t)\\in\\Omega(y_0)} -\\sum_{t=0}^{\\infty}\\beta^t r(y_t, u_t)'
const eqSubP2      = 'w(z_0) = \\max_{x_0} v(y_0)'
const eqPriceLevel = 'p_t = \\bar{h}\\, m_t, \\quad \\bar{h} = \\dfrac{1-\\lambda}{1-\\lambda(1+\\bar{g})}'

// StepAnimator state
const tatState = computed<'idle' | 'playing' | 'paused' | 'done'>(() =>
  tatIter.value === 0 ? 'idle'
  : tatRunning.value ? 'playing'
  : tatIter.value >= TAT_MAX ? 'done'
  : 'paused'
)

// ═══════════════════════════════════════════════════════════════
// SECTION 3: STACKELBERG (RAMSEY) PLAN VS MARKOV PERFECT PLAN IN CAGAN'S MODEL
// (§19.4, Exercises 19.1–19.2). Natural state z = m (money), jump variable x = p (price).
// Cagan demand m_t − p_t = −α(p_{t+1} − p_t) ⇒ p_{t+1} = ((1+α)p_t − m_t)/α.
// y = [m, p]', y_{t+1} = A y_t + B u_t (19.2.5), loss p² + u² + ε m² (19.2.1 with R = diag(ε,1), Q = 1).
// ═══════════════════════════════════════════════════════════════

const cgAlpha = ref(1)
const cgBeta = ref(0.95)
const CG_EPS = 1e-5
const CG_T = 20

type M2 = [[number, number], [number, number]]
interface CaganRamsey {
  A: M2; P: M2; F: [number, number]; iters: number
  x0: number          // p_0 / m_0 = −P22⁻¹P21 (19.4.9)
  loss: number        // P11 − P21²/P22 = −w(z_0) for m_0 = 1
  m: number[]; p: number[]; u: number[]; mu: number[]; pReset: number[]
}
interface CaganMPE { lam: number; g: number; h: number; W: number; iters: number; m: number[]; p: number[]; u: number[]; gPath: number[] }

function solveCaganRamsey(alpha: number, beta: number): CaganRamsey {
  const A: M2 = [[1, 0], [-1 / alpha, (1 + alpha) / alpha]]
  const R: M2 = [[CG_EPS, 0], [0, 1]]
  let P: M2 = [[1, 0], [0, 1]]
  let iters = 0
  // Riccati iteration (19.4.5) with B = [1, 0]', Q = 1
  for (iters = 1; iters <= 5000; iters++) {
    const PA: M2 = [
      [P[0][0] * A[0][0] + P[0][1] * A[1][0], P[0][0] * A[0][1] + P[0][1] * A[1][1]],
      [P[1][0] * A[0][0] + P[1][1] * A[1][0], P[1][0] * A[0][1] + P[1][1] * A[1][1]],
    ]
    const BPA = [PA[0][0], PA[0][1]]          // B'PA (first row, since B = e₁)
    const den = 1 + beta * P[0][0]            // Q + βB'PB
    const Pn: M2 = [[0, 0], [0, 0]]
    let d = 0
    for (let i = 0; i < 2; i++) for (let j = 0; j < 2; j++) {
      const ApPA = A[0][i] * PA[0][j] + A[1][i] * PA[1][j]
      Pn[i][j] = R[i][j] + beta * ApPA - beta * beta * BPA[i] * BPA[j] / den
      d = Math.max(d, Math.abs(Pn[i][j] - P[i][j]))
    }
    const off = 0.5 * (Pn[0][1] + Pn[1][0]); Pn[0][1] = off; Pn[1][0] = off   // keep P symmetric
    P = Pn
    if (d < 1e-12) break
  }
  const PA0 = P[0][0] * A[0][0] + P[0][1] * A[1][0], PA1 = P[0][0] * A[0][1] + P[0][1] * A[1][1]
  const den = 1 + beta * P[0][0]
  const F: [number, number] = [beta * PA0 / den, beta * PA1 / den]           // (19.4.7)
  const x0 = -P[1][0] / P[1][1]
  const m = [1], p = [x0], u: number[] = [], mu: number[] = [], pReset: number[] = []
  for (let t = 0; t < CG_T; t++) {
    const ut = -(F[0] * m[t] + F[1] * p[t])                                    // (19.4.6)
    u.push(ut)
    mu.push(P[1][0] * m[t] + P[1][1] * p[t])                                  // (19.4.10)
    pReset.push(x0 * m[t])                                                   // what a re-optimising leader would set
    m.push(m[t] + ut)
    p.push(((1 + alpha) * p[t] - m[t]) / alpha)
  }
  return { A, P, F, iters, x0, loss: P[0][0] - P[1][0] * P[1][0] / P[1][1], m, p, u, mu, pReset }
}

// Markov perfect plan (Exercise 19.2): future governments set u = ḡ m, so p = h̄ m with
// h̄ = (1−λ)/(1−λ(1+ḡ)), λ = α/(1+α). Today's government chooses u_0 given p_0 = λh̄(m_0+u_0) + (1−λ)m_0
// and continuation loss W m_1², W = (h̄² + ḡ² + ε)/(1 − β(1+ḡ)²). Iterate ḡ to a fixed point.
function mpeBestResponse(g: number, alpha: number, beta: number) {
  const lam = alpha / (1 + alpha)
  const h = (1 - lam) / (1 - lam * (1 + g))
  const W = (h * h + g * g + CG_EPS) / (1 - beta * (1 + g) * (1 + g))
  const a = lam * h
  return { lam, h, W, a, gNew: -(a * (a + 1 - lam) + beta * W) / (a * a + 1 + beta * W) }
}
function solveCaganMPE(alpha: number, beta: number): CaganMPE {
  let g = 0
  const gPath = [g]
  let iters = 0
  for (iters = 1; iters <= 2000; iters++) {
    const gn = mpeBestResponse(g, alpha, beta).gNew
    gPath.push(gn)
    const done = Math.abs(gn - g) < 1e-13
    g = gn
    if (done) break
  }
  const { lam, h, W } = mpeBestResponse(g, alpha, beta)
  const m = [1], p: number[] = [], u: number[] = []
  for (let t = 0; t < CG_T; t++) { p.push(h * m[t]); u.push(g * m[t]); m.push(m[t] * (1 + g)) }
  return { lam, g, h, W, iters, m, p, u, gPath }
}

const cgRamsey = computed(() => solveCaganRamsey(cgAlpha.value, cgBeta.value))
const cgMPE = computed(() => solveCaganMPE(cgAlpha.value, cgBeta.value))

const cgPathSeries = computed((): PlotSeries[] => {
  const R = cgRamsey.value, M = cgMPE.value
  const pts = (arr: number[]) => arr.slice(0, CG_T).map((v, t) => [t, v] as [number, number])
  return [
    { name: 'p_t  Ramsey', points: pts(R.p), color: colors.cyan, width: 2.4 },
    { name: 'p_t  Markov perfect', points: pts(M.p), color: colors.magenta, width: 2.4 },
    { name: 'm_t  Ramsey', points: pts(R.m), color: colors.cyan, dashed: true, width: 1.5 },
    { name: 'm_t  Markov perfect', points: pts(M.m), color: colors.magenta, dashed: true, width: 1.5 },
  ]
})
const cgMuSeries = computed((): PlotSeries[] => {
  const R = cgRamsey.value
  const pts = (arr: number[]) => arr.slice(0, CG_T).map((v, t) => [t, v] as [number, number])
  return [
    { name: 'μ_x,t = P₂₁m_t + P₂₂p_t', points: pts(R.mu), color: colors.yellow, width: 2.4 },
    { name: 'p_t(reset) − p_t(plan)', points: R.pReset.map((v, t) => [t, v - R.p[t]] as [number, number]), color: colors.accent, width: 2, dashed: true },
  ]
})
const cgLossGap = computed(() => (cgMPE.value.W / cgRamsey.value.loss - 1) * 100)

// ── Worked example 1: the two subproblems, with numbers
const cgSteps = computed((): ExampleStep[] => {
  const R = cgRamsey.value, a = cgAlpha.value, b = cgBeta.value
  const P = R.P
  return [
    { title: 'State-space form (19.2.5)', text: 'Stack the natural state $m_t$ and the jump variable $p_t$ in $y_t$. The Cagan equation solved for $p_{t+1}$ supplies the second row:', latex: `\\begin{bmatrix} m_{t+1} \\\\ p_{t+1}\\end{bmatrix} = \\begin{bmatrix} 1 & 0 \\\\ ${fmt(-1 / a, 4)} & ${fmt((1 + a) / a, 4)}\\end{bmatrix}\\begin{bmatrix} m_t \\\\ p_t\\end{bmatrix} + \\begin{bmatrix} 1 \\\\ 0\\end{bmatrix} u_t` },
    { title: 'Subproblem 1: Riccati equation (19.4.5)', text: `With $R = \\mathrm{diag}(10^{-5}, 1)$, $Q = 1$ and $\\beta = ${fmt(b, 3)}$, iterating (19.4.5) from $P = I$ converges in ${R.iters} steps to`, latex: `P = \\begin{bmatrix} ${fmt(P[0][0], 4)} & ${fmt(P[0][1], 4)} \\\\ ${fmt(P[1][0], 4)} & ${fmt(P[1][1], 4)}\\end{bmatrix}` },
    { title: 'Decision rule (19.4.6–19.4.7)', text: 'The feedback rule for money growth is', latex: `F = \\beta(Q + \\beta B'PB)^{-1}B'PA = [\\,${fmt(R.F[0], 4)},\\; ${fmt(R.F[1], 4)}\\,], \\qquad u_t = ${fmt(-R.F[0], 4)}\\,m_t ${R.F[1] > 0 ? '-' : '+'} ${fmt(Math.abs(R.F[1]), 4)}\\,p_t` },
    { title: 'Subproblem 2: choose p₀ (19.4.9)', text: 'The leader picks the initial price level by setting the derivative of $v(y_0)$ with respect to $p_0$ to zero, which also sets $\\mu_{x0} = 0$ (19.4.11):', latex: `p_0 = -P_{22}^{-1}P_{21}\\,m_0 = -\\frac{${fmt(P[1][0], 4)}}{${fmt(P[1][1], 4)}}\\times 1`, result: `p_0 = ${fmt(R.x0, 4)}` },
    { title: 'First period and value', text: `Money growth at $t = 0$ is $u_0 = ${fmt(R.u[0], 4)}$, so $m_1 = ${fmt(R.m[1], 4)}$ and, from the Cagan equation, $p_1 = ${fmt(R.p[1], 4)}$. The minimised loss is $P_{11} - P_{21}^2/P_{22} = ${fmt(R.loss, 5)}$.` },
    { title: 'Time inconsistency', text: `At $t = 1$ the multiplier is $\\mu_{x1} = P_{21}m_1 + P_{22}p_1 = ${fmt(R.mu[1], 4)} \\neq 0$. A leader allowed to start over at $t = 1$ would reset it to zero by choosing $p_1 = ${fmt(R.x0, 4)}\\,m_1 = ${fmt(R.pReset[1], 4)}$ instead of the promised $${fmt(R.p[1], 4)}$.` },
  ]
})

// ── Worked example 2: the Markov perfect fixed point
const cgMpeSteps = computed((): ExampleStep[] => {
  const a = cgAlpha.value, b = cgBeta.value, M = cgMPE.value
  const first = mpeBestResponse(0, a, b)
  return [
    { title: 'Money demand weight', text: 'Solving the Cagan equation forward gives $p_t = (1-\\lambda)m_t + \\lambda p_{t+1}$ with', latex: `\\lambda = \\frac{\\alpha}{1+\\alpha} = \\frac{${fmt(a, 2)}}{${fmt(1 + a, 2)}} = ${fmt(M.lam, 4)}` },
    { title: 'Start from ḡ = 0', text: `If future governments keep money constant, $\\bar h = 1$ and the continuation loss is $W = (1 + 10^{-5})/(1-\\beta) = ${fmt(first.W, 4)}$ per unit of $m^2$. Today's government minimises $p_0^2 + u_0^2 + \\beta W(m_0+u_0)^2$ with $p_0 = \\lambda\\bar h(m_0+u_0) + (1-\\lambda)m_0$:`, latex: `\\bar g_{\\text{new}} = -\\frac{\\lambda\\bar h(\\lambda\\bar h + 1 - \\lambda) + \\beta W}{(\\lambda\\bar h)^2 + 1 + \\beta W} = ${fmt(first.gNew, 4)}` },
    { title: 'Iterate to a fixed point', text: `Update $\\bar h = (1-\\lambda)/(1-\\lambda(1+\\bar g))$ and $W = (\\bar h^2 + \\bar g^2 + 10^{-5})/(1-\\beta(1+\\bar g)^2)$, then recompute $\\bar g$. The first iterates are ${M.gPath.slice(0, 5).map((g) => fmt(g, 4)).join(', ')}, … and the sequence converges in ${M.iters} steps.`, result: `\\bar g = ${fmt(M.g, 4)},\\quad \\bar h = ${fmt(M.h, 4)}` },
    { title: 'Compare the two plans', text: `Markov perfect loss $W = ${fmt(M.W, 5)}$ versus Ramsey loss $${fmt(cgRamsey.value.loss, 5)}$: the inability to commit costs ${fmt(cgLossGap.value, 2)}% of the Ramsey loss. The Ramsey plan starts with a lower price level, $p_0 = ${fmt(cgRamsey.value.x0, 4)}$ against $\\bar h = ${fmt(M.h, 4)}$, because the leader can promise future monetary contraction that holders of money anticipate today.` },
  ]
})
</script>

<template>
  <div class="ch19-wrap">

    <header class="ch-header">
      <div class="ch-num mono">Chapter 19</div>
      <h1 class="ch-title">Dynamic Stackelberg Problems</h1>
      <p class="ch-subtitle">Time consistency, inflation bias, Barro-Gordon, LQ Stackelberg leader</p>
    </header>

    <ChapterIntro
      overview="Chapter 19 introduces time consistency problems in dynamic games. A Stackelberg leader commits to a policy sequence at time 0, but later wants to reoptimize — creating a credibility problem. This framework underlies the literature on rules vs. discretion in monetary and fiscal policy: announcements are not credible unless supported by equilibrium incentives."
      :keyIdeas="[
        'Time inconsistency: a policy that is optimal ex ante (before private agents form expectations) may not be optimal ex post (after expectations are formed). Capital taxes are the classic example: announce zero capital tax, wait for investment, then tax it heavily — the invested capital is a sunk cost.',
        'The Ramsey planner commits at time 0 to an entire sequence of policies. This requires solving a modified optimization problem where the planner internalizes that current announcements affect future private expectations — leading to a recursion involving Lagrange multipliers as state variables.',
        'Sustainable plans (Chari-Kehoe): a policy is sustainable if the government never wants to deviate, given that deviation triggers a punishment equilibrium. The set of sustainable outcomes is bounded by the threat of reverting to the worst equilibrium.',
        'Markov perfect equilibrium: an alternative where the government reoptimizes each period, taking equilibrium behavior of future governments as given. MPE yields lower welfare than commitment but is credible by construction — no promises to break.'
      ]"
    />

    <!-- ══ Section 1: Barro-Gordon Tatonnement ══════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Inflation Bias &amp; the Time-Inconsistency Trap</h2>
      <p class="section-desc">
        A discretionary central bank solves a <em>one-shot</em> optimisation each period.
        The unique Nash equilibrium lies where the best-response line crosses the 45° line —
        strictly above the welfare-optimal commitment outcome.
        The tatonnement animation shows how expectations converge to the inflationary Nash.
      </p>

      <div class="sec1-layout">
        <!-- Left: sliders + stat cards -->
        <div class="controls-col">
          <SliderControl label="\lambda \text{ (output wt.)}" :min="0.5" :max="5" :step="0.1" v-model="lambda" />
          <SliderControl label="k \text{ (output wedge)}" :min="0.05" :max="1" :step="0.05" v-model="kParam" />
          <SliderControl label="\pi_0^e \text{ (init. expect.)}" :min="0" :max="piMax * 0.9" :step="0.1" v-model="pi_e0" />

          <div class="stat-grid">
            <div class="stat-card">
              <span class="stat-label">Nash π*</span>
              <span class="stat-value" :style="{ color: colors.magenta }">{{ piNash.toFixed(2) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Commitment π*</span>
              <span class="stat-value" :style="{ color: colors.cyan }">{{ piCommit.toFixed(2) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Inflation Bias</span>
              <span class="stat-value" :style="{ color: colors.yellow }">{{ inflBias.toFixed(2) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Loss Gap ΔL</span>
              <span class="stat-value" :style="{ color: colors.accent }">{{ deltaL.toFixed(3) }}</span>
            </div>
          </div>

          <StepAnimator
            :state="tatState"
            :iter="tatIter"
            :max-iter="TAT_MAX"
            @play="startTat"
            @pause="stopTat"
            @step="tatStep"
            @reset="resetTat"
          />
        </div>

        <!-- Right: SVG -->
        <div class="chart-col">
          <svg viewBox="0 0 420 340" style="width:100%; height:auto">
            <!-- Grid -->
            <g class="grid">
              <line v-for="t in xTicks1" :key="'gx'+t.v"
                :x1="t.x" :y1="mg.top" :x2="t.x" :y2="SVG_H - mg.bottom"
                stroke="#222" stroke-width="0.5" />
              <line v-for="t in yTicks1" :key="'gy'+t.v"
                :x1="mg.left" :y1="t.y" :x2="SVG_W - mg.right" :y2="t.y"
                stroke="#222" stroke-width="0.5" />
            </g>
            <!-- 45° line -->
            <line :x1="line45.x1" :y1="line45.y1" :x2="line45.x2" :y2="line45.y2"
              stroke="#555" stroke-width="1.5" stroke-dasharray="6,4" />
            <!-- BR line -->
            <line :x1="brLine.x1" :y1="brLine.y1" :x2="brLine.x2" :y2="brLine.y2"
              :stroke="colors.accent" stroke-width="2.5" />
            <!-- Nash point -->
            <circle
              :cx="xScale1(piNash)" :cy="yScale1(piNash)"
              r="6" :fill="colors.magenta" />
            <text :x="xScale1(piNash)+8" :y="yScale1(piNash)-6"
              fill="#ccc" font-size="11">Nash</text>
            <!-- Commitment point -->
            <circle :cx="xScale1(0)" :cy="yScale1(0)" r="6" :fill="colors.cyan" />
            <text :x="xScale1(0)+8" :y="yScale1(0)-6" fill="#ccc" font-size="11">Commit</text>
            <!-- Tatonnement path -->
            <path v-if="tatSvgPath" :d="tatSvgPath"
              :stroke="colors.yellow" stroke-width="2" fill="none"
              stroke-linejoin="round" />
            <!-- Current position dot -->
            <circle v-if="tatIter > 0 && visibleTatPath.length"
              :cx="xScale1(visibleTatPath[visibleTatPath.length-1][0])"
              :cy="yScale1(visibleTatPath[visibleTatPath.length-1][1])"
              r="5" :fill="colors.yellow" />
            <!-- Axes -->
            <line :x1="mg.left" :y1="SVG_H-mg.bottom" :x2="SVG_W-mg.right" :y2="SVG_H-mg.bottom"
              stroke="#555" stroke-width="1.5" />
            <line :x1="mg.left" :y1="mg.top" :x2="mg.left" :y2="SVG_H-mg.bottom"
              stroke="#555" stroke-width="1.5" />
            <!-- X ticks -->
            <g v-for="t in xTicks1" :key="'tx'+t.v">
              <line :x1="t.x" :y1="SVG_H-mg.bottom" :x2="t.x" :y2="SVG_H-mg.bottom+4" stroke="#777" />
              <text :x="t.x" :y="SVG_H-mg.bottom+16" text-anchor="middle" fill="#999" font-size="10">{{ t.v.toFixed(1) }}</text>
            </g>
            <!-- Y ticks -->
            <g v-for="t in yTicks1" :key="'ty'+t.v">
              <line :x1="mg.left-4" :y1="t.y" :x2="mg.left" :y2="t.y" stroke="#777" />
              <text :x="mg.left-8" :y="t.y+4" text-anchor="end" fill="#999" font-size="10">{{ t.v.toFixed(1) }}</text>
            </g>
            <!-- Axis labels -->
            <text :x="SVG_W/2" :y="SVG_H-4" text-anchor="middle" fill="#aaa" font-size="12">πᵉ (expected inflation)</text>
            <text :x="16" :y="SVG_H/2" text-anchor="middle" fill="#aaa" font-size="12"
              transform="rotate(-90,16,170)">π (actual inflation)</text>
            <!-- Legend -->
            <line :x1="SVG_W-mg.right-90" :y1="mg.top+12" :x2="SVG_W-mg.right-70" :y2="mg.top+12"
              :stroke="colors.accent" stroke-width="2.5" />
            <text :x="SVG_W-mg.right-66" :y="mg.top+16" fill="#ccc" font-size="10">BR(πᵉ)</text>
            <line :x1="SVG_W-mg.right-90" :y1="mg.top+26" :x2="SVG_W-mg.right-70" :y2="mg.top+26"
              stroke="#555" stroke-width="1.5" stroke-dasharray="4,3" />
            <text :x="SVG_W-mg.right-66" :y="mg.top+30" fill="#ccc" font-size="10">45°</text>
          </svg>
        </div>
      </div>

      <!-- Equation cards -->
      <div class="eq-row">
        <EquationCard
          label="CB Loss"
          :latex="eqLoss"
          description="Barro-Gordon loss: squared inflation plus λ times the squared gap between the surprise-driven output term and the target wedge k."
          purpose="Defines the central bank's quadratic loss function over inflation and output — the standard monetary policy objective."
          intuition="The quadratic form implies symmetric penalties: inflation above or below target is equally costly, as is output above or below potential. The relative weight on inflation vs. output determines the 'hawkishness' of the central bank."
          notation="L — loss function; π — actual inflation; π^e — expected inflation; π − π^e — inflation surprise, which raises output; k — wedge between the output target and potential output; λ — relative weight on the output term"
        />
        <EquationCard
          label="Best Response"
          :latex="eqBR"
          description="Inflation the discretionary central bank chooses for any given expected inflation π^e."
          purpose="The central bank's optimal policy given private sector wage/price-setting expectations."
          intuition="The central bank exploits inflation surprises (π > π^e) to boost output. But private agents anticipate this, setting π^e accordingly — generating the inflation bias in equilibrium. The best-response function is the source of the time-consistency problem."
          notation="π — chosen inflation; π^e — expected inflation; k — output-target wedge above potential; λ — loss weight on output"
        />
        <EquationCard
          label="Nash"
          :latex="eqNash"
          description="Discretionary equilibrium: with π^e = π the best response gives inflation λk, with no output gain."
          purpose="The discretion (Nash) equilibrium: inflation is positive even though output equals potential — pure welfare loss."
          intuition="In Nash equilibrium, π^e = π (expectations are correct), so setting π = BR(π) gives π = λk > 0. Despite higher inflation, output equals potential. Society would prefer the commitment equilibrium π = 0 but cannot achieve it without a credible commitment device."
          notation="\pi^*_{\text{disc}} — discretionary (Nash) equilibrium inflation; λ — loss weight on output; k — output-target wedge above potential"
        />
        <EquationCard
          label="Commitment"
          :latex="eqCommit"
          description="With a credible commitment the bank announces and delivers zero inflation."
          purpose="The first-best outcome under commitment: zero inflation and target output, achieving the social optimum."
          intuition="A committed central bank announces π = 0, private agents set π^e = 0, and both inflation and the output gap are zero. This is better than Nash for everyone — but it requires the CB to resist the temptation to inflate once expectations are set."
          notation="\pi^*_{\text{commit}} — inflation under commitment (= 0); π^e — expected inflation (also 0 under commitment)"
        />
        <EquationCard
          label="Loss Gap"
          :latex="eqBias"
          description="Welfare cost of discretion: Nash loss minus commitment loss"
          purpose="Quantifies the value of commitment as the difference between the discretionary and commitment losses in the Barro-Gordon model."
          intuition="Under discretion π = π^e = λk, so the output term is the same (λ/2)k² as under commitment, and the only extra cost is the inflation term ½(λk)². The gap therefore rises with the square of both the output-target wedge k and the weight λ on output: a policymaker who cares more about output, or aims further above potential, suffers more from its inability to commit. With k = 0 there is no temptation to inflate and the gap vanishes."
          notation="\Delta L — loss under discretion minus loss under commitment; λ — weight on the output (surprise-inflation) term; k — output-target wedge above potential"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Stage reward"
          :latex="eqReward"
          tag="19.2.1"
          description="One-period payoff in LQ Stackelberg problem"
          purpose="The one-period payoff in the LQ Stackelberg game between leader and followers."
          intuition="In the LQ Stackelberg framework, both leader and followers have quadratic objectives. The stage reward is a quadratic form in state z and control u. The leader chooses u to minimize cumulative discounted stage rewards, anticipating the followers' reactions."
          notation="r(y,u) — stage reward; y — augmented state vector [z, x]'; u — leader's control; z — exogenous state; x — follower's jump variable"
        />
        <EquationCard
          label="State transition"
          :latex="eqStateEq"
          tag="19.2.5"
          description="Augmented state y = [z, x]' includes forward-looking variables"
          purpose="Stacks the natural state z_t and the followers' forward-looking variables x_t into one linear law of motion that the leader takes as a constraint."
          intuition="The second block of rows encodes the followers' Euler equations, which are forward-looking: x_t is a jump variable with no initial condition. Writing them as y_{t+1} = Ay_t + Bu_t lets the leader treat the followers' best responses as ordinary state dynamics. Because only z_0 is given, the leader can also choose x_0 — and that freedom is the source of time inconsistency and history-dependent policy."
          notation="y_t — augmented state [z_t, x_t]'; A — transition matrix (after inverting the left-hand matrix in 19.2.3); B — control loading matrix; u_t — leader's control"
        />
        <EquationCard
          label="Stackelberg Bellman (Sub-problem 1)"
          :latex="eqBellman"
          tag="19.4.3"
          description="Value function solves this Bellman equation with leader's choice of u"
          color="cyan"
          purpose="Recursive form of subproblem 1: for a given y, including the jump variables x, the leader's value is today's payoff plus the discounted value of next period's state."
          intuition="Once x is treated as a state like z, subproblem 1 is a standard LQ dynamic program from chapter 5, so the guess v(y) = −y'Py leads to the Riccati equation (19.4.5). The resulting rule u = −Fy feeds back on x_t, which itself carries the leader's past promises — that is how history dependence enters a seemingly Markov problem."
          notation="v(y) — leader's value function in subproblem 1; y — augmented state [z, x]'; u — leader's control; r(y,u) — one-period loss; β — discount factor; y' — next-period state, y' = Ay + Bu"
        />
        <EquationCard
          label="Riccati equation"
          :latex="eqRiccati"
          tag="19.4.5"
          description="Matrix Riccati equation determining the optimal value matrix P"
          color="accent"
          purpose="The matrix Riccati equation whose solution P gives the optimal value matrix for the Stackelberg subproblem."
          intuition="This is the LQ version of the Bellman equation. The solution P = P' > 0 gives V(y) = y'Py. The Riccati iteration converges geometrically, just as value function iteration converges for standard Bellman equations — with the same stability conditions."
          notation="P — symmetric value matrix; A, B — state and control matrices; R, Q — cost matrices; β — discount factor"
        />
      </div>

      <div class="insight-box">
        <strong>Time inconsistency:</strong> Commitment π = 0 is socially optimal but not credible.
        Once the public expects π = 0 the CB's <em>ex-post</em> best response is π = λk/(1+λ) > 0.
        Rational expectations pins the equilibrium at the Nash point π* = λk — the <em>inflation bias</em>.
        Eliminating bias requires a commitment device (reputation, contracts, currency board) —
        the subject of Chs. 24–25 APS/Chang theory.
      </div>
    </section>

    <!-- ══ Section 2: Fiscal Shock Simulation ══════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Three Regimes Under Fiscal Shocks</h2>
      <p class="section-desc">
        Output target k<sub>t</sub> follows an AR(1) with random shocks. Compare three policy regimes:
        <em>Commitment</em> (π = 0 always), <em>Discretion</em> (myopic Nash each period),
        and <em>Cheat-then-revert</em> (exploit credibility for one period then face Nash forever).
      </p>

      <div class="sim-controls">
        <SliderControl label="\rho_k \text{ (persistence)}" :min="0" :max="0.98" :step="0.02" v-model="rhoK" />
        <SliderControl label="\beta \text{ (discount)}" :min="0.7" :max="0.99" :step="0.01" v-model="beta2" />
        <SliderControl label="t^* \text{ (cheat period)}" :min="5" :max="55" :step="1" v-model="cheatT" />
      </div>

      <!-- Inflation paths chart -->
      <div class="chart-label">Inflation path (π_t)</div>
      <svg viewBox="0 0 560 200" style="width:100%;height:auto">
        <!-- Grid -->
        <line v-for="t in xTicks2" :key="'gx2'+t.v"
          :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="SVG_H2-mg2.bottom"
          stroke="#222" stroke-width="0.5" />
        <line v-for="t in yTicksPi2" :key="'gy2'+t.v"
          :x1="mg2.left" :y1="t.y" :x2="SVG_W2-mg2.right" :y2="t.y"
          stroke="#222" stroke-width="0.5" />
        <!-- Cheat marker -->
        <line :x1="cheatX" :y1="mg2.top" :x2="cheatX" :y2="SVG_H2-mg2.bottom"
          :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="5,3" opacity="0.6" />
        <text :x="cheatX+3" :y="mg2.top+11" :fill="colors.yellow" font-size="10">t*</text>
        <!-- Lines -->
        <path :d="piPaths2.discret" :stroke="colors.magenta" stroke-width="1.8" fill="none" />
        <path :d="piPaths2.commit"  :stroke="colors.cyan"    stroke-width="2"   fill="none" stroke-dasharray="6,3" />
        <path :d="piPaths2.cheat"   :stroke="colors.yellow"  stroke-width="1.8" fill="none" stroke-dasharray="3,2" />
        <!-- Axes -->
        <line :x1="mg2.left" :y1="SVG_H2-mg2.bottom" :x2="SVG_W2-mg2.right" :y2="SVG_H2-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="SVG_H2-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <g v-for="t in xTicks2" :key="'tx2'+t.v">
          <text :x="t.x" :y="SVG_H2-mg2.bottom+14" text-anchor="middle" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicksPi2" :key="'ty2'+t.v">
          <text :x="mg2.left-6" :y="t.y+4" text-anchor="end" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="mg2.left-36" :y="SVG_H2/2+4" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg2.left-36},${SVG_H2/2})`">π_t</text>
        <!-- Legend -->
        <line x1="350" y1="26" x2="368" y2="26" :stroke="colors.magenta" stroke-width="2" />
        <text x="372" y="30" fill="#ccc" font-size="10">Discretion</text>
        <line x1="350" y1="40" x2="368" y2="40" :stroke="colors.cyan" stroke-width="2" stroke-dasharray="5,3" />
        <text x="372" y="44" fill="#ccc" font-size="10">Commitment</text>
        <line x1="350" y1="54" x2="368" y2="54" :stroke="colors.yellow" stroke-width="2" stroke-dasharray="3,2" />
        <text x="372" y="58" fill="#ccc" font-size="10">Cheat→Nash</text>
      </svg>

      <!-- Cumulative loss chart -->
      <div class="chart-label">Cumulative discounted loss Σ β<sup>t</sup> L<sub>t</sub></div>
      <svg viewBox="0 0 560 200" style="width:100%;height:auto">
        <line v-for="t in xTicks2" :key="'gxL'+t.v"
          :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="SVG_H2-mg2.bottom"
          stroke="#222" stroke-width="0.5" />
        <line v-for="t in yTicksL2" :key="'gyL'+t.v"
          :x1="mg2.left" :y1="t.y" :x2="SVG_W2-mg2.right" :y2="t.y"
          stroke="#222" stroke-width="0.5" />
        <line :x1="cheatX" :y1="mg2.top" :x2="cheatX" :y2="SVG_H2-mg2.bottom"
          :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="5,3" opacity="0.6" />
        <path :d="lossPaths2.discret" :stroke="colors.magenta" stroke-width="1.8" fill="none" />
        <path :d="lossPaths2.commit"  :stroke="colors.cyan"    stroke-width="2"   fill="none" stroke-dasharray="6,3" />
        <path :d="lossPaths2.cheat"   :stroke="colors.yellow"  stroke-width="1.8" fill="none" stroke-dasharray="3,2" />
        <line :x1="mg2.left" :y1="SVG_H2-mg2.bottom" :x2="SVG_W2-mg2.right" :y2="SVG_H2-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="SVG_H2-mg2.bottom" stroke="#555" stroke-width="1.5" />
        <g v-for="t in xTicks2" :key="'txL'+t.v">
          <text :x="t.x" :y="SVG_H2-mg2.bottom+14" text-anchor="middle" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicksL2" :key="'tyL'+t.v">
          <text :x="mg2.left-6" :y="t.y+4" text-anchor="end" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="mg2.left-36" :y="SVG_H2/2+4" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg2.left-36},${SVG_H2/2})`">Cumul. L</text>
        <text :x="SVG_W2/2" :y="SVG_H2-2" text-anchor="middle" fill="#aaa" font-size="11">Period t</text>
      </svg>

      <!-- Additional Stackelberg equations -->
      <div class="eq-grid">
        <EquationCard
          label="Inner subproblem (x₀ given)"
          :latex="eqValFn"
          tag="19.4.1"
          description="Leader's value: optimise over all feasible (y,u) sequences from y₀"
          purpose="Subproblem 1 of the Stackelberg problem: the leader's maximal discounted payoff from a given full initial state y_0, over all sequences satisfying y_{t+1} = Ay_t + Bu_t."
          intuition="Splitting the problem in two isolates the hard part. Here y_0 = [z_0, x_0]' is taken as fixed, including the followers' initial jump variable, so this is an ordinary optimal-control problem. The answer v(y_0) = −y_0'Py_0 is quadratic in y_0, which makes the second step — choosing x_0 — a simple quadratic maximisation."
          notation="v(y_0) — value of subproblem 1 given initial state y_0; \Omega(y_0) — set of sequences satisfying y_{t+1} = Ay_t + Bu_t from y_0; \tilde{y}_t, \tilde{u}_t — state and control sequences; β — discount factor; r(y_t,u_t) — one-period loss"
        />
        <EquationCard
          label="Sub-problem 2 (choose x₀)"
          :latex="eqSubP2"
          tag="19.4.2"
          description="Given the predetermined z₀, the leader chooses the forward-looking initial state x₀ to maximise v(y₀); the value w depends on z₀ only"
          color="yellow"
          purpose="Subproblem 2: the leader picks the followers' initial jump variable x_0 to maximise the subproblem-1 value, since only z_0 is predetermined."
          intuition="Because x_0 is not inherited from the past, the leader at time 0 chooses it optimally; the first-order condition sets the shadow price of x_0 to zero (∂v/∂x_0 = 0). In later periods the shadow price of x_t is generally not zero — the leader is bound by past promises — so a leader allowed to re-solve at t > 0 would reset it. This is exactly the temptation to deviate that the cheating path in the simulation exploits."
          notation="w(z_0) — leader's value after optimally choosing x_0, a function of the predetermined z_0 only; z_0 — natural (predetermined) initial state; x_0 — followers' initial forward-looking variables; v(y_0) — subproblem-1 value at y_0 = [z_0, x_0]'"
        />
        <EquationCard
          label="Rational-expectations price"
          :latex="eqPriceLevel"
          tag="Ex. 19.2"
          description="Exercise 19.2 (Markov perfect policy): price level when the public expects constant money growth ḡ; here λ is the money-demand parameter, not the loss weight"
          color="magenta"
          purpose="Gives the price level that solves the money holders' forward-looking difference equation p_t = (1−λ)m_t + λp_{t+1} when they expect money to grow at a constant rate ḡ."
          intuition="Today's price level is a weighted average of today's money and tomorrow's expected price, so expected future money growth is capitalised into p_t today. With m_{t+1} = (1+ḡ)m_t, guessing p_t = h̄m_t and matching coefficients gives h̄; faster expected money growth ḡ raises h̄ and the price level today. This forward-looking pricing is the follower behaviour the monetary authority exploits — or must take as given — when choosing u_t."
          notation="p_t — (log) price level; m_t — (log) money supply; \bar{h} — price-money coefficient; λ — weight on next period's price in the money-demand difference equation (not the loss weight above); \bar{g} — constant money growth rate the public expects"
        />
      </div>

      <!-- Cross-link -->
      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 24 APS:</strong> The <em>B(W)</em> operator characterises which
          continuation values support credible commitment. The Nash equilibrium here
          is the worst sustainable plan — the lower bound of the SPE value set.
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 25 Chang:</strong> Replace π with <em>h<sub>t</sub></em> (debasement rate)
          and this becomes the Roman monetary credibility model. The <em>D(Ω)</em> operator
          describes the set of sustainable seigniorage plans.
        </div>
      </div>
    </section>

    <!-- ══ Section 3: Stackelberg plan vs Markov perfect plan (Cagan model) ══ -->
    <section class="viz-section">
      <h2 class="section-title">Solving a Stackelberg Problem: Money and Prices in Cagan's Model <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Exercises 19.1–19.2 apply the machinery of §19.4 to a monetary authority facing Cagan money holders,
        m<sub>t</sub> − p<sub>t</sub> = −α(p<sub>t+1</sub> − p<sub>t</sub>). Money m<sub>t</sub> is the natural state z, the price level
        p<sub>t</sub> is the forward-looking variable x, and the authority picks money growth u<sub>t</sub> = m<sub>t+1</sub> − m<sub>t</sub>
        to minimise Σ β<sup>t</sup>(p<sub>t</sub><sup>2</sup> + u<sub>t</sub><sup>2</sup> + 0.00001 m<sub>t</sub><sup>2</sup>), starting from m<sub>0</sub> = 1.
        The Ramsey (Stackelberg) plan solves the Riccati equation and then chooses p<sub>0</sub>; the Markov perfect plan is the fixed point
        of a sequence of governments that each choose only today's u<sub>t</sub>.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'F = \\beta(Q + \\beta B\'PB)^{-1}B\'PA, \\quad u_t = -F y_t'" label="19.4.6–19.4.7 — Leader's decision rule" tag="19.4.7" color="cyan"
          purpose="Subproblem 1's optimal feedback rule, computed from the fixed point P of the Riccati equation (19.4.5)."
          intuition="The rule feeds back on both money and the price level. Because p_t is a jump variable, feeding back on it is how the leader honours promises made to money holders in earlier periods."
          notation="F — feedback matrix; P — Riccati solution; A, B — transition matrices; Q — weight on u; β — discount factor; y_t = [m_t, p_t]'" />
        <EquationCard :latex="'x_0 = -P_{22}^{-1}P_{21}\\,z_0'" label="19.4.9 — Initial jump variable" tag="19.4.9" color="yellow"
          purpose="Subproblem 2: the leader chooses the followers' initial forward-looking variable to maximise v(y_0) = −y_0'Py_0."
          intuition="Here x_0 is the initial price level. Setting ∂v/∂x_0 = 0 gives a linear rule in the predetermined state m_0."
          notation="x_0 — initial jump variable (p_0); z_0 — natural state (m_0); P_{21}, P_{22} — blocks of P" />
        <EquationCard :latex="'\\mu_{xt} = P_{21}z_t + P_{22}x_t, \\qquad \\mu_{x0} = 0'" label="19.4.10–19.4.11 — Multiplier on the jump variable" tag="19.4.10" color="accent"
          purpose="The shadow price of the forward-looking variable. It is zero at t = 0 and becomes a state variable afterwards."
          intuition="At t = 0 the leader is free to pick p_0, so the multiplier is zero. Later the plan requires μ_xt ≠ 0: the leader is bound by what it promised. A leader allowed to re-optimise at t would reset μ_xt to zero, which is the time inconsistency of the Ramsey plan."
          notation="μ_{xt} — Lagrange multiplier on the implementability condition for x; z_t, x_t — natural and jump states" />
        <EquationCard :latex="'p_t = \\bar h\\,m_t,\\quad \\bar h = \\frac{1-\\lambda}{1-\\lambda(1+\\bar g)},\\quad \\lambda = \\frac{\\alpha}{1+\\alpha}'" label="Exercise 19.2 — Markov perfect price rule" color="magenta"
          purpose="If every future government sets u = ḡm, money holders price money with p = h̄m."
          intuition="Today's government takes h̄ and ḡ of its successors as given and chooses only u_0. A Markov perfect equilibrium is a ḡ that reproduces itself as today's best response."
          notation="ḡ — money growth rate chosen by future governments; h̄ — price-money ratio; λ — forward weight in the Cagan model" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="cgAlpha" :min="0.3" :max="5" :step="0.1" label="\alpha \text{ (semi-elasticity)}" />
          <SliderControl v-model="cgBeta" :min="0.9" :max="0.99" :step="0.005" label="\beta" />
        </div>
        <div class="stat-grid wide">
          <div class="stat-card"><span class="stat-label">Ramsey p₀ = −P₂₂⁻¹P₂₁</span><span class="stat-value" :style="{ color: colors.cyan }">{{ fmt(cgRamsey.x0, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">Markov perfect p₀ = h̄</span><span class="stat-value" :style="{ color: colors.magenta }">{{ fmt(cgMPE.h, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">Ramsey loss</span><span class="stat-value" :style="{ color: colors.cyan }">{{ fmt(cgRamsey.loss, 5) }}</span></div>
          <div class="stat-card"><span class="stat-label">Markov perfect loss (+{{ fmt(cgLossGap, 2) }}%)</span><span class="stat-value" :style="{ color: colors.magenta }">{{ fmt(cgMPE.W, 5) }}</span></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="cgPathSeries" x-label="t" y-label="level (m₀ = 1)" title="Price level and money under the two plans" :x-decimals="0" legend="top-right" />
        <PlotXY :series="cgMuSeries" :hlines="[{ value: 0, color: colors.muted }]" x-label="t" y-label="" title="Ramsey plan: μ_x,t and the temptation to reset" :x-decimals="0" legend="bottom-right" />
      </div>
      <div class="insight-box">
        Both plans contract money (u &lt; 0) to bring prices down, but the Ramsey plan does so with a lower initial price level because money
        holders believe the promised path. The right panel shows why that promise is not credible: after t = 0 the multiplier μ<sub>x,t</sub> is
        nonzero, and a leader who could start over would set a different price level than the one it promised.
      </div>
    </section>

    <!-- ══ Worked examples ══ -->
    <section class="viz-section">
      <h2 class="section-title">Worked Examples</h2>
      <div class="we-stack">
        <WorkedExample title="The two subproblems for Cagan's model" reference="§19.4, Exercise 19.1"
          problem="Using $\alpha$ and $\beta$ from the sliders above, write the problem in the form (19.2.5), solve subproblem 1 by iterating the Riccati equation, choose the initial price level in subproblem 2, and check the multiplier on $p_t$ after date 0."
          :steps="cgSteps"
          conclusion="The leader's plan is a linear rule in $(m_t, p_t)$ plus one extra decision at date 0. The nonzero multiplier $\mu_{xt}$ for $t \ge 1$ is the formal statement that the Ramsey plan is not time consistent." />
        <WorkedExample title="Computing the Markov perfect equilibrium" reference="Exercise 19.2"
          problem="Find the constant money growth rate $\bar g$ and price ratio $\bar h$ such that, if all future governments use $u = \bar g m$, today's government also chooses $u_0 = \bar g m_0$. Same $\alpha, \beta$ as above."
          :steps="cgMpeSteps"
          conclusion="The Markov perfect government cannot influence expectations of future policy, so it cannot use promised future contraction to lower today's price level. Its loss is therefore higher than the Ramsey loss." />
      </div>
    </section>

    <!-- ══ Exercises ══ -->
    <section class="viz-section">
      <h2 class="section-title">Exercises</h2>
      <div class="we-stack">
        <ExerciseCard number="19.A" title="Price level under expected money growth" difficulty="easy" reference="Exercise 19.2"
          prompt="In Cagan's model with $\alpha = 3$, the public expects money to grow at $\bar g = 0.02$ forever. Compute $\bar h = (1-\lambda)/(1-\lambda(1+\bar g))$ with $\lambda = \alpha/(1+\alpha)$."
          :answer="0.25 / (1 - 0.75 * 1.02)" answer-label="$\bar h =$"
          :hints="['$\\lambda = 3/4$, so $1 - \\lambda = 0.25$.', '$\\lambda(1+\\bar g) = 0.75 \\times 1.02 = 0.765$.']"
          :solution="['$\\lambda = \\alpha/(1+\\alpha) = 0.75$.', '$\\bar h = 0.25/(1 - 0.765) = 0.25/0.235 \\approx 1.0638$. Expected money growth of 2% raises today’s price level about 6.4% above the no-growth level $\\bar h = 1$.']" />
        <ExerciseCard number="19.B" title="A scalar Riccati equation" difficulty="medium" reference="eqs. 19.4.5, 19.4.7"
          prompt="Take the scalar case $R = Q = A = B = 1$ and $\beta = 0.95$ of (19.4.5). Compute the feedback coefficient $F = \beta P/(1 + \beta P)$ in $u_t = -F y_t$."
          :answer="0.95 * ((0.9 + Math.sqrt(4.61)) / 1.9) / (1 + 0.95 * ((0.9 + Math.sqrt(4.61)) / 1.9))" answer-label="$F =$"
          :hints="['Multiply $P = 1 + \\beta P - \\beta^2P^2/(1+\\beta P)$ through by $1 + \\beta P$.', 'You get $\\beta P^2 + (1-2\\beta)P - 1 = 0$; take the positive root.']"
          :solution="['Multiplying by $1+\\beta P$: $P + \\beta P^2 = 1 + 2\\beta P$, i.e. $0.95P^2 - 0.9P - 1 = 0$.', '$P = (0.9 + \\sqrt{0.81 + 3.8})/1.9 = (0.9 + 2.1471)/1.9 = 1.6037$.', '$F = 0.95 \\times 1.6037/(1 + 0.95 \\times 1.6037) = 1.5235/2.5235 \\approx 0.6037$.']" />
        <ExerciseCard number="19.C" title="Subproblem 2 by hand" difficulty="medium" reference="eqs. 19.4.8–19.4.9"
          prompt="Subproblem 1 has delivered $v(y_0) = -y_0'Py_0$ with $P = \begin{bmatrix} 2 & -1 \\ -1 & 4 \end{bmatrix}$ and $y_0 = [z_0, x_0]'$. With $z_0 = 1$, compute the leader's value $w(z_0) = \max_{x_0} v(y_0)$."
          :answer="-(2 - 1 / 4)" answer-label="$w(1) =$"
          :hints="['(19.4.9): $x_0 = -P_{22}^{-1}P_{21}z_0$.', 'Substitute back: $w(z_0) = -(P_{11} - P_{12}P_{22}^{-1}P_{21})z_0^2$.']"
          :solution="['$x_0 = -(-1)/4 = 0.25$.', '$v = -(P_{11} + 2P_{21}x_0 + P_{22}x_0^2) = -(2 - 0.5 + 0.25) = -1.75$, which equals $-(2 - 1/4)$.']" />
        <ExerciseCard number="19.D" title="Why the Ramsey plan is not time consistent" difficulty="easy" reference="§19.4.3"
          prompt="In the Stackelberg solution, the multiplier on the forward-looking variable satisfies $\mu_{x0} = 0$, while $\mu_{xt} \neq 0$ for some $t > 0$. What does this imply?"
          :choices="['The leader’s plan is suboptimal from the point of view of date 0.', 'A leader who could re-optimise at date t would reset $\\mu_{xt}$ to zero and choose a different $x_t$, so it would abandon the original plan.', 'Followers are not behaving rationally after date 0.', 'The Riccati equation has no stabilising solution.']"
          :correct-choice="1"
          :solution="['$\\mu_{x0} = 0$ comes from the leader optimally choosing $x_0$ in subproblem 2. At a later date the same reasoning, applied afresh, would again set the multiplier to zero.', 'Since the original plan has $\\mu_{xt} \\neq 0$, the re-optimised choice of $x_t$ differs from the promised one. The plan is optimal at date 0 but not time consistent. Followers are fully rational throughout; their expectations are what the leader exploits at date 0.']" />
        <ExerciseCard number="19.E" title="One step of the Markov perfect iteration" difficulty="hard" reference="Exercise 19.2"
          prompt="Cagan's model with $\alpha = 1$, $\beta = 0.95$, loss $p_t^2 + u_t^2 + 0.00001\,m_t^2$. Future governments are expected to keep money constant ($\bar g = 0$). Compute today's best-response money growth coefficient $u_0/m_0$."
          :answer="-(0.5 + 0.95 * (1.00001 / 0.05)) / (0.25 + 1 + 0.95 * (1.00001 / 0.05))" answer-label="$u_0/m_0 =$"
          :hints="['With $\\bar g = 0$: $\\lambda = 0.5$, $\\bar h = 1$, and the continuation loss per unit of $m_1^2$ is $W = (1 + 0.00001)/(1-\\beta) = 20.0002$.', 'Minimise $p_0^2 + u_0^2 + \\beta W(m_0+u_0)^2$ with $p_0 = \\lambda\\bar h(m_0+u_0) + (1-\\lambda)m_0 = 0.5(m_0 + u_0) + 0.5m_0$.']"
          :solution="['The first-order condition is $2p_0\\lambda\\bar h + 2u_0 + 2\\beta W(m_0+u_0) = 0$.', 'With $\\lambda\\bar h = 0.5$, $p_0 = m_0 + 0.5u_0$, so $0.5(m_0 + 0.5u_0) + u_0 + 19.0002(m_0 + u_0) = 0$.', 'Collecting terms: $u_0(0.25 + 1 + 19.0002) = -(0.5 + 19.0002)m_0$, so $u_0/m_0 = -19.5002/20.2502 \\approx -0.9630$. Iterating this best response converges to the Markov perfect $\\bar g$ shown in the worked example (about $-0.568$ for $\\alpha = 1$).']" />
      </div>
    </section>

  <EquationDrawer :chapter="19" />
  </div>
</template>

<style scoped>
.ch19-wrap { padding: 1rem 1.5rem; }
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }

.viz-section {
  background: #111;
  border: 1px solid #2a2a2a;
  border-radius: 10px;
  padding: 1.5rem;
  margin-bottom: 2rem;
}
.section-title {
  font-size: 1.15rem;
  font-weight: 600;
  color: #e8e8e8;
  margin: 0 0 0.4rem;
}
.section-desc {
  font-size: 0.88rem;
  color: #999;
  margin: 0 0 1.2rem;
  line-height: 1.55;
}

.sec1-layout {
  display: flex;
  gap: 1.5rem;
  align-items: flex-start;
}
.controls-col { flex: 0 0 240px; display: flex; flex-direction: column; gap: 0.75rem; }
.chart-col { flex: 1; }

.stat-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 0.5rem;
  margin-top: 0.25rem;
}
.stat-card {
  background: #181818;
  border: 1px solid #2a2a2a;
  border-radius: 6px;
  padding: 0.5rem 0.7rem;
  display: flex;
  flex-direction: column;
  gap: 0.15rem;
}
.stat-label { font-size: 0.75rem; color: #777; }
.stat-value { font-size: 1.1rem; font-weight: 700; font-variant-numeric: tabular-nums; }

.eq-row {
  display: flex;
  flex-wrap: wrap;
  gap: 0.6rem;
  margin: 1rem 0;
}

.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 0.6rem;
  margin: 0.8rem 0;
}

.insight-box {
  background: #0f1a14;
  border-left: 3px solid v-bind('colors.green');
  padding: 0.75rem 1rem;
  font-size: 0.87rem;
  color: #bbb;
  border-radius: 0 6px 6px 0;
  line-height: 1.55;
}

.sim-controls {
  display: flex;
  gap: 1.5rem;
  flex-wrap: wrap;
  margin-bottom: 1rem;
}
.chart-label {
  font-size: 0.82rem;
  color: #888;
  text-align: center;
  margin-bottom: 4px;
}

.crosslink-card {
  display: flex;
  gap: 1rem;
  background: #161620;
  border: 1px solid #2a2a40;
  border-radius: 8px;
  padding: 0.9rem 1rem;
  font-size: 0.85rem;
  color: #bbb;
  line-height: 1.5;
  align-items: flex-start;
  margin-top: 1rem;
}
.crosslink-icon { font-size: 1.4rem; color: v-bind('colors.accent'); flex-shrink: 0; }
.crosslink-sep { width: 1px; background: #333; align-self: stretch; flex-shrink: 0; }
.section-badge { font-size: 10px; font-weight: 700; color: var(--accent); background: color-mix(in srgb, var(--accent) 12%, transparent); border: 1px solid var(--accent); border-radius: 4px; padding: 2px 7px; margin-left: 8px; vertical-align: middle; }
.controls-row { display: flex; gap: 1.5rem; flex-wrap: wrap; align-items: flex-start; margin: 1rem 0; }
.slider-grid { display: grid; grid-template-columns: 1fr; gap: 0.75rem; flex: 1; min-width: 260px; max-width: 420px; }
.stat-grid.wide { flex: 1; min-width: 300px; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin: 12px 0; }
.we-stack { display: flex; flex-direction: column; gap: 16px; }
</style>