<script setup lang="ts">
// Chapter 30: Matching Model Mechanics — Shimer Puzzle, Hagedorn-Manovskii
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import { useSeededRNG } from '@/composables/useSeededRNG'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ── Shared DMP parameters ─────────────────────────────────────────────────────
const mu   = ref(0.60)
const eta  = ref(0.50)
const s    = ref(0.03)
const r    = ref(0.04)
const k    = ref(0.20)
const beta = ref(0.50)
const yBar = ref(1.00)   // mean productivity

function fTheta(theta: number, muV: number, etaV: number): number {
  return muV * Math.pow(Math.max(theta, 1e-9), 1 - etaV)
}
function qTheta(theta: number, muV: number, etaV: number): number {
  return muV * Math.pow(Math.max(theta, 1e-9), -etaV)
}
function nashWage(theta: number, yV: number, kV: number, bV: number, betaV: number): number {
  return betaV * (yV + kV * theta) + (1 - betaV) * bV
}
// Free entry (29.3.6): (y − w)q(θ) = (r + s)k; with the Nash wage this is (30.2.2):
//   (1 − φ)(y − z)/c = (r + s)/q(θ) + φθ
function freeEntryResidual(theta: number, yV: number, kV: number, bV: number,
  betaV: number, muV: number, etaV: number, rV: number, sV: number): number {
  const w = nashWage(theta, yV, kV, bV, betaV)
  return (yV - w) * qTheta(theta, muV, etaV) - (rV + sV) * kV
}
function solveTheta(yV: number, kV: number, bV: number, betaV: number,
  muV: number, etaV: number, rV: number, sV: number): number {
  const f = (t: number) => freeEntryResidual(t, yV, kV, bV, betaV, muV, etaV, rV, sV)
  let lo = 1e-6, hi = 100
  if (f(lo) <= 0) return lo
  if (f(hi) <= 0) {
    // binary search
    for (let i = 0; i < 80; i++) {
      const mid = (lo + hi) / 2
      if (f(mid) <= 0) hi = mid; else lo = mid
    }
    return (lo + hi) / 2
  }
  return hi  // no solution: very loose market
}

// ── Section 1: Shimer Puzzle ──────────────────────────────────────────────────
// Simulate AR(1) productivity shocks; compute u_t for each y_t
// Compare std(log u)/std(log y) in model vs data (~20)

const rhoY  = ref(0.95)   // AR(1) persistence
const sigY  = ref(0.01)   // AR(1) volatility
const bShim = ref(0.40)   // flow value of unemployment (standard calibration)
const T_SIM = 200          // quarters

const { normal } = useSeededRNG(42)

// Simulate productivity series and equilibrium unemployment
const shimSim = computed(() => {
  const muV = mu.value, etaV = eta.value, sV = s.value, rV = r.value
  const kV = k.value, betaV = beta.value, bV = bShim.value
  const rho = rhoY.value, sig = sigY.value

  const yArr: number[] = new Array(T_SIM)
  const uArr: number[] = new Array(T_SIM)
  const shocks = normal(T_SIM)

  yArr[0] = yBar.value
  for (let t = 1; t < T_SIM; t++) {
    yArr[t] = yBar.value + rho * (yArr[t-1] - yBar.value) + sig * shocks[t]
  }
  for (let t = 0; t < T_SIM; t++) {
    const th = solveTheta(yArr[t], kV, bV, betaV, muV, etaV, rV, sV)
    const fR  = fTheta(th, muV, etaV)
    uArr[t]   = sV / (sV + fR)
  }

  // Log volatilities
  const logY = yArr.map(v => Math.log(v))
  const logU = uArr.map(v => Math.log(Math.max(v, 1e-9)))
  const meanLogY = logY.reduce((a,b) => a+b, 0) / T_SIM
  const meanLogU = logU.reduce((a,b) => a+b, 0) / T_SIM
  const stdLogY = Math.sqrt(logY.reduce((a,v) => a + (v-meanLogY)**2, 0) / T_SIM)
  const stdLogU = Math.sqrt(logU.reduce((a,v) => a + (v-meanLogU)**2, 0) / T_SIM)
  const amplification = stdLogY > 0 ? stdLogU / stdLogY : 0

  return { yArr, uArr, logY, logU, stdLogY, stdLogU, amplification }
})

// Shimer (2005, Table 1), US 1951–2003, quarterly HP-filtered: std(log u) = 0.190,
// std(log v/u) = 0.382, std(log p) = 0.020. So the unemployment ratio is ≈ 9.5 and the
// market-tightness ratio ≈ 19 (the latter is the target for dlogθ/dlogy in Section 2).
const DATA_AMP = 9.5        // std(log u)/std(log y)
const THETA_DATA_AMP = 19   // std(log θ)/std(log y)

// Scatter chart: (y_t, u_t)
const SVG1_W = 420, SVG1_H = 300
const mg1 = { top: 20, right: 20, bottom: 44, left: 56 }

const yMin1 = computed(() => Math.min(...shimSim.value.yArr) * 0.998)
const yMax1 = computed(() => Math.max(...shimSim.value.yArr) * 1.002)
const uMin1 = computed(() => Math.min(...shimSim.value.uArr) * 0.98)
const uMax1 = computed(() => Math.max(...shimSim.value.uArr) * 1.02)

const xS1 = computed(() => d3.scaleLinear([yMin1.value, yMax1.value], [mg1.left, SVG1_W - mg1.right]))
const yS1 = computed(() => d3.scaleLinear([uMin1.value, uMax1.value], [SVG1_H - mg1.bottom, mg1.top]))

// Time series chart
const SVG1b_W = 420, SVG1b_H = 200
const mg1b = { top: 16, right: 20, bottom: 36, left: 56 }
const xSt  = computed(() => d3.scaleLinear([0, T_SIM - 1], [mg1b.left, SVG1b_W - mg1b.right]))
const yStu = computed(() => d3.scaleLinear([uMin1.value, uMax1.value], [SVG1b_H - mg1b.bottom, mg1b.top]))

const uTsPath = computed(() =>
  shimSim.value.uArr.map((u, t) =>
    `${t === 0 ? 'M' : 'L'}${xSt.value(t).toFixed(1)},${yStu.value(u).toFixed(1)}`).join(' '))

// Regression line for scatter
const scatterLine = computed(() => {
  const { yArr, uArr } = shimSim.value
  const n = yArr.length
  const mx = yArr.reduce((a,b)=>a+b,0)/n, my = uArr.reduce((a,b)=>a+b,0)/n
  const num = yArr.reduce((a,v,i) => a + (v-mx)*(uArr[i]-my), 0)
  const den = yArr.reduce((a,v) => a + (v-mx)**2, 0)
  const slope = den > 0 ? num/den : 0
  return { slope, intercept: my - slope*mx }
})

// ── Section 2: Hagedorn-Manovskii Fix ────────────────────────────────────────
// L&S (30.2.4): η_{θ,y} = Υ^Nash · y/(y − z),  Υ^Nash = [(r+s) + φθq] / [α(r+s) + φθq] ∈ [1, 1/α]
// Chart: exact elasticity vs b/y, with y normalised to 1 and b held FIXED IN LEVELS
// (only y moves), as in the fundamental-surplus comparative static.

const byRatio  = ref(0.72)   // b/y ratio (slider)
const sHM      = ref(0.03)
const rHM      = ref(0.04)

// Book closed form (30.2.4) at y = 1, b = by (α = η here since q(θ) = μθ^{−η})
function bookElasticity(by: number, etaV: number, kV: number, betaV: number, muV: number,
  rV: number, sV: number): number {
  const th = solveTheta(1, kV, by, betaV, muV, etaV, rV, sV)
  const fR = fTheta(th, muV, etaV)
  const ups = ((rV + sV) + betaV * fR) / (etaV * (rV + sV) + betaV * fR)
  return ups / (1 - by)
}

// Exact numerical amplification via dθ/dy finite difference
// b is held fixed in levels at b = by·ȳ (ȳ = 1); only y is perturbed. (Holding b/y fixed
// would move b with y and leave only the bounded factor Υ ≈ 1.)
function exactAmp(by: number, etaV: number, kV: number, betaV: number, muV: number,
  rV: number, sV: number): number {
  const dy = 0.001
  const bLevel = by
  const y1 = 1.0 - dy/2, y2 = 1.0 + dy/2
  const th1 = solveTheta(y1, kV, bLevel, betaV, muV, etaV, rV, sV)
  const th2 = solveTheta(y2, kV, bLevel, betaV, muV, etaV, rV, sV)
  if (th1 <= 0 || th2 <= 0) return 0
  return (Math.log(th2) - Math.log(th1)) / (Math.log(y2) - Math.log(y1))
}

