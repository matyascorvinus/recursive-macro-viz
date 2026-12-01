<script setup lang="ts">
// Chapter 31: Aggregate Labor Supply — Employment Lotteries, Prescott Taxation
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ── Section 1: Employment Lotteries vs Time Averaging ────────────────────────
// Without lotteries: u(c,h) = log(c) + A·log(1−h), choose h ∈ [0,1]
// With lotteries: U(c,n) = log(c) + A·n·log(1−h̄)  — linear in employment prob n
// Labour supply (no lottery): w·(1−h) = A·c  → h = 1 − A·c/w
// Labour supply (lottery): extensive margin only; individual works h̄ or 0

const A_leis  = ref(1.60)   // leisure weight
const hBar    = ref(0.33)   // fixed hours if employed
const sigma   = ref(1.00)   // CRRA for consumption (1 = log)
const wRange  = [0.1, 3.0]

// ── Utility functions ─────────────────────────────────────────────────────────
// Without lotteries: given wage w and optimal c (normalised, c=1)
// FOC: w = A·c/(1−h)  → h*(w) = 1 − A/w  (interior solution if A/w < 1)
function hNoLottery(w: number, A: number): number {
  const h = 1 - A / w
  return Math.max(0, Math.min(1, h))
}

// With lottery: employment probability n*(w)
// Representative agent solves: max_{n} log(c) + A·n·log(1−h̄)
// Budget: c = w·n·h̄ + (1−n)·b_out  (b_out=0 for simplicity)
// FOC: A·log(1−h̄) + 1/(n·h̄·w) · h̄·w = 0 ?
// Actually linear utility in n → corner: if w·h̄ > −A·log(1−h̄) → n=1 else n=0
// Aggregate: n*(w) = 1 if w > w_res, 0 otherwise
// Reservation wage: w_res s.t. U(work) = U(not work)
// log(w·h̄) + A·log(1−h̄) = log(0) → ill-defined; use standard result:
// w_res·h̄ = −A·log(1−h̄)  (flow value of leisure = wage value)
// Employment prob at aggregate level: smooth via DMP-style matching (for chart)
// For display: treat n as fraction of pop employed at wage w

function wReservation(A: number, hBarV: number): number {
  return -A * Math.log(Math.max(1 - hBarV, 1e-9)) / hBarV
}

// Aggregate hours with no lottery: h*(w) (intensive margin)
// Aggregate hours with lottery:   n*(w)·h̄  (extensive margin only)
// n*(w): smooth version via logistic near w_res for visualization
function nLottery(w: number, A: number, hBarV: number): number {
  const wRes = wReservation(A, hBarV)
  // Sharp: 0 or 1; smooth for display
  const sharpness = 30
  return 1 / (1 + Math.exp(-sharpness * (w - wRes)))
}

// Indifference curves in (h, c) space for no-lottery case
// u(c,h) = log(c) + A·log(1−h) = K  → c = exp(K − A·log(1−h))
function icNoLottery(h: number, K: number, A: number): number {
  return Math.exp(K - A * Math.log(Math.max(1 - h, 0.001)))
}

// Indifference curves for lottery case: U = log(c) + A·n·log(1−h̄) = K
// Along IC: for given n, c = exp(K − A·n·log(1−h̄))
// In (n, c) space: straight line in n since utility linear in n
// In (h=n·h̄, c) space: straight line
function icLottery(h: number, K: number, A: number, hBarV: number): number {
  const n = h / hBarV   // employment prob
  if (n < 0 || n > 1) return NaN
  return Math.exp(K - A * n * Math.log(Math.max(1 - hBarV, 0.001)))
}

// Chart 1: Labour supply curves h vs w
const SVG1_W = 400, SVG1_H = 300
const mg1 = { top: 20, right: 20, bottom: 44, left: 52 }

const xS1 = computed(() => d3.scaleLinear([0, 0.7], [mg1.left, SVG1_W - mg1.right]))
const yS1 = computed(() => d3.scaleLinear(wRange, [SVG1_H - mg1.bottom, mg1.top]))

const noLotteryPath = computed(() => {
  const pts = d3.range(0, 0.71, 0.005).map(h => ({
    h, w: A_leis.value / (1 - h)  // inverse of h*(w) = 1 − A/w
  })).filter(p => p.w >= wRange[0] && p.w <= wRange[1])
  return pts.map((p, i) =>
    `${i === 0 ? 'M' : 'L'}${xS1.value(p.h).toFixed(1)},${yS1.value(p.w).toFixed(1)}`).join(' ')
})

const lotteryPath = computed(() => {
  const hBarV = hBar.value, A = A_leis.value
  const wRes  = wReservation(A, hBarV)
  const pts: Array<{h: number; w: number}> = []
  // Below w_res: n=0 → h=0
  pts.push({ h: 0, w: wRange[0] }, { h: 0, w: wRes })
  // Above w_res: n=1 → h=h̄
  if (wRes <= wRange[1]) {
    pts.push({ h: hBarV, w: wRes }, { h: hBarV, w: wRange[1] })
  }
  const visible = pts.filter(p => p.w >= wRange[0] && p.w <= wRange[1])
  return visible.map((p, i) =>
    `${i === 0 ? 'M' : 'L'}${xS1.value(p.h).toFixed(1)},${yS1.value(p.w).toFixed(1)}`).join(' ')
})

// Chart 2: Indifference curves in (h, c) space
const SVG1b_W = 380, SVG1b_H = 280
const mg1b = { top: 20, right: 20, bottom: 40, left: 50 }
const xS1b = computed(() => d3.scaleLinear([0, 0.65], [mg1b.left, SVG1b_W - mg1b.right]))
const yS1b = computed(() => d3.scaleLinear([0, 3.5], [SVG1b_H - mg1b.bottom, mg1b.top]))

const icLevels = [-0.5, 0.0, 0.5, 1.0]

const icNoLotteryPaths = computed(() =>
  icLevels.map(K => {
    const pts = d3.range(0, 0.62, 0.005).map(h => ({
      h, c: icNoLottery(h, K, A_leis.value)
    })).filter(p => p.c > 0 && p.c <= 3.5)
    return pts.map((p, i) =>
      `${i === 0 ? 'M' : 'L'}${xS1b.value(p.h).toFixed(1)},${yS1b.value(p.c).toFixed(1)}`).join(' ')
  }))

const icLotteryPaths = computed(() =>
  icLevels.map(K => {
    const pts = d3.range(0, hBar.value + 0.001, 0.005).map(h => ({
      h, c: icLottery(h, K, A_leis.value, hBar.value)
    })).filter(p => !isNaN(p.c) && p.c > 0 && p.c <= 3.5)
    return pts.map((p, i) =>
      `${i === 0 ? 'M' : 'L'}${xS1b.value(p.h).toFixed(1)},${yS1b.value(p.c).toFixed(1)}`).join(' ')
  }))

const xTicks1b = computed(() =>
  d3.ticks(0, 0.65, 5).map(v => ({ v: v.toFixed(1), x: xS1b.value(v), y: SVG1b_H - mg1b.bottom })))
const yTicks1b = computed(() =>
  d3.ticks(0, 3.5, 4).map(v => ({ v: v.toFixed(1), x: mg1b.left, y: yS1b.value(v) })))

// ── Section 2: Prescott Taxation & Hours ─────────────────────────────────────
// Prescott (2004): τ_eff explains US vs Europe hours gap
// Model (log utility): u(c,h) = log(c) + A·log(1−h)
// After tax: (1−τ)·w·h = c (budget, k fixed, simplified)
// Labour FOC: (1−τ)·w = A·c/(1−h)
// Capital FOC: r = α·(k/h)^(α−1) − δ  (determines k/h ratio)
// Goods market: c + δ·k = k^α·h^(1−α)
// Solve jointly for (c*, h*, k*)

const tau   = ref(0.40)    // effective tax rate
const alpha = ref(0.36)    // capital share
const delta = ref(0.08)    // depreciation
const A_p   = ref(1.54)    // leisure weight (Prescott calibration)
const r_p   = ref(0.04)    // interest rate