const ampCurveData = computed(() => {
  const etaV = eta.value, kV = k.value, betaV = beta.value, muV = mu.value, rV = rHM.value, sV = s.value
  return d3.range(BY_MIN, 0.995, 0.005).map(by => ({
    by,
    amp: exactAmp(by, etaV, kV, betaV, muV, rV, sV),
    book: bookElasticity(by, etaV, kV, betaV, muV, rV, sV)
  }))
})

const ampAtCurrent = computed(() =>
  exactAmp(byRatio.value, eta.value, k.value, beta.value, mu.value, rHM.value, s.value))
const upsAtCurrent = computed(() =>
  bookElasticity(byRatio.value, eta.value, k.value, beta.value, mu.value, rHM.value, s.value) * (1 - byRatio.value))

const SVG2_W = 460, SVG2_H = 300
const mg2 = { top: 24, right: 24, bottom: 48, left: 60 }

const BY_MIN = 0.30
const ampMax = computed(() => Math.min(60, Math.max(...ampCurveData.value.filter(p => isFinite(p.amp)).map(p => p.amp)) * 1.1))
const xS2 = computed(() => d3.scaleLinear([BY_MIN, 0.99], [mg2.left, SVG2_W - mg2.right]))
const yS2 = computed(() => d3.scaleLinear([0, ampMax.value], [SVG2_H - mg2.bottom, mg2.top]))

const ampPath = computed(() => {
  const pts = ampCurveData.value.filter(p => isFinite(p.amp) && p.amp <= ampMax.value)
  return pts.map((p, i) =>
    `${i === 0 ? 'M' : 'L'}${xS2.value(p.by).toFixed(1)},${yS2.value(p.amp).toFixed(1)}`).join(' ')
})

const xTicks2 = computed(() =>
  d3.ticks(BY_MIN, 0.99, 7).map(v => ({ v: v.toFixed(2), x: xS2.value(v), y: SVG2_H - mg2.bottom })))
const yTicks2 = computed(() =>
  d3.ticks(0, ampMax.value, 5).map(v => ({ v: v.toFixed(0), x: mg2.left, y: yS2.value(v) })))

// Reference points
const ampStandard = computed(() => exactAmp(0.40, eta.value, k.value, beta.value, mu.value, rHM.value, s.value))
const ampHM       = computed(() => exactAmp(0.95, eta.value, k.value, beta.value, mu.value, rHM.value, s.value))

// Equations
const eqAR1    = 'y_t = \\bar{y} + \\rho(y_{t-1} - \\bar{y}) + \\sigma_y \\varepsilon_t'
const eqUstar  = 'u_t = \\dfrac{s}{s + f(\\theta^*(y_t))}'
const eqFS     = '\\text{FS fraction} = \\frac{y - z}{y}, \\qquad \\eta_{\\theta,y} = \\Upsilon^{\\text{Nash}}\\,\\frac{y}{y-z}, \\quad 1 \\le \\Upsilon^{\\text{Nash}} \\le \\frac{1}{\\alpha}'
const eqNMamp  = '\\eta_{\\theta,y} = \\frac{(r+s) + \\phi\\,\\theta q(\\theta)}{\\alpha(r+s) + \\phi\\,\\theta q(\\theta)}\\;\\frac{y}{y-z} \\equiv \\Upsilon^{\\text{Nash}}\\,\\frac{y}{y-z}'
// Additional catalog equations — Ch30
// Market tightness elasticity: Nash bargaining (30.2.3)
const eqElasThetaY = '\\frac{d\\theta}{dy} = \\frac{\\frac{1-\\phi}{c}}{\\frac{-q\'(\\theta)(r+s)}{q(\\theta)^2} + \\phi} = \\Upsilon^{\\text{Nash}}\\,\\frac{\\theta}{y-z}'
// Hosios condition for efficiency: φ = α (matching elasticity)
const eqHosios = '\\phi = \\alpha \\implies \\text{decentralised equilibrium is efficient (Hosios 1990)}'
// Firm surplus with fixed matching cost (30.2.12)
const eqFirmSurplus = 'c = [\\beta q(\\theta)]\\,S_f \\implies S_f = \\dfrac{c}{\\beta q(\\theta)}'
// Market tightness JC condition with fixed matching cost (30.2.13)
const eqJCFixed = '\\frac{1-\\phi}{c}[y - z - \\beta(r+s)H] = \\frac{r+s}{q(\\theta)} + \\phi\\theta'
// Sticky wage equilibrium (30.2.15)
const eqStickyW = '\\hat{w} = y - \\dfrac{r+s}{q(\\theta)}\\,c'
// Sticky wage amplification elasticity (30.2.16)
const eqStickyAmp = '\\eta_{\\theta,y} = \\dfrac{1}{\\alpha} \\cdot \\dfrac{y}{y - \\hat{w}} = \\gamma^{\\text{sticky}} \\dfrac{y}{y - \\hat{w}}'
// Nash bargaining surplus share (30.4.8)
const eqNashShare = 'E_i(\\varepsilon) - U_i = \\phi S_i(\\varepsilon) = \\dfrac{\\phi}{1-\\phi}J_i(\\varepsilon)'

// ═══════════════════════════════════════════════════════════════
// SECTION 3: LIFE-CYCLE MATCHING WITH DIRECTED SEARCH (§30.5)
// Workers live T periods (a period is a year). Age-specific submarkets i = 1..T−1.
// Backward recursion: S_T = y − z; q(θ_i) = c / (β J_{i+1}) with J = (1−φ)S  (30.5.5, 30.5.7);
// S_i = y − z − φ/(1−φ)·c·θ_i + β(1−s)S_{i+1}  (30.5.9). Then u_i forward from u_1 = 1 (30.5.16).
// Matching function M = uv/(u^ι + v^ι)^{1/ι} so that q(θ), θq(θ) ∈ [0, 1] at every age.
// ═══════════════════════════════════════════════════════════════

const lcT = ref(40)
const lcZ = ref(0.4)
const lcC = ref(0.3)
const lcS = ref(0.1)
const lcPhi = ref(0.5)
const LC_R = 0.04
const LC_IOTA = 1.25

const lcQ = (t: number) => Math.pow(1 + Math.pow(t, LC_IOTA), -1 / LC_IOTA)
// invert q(θ) = qn for θ (qn < 1)
const lcThetaFromQ = (qn: number) => (qn < 1 ? Math.pow(Math.pow(qn, -LC_IOTA) - 1, 1 / LC_IOTA) : 0)

const lcModel = computed(() => {
  const T = lcT.value, z = lcZ.value, c = lcC.value, s = lcS.value, phi = lcPhi.value
  const y = 1, bet = 1 / (1 + LC_R)
  const S = new Array(T + 2).fill(0)
  const th = new Array(T + 1).fill(0)
  const f = new Array(T + 1).fill(0)
  S[T] = y - z
  for (let i = T - 1; i >= 1; i--) {
    const J = (1 - phi) * S[i + 1]
    const t = J > 0 ? lcThetaFromQ(c / (bet * J)) : 0
    th[i] = t
    f[i] = t * lcQ(t)
    S[i] = y - z - (phi / (1 - phi)) * c * t + bet * (1 - s) * S[i + 1]
  }
  const u = new Array(T + 1).fill(0)
  u[1] = 1
  for (let i = 2; i <= T; i++) u[i] = (1 - f[i - 1]) * u[i - 1] + s * (1 - u[i - 1])
  // Infinite-horizon benchmark (30.2.2): (1−φ)(y−z)/c = (r+s)/q(θ) + φθ
  const g = (t: number) => (1 - phi) * (y - z) / c - (LC_R + s) / lcQ(t) - phi * t
  let thInf = 0
  if (g(1e-9) > 0) {
    let lo = 1e-9, hi = 1e4
    for (let k = 0; k < 120; k++) { const m = Math.sqrt(lo * hi); if (g(m) > 0) lo = m; else hi = m }
    thInf = lo
  }
  const fInf = thInf * lcQ(thInf)
  const uInf = s / (s + fInf)
  // first age at which f_i falls below 90% of the long-horizon rate
  let ageDrop = T
  for (let i = 1; i <= T - 1; i++) { if (fInf > 0 && f[i] < 0.9 * fInf) { ageDrop = i; break } }
  let uMean = 0
  for (let i = 1; i <= T; i++) uMean += u[i]
  uMean /= T
  return { T, th, f, u, S, fInf, uInf, thInf, ageDrop, uMean }
})

const lcFSeries = computed((): PlotSeries[] => {
  const m = lcModel.value
  const pts: [number, number][] = []
  for (let i = 1; i <= m.T - 1; i++) pts.push([i, m.f[i]])
  return [{ name: 'f_i = θ_i q(θ_i)', points: pts, color: colors.accent, kind: 'line' },
    { points: pts, color: colors.accent, kind: 'scatter', r: 2.2 }]
})
const lcUSeries = computed((): PlotSeries[] => {
  const m = lcModel.value
  const pts: [number, number][] = []
  for (let i = 1; i <= m.T; i++) pts.push([i, m.u[i]])
  return [{ name: 'u_i', points: pts, color: colors.cyan, kind: 'line' },
    { points: pts, color: colors.cyan, kind: 'scatter', r: 2.2 }]
})

// ── Worked example 1: fixed matching cost (30.2.13)–(30.2.14)
const fmZ = ref(0.6)
const fmH = ref(2)
const FM = { mu: 0.6, al: 0.5, c: 0.2, phi: 0.5, r: 0.04, s: 0.03 }
function fmTheta(y: number, z: number, H: number): number {
  const bet = 1 / (1 + FM.r)
  const a = bet * (FM.r + FM.s) * H
  const g = (t: number) => (1 - FM.phi) * (y - z - a) / FM.c - (FM.r + FM.s) * Math.pow(t, FM.al) / FM.mu - FM.phi * t
  if (g(1e-10) <= 0) return 0
  let lo = 1e-10, hi = 1e6
  for (let k = 0; k < 160; k++) { const m = Math.sqrt(lo * hi); if (g(m) > 0) lo = m; else hi = m }
  return lo
}
function fmUps(t: number): number {
  const f = FM.mu * Math.pow(t, 1 - FM.al)
  return ((FM.r + FM.s) + FM.phi * f) / (FM.al * (FM.r + FM.s) + FM.phi * f)
}
const fmSteps = computed((): ExampleStep[] => {
  const z = fmZ.value, H = fmH.value
  const bet = 1 / (1 + FM.r)
  const a = bet * (FM.r + FM.s) * H
  const t0 = fmTheta(1, z, 0), tH = fmTheta(1, z, H)
  const u0 = fmUps(t0), uH = fmUps(tH)
  const e0 = u0 / (1 - z), eH = uH / (1 - z - a)
  return [
    { title: 'Annuitize the matching cost', text: 'A one-time cost $H$ paid when a match forms is equivalent to a flow $a$ paid every period the match survives: $\\sum_t \\beta^t(1-s)^t a = H$.', latex: `a = [1-\\beta(1-s)]H = \\beta(r+s)H = \\frac{${fmt(FM.r + FM.s, 2)}}{${fmt(1 + FM.r, 2)}}\\times ${fmt(H, 2)} = ${fmt(a, 4)}` },
    { title: 'Fundamental surplus', text: 'The cost comes off the top of what the match can pay out, so the fundamental surplus shrinks:', latex: `y - z - \\beta(r+s)H = 1 - ${fmt(z, 2)} - ${fmt(a, 4)} = ${fmt(1 - z - a, 4)}` },
    { title: 'Solve (30.2.13) for tightness', text: 'With $q(\\theta) = 0.6\\,\\theta^{-0.5}$, bisect on $\\theta$ until $\\frac{1-\\phi}{c}[y-z-\\beta(r+s)H] = \\frac{r+s}{q(\\theta)} + \\phi\\theta$:', latex: `\\theta_{H} = ${fmt(tH, 4)} \\qquad (\\text{vs. } \\theta_{0} = ${fmt(t0, 4)} \\text{ with } H = 0)` },
    { title: 'Bounded factor', text: 'The job-finding rate is $\\theta q(\\theta) = 0.6\\,\\theta^{0.5}$; plug into $\\Upsilon^{\\text{Nash}}$ with $\\alpha = 0.5$:', latex: `\\Upsilon^{\\text{Nash}} = \\frac{(r+s) + \\phi\\theta q}{\\alpha(r+s) + \\phi\\theta q} = \\frac{${fmt(FM.r + FM.s, 2)} + ${fmt(FM.phi * FM.mu * Math.sqrt(tH), 4)}}{${fmt(FM.al * (FM.r + FM.s), 3)} + ${fmt(FM.phi * FM.mu * Math.sqrt(tH), 4)}} = ${fmt(uH, 4)}` },
    { title: 'Elasticity (30.2.14)', text: 'Multiply by the inverse fundamental-surplus fraction:', latex: `\\eta_{\\theta,y} = ${fmt(uH, 4)} \\times \\frac{1}{${fmt(1 - z - a, 4)}} = ${fmt(eH, 3)} \\qquad (\\text{vs. } ${fmt(u0, 4)} \\times \\tfrac{1}{${fmt(1 - z, 2)}} = ${fmt(e0, 3)} \\text{ with } H = 0)`, result: `\\eta_{\\theta,y} = ${fmt(eH, 3)}` },
  ]
})

// ── Worked example 2: reservation productivity by age (30.4.14), uniform G on [0, 1]
const rpZ = ref(0.6)
const rpF = ref(0.5)
const rpPhi = ref(0.5)
const RP_BETA = 0.96
const rpSteps = computed((): ExampleStep[] => {
  const z = rpZ.value, f = rpF.value, phi = rpPhi.value
  const kk = RP_BETA * (1 - f * phi)
  const R: number[] = [z]
  for (let j = 0; j < 3; j++) R.push(z - kk * (1 - R[j]) ** 2 / 2)
  const D = 1 - 2 * kk * (1 - z)
  const Rinf = D >= 0 ? 1 - (1 - Math.sqrt(D)) / kk : NaN
  return [
    { title: 'Integral for uniform G', text: 'With $G(\\epsilon) = \\epsilon$ on $[0,1]$, $\\int_{R}^{1}[1-G(\\epsilon)]\\,d\\epsilon = (1-R)^2/2$, so (30.4.14a) becomes a one-line recursion:', latex: `R_i = z - \\beta[1-\\theta q(\\theta)\\phi]\\,\\frac{(1-R_{i+1})^2}{2}, \\qquad \\beta[1-\\theta q\\phi] = ${fmt(RP_BETA, 2)}\\times(1 - ${fmt(f, 2)}\\times${fmt(phi, 2)}) = ${fmt(kk, 4)}` },
    { title: 'Last period (30.4.14b)', text: 'A worker of age $T$ has no future, so a match is kept only if it beats leisure:', latex: `R_T = z = ${fmt(z, 4)}` },
    { title: 'One period before retirement', latex: `R_{T-1} = ${fmt(z, 2)} - ${fmt(kk, 4)}\\times\\frac{(1-${fmt(R[0], 4)})^2}{2} = ${fmt(R[1], 4)}` },
    { title: 'Two periods before retirement', latex: `R_{T-2} = ${fmt(z, 2)} - ${fmt(kk, 4)}\\times\\frac{(1-${fmt(R[1], 4)})^2}{2} = ${fmt(R[2], 4)}`, result: `R_{T-2} = ${fmt(R[2], 4)} < R_{T-1} < R_T` },
    { title: 'Long horizon', text: 'Far from retirement $R_i$ converges to the fixed point of the recursion, the larger root of $\\tfrac{k}{2}(1-R)^2 + R - z = 0$ with $k = ' + fmt(kk, 4) + '$:', latex: Number.isFinite(Rinf) ? `R_{\\infty} = 1 - \\frac{1-\\sqrt{1-2k(1-z)}}{k} = ${fmt(Rinf, 4)}` : '\\text{no fixed point with } R \\ge 0' },
  ]
})
</script>