function prescottSS(tauV: number, alphaV: number, deltaV: number, A_pV: number, r_pV: number) {
  // From capital FOC: k/h = (α/(r_p+δ))^(1/(1−α))
  const kh = Math.pow(alphaV / (r_pV + deltaV), 1 / (1 - alphaV))
  // Output per hour: y/h = kh^α
  const yh = Math.pow(kh, alphaV)
  // Wage: w = (1−α)·(k/h)^α = (1−α)·yh
  const w = (1 - alphaV) * yh
  // Labour FOC (1−τ)·w = A·c/(1−h); goods mkt c = yh·h − δ·kh·h = (yh − δ·kh)·h
  // Let γ = yh − δ·kh
  const gamma = yh - deltaV * kh
  // (1−τ)·w·(1−h) = A·c = A·γ·h
  // h·[A·γ + (1−τ)·w] = (1−τ)·w
  const h = (1 - tauV) * w / (A_pV * gamma + (1 - tauV) * w)
  const c = gamma * h
  const k = kh * h
  return { h: Math.max(0.01, Math.min(0.99, h)), c: Math.max(0, c), k: Math.max(0, k), w }
}

const ssCurrent = computed(() => prescottSS(tau.value, alpha.value, delta.value, A_p.value, r_p.value))
const ssUS      = computed(() => prescottSS(0.40, alpha.value, delta.value, A_p.value, r_p.value))
const ssEU      = computed(() => prescottSS(0.55, alpha.value, delta.value, A_p.value, r_p.value))

// Hours vs tau curve
const tauRange = d3.range(0, 0.71, 0.01)
const hoursCurve = computed(() =>
  tauRange.map(tauV => ({
    tau: tauV,
    h: prescottSS(tauV, alpha.value, delta.value, A_p.value, r_p.value).h
  })))

const SVG2_W = 440, SVG2_H = 300
const mg2 = { top: 24, right: 24, bottom: 48, left: 56 }
const xS2 = computed(() => d3.scaleLinear([0, 0.70], [mg2.left, SVG2_W - mg2.right]))
const hMin2 = computed(() => Math.min(...hoursCurve.value.map(p => p.h)) * 0.95)
const hMax2 = computed(() => Math.max(...hoursCurve.value.map(p => p.h)) * 1.05)
const yS2   = computed(() => d3.scaleLinear([hMin2.value, hMax2.value], [SVG2_H - mg2.bottom, mg2.top]))

const hoursPath = computed(() =>
  hoursCurve.value.map((p, i) =>
    `${i === 0 ? 'M' : 'L'}${xS2.value(p.tau).toFixed(1)},${yS2.value(p.h).toFixed(1)}`).join(' '))

const xTicks2 = computed(() =>
  d3.ticks(0, 0.70, 7).map(v => ({ v: (v * 100).toFixed(0) + '%', x: xS2.value(v), y: SVG2_H - mg2.bottom })))
const yTicks2 = computed(() =>
  d3.ticks(hMin2.value, hMax2.value, 5).map(v => ({ v: v.toFixed(2), x: mg2.left, y: yS2.value(v) })))

// Ben-Porath: human capital investment profile over lifecycle
// h_E(t) = fraction of time in education/training — u-shaped? No: declining with age
// Standard: investment fraction n(t) declining from ~0.8 at t=0 to ~0 at retirement
// Ben-Porath: n*(t) = (r+δ_h) / Q(t)  where Q is productivity of human capital
// Simplified: exponential decay n(t) = n0·exp(−λ·t)
// Age groups: 20-25, 25-30, ..., 60-65
const ageGroups = ['20-25', '25-30', '30-35', '35-40', '40-45', '45-50', '50-55', '55-60', '60-65']
const n0BP  = ref(0.55)   // initial training fraction
const lamBP = ref(0.12)   // decay rate

const benPorath = computed(() =>
  ageGroups.map((label, i) => ({
    label,
    n: n0BP.value * Math.exp(-lamBP.value * i * 5)
  })))

const barW = computed(() => {
  const totalW = SVG2_W - mg2.left - mg2.right
  return totalW / ageGroups.length - 4
})

const SVG3_W = 440, SVG3_H = 220
const mg3 = { top: 20, right: 20, bottom: 48, left: 56 }
const xS3 = computed(() => d3.scaleBand(ageGroups, [mg3.left, SVG3_W - mg3.right]).padding(0.15))
const yS3 = computed(() => d3.scaleLinear([0, n0BP.value * 1.1], [SVG3_H - mg3.bottom, mg3.top]))

// Equations
const eqNoLottery  = 'u(c,h) = \\log c + A\\log(1-h), \\quad h \\in [0,1]'
const eqLotteryU   = 'U(c,n) = \\log c + A \\cdot n \\log(1-\\bar{h})'
const eqPrescottFOC = '(1-\\tau)w = \\frac{A \\cdot c}{1-h}'
const eqBenPorath  = 'n_E(t) = n_0 \\, e^{-\\lambda t}'
// Additional catalog equations — Ch31
// Employment lottery: planner's problem (31.5.3)
const eqLotteryPlanner = '\\max_{c,\\bar{n},\\psi}\\left\\{u(c) - \\psi v(\\bar{n})\\right\\}'
// Budget constraint with lottery (31.5.4)
const eqLotteryBC = 'c \\leq \\psi\\,w(\\bar{n} - \\underline{n})\\,\\varepsilon'
// FOC — labour-leisure (31.5.5a)
const eqLotteryFOC = "u'\\!\\left(\\psi w(\\bar{n}-\\underline{n})\\right) w(\\bar{n}-\\underline{n}) = v(\\bar{n})"
// Ben-Porath human capital technology (31.6.1)
const eqBenPorath2 = 'h = m^{\\gamma},\\quad \\gamma \\in (0,1)'
// Ben-Porath optimal career length (31.6.5)
const eqCareerLen = 'T = \\dfrac{1}{(1-\\gamma)B}'
// Ben-Porath budget + FOCs (31.6.3–4a)
const eqBenPBudget = '\\bar{c} \\leq (1-\\tau)m^{\\gamma}T - (1-\\tau\\varepsilon)m,\\quad m^{1-\\gamma} = \\dfrac{\\gamma(1-\\tau)w}{1-\\tau\\varepsilon}T'

// ═══════════════════════════════════════════════════════════════
// SECTION 3: CAREER LENGTH UNDER TAXES, SOCIAL SECURITY AND HUMAN CAPITAL (§31.3, §31.6)
// Time averaging, log utility, lifetime of length 1, no discounting.
//   No rebate: T = 1/B (31.2.11).  Prescott tax-and-transfer: T* = (1−τ)/B (31.3.5).
//   Social security with official retirement age R:
//     T⁺(τ) = (1−τ)/B (31.3.10) if workers retire before R; T⁻(τ) = smaller root of (31.3.13) if after R;
//     T̃ = T⁺ when T⁺ ≤ R, T̃ = T⁻ when T⁻ ≥ R, and T̃ = R (everyone retires at the official age) in between.
//   Human capital with Prescott taxation (31.6.13): T* = (1−τ) / ([1 − γ(1−τ)/(1−τε)] B).
// ═══════════════════════════════════════════════════════════════

const ctB = ref(2.0)
const ctR = ref(0.45)
const ctTau = ref(0.3)
const ctGamma = ref(0.4)
const ctEps = ref(0.5)

const ctPrescott = (tauV: number, B: number) => (1 - tauV) / B
const ctTminus = (tauV: number, B: number) => (1 + B - Math.sqrt((1 + B) ** 2 - 4 * B * (1 - tauV))) / (2 * B)
function ctSocialSecurity(tauV: number, B: number, R: number): { T: number; regime: 'before R' | 'after R' | 'at R'; rho: number } {
  const Tp = ctPrescott(tauV, B), Tm = ctTminus(tauV, B)
  let T: number, regime: 'before R' | 'after R' | 'at R'
  if (Tp <= R) { T = Tp; regime = 'before R' }
  else if (Tm >= R) { T = Tm; regime = 'after R' }
  else { T = R; regime = 'at R' }
  const rho = tauV * T / (1 - Math.max(R, T))   // (31.3.7)
  return { T, regime, rho }
}
const ctHC = (tauV: number, B: number, g: number, eps: number) =>
  Math.min(1, (1 - tauV) / ((1 - g * (1 - tauV) / (1 - tauV * eps)) * B))

const CT_TAUS = Array.from({ length: 91 }, (_, i) => i * 0.01)