<template>
  <div class="ch30-wrap">

    <!-- ══ Header ══════════════════════════════════════════════════════════ -->
    <header class="ch-header">
      <div class="ch-num mono">Chapter 30</div>
      <h1 class="ch-title">Matching Model Mechanics</h1>
      <p class="ch-subtitle">Shimer puzzle · Fundamental surplus · Hagedorn-Manovskii amplification</p>
    </header>

    <ChapterIntro
      overview="Chapter 30 digs deeper into the mechanics of matching models — heterogeneous workers and firms, directed search (workers choose where to apply), and multi-worker firms. It also covers the Shimer (2005) puzzle: the standard DMP model generates too little unemployment volatility relative to productivity shocks, motivating extensions with wage rigidity or on-the-job search."
      :keyIdeas="[
        'The Shimer puzzle: standard DMP generates unemployment volatility only 1/10 of observed fluctuations in response to productivity shocks. The model needs implausibly large shocks to match business cycle unemployment swings.',
        'Hagedorn-Manovskii fix: if the value of non-employment b is close to productivity p, match surplus is small and unemployment becomes very sensitive to productivity shocks. But this requires b ≈ 0.95p — implying very high welfare from unemployment.',
        'Directed search (Moen 1997): workers choose which submarkets to enter based on posted wages and vacancy ratios. In equilibrium, wages adjust so that all submarkets offer equal expected utility — the directed search version of the Hosios condition is automatically satisfied.',
        'On-the-job search: employed workers continue searching and can move to better-paying firms. This generates wage dispersion among identical workers (the Burdett-Mortensen model) and an endogenous wage-tenure profile as workers climb the job ladder.',
      ]"
    />

    <!-- ══ Section 1: Shimer Puzzle ════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">The Shimer Puzzle: Too Little Unemployment Volatility</h2>
      <p class="section-desc">
        Shimer (2005) showed that the standard DMP model with Nash bargaining generates
        unemployment fluctuations only ~1/10th as large as in the data. With standard
        calibration (b/y ≈ 0.40), profits per match are large, so small productivity
        shocks barely move market tightness θ*. The
        <span :style="{color: colors.accent}">scatter plot</span> shows near-vertical
        fit — almost no co-movement between y and u in the model.
        Data target: std(log u)/std(log y) ≈ {{ DATA_AMP }} (Shimer 2005, Table 1: 0.19/0.02, quarterly HP-filtered;
        the corresponding ratio for θ = v/u is ≈ {{ THETA_DATA_AMP }}).
      </p>

      <div class="eq-grid">
        <EquationCard
          label="AR(1) productivity"
          :latex="eqAR1"
          description="Labor productivity mean-reverts to ȳ with persistence ρ and Gaussian shocks of size σ_y."
          purpose="Generates the exogenous productivity series that drives the Shimer-puzzle simulation."
          intuition="High ρ makes shocks long-lived, so each period's y is close to a permanent level shift — the setting in which a steady-state comparative static dθ*/dy is a good guide to dynamics. σ_y scales the volatility of log y, the denominator of the amplification ratio std(log u)/std(log y). Changing σ_y moves both series proportionally and leaves the ratio almost unchanged: amplification is a property of the matching block, not of the shock process."
          notation="y_t — labor productivity in period t; \bar{y} — mean productivity; \rho — persistence; \sigma_y — shock standard deviation; \varepsilon_t — i.i.d. standard normal shock"
        />
        <EquationCard
          label="Equilibrium unemployment"
          :latex="eqUstar"
          description="Each period unemployment is set at the steady-state level implied by the tightness that free entry delivers for current productivity."
          purpose="Maps simulated productivity into unemployment through equilibrium tightness, so the chart can compare model and data volatility."
          intuition="For each y_t the code solves the free-entry and Nash-wage conditions for θ*(y_t) and plugs the job-finding rate f(θ*) into the flow-balance formula. With Nash bargaining and a modest b/y the wage absorbs most of a productivity gain, so θ* barely moves and u_t is nearly flat — the scatter is almost vertical. Raising b toward y shrinks the fundamental surplus and makes θ*, hence u_t, far more responsive."
          notation="u_t — unemployment rate; s — separation rate; f(\theta) — job-finding rate; \theta^*(y_t) — equilibrium market tightness given productivity y_t"
        />
        <EquationCard label="Hosios efficiency condition" :latex="eqHosios" tag="Hosios" color="green" description="Worker bargaining power φ must equal the matching elasticity α for the decentralised equilibrium to be efficient."
          purpose="States the condition under which the decentralized search equilibrium achieves the social optimum."
          intuition="The matching process creates externalities: more vacancies help workers (thick market) but hurt existing firms (congestion). When φ = α, these externalities exactly cancel — the worker's bargaining share internalizes the matching externalities. When φ ≠ α, there are too many or too few vacancies."
          notation="φ — worker bargaining share; α — elasticity of matching function M(u,v) with respect to v; u — unemployment; v — vacancies"
        />
        <EquationCard
          label="Nash share / worker surplus (30.4.8)"
          :latex="eqNashShare"
          tag="30.4.8"
          color="cyan"
          description="Age-dependent Nash bargaining: worker surplus equals φ/(1−φ) times firm's match value."
          purpose="Splits the match surplus between a worker of age i and the firm in the overlapping-generations matching model of §30.4."
          intuition="The total surplus S_i(ε) = J_i(ε) + E_i(ε) − U_i of a job with productivity ε is shared in fixed proportions, so the worker's and firm's gains are proportional: E − U = φS and J = (1 − φ)S. Because older workers have fewer future periods to enjoy a match, their surplus is smaller, which raises their reservation productivity R_i and lowers their wage. The proportional split also means that firms' incentive to post vacancies depends on the age mix of the unemployed through J_i."
          notation="E_i(\varepsilon) — value of employment for a worker of age i in a job of productivity ε; U_i — value of unemployment at age i; \phi — worker bargaining weight; S_i(\varepsilon) — total match surplus; J_i(\varepsilon) — firm's value of the filled job"
        />
        <EquationCard label="Market tightness elasticity (30.2.3)" :latex="eqElasThetaY" tag="30.2.3" color="yellow" description="Implicit differentiation of (30.2.2): dθ/dy = Υ^Nash·θ/(y − z), so the elasticity is Υ^Nash·y/(y − z)."
          purpose="Differentiates the Nash-bargaining equilibrium condition (30.2.2), (1 − φ)(y − z)/c = (r + s)/q(θ) + φθ, to get the response of market tightness to productivity — the first step to the Shimer puzzle."
          intuition="A rise in y raises the left side of (30.2.2) by (1 − φ)/c; tightness must rise until longer vacancy durations, −q′(θ)(r + s)/q², and higher wages, φ, absorb it. Using α = −q′θ/q rewrites the result as Υ^Nash·θ/(y − z): a bounded factor times θ divided by the fundamental surplus. With z well below y the implied elasticity (dθ/dy)·y/θ is only about 1–2, far below the ≈ 19 in the data — Shimer's critique. A high z (Hagedorn-Manovskii) is needed to amplify."
          notation="θ — market tightness; y — productivity; φ — worker bargaining weight; c — vacancy cost per period; q(θ), q'(θ) — vacancy-filling probability and its derivative; r — interest rate; s — separation rate; \Upsilon^{\text{Nash}} — bounded factor in [1, 1/α]; z — value of leisure"
        />
      </div>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="\rho \text{ (AR(1) persist.)}" :min="0.5" :max="0.99" :step="0.01" v-model="rhoY" :decimals="2" />
          <SliderControl label="\sigma_y \text{ (shock vol.)}" :min="0.001" :max="0.05" :step="0.001" v-model="sigY" :decimals="3" />
          <SliderControl label="b \text{ (UI benefit)}" :min="0.1" :max="0.9" :step="0.02" v-model="bShim" :decimals="2" />
          <SliderControl label="\eta \text{ (match elast.)}" :min="0.1" :max="0.9" :step="0.02" v-model="eta" :decimals="2" />
          <SliderControl label="s \text{ (separation)}" :min="0.01" :max="0.10" :step="0.005" v-model="s" :decimals="3" />

          <div class="amp-card">
            <div class="amp-row">
              <span class="amp-label">Model amplification</span>
              <span class="amp-val" :style="{color: colors.accent}">
                {{ shimSim.amplification.toFixed(2) }}
              </span>
            </div>
            <div class="amp-row">
              <span class="amp-label">Data target (Shimer)</span>
              <span class="amp-val" :style="{color: colors.cyan}">~{{ DATA_AMP }}</span>
            </div>
            <div class="amp-row">
              <span class="amp-label">std(log y)</span>
              <span class="amp-val" :style="{color: colors.muted}">{{ shimSim.stdLogY.toFixed(4) }}</span>
            </div>
            <div class="amp-row">
              <span class="amp-label">std(log u)</span>
              <span class="amp-val" :style="{color: colors.muted}">{{ shimSim.stdLogU.toFixed(4) }}</span>
            </div>
            <div class="amp-gap">
              <div class="amp-bar-bg">
                <div class="amp-bar-fill"
                  :style="{width: Math.min(100, shimSim.amplification/DATA_AMP*100) + '%',
                    background: shimSim.amplification < DATA_AMP*0.5 ? colors.magenta : colors.green}" />
              </div>
              <span class="amp-pct">{{ Math.min(100, (shimSim.amplification/DATA_AMP*100)).toFixed(0) }}% of data</span>
            </div>
          </div>
        </div>

        <div class="chart-col">
          <!-- Scatter (y_t, u_t) -->
          <svg viewBox="0 0 420 300" style="width:100%; height:auto">
            <text :x="(mg1.left+SVG1_W-mg1.right)/2" :y="mg1.top-4"
              text-anchor="middle" :fill="colors.muted" font-size="11">Scatter: (y_t, u_t)</text>

            <!-- Scatter dots -->
            <circle v-for="(y_, t) in shimSim.yArr" :key="'sc'+t"
              :cx="xS1(y_)" :cy="yS1(shimSim.uArr[t])" r="2"
              :fill="colors.accent" opacity="0.5" />

            <!-- Regression line -->
            <line
              :x1="xS1(yMin1)" :y1="yS1(scatterLine.slope*yMin1 + scatterLine.intercept)"
              :x2="xS1(yMax1)" :y2="yS1(scatterLine.slope*yMax1 + scatterLine.intercept)"
              :stroke="colors.yellow" stroke-width="1.8" />

            <!-- Axes -->
            <line :x1="mg1.left" :y1="SVG1_H-mg1.bottom" :x2="SVG1_W-mg1.right" :y2="SVG1_H-mg1.bottom"
              stroke="#555" stroke-width="1" />
            <line :x1="mg1.left" :y1="mg1.top" :x2="mg1.left" :y2="SVG1_H-mg1.bottom"
              stroke="#555" stroke-width="1" />

            <text :x="(mg1.left+SVG1_W-mg1.right)/2" :y="SVG1_H-4"
              text-anchor="middle" :fill="colors.muted" font-size="10">y (productivity)</text>
            <text :x="12" :y="(mg1.top+SVG1_H-mg1.bottom)/2"
              text-anchor="middle" :fill="colors.muted" font-size="10"
              transform="rotate(-90,12,150)">u (unemployment)</text>
          </svg>

          <!-- Time series of u_t -->
          <svg viewBox="0 0 420 200" style="width:100%; height:auto">
            <text :x="mg1b.left" :y="mg1b.top-2" :fill="colors.muted" font-size="10">u_t over 200 quarters</text>
            <path :d="uTsPath" fill="none" :stroke="colors.cyan" stroke-width="1.5" />
            <line :x1="mg1b.left" :y1="SVG1b_H-mg1b.bottom" :x2="SVG1b_W-mg1b.right" :y2="SVG1b_H-mg1b.bottom"
              stroke="#555" stroke-width="1" />
            <line :x1="mg1b.left" :y1="mg1b.top" :x2="mg1b.left" :y2="SVG1b_H-mg1b.bottom"
              stroke="#555" stroke-width="1" />
          </svg>
        </div>
      </div>
    </section>

    <!-- ══ Section 2: Hagedorn-Manovskii Fix ═══════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Fundamental Surplus and Hagedorn-Manovskii (2008)</h2>
      <p class="section-desc">
        Hagedorn and Manovskii (2008) calibrate b ≈ y (UI benefit nearly as large as output),
        making the <em>fundamental surplus</em> FS = y − b ≈ 0.
        A 1% change in y → large % change in profits per match → amplified response in θ*.
        L&amp;S (30.2.4) give dlog(θ)/dlog(y) = Υ<sup>Nash</sup>·y/(y−b), where the bounded factor
        Υ<sup>Nash</sup> ∈ [1, 1/α] stays close to 1, so the inverse fundamental-surplus fraction does the work.
        The curve below holds b fixed in levels and moves only y. At the default parameters the standard
        calibration (b/y = 0.40) gives ≈ 1.8×, while the HM calibration (b/y = 0.95) gives ≈ 25×, enough to match
        the ≈ {{ THETA_DATA_AMP }}× volatility of θ relative to productivity in Shimer's data.
      </p>

      <div class="eq-grid">
        <EquationCard label="Fundamental surplus" :latex="eqFS" tag="FS"
          purpose="Defines the fundamental surplus fraction (y − z)/y — the share of output the invisible hand can allocate to vacancy creation — and states that its inverse, times a bounded factor, is the elasticity of tightness."
          intuition="Workers must receive at least the value of leisure z, so only y − z is available to reward vacancy creation. A 1% change in y is a y/(y − z) percent change in that surplus. Because the first factor Υ^Nash is bounded between 1 and 1/α, a large elasticity of θ requires a small fundamental surplus fraction — the Hagedorn-Manovskii high-z calibration, and the common thread L&amp;S find behind sticky wages and fixed matching costs."
          notation="y — match productivity; z — value of leisure (b in the sliders); \eta_{\theta,y} — elasticity of market tightness with respect to productivity; \Upsilon^{\text{Nash}} — bounded first factor; \alpha — elasticity of matching with respect to unemployment"
        />
        <EquationCard
          label="Elasticity of tightness (30.2.4)"
          :latex="eqNMamp"
          tag="30.2.4"
          description="Exact elasticity: bounded factor Υ^Nash times the inverse fundamental surplus fraction y/(y − z)."
          purpose="Isolates the single number that governs how much a matching model amplifies productivity shocks."
          intuition="The first factor Υ^Nash lies between 1 and 1/α; because the job-finding rate θq(θ) is large relative to r + s, it is close to 1 (about 1.07 at b/y = 0.40 and 1.23 at b/y = 0.95 with the default parameters). The action therefore comes from y/(y − z): with b/y = 0.4 the elasticity is about 1.8, with b/y = 0.95 about 25. The chart computes it by perturbing y with b held fixed; holding b/y fixed instead would cancel the second factor and leave only Υ ≈ 1. Raising the benefit-ratio slider pushes the curve up steeply as the fundamental surplus approaches zero."
          notation="\eta_{\theta,y} — elasticity of market tightness with respect to productivity; r — interest rate; s — separation rate; \phi — worker bargaining weight; \theta q(\theta) — job-finding rate; \alpha — elasticity of matching with respect to unemployment (η in the sliders); y — productivity; z — value of leisure (b in the sliders); \Upsilon^{\text{Nash}} — bounded first factor"
        />
        <EquationCard label="Firm surplus / free entry (30.2.12)" :latex="eqFirmSurplus" tag="30.2.12" color="cyan" description="Free-entry condition with fixed matching cost H: amortised cost equals discounted firm's match surplus."
          purpose="Zero-profit condition for vacancy creation in the fixed-matching-cost model of §30.2.6: the vacancy cost c paid today equals the discounted expected firm surplus from a match next period."
          intuition="A vacancy costs c this period and is filled next period with probability q(θ), delivering the firm's match surplus S_f, discounted by β. Entry continues until c = βq(θ)S_f. In this model the firm also pays a fixed cost H once a match forms, which lowers S_f in (30.2.11) by the annuity β(r + s)H; combining the two expressions for S_f gives (30.2.13)."
          notation="c — vacancy posting cost per period; \beta — discount factor, 1/(1+r); q(θ) — vacancy-filling probability; S_f — firm's match surplus; θ — market tightness"
        />
        <EquationCard
          label="JC curve with matching cost (30.2.13)"
          :latex="eqJCFixed"
          tag="30.2.13"
          color="yellow"
          description="Job-creation condition: profitability gap y−z−β(r+s)H must cover tightness-related costs."
          purpose="Combines Nash bargaining with free entry to pin down equilibrium tightness when firms also pay a fixed cost H on matching."
          intuition="The left side is the firm's share (1 − φ) of the fundamental surplus net of the annuity value β(r+s)H of the fixed matching cost, measured in units of the vacancy cost c; the right side rises with θ through longer vacancy durations (r + s)/q(θ) and the wage term φθ. With H = 0 it reduces to (30.2.2). Subtracting β(r+s)H shrinks the fundamental surplus, so by (30.2.14) the elasticity of θ with respect to y rises — Pissarides's (2009) amplification result. The effect is large only when y − z is already small."
          notation="\phi — worker bargaining weight; c — vacancy posting cost per period; y — productivity; z — value of leisure; \beta — discount factor, 1/(1+r); r — interest rate; s — separation rate; H — fixed matching cost; q(\theta) — vacancy-filling probability; \theta — market tightness"
        />
        <EquationCard
          label="Sticky wage (30.2.15)"
          :latex="eqStickyW"
          tag="30.2.15"
          color="green"
          description="Hall (2005): any constant wage in [z, y−(r+s)c] supports an equilibrium — wages need not move with y."
          purpose="Gives the zero-profit condition for vacancy creation when the wage is a fixed norm ŵ rather than a bargaining outcome."
          intuition="With ŵ fixed, all of a productivity increase flows to the firm's profit y − ŵ, so vacancies must expand until the longer expected vacancy duration 1/q(θ) eats the gain. Nothing in the match forces wages to adjust because any ŵ between z and y − (r + s)c leaves both sides better off than separating. This is Hall's response to the Shimer critique."
          notation="\hat{w} — constant wage norm; y — productivity; r — interest rate; s — separation rate; q(\theta) — vacancy-filling probability; c — vacancy posting cost per period"
        />
        <EquationCard
          label="Sticky wage amplification (30.2.16)"
          :latex="eqStickyAmp"
          tag="30.2.16"
          color="magenta"
          description="Sticky wages amplify: elasticity is γ·y/(y−ŵ) >> Nash bargaining elasticity because ŵ stays fixed."
          purpose="Computes the elasticity of tightness under a constant wage and shows it again factors into a bounded term times an inverse fundamental surplus."
          intuition="The first factor attains its upper bound 1/α, but that bound is modest, so as L&amp;S stress the amplification still comes from y/(y − ŵ). A wage norm close to y makes the relevant surplus y − ŵ small and θ very volatile; setting ŵ = z reproduces the Nash elasticity with φ = 0. Sticky wages thus work by shrinking the appropriately defined fundamental surplus, not by a separate mechanism."
          notation="\eta_{\theta,y} — elasticity of market tightness with respect to productivity; \alpha — elasticity of matching with respect to unemployment; y — productivity; \hat{w} — constant wage norm; \gamma^{\text{sticky}} — bounded first factor, equal to 1/α"
        />
      </div>

      <div class="s2-layout">
        <div class="controls-col">
          <SliderControl label="b/y \text{ (benefit ratio)}" :min="0.50" :max="0.99" :step="0.01" v-model="byRatio" :decimals="2" />
          <SliderControl label="\eta \text{ (match elast.)}" :min="0.1" :max="0.9" :step="0.02" v-model="eta" :decimals="2" />
          <SliderControl label="s \text{ (separation)}" :min="0.01" :max="0.10" :step="0.005" v-model="s" :decimals="3" />

          <div class="hm-card-grid">
            <div class="hm-card">
              <div class="hm-label">Standard (b/y=0.40)</div>
              <div class="hm-val" :style="{color: colors.magenta}">
                {{ isFinite(ampStandard) ? ampStandard.toFixed(1) : '>100' }}×
              </div>
            </div>
            <div class="hm-card">
              <div class="hm-label">HM (b/y=0.95)</div>
              <div class="hm-val" :style="{color: colors.green}">
                {{ isFinite(ampHM) && ampHM < 200 ? ampHM.toFixed(1) : '>100' }}×
              </div>
            </div>
            <div class="hm-card">
              <div class="hm-label">Data: std log θ / std log y</div>
              <div class="hm-val" :style="{color: colors.cyan}">~{{ THETA_DATA_AMP }}×</div>
            </div>
            <div class="hm-card">
              <div class="hm-label">Current (b/y={{ byRatio.toFixed(2) }})</div>
              <div class="hm-val" :style="{color: colors.accent}">
                {{ isFinite(ampAtCurrent) && ampAtCurrent < 200 ? ampAtCurrent.toFixed(1) : '>100' }}×
              </div>
            </div>
            <div class="hm-card">
              <div class="hm-label">Υ<sup>Nash</sup> at current b/y</div>
              <div class="hm-val" :style="{color: colors.muted}">{{ upsAtCurrent.toFixed(3) }}</div>
            </div>
          </div>
        </div>

        <svg viewBox="0 0 460 300" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks2" :key="'g2x'+t.v"
            :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="SVG2_H-mg2.bottom"
            stroke="#1e1e1e" stroke-width="0.8" />
          <line v-for="t in yTicks2" :key="'g2y'+t.v"
            :x1="mg2.left" :y1="t.y" :x2="SVG2_W-mg2.right" :y2="t.y"
            stroke="#1e1e1e" stroke-width="0.8" />

          <!-- Amplification curve -->
          <path :d="ampPath" fill="none" :stroke="colors.accent" stroke-width="2.5" />

          <!-- Data target line: std(log θ)/std(log y) ≈ 19 (Shimer 2005) -->
          <line v-if="THETA_DATA_AMP <= ampMax"
            :x1="mg2.left" :y1="yS2(THETA_DATA_AMP)" :x2="SVG2_W-mg2.right" :y2="yS2(THETA_DATA_AMP)"
            :stroke="colors.cyan" stroke-width="1.5" stroke-dasharray="6,3" />
          <text v-if="THETA_DATA_AMP <= ampMax"
            :x="SVG2_W-mg2.right-4" :y="yS2(THETA_DATA_AMP)-4"
            text-anchor="end" :fill="colors.cyan" font-size="10">data (θ) ≈{{ THETA_DATA_AMP }}×</text>

          <!-- Standard calibration marker (b/y=0.40) -->
          <line :x1="xS2(0.40)" :y1="mg2.top" :x2="xS2(0.40)" :y2="SVG2_H-mg2.bottom"
            :stroke="colors.magenta" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />
          <text :x="xS2(0.40)+3" :y="mg2.top+18" :fill="colors.magenta" font-size="9">Standard</text>

          <!-- HM calibration marker (b/y=0.95) -->
          <line :x1="xS2(0.95)" :y1="mg2.top" :x2="xS2(0.95)" :y2="SVG2_H-mg2.bottom"
            :stroke="colors.green" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />
          <text :x="xS2(0.95)-4" :y="mg2.top+18" text-anchor="end" :fill="colors.green" font-size="9">HM</text>

          <!-- Current b/y slider marker -->
          <line :x1="xS2(byRatio)" :y1="mg2.top" :x2="xS2(byRatio)" :y2="SVG2_H-mg2.bottom"
            :stroke="colors.yellow" stroke-width="2" opacity="0.8" />
          <circle v-if="ampAtCurrent <= ampMax && xS2(byRatio) >= mg2.left"
            :cx="xS2(byRatio)" :cy="yS2(Math.min(ampAtCurrent, ampMax))" r="6"
            :fill="colors.yellow" stroke="#1a1815" stroke-width="1.5" />

          <!-- Axes -->
          <line :x1="mg2.left" :y1="SVG2_H-mg2.bottom" :x2="SVG2_W-mg2.right" :y2="SVG2_H-mg2.bottom"
            stroke="#555" stroke-width="1" />
          <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="SVG2_H-mg2.bottom"
            stroke="#555" stroke-width="1" />

          <text v-for="t in xTicks2" :key="'x2l'+t.v"
            :x="t.x" :y="t.y+14" text-anchor="middle" :fill="colors.muted" font-size="10">{{ t.v }}</text>
          <text v-for="t in yTicks2" :key="'y2l'+t.v"
            :x="t.x-4" :y="t.y+4" text-anchor="end" :fill="colors.muted" font-size="10">{{ t.v }}</text>

          <text :x="(mg2.left+SVG2_W-mg2.right)/2" :y="SVG2_H-4"
            text-anchor="middle" :fill="colors.muted" font-size="11">b/y (UI benefit ratio)</text>
          <text :x="14" :y="(mg2.top+SVG2_H-mg2.bottom)/2"
            text-anchor="middle" :fill="colors.muted" font-size="11"
            transform="rotate(-90,14,150)">Amplification dlogθ/dlogy</text>
        </svg>
      </div>
    </section>

    <!-- ══ Section 3: Life-cycle matching (§30.5) ═══════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Job Finding over the Life Cycle (§30.5) <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        In §30.5 workers live for T periods and firms direct their vacancies to age-specific submarkets.
        The model is block recursive: tightness θ<sub>i</sub> in the submarket for age i depends only on the value of a
        match with a worker of age i + 1, so it can be computed backward from retirement without knowing the
        distribution of unemployment. Unemployment by age then follows forward from u<sub>1</sub> = 1.
        Here a period is a year, y = 1, r = 0.04, and the matching function is
        M(u, v) = uv/(u<sup>ι</sup> + v<sup>ι</sup>)<sup>1/ι</sup> with ι = 1.25, which keeps both q(θ) and θq(θ) between 0 and 1
        at every age. The dashed lines show the infinite-horizon benchmark (30.2.2).
      </p>

      <div class="eq-grid">
        <EquationCard :latex="'q(\\theta_i) = \\frac{c}{\\beta J_{i+1}}'" label="Free entry by age (30.5.5)" tag="30.5.5"
          purpose="Zero-profit condition for vacancies aimed at unemployed workers of age i: the vacancy cost equals the discounted value of the job the firm gets if it fills the vacancy."
          intuition="A match formed this period starts producing next period, when the worker is age i + 1. Close to retirement J_{i+1} is small because the job has few periods left, so free entry requires a high vacancy-filling probability q(θ_i), which means a low θ_i and a low job-finding rate."
          notation="q(\theta_i) — vacancy-filling probability in the age-i submarket; c — vacancy cost per period; \beta — discount factor 1/(1+r); J_{i+1} — firm value of a job filled by a worker of age i+1" />
        <EquationCard :latex="'S_i = y - z - \\frac{\\phi}{1-\\phi}c\\,\\theta_i + \\beta(1-s)S_{i+1}'" label="Match surplus by age (30.5.9)" tag="30.5.9" color="yellow"
          purpose="Backward recursion for the surplus of a match with a worker of age i, starting from S_T = y − z in the last working period."
          intuition="Each period the match produces y − z over the worker's leisure, minus the worker's search premium φ/(1−φ)·cθ_i that the outside option commands, plus the discounted surplus next period if the match survives. The sum runs only to T, so the surplus falls as retirement approaches. With J = (1 − φ)S this feeds back into (30.5.5)."
          notation="S_i — total match surplus at age i; y — productivity; z — value of leisure; \phi — worker bargaining weight; c — vacancy cost; \theta_i — tightness in submarket i; s — separation probability" />
        <EquationCard :latex="'u_i = \\left[1 - \\theta_{i-1}q(\\theta_{i-1})\\right]u_{i-1} + s(1 - u_{i-1})'" label="Unemployment by age (30.5.16)" tag="30.5.16" color="cyan"
          purpose="Law of motion for the unemployment rate of a cohort as it ages, computed after the tightness profile is known."
          intuition="Unemployed workers of age i − 1 find jobs with probability θ_{i−1}q(θ_{i−1}); employed workers lose them with probability s. Entrants start unemployed, so u_i falls quickly toward s/(s + f) and rises again when the job-finding rate collapses before retirement."
          notation="u_i — unemployment rate at age i; \theta_{i-1}q(\theta_{i-1}) — job-finding probability at age i−1; s — separation probability" />
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="lcT" :min="10" :max="45" :step="1" label="T \text{ (working years)}" :decimals="0" />
          <SliderControl v-model="lcZ" :min="0.2" :max="0.8" :step="0.01" label="z" :decimals="2" />
          <SliderControl v-model="lcC" :min="0.1" :max="1" :step="0.01" label="c" :decimals="2" />
          <SliderControl v-model="lcS" :min="0.03" :max="0.3" :step="0.01" label="s" :decimals="2" />
          <SliderControl v-model="lcPhi" :min="0.2" :max="0.8" :step="0.01" label="\phi" :decimals="2" />
        </div>
        <div class="hm-card-grid">
          <div class="hm-card"><div class="hm-label">f* (infinite horizon)</div><div class="hm-val" :style="{ color: colors.accent }">{{ fmt(lcModel.fInf, 3) }}</div></div>
          <div class="hm-card"><div class="hm-label">u* = s/(s + f*)</div><div class="hm-val" :style="{ color: colors.cyan }">{{ fmt(lcModel.uInf, 3) }}</div></div>
          <div class="hm-card"><div class="hm-label">f at age T − 1</div><div class="hm-val" :style="{ color: colors.magenta }">{{ fmt(lcModel.f[lcModel.T - 1], 3) }}</div></div>
          <div class="hm-card"><div class="hm-label">f &lt; 0.9 f* from age</div><div class="hm-val" :style="{ color: colors.yellow }">{{ lcModel.fInf > 0 ? lcModel.ageDrop : '—' }}</div></div>
          <div class="hm-card"><div class="hm-label">lifetime mean u</div><div class="hm-val" :style="{ color: colors.green }">{{ fmt(lcModel.uMean, 3) }}</div></div>
        </div>
      </div>

      <div class="two-charts">
        <PlotXY :series="lcFSeries" :hlines="[{ value: lcModel.fInf, label: 'f* (T = ∞)', color: colors.muted, dashed: true }]"
          :x-domain="[1, lcModel.T]" :y-domain="[0, 1]" x-label="age i (years in the labor market)" y-label="job-finding probability"
          title="Job-finding probability by age" legend="bottom-left" :x-decimals="0" />
        <PlotXY :series="lcUSeries" :hlines="[{ value: lcModel.uInf, label: 'u* (T = ∞)', color: colors.muted, dashed: true }]"
          :x-domain="[1, lcModel.T]" :y-domain="[0, 1]" x-label="age i (years in the labor market)" y-label="unemployment rate"
          title="Unemployment rate by age" legend="top-right" :x-decimals="0" />
      </div>
    </section>

    <!-- ══ Worked examples ══════════════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="A fixed matching cost shrinks the fundamental surplus" reference="§30.2.6"
        problem="Nash bargaining with $\phi = 0.5$, vacancy cost $c = 0.2$, $r = 0.04$, $s = 0.03$, $\beta = 1/(1+r)$, $y = 1$ and $q(\theta) = 0.6\,\theta^{-0.5}$ (so $\alpha = 0.5$). Firms pay a one-time cost $H$ when a match forms. Solve (30.2.13) for tightness and compute the elasticity (30.2.14). Compare with $H = 0$."
        :steps="fmSteps"
        conclusion="The bounded factor $\Upsilon^{\text{Nash}}$ barely moves. The elasticity rises because $\beta(r+s)H$ is subtracted from $y - z$. As Ljungqvist and Sargent stress, the cost has a large effect only when $y - z$ is already small: raise $z$ toward 0.85 and the same $H$ multiplies the elasticity several times over.">
        <SliderControl v-model="fmZ" :min="0.4" :max="0.85" :step="0.01" label="z" :decimals="2" />
        <SliderControl v-model="fmH" :min="0" :max="2" :step="0.05" label="H" :decimals="2" />
      </WorkedExample>
      <WorkedExample title="Reservation productivity rises with age" reference="§30.4.2"
        problem="In the overlapping-generations matching model of §30.4, match productivity $\epsilon$ is redrawn each period from $G$. Let $G$ be uniform on $[0, 1]$, $\beta = 0.96$, and take the job-finding probability $\theta q(\theta)$ and bargaining weight $\phi$ as given. Compute the reservation productivities $R_T, R_{T-1}, R_{T-2}$ from (30.4.14) and their long-horizon limit."
        :steps="rpSteps"
        conclusion="Young workers accept matches with productivity below $z$: a match keeps the option to draw a better $\epsilon$ next period, and that option is worth more the longer the remaining working life. At age $T$ the option is gone and $R_T = z$. A higher job-finding probability or bargaining weight lowers $\beta[1 - \theta q\phi]$, which makes unemployment relatively more attractive and raises every $R_i$.">
        <SliderControl v-model="rpZ" :min="0.5" :max="0.95" :step="0.01" label="z" :decimals="2" />
        <SliderControl v-model="rpF" :min="0.1" :max="0.9" :step="0.01" label="\theta q(\theta)" :decimals="2" />
        <SliderControl v-model="rpPhi" :min="0.1" :max="0.9" :step="0.01" label="\phi" :decimals="2" />
      </WorkedExample>
    </section>

    <!-- ══ Exercises ════════════════════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="30.A" title="Elasticity of unemployment to tightness" difficulty="easy" reference="§30.2.1"
        prompt="Steady-state unemployment is $u = s/(s + \theta q(\theta))$. With matching elasticity $\alpha = 0.5$ and $u = 0.05$, compute $\eta_{u,\theta} = \frac{du}{d\theta}\frac{\theta}{u}$."
        :answer="-(1 - 0.5) * (1 - 0.05)" answer-label="$\eta_{u,\theta} =$"
        :hints="['Use $\\theta q^{\\prime}(\\theta)/q(\\theta) = -\\alpha$ when differentiating $s/(s+\\theta q(\\theta))$.', 'The result is $\\eta_{u,\\theta} = -(1-\\alpha)(1-u)$.']"
        :solution="['$\\frac{du}{d\\theta} = -\\frac{s[q + \\theta q^{\\prime}]}{(s+\\theta q)^2} = -(1-\\alpha)\\frac{u\\,q}{s + \\theta q}$.', 'Multiplying by $\\theta/u$ gives $\\eta_{u,\\theta} = -(1-\\alpha)\\frac{\\theta q}{s+\\theta q} = -(1-\\alpha)(1-u) = -0.5 \\times 0.95 = -0.475$.', 'So unemployment moves about half as much (in percent) as tightness. Large swings in $u$ need large swings in $\\theta$.']" />
      <ExerciseCard number="30.B" title="Sticky-wage amplification" difficulty="easy" reference="eq. 30.2.16"
        prompt="With a constant wage norm $\hat w = 0.95$, productivity $y = 1$ and matching elasticity $\alpha = 0.5$, compute the elasticity of market tightness $\eta_{\theta,y}$."
        :answer="(1 / 0.5) * (1 / (1 - 0.95))" answer-label="$\eta_{\theta,y} =$"
        :hints="['Under sticky wages the bounded factor attains its upper bound $1/\\alpha$.']"
        :solution="['(30.2.16): $\\eta_{\\theta,y} = \\frac{1}{\\alpha}\\,\\frac{y}{y - \\hat w} = 2 \\times \\frac{1}{0.05} = 40$.', 'The fundamental surplus is now $y - \\hat w = 0.05$, so 1/20 of output. The amplification comes from that small number, not from the factor $1/\\alpha = 2$.']" />
      <ExerciseCard number="30.C" title="Alternating-offer wage" difficulty="medium" reference="eq. 30.2.24"
        prompt="In Hall–Milgrom alternating-offer bargaining with breakdown probability $\delta = s$, let $\tilde\beta = \beta(1-s) = 0.9$, $z = 0.4$, $y = 1$ and delay cost $\gamma = 0.1$. Compute the wage $w^f$ the firm offers on first meeting."
        :answer="(0.4 + 0.9 * 1.1) / 1.9" answer-label="$w^f =$"
        :hints="['Solve $w^f = (1-\\tilde\\beta)z + \\tilde\\beta w^w$ and $y - w^w = -(1-\\tilde\\beta)\\gamma + \\tilde\\beta(y - w^f)$ together.', 'The solution is $w^f = [z + \\tilde\\beta(y+\\gamma)]/(1+\\tilde\\beta)$.']"
        :solution="['From (30.2.23), $w^w = (1-\\tilde\\beta)(y+\\gamma) + \\tilde\\beta w^f$. Substituting into (30.2.22): $w^f = (1-\\tilde\\beta)z + \\tilde\\beta(1-\\tilde\\beta)(y+\\gamma) + \\tilde\\beta^2 w^f$.', 'Divide by $1-\\tilde\\beta^2 = (1-\\tilde\\beta)(1+\\tilde\\beta)$: $w^f = \\frac{z + \\tilde\\beta(y+\\gamma)}{1+\\tilde\\beta} = \\frac{0.4 + 0.9 \\times 1.1}{1.9} = \\frac{1.39}{1.9} \\approx 0.7316$.', 'The outside value $U$ does not appear: with $\\delta = s$ it drops out of (30.2.21). By (30.2.26) the fundamental surplus is $y - z - \\tilde\\beta\\gamma = 0.51$.']" />
      <ExerciseCard number="30.D" title="Elasticity with a fixed matching cost" difficulty="medium" reference="eq. 30.2.14"
        prompt="Let $y = 1$, $z = 0.6$, $r = 0.04$, $s = 0.03$, $\beta = 1/1.04$ and a fixed matching cost $H = 2$. Take the bounded factor as $\Upsilon^{\text{Nash}} = 1.1$. Compute $\eta_{\theta,y}$ from (30.2.14)."
        :answer="1.1 / (1 - 0.6 - 0.07 * 2 / 1.04)" answer-label="$\eta_{\theta,y} =$"
        :hints="['First annuitize: $\\beta(r+s)H = 0.07 \\times 2 / 1.04$.', 'Then $\\eta_{\\theta,y} = \\Upsilon^{\\text{Nash}}\\, y/(y - z - \\beta(r+s)H)$.']"
        :solution="['$\\beta(r+s)H = 0.14/1.04 = 0.13462$.', 'The fundamental surplus is $1 - 0.6 - 0.13462 = 0.26538$.', '$\\eta_{\\theta,y} = 1.1/0.26538 \\approx 4.145$, compared with $1.1/0.4 = 2.75$ without the cost.']" />
      <ExerciseCard number="30.E" title="Reservation productivity two years before retirement" difficulty="hard" reference="eq. 30.4.14"
        prompt="With $G$ uniform on $[0,1]$, $z = 0.6$, $\beta = 0.96$, job-finding probability $\theta q(\theta) = 0.5$ and $\phi = 0.5$, compute $R_{T-2}$ from $R_i = z - \beta[1-\theta q(\theta)\phi]\int_{R_{i+1}}^{1}[1-G(\epsilon)]\,d\epsilon$ and $R_T = z$."
        :answer="0.6 - 0.72 * Math.pow(1 - (0.6 - 0.72 * 0.16 / 2), 2) / 2" answer-label="$R_{T-2} =$"
        :hints="['For the uniform distribution, $\\int_R^1 (1-\\epsilon)\\,d\\epsilon = (1-R)^2/2$.', '$\\beta[1-\\theta q\\phi] = 0.96 \\times 0.75 = 0.72$.', 'Compute $R_{T-1}$ first, then use it for $R_{T-2}$.']"
        :solution="['$k = \\beta[1-\\theta q\\phi] = 0.72$ and $R_T = 0.6$.', '$R_{T-1} = 0.6 - 0.72 \\times 0.4^2/2 = 0.6 - 0.0576 = 0.5424$.', '$R_{T-2} = 0.6 - 0.72 \\times 0.4576^2/2 = 0.6 - 0.72 \\times 0.10470 = 0.6 - 0.07538 \\approx 0.5246$.', 'The sequence $0.5246 < 0.5424 < 0.6$ shows reservation productivity increasing in age.']" />
      <ExerciseCard number="30.F" title="Why job finding falls near retirement" difficulty="medium" reference="§30.5.2"
        prompt="In the directed-search life-cycle model of §30.5, productivity $y$ and the separation rate $s$ do not depend on age, yet the job-finding probability $\theta_i q(\theta_i)$ falls as workers approach retirement. Why?"
        :choices="['Older workers have more bargaining power, so firms earn less from hiring them.', 'The firm value $J_{i+1}$ of a new match shrinks as the remaining working life shortens, so free entry (30.5.5) requires a higher $q(\\theta_i)$, i.e. lower tightness.', 'Older workers separate from jobs more often.', 'Older unemployed workers search less intensively because their value of leisure is higher.']"
        :correct-choice="1"
        :solution="['Free entry in submarket $i$ is $c = \\beta q(\\theta_i) J_{i+1}$. Nothing in the model makes $\\phi$, $s$, $y$ or $z$ depend on age.', 'What changes with age is the horizon: $J_{i+1} = (1-\\phi)S_{i+1}$ and (30.5.9) sums surplus flows only up to $T$. As $J_{i+1}$ falls, $q(\\theta_i)$ must rise, which requires lower $\\theta_i$ and therefore a lower job-finding probability. At age $T-1$ a new match lasts a single period.']" />
    </section>

  <EquationDrawer :chapter="30" />

  </div>