const ctCareerSeries = computed((): PlotSeries[] => {
  const B = ctB.value, R = ctR.value
  return [
    { name: 'no rebate: 1/B', points: CT_TAUS.map((t): [number, number] => [t, 1 / B]), color: colors.muted, dashed: true },
    { name: 'Prescott: (1−τ)/B', points: CT_TAUS.map((t): [number, number] => [t, ctPrescott(t, B)]), color: colors.accent, width: 2.4 },
    { name: 'T⁻(τ) (31.3.14)', points: CT_TAUS.map((t): [number, number] => [t, ctTminus(t, B)]), color: colors.magenta, dashed: true, width: 1.4 },
    { name: 'social security T̃', points: CT_TAUS.map((t): [number, number] => [t, ctSocialSecurity(t, B, R).T]), color: colors.cyan, width: 2.4 },
  ]
})
const ctCareerMarkers = computed((): PlotMarker[] => {
  const t = ctTau.value, B = ctB.value
  return [
    { x: t, y: ctPrescott(t, B), color: colors.accent, r: 5 },
    { x: t, y: ctSocialSecurity(t, B, ctR.value).T, color: colors.cyan, r: 5 },
  ]
})

const ctHCSeries = computed((): PlotSeries[] => {
  const B = ctB.value, g = ctGamma.value
  return [
    { name: 'no rebate: 1/((1−γ)B)', points: CT_TAUS.map((t): [number, number] => [t, Math.min(1, 1 / ((1 - g) * B))]), color: colors.muted, dashed: true },
    { name: 'ε = 0', points: CT_TAUS.map((t): [number, number] => [t, ctHC(t, B, g, 0)]), color: colors.magenta },
    { name: `ε = ${ctEps.value.toFixed(2)}`, points: CT_TAUS.map((t): [number, number] => [t, ctHC(t, B, g, ctEps.value)]), color: colors.yellow, width: 2.4 },
    { name: 'ε = 1', points: CT_TAUS.map((t): [number, number] => [t, ctHC(t, B, g, 1)]), color: colors.green },
  ]
})

const ctNow = computed(() => {
  const t = ctTau.value, B = ctB.value
  return {
    prescott: ctPrescott(t, B),
    ss: ctSocialSecurity(t, B, ctR.value),
    hc: ctHC(t, B, ctGamma.value, ctEps.value),
    hc0: Math.min(1, 1 / ((1 - ctGamma.value) * B)),
  }
})

// ── Worked example 1: social security equilibrium (31.3.6)–(31.3.14)
const ssB = ref(2.0)
const ssTau = ref(0.2)
const ssR = ref(0.3)
const ssSteps = computed((): ExampleStep[] => {
  const B = ssB.value, t = ssTau.value, R = ssR.value
  const Tp = ctPrescott(t, B), Tm = ctTminus(t, B)
  const disc = (1 + B) ** 2 - 4 * B * (1 - t)
  const eq = ctSocialSecurity(t, B, R)
  const verdict = eq.regime === 'before R'
    ? `$T^{+} = ${fmt(Tp, 4)} \\le R = ${fmt(R, 2)}$: workers retire **before** the official age, so the benefit $\\rho w(1-R)$ does not depend on their own choice and $\\tilde T = T^{+}$.`
    : eq.regime === 'after R'
      ? `$T^{-} = ${fmt(Tm, 4)} \\ge R = ${fmt(R, 2)}$: workers keep working **past** the official age, every extra year of work costs a year of benefits, and $\\tilde T = T^{-}$.`
      : `$T^{-} = ${fmt(Tm, 4)} < R = ${fmt(R, 2)} < T^{+} = ${fmt(Tp, 4)}$: retiring earlier than $R$ is not worth it, working past $R$ is not worth it either, so everyone retires **at** the official age, $\\tilde T = R$.`
  return [
    { title: 'Retiring before R (31.3.10)', text: 'If $\\tilde T \\le R$, budget balance gives $\\rho w(1-R) = \\tau w\\tilde T$ and the first-order condition (31.3.9) collapses to the Prescott case:', latex: `T^{+}(\\tau) = \\frac{1-\\tau}{B} = \\frac{${fmt(1 - t, 2)}}{${fmt(B, 2)}} = ${fmt(Tp, 4)}` },
    { title: 'Retiring after R (31.3.13)', text: 'If $\\tilde T \\ge R$, then $\\rho = \\tau\\tilde T/(1-\\tilde T)$ and $\\tilde T = (1-\\tau-\\rho)/B$, which rearranges into a quadratic:', latex: `${fmt(B, 2)}\\,\\tilde T^2 - ${fmt(1 + B, 2)}\\,\\tilde T + ${fmt(1 - t, 2)} = 0` },
    { title: 'Smaller root (31.3.14)', latex: `T^{-}(\\tau) = \\frac{${fmt(1 + B, 2)} - \\sqrt{${fmt(disc, 4)}}}{${fmt(2 * B, 2)}} = ${fmt(Tm, 4)}` },
    { title: 'Which regime?', text: verdict, result: `\\tilde T = ${fmt(eq.T, 4)}` },
    { title: 'Replacement rate (31.3.7)', text: 'Benefits are paid from $\\max\\{R, \\tilde T\\}$ until the end of life and are financed by the payroll tax:', latex: `\\rho = \\frac{\\tau\\tilde T}{1-\\max\\{R,\\tilde T\\}} = \\frac{${fmt(t, 2)}\\times ${fmt(eq.T, 4)}}{${fmt(1 - Math.max(R, eq.T), 4)}} = ${fmt(eq.rho, 4)}` },
  ]
})

// ── Worked example 2: a surprise wage change and the retirement date (§31.7)
const shThat = ref(0.6)
const shRatio = ref(1.5)
const SH_T0 = 0.2, SH_B = 2, SH_W = 1
const shSteps = computed((): ExampleStep[] => {
  const th = shThat.value, wh = shRatio.value * SH_W
  const Rbar = SH_T0 + 1 / SH_B
  const tbar = SH_B / (SH_B - 1) * SH_T0
  const A = SH_W * (th - SH_T0) - (SH_W / SH_B) * th
  const Rint = Rbar + (wh - SH_W) / wh * ((SH_B - 1) / SH_B * th - SH_T0)
  const Rhat = Math.min(1, Math.max(th, Rint))
  const corner = Rint !== Rhat
  return [
    { title: 'Original plan (31.7.1)', text: 'Consumption is constant at $\\bar c = w/B$ over the whole life of length 1, and the career lasts $1/B$:', latex: `\\bar c = \\frac{${fmt(SH_W, 0)}}{${fmt(SH_B, 0)}} = ${fmt(SH_W / SH_B, 2)}, \\qquad \\bar R = t_0 + \\frac1B = ${fmt(SH_T0, 2)} + ${fmt(1 / SH_B, 2)} = ${fmt(Rbar, 2)}` },
    { title: 'Debt-repayment date (31.7.3)', text: 'Before $t_0$ the agent borrows to consume; assets turn positive at', latex: `\\bar t = \\frac{B}{B-1}\\,t_0 = ${fmt(tbar, 2)}` },
    { title: 'Assets when the shock hits (31.7.2)', latex: `A(\\hat t) = w(\\hat t - t_0) - \\frac{w}{B}\\hat t = ${fmt(th - SH_T0, 2)} - ${fmt(th / SH_B, 3)} = ${fmt(A, 4)}`, text: `The wage changes to $\\hat w = ${fmt(wh, 2)}$ at $\\hat t = ${fmt(th, 2)}$. The agent is ${A < 0 ? '**still in debt**' : '**already saving** for retirement'}.` },
    { title: 'New retirement age (31.7.6)', latex: `\\hat R = \\bar R + \\frac{\\hat w - w}{\\hat w}\\left(\\frac{B-1}{B}\\hat t - t_0\\right) = ${fmt(Rbar, 2)} + ${fmt((wh - SH_W) / wh, 4)}\\times(${fmt((SH_B - 1) / SH_B * th - SH_T0, 3)}) = ${fmt(Rint, 4)}`, result: corner ? `\\hat R = ${fmt(Rhat, 4)}\\ (\\text{corner})` : `\\hat R = ${fmt(Rhat, 4)}` },
    { title: 'Wealth versus substitution', text: Math.abs(wh - SH_W) < 1e-9 ? 'No change in the wage, so no change in the plan.' : `A ${wh > SH_W ? 'raise' : 'pay cut'} changes the value of the remaining career (a wealth effect) and the reward for each extra year of work (a substitution effect); they push the retirement date in opposite directions. By (31.7.6) the sign of $\\hat R - \\bar R$ is the sign of $(\\hat w - w)(\\hat t - \\bar t)$. ${Math.abs(th - tbar) < 1e-9 ? `The shock hits exactly at $\\bar t = ${fmt(tbar, 2)}$, where the two effects cancel, and the career gets` : `The shock hits ${th < tbar ? 'before' : 'after'} $\\bar t = ${fmt(tbar, 2)}$, so the ${th < tbar ? 'wealth' : 'substitution'} effect dominates and the career gets`} **${Rhat > Rbar ? 'longer' : Rhat < Rbar ? 'shorter' : 'neither longer nor shorter'}**${corner ? ' (the agent retires at once: the corner $\\hat R = \\hat t$)' : ''}.` },
  ]
})
</script>