</template>

<style scoped>
.ch30-wrap {
  
  margin: 0 auto;
  padding: 32px 28px 60px;
  display: flex;
  flex-direction: column;
  gap: 36px;
}
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }

.viz-section { display: flex; flex-direction: column; gap: 16px; }
.section-title { font-size: 17px; font-weight: 600; color: var(--text); margin: 0; }
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }

.eq-row { display: flex; gap: 12px; flex-wrap: wrap; }
.eq-grid { display: flex; gap: 12px; flex-wrap: wrap; }
.s1-layout { display: flex; gap: 24px; align-items: flex-start; flex-wrap: wrap; }
.s2-layout { display: flex; gap: 24px; align-items: flex-start; flex-wrap: wrap; }
.controls-col { display: flex; flex-direction: column; gap: 10px; min-width: 250px; }
.chart-col { display: flex; flex-direction: column; gap: 12px; }

.amp-card {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 12px 14px;
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.amp-row { display: flex; justify-content: space-between; align-items: center; }
.amp-label { font-size: 11px; color: var(--muted); }
.amp-val { font-size: 14px; font-weight: 600; font-family: var(--font-mono); }
.amp-gap { display: flex; align-items: center; gap: 8px; margin-top: 4px; }
.amp-bar-bg { flex: 1; height: 6px; background: var(--border); border-radius: 3px; overflow: hidden; }
.amp-bar-fill { height: 100%; border-radius: 3px; transition: width 0.3s; }
.amp-pct { font-size: 10px; color: var(--muted); font-family: var(--font-mono); min-width: 60px; }

.hm-card-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px;
}
.hm-card {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 8px 10px;
  display: flex;
  flex-direction: column;
  gap: 3px;
}
.hm-label { font-size: 10px; color: var(--muted); }
.hm-val { font-size: 16px; font-weight: 700; font-family: var(--font-mono); }
.section-badge { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; vertical-align: middle; }
.controls-row { display: flex; gap: 32px; align-items: flex-start; flex-wrap: wrap; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; min-width: 280px; flex: 1; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
</style>