<template>
  <div class="ch31-wrap">

    <!-- ══ Header ══════════════════════════════════════════════════════════ -->
    <header class="ch-header">
      <div class="ch-num mono">Chapter 31</div>
      <h1 class="ch-title">Aggregate Labor Supply</h1>
      <p class="ch-subtitle">Employment lotteries · Prescott taxation · Ben-Porath human capital</p>
    </header>

    <ChapterIntro
      overview="Chapter 31 studies the labor supply decision over the life cycle and at business cycle frequencies. It distinguishes the intertemporal substitution elasticity (IES) of labor — how responsive hours are to temporary wage changes — from the compensated elasticity. High IES is needed for RBC models to generate observed employment fluctuations, but micro evidence typically finds low elasticities."
      :keyIdeas="[
        'Static labor supply: maximize u(c, 1-l) subject to c = w·l + T. The labor supply elasticity ε = ∂ln(l)/∂ln(w)|_utility determines the trade-off. High ε means wages drive employment; low ε means employment is largely inelastic.',
        'Intertemporal substitution: workers substitute labor intertemporally — work more when wages are high today, leisure more when wages are low. The Frisch elasticity measures this, holding lifetime wealth constant. RBC models require high Frisch elasticity (~3-4); micro estimates are typically 0.5-1.',
        'The extensive margin: most employment variation over the business cycle is on the extensive margin (employment/unemployment transitions) rather than the intensive margin (hours per worker). Models with indivisible labor (Hansen 1985) can match high aggregate elasticity with low individual elasticity.',
        'Female labor supply has high extensive-margin elasticity — significant changes between working and not working — while male hours are relatively stable. Aggregate elasticity is dominated by the behavior of secondary earners and new entrants.',
      ]"
    />

    <!-- ══ Section 1: Employment Lotteries ════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Employment Lotteries: Infinite Frisch Elasticity</h2>
      <p class="section-desc">
        Hansen (1985) and Rogerson (1988) show that with <em>indivisible labor</em>
        (each worker either works h̄ hours or nothing) and employment lotteries,
        the representative-agent utility becomes linear in employment probability n.
        This makes aggregate labour supply infinitely elastic on the extensive margin —
        a key ingredient for large RBC fluctuations.
        <span :style="{color: colors.cyan}">Dashed curves</span> = no-lottery (bowed-out ICs, finite elasticity);
        <span :style="{color: colors.yellow}">solid lines</span> = lottery (linear ICs, infinite elasticity).
      </p>

      <div class="eq-grid">
        <EquationCard
          label="No lottery"
          :latex="eqNoLottery"
          description="Divisible-labor benchmark: each household chooses its own hours h and enjoys log utility over consumption and leisure."
          purpose="Sets the benchmark against which employment lotteries are compared: an individual's labor supply elasticity is governed by curvature in leisure."
          intuition="With log leisure, the marginal disutility of work A/(1 − h) rises steeply as hours increase, so indifference curves in the (h, c) plane are bowed and the Frisch elasticity (1 − h)/h is finite — about 2 at h = 1/3. A wage change therefore moves hours only modestly. Raising A shifts preference toward leisure and lowers hours, but does not change the bowed shape that limits the elasticity; only the lottery's convexification does."
          notation="u(c,h) — period utility; c — consumption; h — hours worked as a fraction of the time endowment; A — weight on leisure"
        />
        <EquationCard label="With lotteries" :latex="eqLotteryU" tag="Lottery utility" color="cyan" description="Hansen-Rogerson: with employment lotteries utility is linear in employment rate n → infinite Frisch elasticity."
          purpose="Shows that employment lotteries linearize utility in the employment rate, giving infinite aggregate labor supply elasticity."
          intuition="Hansen (1985): if agents randomize over full-time employment and unemployment, and share consumption equally, aggregate behavior is as if there is a representative agent with linear disutility of work. This explains how low individual Frisch elasticity is consistent with high aggregate elasticity — the key to reconciling micro and macro evidence."
          notation="U — utility with lotteries; ψ — employment probability; h̄ — hours if employed; u(c) — consumption utility; χ — disutility of work per hour"
        />
        <EquationCard label="Planner's problem (31.5.3)" :latex="eqLotteryPlanner" tag="31.5.3" color="yellow" description="Social planner maximises utility minus disutility of work, subject to budget and feasibility constraints."
          purpose="The social planner's objective in the lottery model: maximize utility minus the social cost of disutility of work."
          intuition="The planner internalizes that employment lotteries allow separating consumption smoothing from labor supply. By randomizing who works, the planner achieves the first-best — consumption is smoothed across all agents while labor is concentrated on those working full time."
          notation="U — social welfare; n — employment rate; ψ — fraction of households employed; h̄ — hours per employed worker; c — consumption; A — weight on leisure"
        />
        <EquationCard
          label="Budget with lottery (31.5.4)"
          :latex="eqLotteryBC"
          tag="31.5.4"
          description="Consumption bounded by wage income of employed fraction ψ working h̄ hours above the minimum n̲."
          purpose="Constrains the planner in the Prescott et al. (2009) intensive-margin model: common consumption cannot exceed the output of the fraction ψ sent to work."
          intuition="Only hours above the threshold n̲ produce effective labor services, n̄ − n̲, capturing set-up costs of holding a job. Because consumption is shared equally but disutility v(n̄) is borne only by workers, the planner can adjust labor on two margins: how many work (ψ) and how long they work (n̄). The resulting FOCs (31.5.5a,b) equate the marginal cost of effective labor across the extensive margin, v(n̄)/(n̄ − n̲), and the intensive margin, v′(n̄)."
          notation="c — consumption per agent; \psi — fraction of agents sent to work (lottery probability); w — wage per unit of effective labor; \bar{n} — hours of an employed agent; \underline{n} — hours threshold below which labor is unproductive; \varepsilon — factor as decoded from the book (the FOC (31.5.5a) uses c = ψw(n̄ − n̲), i.e. ε = 1)"
        />
        <EquationCard label="FOC: labour-leisure (31.5.5a)" :latex="eqLotteryFOC" tag="31.5.5a" color="green" description="Optimality: marginal utility of consumption times wage equals marginal utility of leisure at the optimum."
          purpose="The optimality condition for labor in the lottery model: the wage must equal the marginal rate of substitution between leisure and consumption."
          intuition="This Intratemporal condition must hold for the employment rate to be optimal. Combined with the Euler equation (intertemporal condition), it pins down both consumption and hours. The wedge between the wage and MRS measures how much labor taxes distort labor supply."
          notation="u'(c) — marginal utility of consumption; w — real wage; A — leisure preference weight; h̄ — hours if working; MRS — marginal rate of substitution"
        />
      </div>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="A \text{ (leisure wt.)}" :min="0.5" :max="3.0" :step="0.05" v-model="A_leis" :decimals="2" />
          <SliderControl label="\bar{h} \text{ (hours)}" :min="0.15" :max="0.55" :step="0.01" v-model="hBar" :decimals="2" />

          <div class="info-box">
            <div class="info-row">
              <span class="info-label">Reservation wage w_res</span>
              <span class="info-val" :style="{color: colors.yellow}">
                {{ wReservation(A_leis, hBar).toFixed(3) }}
              </span>
            </div>
            <div class="info-row">
              <span class="info-label">Fixed hours h̄</span>
              <span class="info-val" :style="{color: colors.cyan}">{{ hBar.toFixed(2) }}</span>
            </div>
            <div class="info-row">
              <span class="info-label">Extensive Frisch elasticity</span>
              <span class="info-val" :style="{color: colors.green}">∞</span>
            </div>
          </div>

          <!-- Labour supply chart -->
          <div class="chart-label">Labour supply: h vs wage w</div>
          <svg viewBox="0 0 400 300" style="width:100%; height:auto">
            <!-- Grid -->
            <line v-for="tick in d3.ticks(0, 0.7, 5)" :key="'g1x'+tick"
              :x1="xS1(tick)" :y1="mg1.top" :x2="xS1(tick)" :y2="SVG1_H-mg1.bottom"
              stroke="#1e1e1e" stroke-width="0.8" />
            <!-- No-lottery supply -->
            <path :d="noLotteryPath" fill="none" :stroke="colors.cyan"
              stroke-width="2.2" stroke-dasharray="6,3" />
            <!-- Lottery supply -->
            <path :d="lotteryPath" fill="none" :stroke="colors.yellow" stroke-width="2.5" />

            <!-- h̄ vertical line -->
            <line :x1="xS1(hBar)" :y1="mg1.top" :x2="xS1(hBar)" :y2="SVG1_H-mg1.bottom"
              :stroke="colors.yellow" stroke-width="1" stroke-dasharray="3,3" opacity="0.5" />
            <text :x="xS1(hBar)+3" :y="mg1.top+10" :fill="colors.yellow" font-size="9">h̄</text>

            <!-- Axes -->
            <line :x1="mg1.left" :y1="SVG1_H-mg1.bottom" :x2="SVG1_W-mg1.right" :y2="SVG1_H-mg1.bottom"
              stroke="#555" stroke-width="1" />
            <line :x1="mg1.left" :y1="mg1.top" :x2="mg1.left" :y2="SVG1_H-mg1.bottom"
              stroke="#555" stroke-width="1" />

            <!-- X ticks -->
            <text v-for="tick in d3.ticks(0, 0.7, 5)" :key="'xl1'+tick"
              :x="xS1(tick)" :y="SVG1_H-mg1.bottom+14"
              text-anchor="middle" :fill="colors.muted" font-size="10">{{ tick.toFixed(1) }}</text>
            <!-- Y ticks -->
            <text v-for="tick in d3.ticks(wRange[0], wRange[1], 5)" :key="'yl1'+tick"
              :x="mg1.left-4" :y="yS1(tick)+4"
              text-anchor="end" :fill="colors.muted" font-size="10">{{ tick.toFixed(1) }}</text>

            <text :x="(mg1.left+SVG1_W-mg1.right)/2" :y="SVG1_H-2"
              text-anchor="middle" :fill="colors.muted" font-size="10">h (hours worked)</text>
            <text :x="12" :y="(mg1.top+SVG1_H-mg1.bottom)/2"
              text-anchor="middle" :fill="colors.muted" font-size="10"
              transform="rotate(-90,12,150)">w (wage)</text>

            <!-- Legend -->
            <line :x1="mg1.left+8" :y1="mg1.top+14" :x2="mg1.left+30" :y2="mg1.top+14"
              :stroke="colors.cyan" stroke-width="2" stroke-dasharray="5,2" />
            <text :x="mg1.left+34" :y="mg1.top+18" :fill="colors.cyan" font-size="9">No lottery</text>
            <line :x1="mg1.left+8" :y1="mg1.top+28" :x2="mg1.left+30" :y2="mg1.top+28"
              :stroke="colors.yellow" stroke-width="2" />
            <text :x="mg1.left+34" :y="mg1.top+32" :fill="colors.yellow" font-size="9">Lottery</text>
          </svg>
        </div>

        <!-- Indifference curves -->
        <div class="chart-col">
          <div class="chart-label">Indifference curves in (h, c) space</div>
          <svg viewBox="0 0 380 280" style="width:100%; height:auto">
            <!-- No-lottery ICs (bowed-out) -->
            <path v-for="(path, i) in icNoLotteryPaths" :key="'icnl'+i"
              :d="path" fill="none" :stroke="colors.cyan"
              stroke-width="1.5" stroke-dasharray="5,3" opacity="0.8" />
            <!-- Lottery ICs (straight lines) -->
            <path v-for="(path, i) in icLotteryPaths" :key="'icl'+i"
              :d="path" fill="none" :stroke="colors.yellow" stroke-width="1.8" opacity="0.9" />

            <!-- h̄ boundary -->
            <line :x1="xS1b(hBar)" :y1="mg1b.top" :x2="xS1b(hBar)" :y2="SVG1b_H-mg1b.bottom"
              :stroke="colors.yellow" stroke-width="1" stroke-dasharray="3,3" opacity="0.5" />
            <text :x="xS1b(hBar)+3" :y="mg1b.top+10" :fill="colors.yellow" font-size="9">h̄={{ hBar.toFixed(2) }}</text>

            <!-- Axes -->
            <line :x1="mg1b.left" :y1="SVG1b_H-mg1b.bottom" :x2="SVG1b_W-mg1b.right" :y2="SVG1b_H-mg1b.bottom"
              stroke="#555" stroke-width="1" />
            <line :x1="mg1b.left" :y1="mg1b.top" :x2="mg1b.left" :y2="SVG1b_H-mg1b.bottom"
              stroke="#555" stroke-width="1" />

            <text v-for="t in xTicks1b" :key="'x1bl'+t.v"
              :x="t.x" :y="t.y+14" text-anchor="middle" :fill="colors.muted" font-size="10">{{ t.v }}</text>
            <text v-for="t in yTicks1b" :key="'y1bl'+t.v"
              :x="t.x-4" :y="t.y+4" text-anchor="end" :fill="colors.muted" font-size="10">{{ t.v }}</text>

            <text :x="(mg1b.left+SVG1b_W-mg1b.right)/2" :y="SVG1b_H-2"
              text-anchor="middle" :fill="colors.muted" font-size="10">h (hours)</text>
            <text :x="12" :y="(mg1b.top+SVG1b_H-mg1b.bottom)/2"
              text-anchor="middle" :fill="colors.muted" font-size="10"
              transform="rotate(-90,12,140)">c (consumption)</text>

            <!-- Note -->
            <text :x="SVG1b_W-mg1b.right-4" :y="mg1b.top+14"
              text-anchor="end" :fill="colors.cyan" font-size="9">Bowed = finite elasticity</text>
            <text :x="SVG1b_W-mg1b.right-4" :y="mg1b.top+26"
              text-anchor="end" :fill="colors.yellow" font-size="9">Linear = infinite elasticity</text>
          </svg>
        </div>
      </div>
    </section>

    <!-- ══ Section 2: Prescott Taxation ════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Prescott (2004): Taxes and Hours Worked</h2>
      <p class="section-desc">
        Prescott (2004) argues that higher effective tax rates in Europe relative to the US
        explain the hours gap. From the log-utility labour FOC:
        (1−τ)·w = A·c/(1−h). Higher τ lowers the after-tax return to work,
        shifting the equilibrium toward more leisure. Calibrated to US (τ≈40%, h≈0.25)
        and European (τ≈55%, h≈0.19) benchmarks.
        The Ben-Porath profile shows how training intensity declines with age.
      </p>

      <div class="eq-grid">
        <EquationCard label="Prescott labour FOC" :latex="eqPrescottFOC" tag="Prescott" color="cyan" description="After-tax wage equals MRS of leisure to consumption: taxes compress hours by raising the leisure-wage wedge."
          purpose="Prescott's (2004) optimality condition: the after-tax wage equals the MRS of leisure to consumption."
          intuition="Prescott argued that differences in hours worked between the US and Europe can be explained entirely by tax differences. The model predicts that a 10 percentage point increase in the labor tax rate reduces hours by ~5-8%, consistent with cross-country evidence."
          notation="τ — labor income tax rate; w — pre-tax wage; c — consumption; A — leisure weight; n — hours worked; MRS — marginal rate of substitution of leisure for consumption, A·c/(1−h)"
        />
        <EquationCard label="Ben-Porath training (31.6.1)" :latex="eqBenPorath2" tag="31.6.1" color="yellow" description="Human capital produced from training time m with diminishing returns; γ governs the tax-sensitivity of human capital."
          purpose="The human capital production function: training time m produces new human capital with diminishing returns."
          intuition="The Ben-Porath model explains the life-cycle pattern of human capital investment: heavy training when young (high return), declining to zero near retirement (short payoff horizon). The parameter γ governs how quickly returns diminish and how sensitive training is to taxation."
          notation="ΔH — human capital investment; m — training time; γ — returns-to-scale parameter; H — current human capital stock"
        />
        <EquationCard
          label="Budget + FOC: Ben-Porath (31.6.3–4a)"
          :latex="eqBenPBudget"
          tag="31.6.3–4a"
          description="Optimal training m balances marginal product γT against the cost (1−τε)/(1−τ); substitution effect varies with γ."
          purpose="States the lifetime budget of an agent who invests m goods in human capital once, then works a career of length T, and the resulting optimal investment rule."
          intuition="Lifetime consumption equals after-tax earnings (1 − τ)m^γ·T minus the after-deduction cost of investment (1 − τε)m. The FOC sets the after-tax marginal return γ(1 − τ)wT·m^(γ−1) equal to the net cost 1 − τε. If investment is fully deductible (ε = 1) the tax cancels and m is unaffected; with ε &lt; 1 returns are taxed more heavily than costs are deducted, so m and human capital fall with τ, more so the closer γ is to one (Manuelli et al. 2012)."
          notation="\bar{c} — constant lifetime consumption; \tau — flat labor income tax rate; m — goods invested in human capital; \gamma — curvature of the human capital technology; T — career length; \varepsilon — fraction of human capital investment that is tax-deductible; w — wage per unit of human capital"
        />
        <EquationCard
          label="Optimal career length (31.6.5)"
          :latex="eqCareerLen"
          tag="31.6.5"
          color="green"
          description="Career length T does not depend on the tax rate (absent lump-sum rebates); with full deductibility ε = 1, human-capital investment m is also tax-invariant."
          purpose="Solves for the optimal length of working life by combining the FOCs for investment (31.6.4a) and career length (31.6.4b)."
          intuition="With log utility income and substitution effects of a lower after-tax return cancel, so T depends only on the disutility of work B and the curvature γ — not on τ or ε, as long as tax revenues are not handed back lump sum. A larger γ means human capital pays off more, raising the value of a longer career and hence T. Taxes still lower earnings through smaller m when ε &lt; 1, but leave the extensive margin of labor supply untouched; it takes lump-sum transfers to shorten careers."
          notation="T — optimal career length; \gamma — curvature of the human capital technology; B — disutility of work per unit of career length"
        />
      </div>

      <div class="s2-layout">
        <div class="controls-col">
          <SliderControl label="\tau \text{ (eff. tax rate)}" :min="0" :max="0.70" :step="0.01" v-model="tau" :decimals="2" />
          <SliderControl label="A \text{ (leisure wt.)}" :min="0.5" :max="3.0" :step="0.05" v-model="A_p" :decimals="2" />
          <SliderControl label="\alpha \text{ (capital share)}" :min="0.2" :max="0.5" :step="0.01" v-model="alpha" :decimals="2" />
          <SliderControl label="\delta \text{ (depreciation)}" :min="0.02" :max="0.15" :step="0.005" v-model="delta" :decimals="3" />

          <div class="compare-grid">
            <div class="cmp-card">
              <div class="cmp-tag" :style="{color: colors.cyan}">US (τ = 40%)</div>
              <div class="cmp-stat">h* = {{ (ssUS.h * 100).toFixed(1) }}%</div>
              <div class="cmp-stat">c* = {{ ssUS.c.toFixed(3) }}</div>
              <div class="cmp-ref">data: ~25%</div>
            </div>
            <div class="cmp-card">
              <div class="cmp-tag" :style="{color: colors.yellow}">Europe (τ = 55%)</div>
              <div class="cmp-stat">h* = {{ (ssEU.h * 100).toFixed(1) }}%</div>
              <div class="cmp-stat">c* = {{ ssEU.c.toFixed(3) }}</div>
              <div class="cmp-ref">data: ~19%</div>
            </div>
            <div class="cmp-card" style="grid-column: span 2;">
              <div class="cmp-tag" :style="{color: colors.accent}">Current (τ = {{ (tau*100).toFixed(0) }}%)</div>
              <div class="cmp-stat">h* = {{ (ssCurrent.h * 100).toFixed(1) }}%</div>
              <div class="cmp-stat">w = {{ ssCurrent.w.toFixed(3) }}, c* = {{ ssCurrent.c.toFixed(3) }}</div>
            </div>
          </div>

          <!-- Ben-Porath sliders -->
          <div class="subsection-title">Ben-Porath Human Capital Investment</div>
          <SliderControl label="n_0 \text{ (init. training)}" :min="0.1" :max="0.9" :step="0.02" v-model="n0BP" :decimals="2" />
          <SliderControl label="\lambda \text{ (decay rate)}" :min="0.02" :max="0.30" :step="0.01" v-model="lamBP" :decimals="2" />
        </div>

        <div class="chart-col">
          <!-- Hours vs tax rate -->
          <svg viewBox="0 0 440 300" style="width:100%; height:auto">
            <!-- Grid -->
            <line v-for="t in xTicks2" :key="'g2x'+t.v"
              :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="SVG2_H-mg2.bottom"
              stroke="#1e1e1e" stroke-width="0.8" />
            <line v-for="t in yTicks2" :key="'g2y'+t.v"
              :x1="mg2.left" :y1="t.y" :x2="SVG2_W-mg2.right" :y2="t.y"
              stroke="#1e1e1e" stroke-width="0.8" />

            <!-- h*(τ) curve -->
            <path :d="hoursPath" fill="none" :stroke="colors.accent" stroke-width="2.5" />

            <!-- US marker -->
            <line :x1="xS2(0.40)" :y1="mg2.top" :x2="xS2(0.40)" :y2="SVG2_H-mg2.bottom"
              :stroke="colors.cyan" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />
            <circle :cx="xS2(0.40)" :cy="yS2(ssUS.h)" r="5"
              :fill="colors.cyan" stroke="#1a1815" stroke-width="1.5" />
            <text :x="xS2(0.40)+4" :y="yS2(ssUS.h)-6" :fill="colors.cyan" font-size="9">US</text>

            <!-- Europe marker -->
            <line :x1="xS2(0.55)" :y1="mg2.top" :x2="xS2(0.55)" :y2="SVG2_H-mg2.bottom"
              :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />
            <circle :cx="xS2(0.55)" :cy="yS2(ssEU.h)" r="5"
              :fill="colors.yellow" stroke="#1a1815" stroke-width="1.5" />
            <text :x="xS2(0.55)+4" :y="yS2(ssEU.h)-6" :fill="colors.yellow" font-size="9">EU</text>

            <!-- Current tau -->
            <circle :cx="xS2(tau)" :cy="yS2(ssCurrent.h)" r="6"
              :fill="colors.accent" stroke="#1a1815" stroke-width="1.5" />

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
              text-anchor="middle" :fill="colors.muted" font-size="11">τ (effective tax rate)</text>
            <text :x="14" :y="(mg2.top+SVG2_H-mg2.bottom)/2"
              text-anchor="middle" :fill="colors.muted" font-size="11"
              transform="rotate(-90,14,150)">h* (hours worked)</text>
          </svg>

          <!-- Ben-Porath bar chart -->
          <svg viewBox="0 0 440 220" style="width:100%; height:auto">
            <text :x="mg3.left" :y="mg3.top-2" :fill="colors.muted" font-size="10">
              Ben-Porath: training fraction by age group
            </text>
            <rect v-for="d in benPorath" :key="'bp'+d.label"
              :x="xS3(d.label) ?? 0" :y="yS3(d.n)"
              :width="xS3.bandwidth()" :height="SVG3_H-mg3.bottom - yS3(d.n)"
              :fill="colors.green" opacity="0.75" rx="2" />
            <text v-for="d in benPorath" :key="'bpl'+d.label"
              :x="(xS3(d.label) ?? 0) + xS3.bandwidth()/2" :y="SVG3_H-mg3.bottom+12"
              text-anchor="middle" :fill="colors.muted" font-size="8">{{ d.label }}</text>
            <text v-for="d in benPorath" :key="'bpv'+d.label"
              :x="(xS3(d.label) ?? 0) + xS3.bandwidth()/2" :y="yS3(d.n)-3"
              text-anchor="middle" :fill="colors.green" font-size="8">
              {{ (d.n*100).toFixed(0) }}%
            </text>
            <line :x1="mg3.left" :y1="SVG3_H-mg3.bottom" :x2="SVG3_W-mg3.right" :y2="SVG3_H-mg3.bottom"
              stroke="#555" stroke-width="1" />
          </svg>
        </div>
      </div>
    </section>

    <!-- ══ Section 3: Career length, taxes and social security ══════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Career Length: Taxes, Social Security and Human Capital (§31.3, §31.6) <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        With indivisible labor and time averaging, an agent with log utility and disutility of work B chooses a career
        length T, the fraction of a unit-length life spent working. Without taxes T = 1/B (31.2.11), and a labor tax whose
        revenue is thrown away leaves T unchanged because income and substitution effects cancel. When the revenue is
        handed back lump sum (Prescott’s tax-and-transfer scheme) only the substitution effect remains and T falls to
        (1 − τ)/B. A payroll tax that finances social security benefits from an official retirement age R behaves
        like Prescott’s scheme for workers who retire before R, but past R each extra year of work also forfeits a year
        of benefits, which gives the steeper branch T⁻(τ). The right panel adds human capital h = m<sup>γ</sup>, where a share ε of the investment m is
        tax deductible. With ε = 1 the deduction makes investment tax neutral and careers shrink in proportion to 1 − τ;
        with ε &lt; 1 the tax falls on the return to investment but not on all of its cost, people invest less, and careers shrink more.
      </p>

      <div class="eq-grid">
        <EquationCard :latex="'T^{\\star}(\\tau) \\equiv \\frac{1-\\tau}{B}'" label="Prescott career length (31.3.5)" tag="31.3.5"
          purpose="Equilibrium career length when labor-tax revenue is rebated lump sum, τwT* = x (31.3.1)."
          intuition="The first-order condition (31.3.4) is (1 − τ)w / [(1 − τ)wT + x] = B. In equilibrium the transfer x equals the tax paid, so the denominator is just wT and T = (1 − τ)/B. The elasticity of career length with respect to the net-of-tax rate 1 − τ is exactly one."
          notation="T — career length (fraction of life spent working); \tau — labor tax rate; B — disutility of work per unit of time; w — wage; x — lump-sum transfer" />
        <EquationCard :latex="'\\tilde{T} = \\frac{1 + B - \\sqrt{(1 + B)^2 - 4B(1 - \\tau)}}{2B} \\equiv T^{-}(\\tau)'" label="Social security, retiring after R (31.3.14)" tag="31.3.14" color="magenta"
          purpose="Career length when workers retire after the official retirement age R, so that benefits ρw are paid only from their own retirement date."
          intuition="Each year worked past R earns (1 − τ)w but forfeits the benefit ρw, so the net reward (1 − τ − ρ)w is lower than under Prescott’s scheme. With ρ = τT̃/(1 − T̃) from the budget (31.3.7) this gives the quadratic (31.3.13); its smaller root equals 1/B at τ = 0 and falls toward zero as τ → 1, faster than (1 − τ)/B."
          notation="\tilde{T} — equilibrium career length; B — disutility of work; \tau — payroll tax rate; \rho — replacement rate; R — official retirement age" />
        <EquationCard :latex="'T^{\\star} = \\frac{1-\\tau}{\\left[1 - \\gamma\\,\\frac{1-\\tau}{1-\\tau\\epsilon}\\right]B}'" label="Career length with human capital (31.6.13)" tag="31.6.13" color="yellow"
          purpose="Equilibrium career length under Prescott taxation when workers first invest m goods in human capital h = m^γ, with a fraction ε of the investment tax deductible."
          intuition="Without the rebate the career would be 1/((1 − γ)B) whatever τ and ε (31.6.5). With the rebate a higher tax shortens the career. With ε = 1 the deduction makes investment tax neutral and T* = (1 − τ)/((1 − γ)B), proportional to 1 − τ (31.6.14). With ε &lt; 1 the tax hits the return to investment but not all of its cost, so workers invest less, a long career is worth less (31.6.12), and T* falls more than in proportion to 1 − τ."
          notation="T^{\star} — equilibrium career length; \tau — labor tax rate; \gamma — curvature of human capital technology; \epsilon — tax-deductible share of investment; B — disutility of work" />
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="ctTau" :min="0" :max="0.9" :step="0.01" label="\tau" :decimals="2" />
          <SliderControl v-model="ctB" :min="1.2" :max="4" :step="0.05" label="B" :decimals="2" />
          <SliderControl v-model="ctR" :min="0.1" :max="0.9" :step="0.01" label="R \text{ (official retirement age)}" :decimals="2" />
          <SliderControl v-model="ctGamma" :min="0" :max="0.6" :step="0.01" label="\gamma" :decimals="2" />
          <SliderControl v-model="ctEps" :min="0" :max="1" :step="0.05" label="\epsilon" :decimals="2" />
        </div>
        <div class="compare-grid">
          <div class="cmp-card"><div class="cmp-tag" :style="{ color: colors.accent }">Prescott T*</div><div class="cmp-stat">{{ fmt(ctNow.prescott, 4) }}</div><div class="cmp-ref">vs 1/B = {{ fmt(1 / ctB, 4) }}</div></div>
          <div class="cmp-card"><div class="cmp-tag" :style="{ color: colors.cyan }">Social security T̃</div><div class="cmp-stat">{{ fmt(ctNow.ss.T, 4) }}</div><div class="cmp-ref">retire {{ ctNow.ss.regime }}</div></div>
          <div class="cmp-card"><div class="cmp-tag" :style="{ color: colors.cyan }">Replacement rate ρ</div><div class="cmp-stat">{{ fmt(ctNow.ss.rho, 4) }}</div><div class="cmp-ref">(31.3.7)</div></div>
          <div class="cmp-card"><div class="cmp-tag" :style="{ color: colors.yellow }">Human capital T*</div><div class="cmp-stat">{{ fmt(ctNow.hc, 4) }}</div><div class="cmp-ref">vs {{ fmt(ctNow.hc0, 4) }} without rebate</div></div>
        </div>
      </div>

      <div class="two-charts">
        <PlotXY :series="ctCareerSeries" :markers="ctCareerMarkers"
          :hlines="[{ value: ctR, label: 'R', color: colors.cyan, dashed: true }]" :vlines="[{ value: ctTau, color: colors.dim }]"
          :x-domain="[0, 0.9]" :y-domain="[0, Math.min(1, Math.max(1 / ctB, ctR) + 0.08)]" x-label="tax rate τ" y-label="career length T"
          title="Taxes and social security (§31.3)" legend="bottom-left" />
        <PlotXY :series="ctHCSeries" :vlines="[{ value: ctTau, color: colors.dim }]"
          :x-domain="[0, 0.9]" :y-domain="[0, 1.02]" x-label="tax rate τ" y-label="career length T*"
          title="Human capital and deductibility (31.6.13)" legend="bottom-left" />
      </div>
    </section>

    <!-- ══ Worked examples ══════════════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Career length with a payroll-financed pension" reference="§31.3.2"
        problem="Agents live on $[0,1]$ with log utility, disutility of work $B$ and no discounting. A payroll tax $\tau$ finances a pension $\rho w$ paid from the later of the official retirement age $R$ and the agent’s own retirement date. Find the equilibrium career length $\tilde T$ and the replacement rate $\rho$."
        :steps="ssSteps"
        conclusion="Social security acts like Prescott’s tax-and-transfer scheme as long as people retire before $R$. Once they would work past $R$, the pension adds an implicit tax on continued work and careers shorten faster. For a range of tax rates the official age is binding and everyone retires exactly at $R$.">
        <SliderControl v-model="ssB" :min="1.2" :max="4" :step="0.05" label="B" :decimals="2" />
        <SliderControl v-model="ssTau" :min="0" :max="0.8" :step="0.01" label="\tau" :decimals="2" />
        <SliderControl v-model="ssR" :min="0.1" :max="0.9" :step="0.01" label="R" :decimals="2" />
      </WorkedExample>
      <WorkedExample title="A surprise wage change and the retirement date" reference="§31.7"
        problem="An agent with log utility, $B = 2$, wage $w = 1$ and no discounting starts working at $t_0 = 0.2$. At date $\hat t$ the wage changes permanently and unexpectedly to $\hat w$. When does the agent now retire?"
        :steps="shSteps"
        conclusion="The same raise can lengthen or shorten a career, depending on when it arrives. What matters is the agent’s position in the life cycle: before $\bar t$ the remaining planned career is long and the change in lifetime wealth dominates; after $\bar t$ the change in the reward for working longer dominates.">
        <SliderControl v-model="shThat" :min="0.2" :max="0.7" :step="0.01" label="\hat t" :decimals="2" />
        <SliderControl v-model="shRatio" :min="0.5" :max="2" :step="0.05" label="\hat w / w" :decimals="2" />
      </WorkedExample>
    </section>

    <!-- ══ Exercises ════════════════════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="31.A" title="Prescott tax and transfer" difficulty="easy" reference="eq. 31.3.5"
        prompt="Log utility, disutility of work $B = 2$, flat wage $w$. A labor tax $\tau = 0.4$ is rebated lump sum. What is the equilibrium career length $T^{\star}$?"
        :answer="(1 - 0.4) / 2" answer-label="$T^{\star} =$"
        :hints="['The first-order condition is $(1-\\tau)w/[(1-\\tau)wT + x] = B$, and in equilibrium $x = \\tau w T$.']"
        :solution="['Substituting $x = \\tau wT$ makes the denominator $wT$, so $(1-\\tau)/T = B$.', '$T^{\\star} = (1-\\tau)/B = 0.6/2 = 0.3$, compared with $1/B = 0.5$ without the tax. If the revenue were not rebated, the career would stay at $0.5$.']" />
      <ExerciseCard number="31.B" title="Hours of those who work" difficulty="easy" reference="eq. 31.5.6"
        prompt="In the lottery economy with an intensive margin, each worker loses a fixed time cost $\underline n = 0.1$ and has disutility $v(n) = n^2$. Find the hours $\bar n$ of those sent to work."
        :answer="0.2" answer-label="$\bar n =$"
        :hints="['Divide the two first-order conditions: $v^{\\prime}(\\bar n) = v(\\bar n)/(\\bar n - \\underline n)$.']"
        :solution="['(31.5.6) reads $2\\bar n = \\bar n^2/(\\bar n - 0.1)$.', 'So $2(\\bar n - 0.1) = \\bar n$, giving $\\bar n = 0.2$. Marginal disutility $2\\bar n = 0.4$ equals average disutility per effective hour $0.04/0.1 = 0.4$.', 'The rule does not involve $w$, $u$ or the tax rate, which is why (31.5.15) says Prescott taxation leaves hours per worker unchanged.']" />
      <ExerciseCard number="31.C" title="Working past the official retirement age" difficulty="medium" reference="eq. 31.3.14"
        prompt="With $B = 2$, payroll tax $\tau = 0.2$ and official retirement age $R = 0.3$, workers retire after $R$. Compute the equilibrium career length $\tilde T = T^{-}(\tau)$."
        :answer="(3 - Math.sqrt(9 - 8 * 0.8)) / 4" answer-label="$\tilde T =$"
        :hints="['The quadratic is $B\\tilde T^2 - (1+B)\\tilde T + 1 - \\tau = 0$.', 'Take the smaller root, then check that it is at least $R$.']"
        :solution="['$2\\tilde T^2 - 3\\tilde T + 0.8 = 0$ has discriminant $9 - 6.4 = 2.6$.', '$\\tilde T = (3 - \\sqrt{2.6})/4 = (3 - 1.6125)/4 \\approx 0.3469 \\ge R = 0.3$, so the regime is consistent.', 'The replacement rate is $\\rho = \\tau\\tilde T/(1-\\tilde T) = 0.2 \\times 0.3469/0.6531 \\approx 0.106$. Under Prescott’s scheme the career would be $0.8/2 = 0.4$.']" />
      <ExerciseCard number="31.D" title="Human capital and Prescott taxation" difficulty="medium" reference="eq. 31.6.13"
        prompt="Human capital $h = m^{\gamma}$ with $\gamma = 0.5$, $B = 2.5$, labor tax $\tau = 0.4$ rebated lump sum, and investment not deductible ($\epsilon = 0$). Compute the equilibrium career length $T^{\star}$."
        :answer="0.6 / ((1 - 0.5 * 0.6) * 2.5)" answer-label="$T^{\star} =$"
        :hints="['With $\\epsilon = 0$, $T^{\\star} = (1-\\tau)/\\{[1 - \\gamma(1-\\tau)]B\\}$.']"
        :solution="['$1 - \\gamma(1-\\tau)/(1 - \\tau\\epsilon) = 1 - 0.5 \\times 0.6 = 0.7$.', '$T^{\\star} = 0.6/(0.7 \\times 2.5) = 0.6/1.75 \\approx 0.3429$.', 'Without the rebate the career would be $1/((1-\\gamma)B) = 0.8$; with $\\epsilon = 1$ it would be $0.6/(0.5 \\times 2.5) = 0.48$.']" />
      <ExerciseCard number="31.E" title="Retirement after a raise" difficulty="hard" reference="eq. 31.7.6"
        prompt="An agent with $B = 2$ and $w = 1$ starts working at $t_0 = 0.2$ and plans to retire at $\bar R = t_0 + 1/B$. At $\hat t = 0.6$ the wage rises unexpectedly to $\hat w = 1.5$. Compute the new retirement age $\hat R$."
        :answer="0.7 + (0.5 / 1.5) * (0.5 * 0.6 - 0.2)" answer-label="$\hat R =$"
        :hints="['$\\bar R = 0.7$ and the debt-repayment date is $\\bar t = B t_0/(B-1) = 0.4$.', 'Use $\\hat R = \\bar R + \\frac{\\hat w - w}{\\hat w}\\left(\\frac{B-1}{B}\\hat t - t_0\\right)$.']"
        :solution="['$(\\hat w - w)/\\hat w = 0.5/1.5 = 1/3$ and $\\frac{B-1}{B}\\hat t - t_0 = 0.3 - 0.2 = 0.1$.', '$\\hat R = 0.7 + 0.1/3 \\approx 0.7333$.', 'The raise comes after $\\bar t = 0.4$, when the agent is already saving, so the career gets longer. The same raise at $\\hat t = 0.3$ would give $\\hat R = 0.7 + (0.15 - 0.2)/3 \\approx 0.683$.']" />
      <ExerciseCard number="31.F" title="Which margin do taxes move?" difficulty="medium" reference="§31.5.3"
        prompt="In the model with both an intensive margin (hours $\bar n$ while working, fixed time cost $\underline n$) and an extensive margin (career length $T$), a labor tax is rebated lump sum. What does the tax change?"
        :choices="['Both hours per worker and career length fall in proportion to $1-\\tau$.', 'Only hours per worker fall; career length is unchanged.', 'Only career length falls; hours per worker still satisfy $v^{\\prime}(\\bar n) = v(\\bar n)/(\\bar n - \\underline n)$.', 'Neither changes, because income and substitution effects cancel under log utility.']"
        :correct-choice="2"
        :solution="['Dividing the two first-order conditions (31.5.14a) and (31.5.14b) eliminates $\\tau$, $w$ and $x$ and gives (31.5.15), $v^{\\prime}(\\bar n) = v(\\bar n)/(\\bar n - \\underline n)$: hours while working are pinned down by preferences and the fixed cost alone.', 'The tax and transfer therefore act only on the extensive margin, $T$. Income and substitution effects would cancel only if the revenue were not handed back (option D describes that case).']" />
    </section>

  <EquationDrawer :chapter="31" />

  </div>
</template>

<style scoped>
.ch31-wrap {
  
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
.controls-col { display: flex; flex-direction: column; gap: 10px; min-width: 260px; }
.chart-col { display: flex; flex-direction: column; gap: 14px; }
.chart-label { font-size: 11px; color: var(--muted); font-weight: 600; text-transform: uppercase; letter-spacing: 0.05em; }
.subsection-title { font-size: 12px; color: var(--text); font-weight: 600; margin-top: 8px; }

.info-box {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 10px 12px;
  display: flex;
  flex-direction: column;
  gap: 5px;
}
.info-row { display: flex; justify-content: space-between; align-items: center; }
.info-label { font-size: 11px; color: var(--muted); }
.info-val { font-size: 13px; font-weight: 600; font-family: var(--font-mono); }

.compare-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px;
}
.cmp-card {
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 9px 11px;
  display: flex;
  flex-direction: column;
  gap: 3px;
}
.cmp-tag { font-size: 11px; font-weight: 700; margin-bottom: 2px; }
.cmp-stat { font-size: 12px; color: var(--text); font-family: var(--font-mono); }
.cmp-ref { font-size: 10px; color: var(--dim); font-style: italic; }
.section-badge { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; vertical-align: middle; }
.controls-row { display: flex; gap: 32px; align-items: flex-start; flex-wrap: wrap; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; min-width: 280px; flex: 1; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
</style>