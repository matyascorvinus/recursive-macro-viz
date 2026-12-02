<script setup lang="ts">
// Chapter 22: Equilibrium with Recursive Contracts
// Alvarez-Jermann limited enforcement: endogenous debt limits and asset pricing with frictions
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
import { useSeededRNG } from '@/composables/useSeededRNG'

// ── Section 1 Parameters ─────────────────────────────────────────────────────
const beta1   = ref(0.90)   // discount factor
const sigmaC  = ref(2.0)    // CRRA risk aversion
const yHi1    = ref(1.5)    // high endowment
const yLo1    = ref(0.5)    // low endowment
const pHi1    = ref(0.5)    // prob of high state

// Alvarez-Jermann: no-default constraint
// W_contract(w, s) >= W_autarky(s) determines endogenous debt limit ā(s)
// Autarky value: V_aut(s) = u(y(s)) / (1 - β)  (simplified: autarky = consume endowment forever)
function crraU(c: number, s: number): number {
  if (c <= 0) return -1e9
  if (s === 1) return Math.log(c)
  return Math.pow(c, 1 - s) / (1 - s)
}

const vAutHi = computed(() => crraU(yHi1.value, sigmaC.value) / (1 - beta1.value))
const vAutLo = computed(() => crraU(yLo1.value, sigmaC.value) / (1 - beta1.value))

// Under full risk sharing: consume average endowment each period
const yAvg = computed(() => pHi1.value * yHi1.value + (1 - pHi1.value) * yLo1.value)
const vFullHi = computed(() => crraU(yAvg.value, sigmaC.value) / (1 - beta1.value))
const vFullLo = computed(() => crraU(yAvg.value, sigmaC.value) / (1 - beta1.value))

// At β=1: full risk sharing always satisfies no-default (ā → -∞)
// At β < β*: autarky value exceeds contract value → financial autarky (ā = 0)
// Critical β: where V_full(s_lo) = V_aut(s_lo)
// V_full = u(ȳ)/(1-β),  V_aut(lo) = u(y_lo)/(1-β)  → always V_full > V_aut if ȳ > y_lo
// The constraint binds when receiving high income: agent wants to default rather than transfer
// Simplified: endogenous borrowing limit ā(s_lo) computed from the no-default condition

// Debt limit as function of β: at β → 1, ā → -∞; at β = β_min, ā = 0
// Formula: ā(β) = [V_contract(β) - V_aut] expressed as asset level
// Simplified Kehoe-Levine style: ā(β,s) = (V_aut(s) - u(ȳ)/(1-β)) scaled to consumption
const debtLimitLo = computed(() => {
  // ā(s_lo): when agent has low income, constraint on how much they can borrow
  // More negative = more borrowing allowed (less tight constraint)
  // At β close to 1: V_full >> V_aut → constraint slack, ā → -large
  // At β = β_min: V_full = V_aut → ā = 0
  const b = beta1.value, s = sigmaC.value
  const vF = crraU(yAvg.value, s) / (1 - b)
  const vA = crraU(yLo1.value, s) / (1 - b)
  const slack = vF - vA
  if (slack <= 0) return 0
  // Convert welfare slack to consumption-equivalent asset level
  return -slack * (1 - b) / Math.max(crraU(yLo1.value + 0.01, s) - crraU(yLo1.value, s), 1e-6) * 0.5
})

const debtLimitHi = computed(() => {
  // ā(s_hi): constraint when agent has high income — they may want to save, less binding
  const b = beta1.value, s = sigmaC.value
  const vF = crraU(yAvg.value, s) / (1 - b)
  const vA = crraU(yHi1.value, s) / (1 - b)
  const slack = vF - vA
  // High-income autarky better than average → constraint always binds for transfers from rich to poor
  if (slack >= 0) return 0
  return slack * (1 - b) / Math.max(Math.abs(crraU(yHi1.value + 0.01, s) - crraU(yHi1.value, s)), 1e-6) * 0.5
})

// ── Debt limit vs β chart ─────────────────────────────────────────────────────
const S1W = 380, S1H = 280
const mg1 = { top: 20, right: 20, bottom: 44, left: 64 }
const BETA_RANGE = d3.range(0.70, 1.00, 0.005)

const dlLoPath = computed(() => {
  const s = sigmaC.value, yl = yLo1.value, yh = yHi1.value, ph = pHi1.value
  const ya = ph * yh + (1 - ph) * yl
  const pts = BETA_RANGE.map(b => {
    const denom = 1 - b
    if (denom < 1e-9) return { b, dl: 0 }
    const vF = crraU(ya, s) / denom
    const vA = crraU(yl, s) / denom
    const slack = vF - vA
    const dl = (!isFinite(slack) || slack <= 0) ? 0 : -slack * denom / Math.max(crraU(yl + 0.01, s) - crraU(yl, s), 1e-6) * 0.5
    return { b, dl: isFinite(dl) ? dl : 0 }
  })
  return pts
})

const dlHiPath = computed(() => {
  const s = sigmaC.value, yl = yLo1.value, yh = yHi1.value, ph = pHi1.value
  const ya = ph * yh + (1 - ph) * yl
  const pts = BETA_RANGE.map(b => {
    const denom = 1 - b
    if (denom < 1e-9) return { b, dl: 0 }
    const vF = crraU(ya, s) / denom
    const vA = crraU(yh, s) / denom
    const slack = vF - vA
    const dl = (!isFinite(slack) || slack >= 0) ? 0 : slack * denom / Math.max(Math.abs(crraU(yh + 0.01, s) - crraU(yh, s)), 1e-6) * 0.5
    return { b, dl: isFinite(dl) ? dl : 0 }
  })
  return pts
})

const dlExtent = computed(() => {
  const allVals = [...dlLoPath.value.map(d => d.dl), ...dlHiPath.value.map(d => d.dl)].filter(v => isFinite(v))
  const lo = allVals.length ? Math.min(...allVals) : -1
  const hi = allVals.length ? Math.max(...allVals) : 1
  const range = hi - lo
  const pad = range > 1e-9 ? range * 0.1 : 0.5
  return { lo: lo - pad, hi: hi + pad }
})

const xS1 = computed(() => d3.scaleLinear([0.70, 1.00], [mg1.left, S1W - mg1.right]))
const yS1 = computed(() => d3.scaleLinear([dlExtent.value.lo, dlExtent.value.hi], [S1H - mg1.bottom, mg1.top]))

function safeCoord(v: number | undefined): string {
  return (typeof v === 'number' && isFinite(v)) ? v.toFixed(1) : '0'
}

const svgLoPath = computed(() => {
  const pts = dlLoPath.value
  return pts.map((d, i) =>
    `${i === 0 ? 'M' : 'L'}${safeCoord(xS1.value(d.b))},${safeCoord(yS1.value(d.dl))}`).join(' ')
})
const svgHiPath = computed(() => {
  const pts = dlHiPath.value
  return pts.map((d, i) =>
    `${i === 0 ? 'M' : 'L'}${safeCoord(xS1.value(d.b))},${safeCoord(yS1.value(d.dl))}`).join(' ')
})

const zeroY1 = computed(() => yS1.value(0))
const curBX1 = computed(() => xS1.value(beta1.value))
const curLoY1 = computed(() => yS1.value(debtLimitLo.value))
const curHiY1 = computed(() => yS1.value(debtLimitHi.value))

const xTicks1 = computed(() =>
  d3.ticks(0.70, 1.00, 6).map(v => ({ v: v.toFixed(2), x: xS1.value(v), y: S1H - mg1.bottom })))
const yTicks1 = computed(() =>
  d3.ticks(dlExtent.value.lo, dlExtent.value.hi, 5).map(v => ({ v: v.toFixed(2), x: mg1.left, y: yS1.value(v) })))

// ── Section 2 Parameters ─────────────────────────────────────────────────────
const beta2   = ref(0.92)
const sigmaC2 = ref(2.0)
const yStd    = ref(0.4)    // income variance
const pLo2    = ref(0.3)    // probability of low state

// Risk-free rate under limited enforcement vs complete markets
// Complete markets: R_f = 1/β  (Euler equation, no friction)
// Limited enforcement: R_f < 1/β (liquidity premium reduces rate)
// Autarky: R_f = u'(ȳ)/β·u'(ȳ) = 1/β but borrowing impossible → price lower

// Income process
const yHi2 = computed(() => 1 + yStd.value)
const yLo2 = computed(() => Math.max(0.1, 1 - yStd.value))
const yAvg2 = computed(() => pLo2.value * yLo2.value + (1 - pLo2.value) * yHi2.value)

// Complete markets R_f
const rfComplete = computed(() => 1 / beta2.value)

// Limited enforcement R_f: reduced by constraint risk
// Lagrange multiplier on the no-default constraint reduces the risk-free rate
// Approximate: R_f^LE ≈ 1/β · (1 - λ·Var(y))  where λ depends on σ
function rfLE(b: number, s: number, plo: number, ylo: number, yhi: number): number {
  const ya = plo * ylo + (1 - plo) * yhi
  const vary = plo * (ylo - ya) ** 2 + (1 - plo) * (yhi - ya) ** 2
  const muU = Math.pow(ya, -s) // u'(ȳ)
  const muLo = Math.pow(ylo, -s)
  const muHi = Math.pow(yhi, -s)
  // Constraint binding when low income: marginal value of relaxing constraint
  const lambdaLo = Math.max(0, (muLo - muHi) / muU * plo)
  const rf = (1 / b) * (1 - lambdaLo * vary * 0.3)
  return Math.max(0.5, rf)
}

const rfLE2 = computed(() => rfLE(beta2.value, sigmaC2.value, pLo2.value, yLo2.value, yHi2.value))
const rfAutarky = computed(() => 0.95 / beta2.value)  // lower than frictionless

// Equity premium (risk compensation under limited enforcement)
const equityPremiumCM = computed(() => {
  const s = sigmaC2.value
  const ya = yAvg2.value
  const vary = pLo2.value * (yLo2.value - ya) ** 2 + (1 - pLo2.value) * (yHi2.value - ya) ** 2
  // Hansen-Jagannathan: E[R_e] - R_f ≈ σ · Cov(R_e, Δc) / Var(Δc)
  return s * Math.sqrt(vary) / ya * 0.5
})

const equityPremiumLE = computed(() =>
  equityPremiumCM.value * (1 + Math.max(0, 1 - beta2.value) * sigmaC2.value * 2))

const liquidityPremium = computed(() => rfComplete.value - rfLE2.value)

// Section 2 chart: R_f and equity premium vs β
const S2W = 440, S2H = 260
const mg2 = { top: 20, right: 20, bottom: 44, left: 60 }
const BETA_R = d3.range(0.70, 0.99, 0.005)

const rfCurves = computed(() => {
  const s = sigmaC2.value, plo = pLo2.value
  const ylo = yLo2.value, yhi = yHi2.value
  return BETA_R.map(b => ({
    b,
    cm: 1 / b,
    le: rfLE(b, s, plo, ylo, yhi),
    aut: 0.95 / b
  }))
})

const rfExtent = computed(() => {
  const all = rfCurves.value.reduce<number[]>((acc, d) => { acc.push(d.cm, d.le, d.aut); return acc }, []).filter(v => isFinite(v))
  const lo = all.length ? Math.min(...all) : 0.5
  const hi = all.length ? Math.max(...all) : 2
  const range = hi - lo
  const pad = range > 1e-9 ? range * 0.08 : 0.1
  return { lo: lo - pad, hi: hi + pad }
})

const xS2 = computed(() => d3.scaleLinear([0.70, 0.99], [mg2.left, S2W - mg2.right]))
const yS2 = computed(() => d3.scaleLinear([rfExtent.value.lo, rfExtent.value.hi], [S2H - mg2.bottom, mg2.top]))

function makeSvgPath(pts: Array<{b: number; v: number}>): string {
  return pts.map((d, i) =>
    `${i === 0 ? 'M' : 'L'}${safeCoord(xS2.value(d.b))},${safeCoord(yS2.value(d.v))}`).join(' ')
}

const cmPath = computed(() => makeSvgPath(rfCurves.value.map(d => ({ b: d.b, v: d.cm }))))
const lePath  = computed(() => makeSvgPath(rfCurves.value.map(d => ({ b: d.b, v: d.le }))))
const autPath = computed(() => makeSvgPath(rfCurves.value.map(d => ({ b: d.b, v: d.aut }))))

const curBX2 = computed(() => xS2.value(beta2.value))
const curCMY = computed(() => yS2.value(rfComplete.value))
const curLEY = computed(() => yS2.value(rfLE2.value))
const curAUY = computed(() => yS2.value(rfAutarky.value))

const xTicks2 = computed(() =>
  d3.ticks(0.70, 0.99, 6).map(v => ({ v: v.toFixed(2), x: xS2.value(v), y: S2H - mg2.bottom })))
const yTicks2 = computed(() =>
  d3.ticks(rfExtent.value.lo, rfExtent.value.hi, 5).map(v => ({ v: v.toFixed(3), x: mg2.left, y: yS2.value(v) })))

// Equations
const eqNoDefault = 'W^{\\text{contract}}(w, s) \\geq W^{\\text{aut}}(s) \\quad\\forall\\, t, s'
const eqDebtLimit = '\\bar{a}(s) = \\inf\\bigl\\{ a : W^{\\text{contract}}(a, s) \\geq W^{\\text{aut}}(s) \\bigr\\}'
const eqEuler     = 'u\'(c_t) = \\beta R_f \\, u\'(c_{t+1}) + \\mu_t \\quad (\\mu_t \\geq 0;\\ \\mu_t = 0 \\text{ when the constraint is slack})'
const eqLiqPrem   = 'R_f^{\\text{LE}} < \\tfrac{1}{\\beta} = R_f^{\\text{CM}} \\quad\\Rightarrow\\quad \\text{liquidity premium} = \\tfrac{1}{\\beta} - R_f^{\\text{LE}}'
// Additional Ch22 equations from catalog
const eqSustain1  = 'u(c_t)-u(y_t)+\\beta E_t\\sum_{j=1}^{\\infty}\\beta^{j-1}[u(c_{t+j})-u(y_{t+j})]\\geq 0'
const eqTWBell    = 'Q_s(x) = \\max_{c,\\{\\chi_j\\}}\\left\\{u(1-c)-u(1-\\bar{y}_s)+\\beta\\sum_{j=1}^S \\Pi_j Q_j(\\chi_j)\\right\\}'
const eqTWPC      = 'u(c)-u(\\bar{y}_s)+\\beta\\sum_{j=1}^S \\Pi_j \\chi_j \\geq x'
const eqParetoCon = 'Q^\\prime_s(x) = -\\dfrac{u^\\prime(1-c)}{u^\\prime(c)}'
const eqConDyn    = 'c_j = \\begin{cases}\\underline{c}_j & \\text{if }c<\\underline{c}_j,\\\\ c & \\text{if }c\\in[\\underline{c}_j,\\bar{c}_j],\\\\ \\bar{c}_j & \\text{if }c>\\bar{c}_j\\end{cases}'

// ═══════════════════════════════════════════════════════════════
// SECTION 3: TWO-STATE EXAMPLE — AMNESIA OVERWHELMS MEMORY (§22.10, §22.4, §22.6)
// Type 1 endowment ȳ or 1 − ȳ with probability ½ each (i.i.d.), type 2 gets the rest.
// u(c) = (c^{1−σ} − 1)/(1 − σ)  (ln c when σ = 1)
// ═══════════════════════════════════════════════════════════════

const tsBeta = ref(0.6)
const tsYbar = ref(0.8)
const tsSigma = ref(1.0)
const tsC0 = ref(0.72)

function tsU(c: number, s: number): number {
  return Math.abs(s - 1) < 1e-9 ? Math.log(c) : (Math.pow(c, 1 - s) - 1) / (1 - s)
}
function tsUp(c: number, s: number): number { return Math.pow(c, -s) }

interface TwoStateSol {
  vAut: number      // ex ante autarky value
  cBar: number      // consumption of the high-endowment household (0.5 = full insurance)
  vBar: number      // stationary continuation value (22.10.1)
  bStar: number     // smallest β at which full insurance is sustainable
  bAut: number      // below this β autarky is the only sustainable allocation
  regime: 'autarky' | 'partial' | 'full'
}

// Solve the stationary problem (22.10.2a–b): smallest c̄ ∈ [½, ȳ] with
// g(c̄) = u(c̄) + β v̄(c̄) − u(ȳ) − β v_aut ≥ 0. g is concave with g(ȳ) = 0.
function solveTwoState(b: number, y: number, s: number): TwoStateSol {
  const u = (c: number) => tsU(c, s)
  const vAut = 0.5 * (u(y) + u(1 - y)) / (1 - b)
  const vB = (c: number) => 0.5 * (u(c) + u(1 - c)) / (1 - b)
  const g = (c: number) => u(c) + b * vB(c) - u(y) - b * vAut
  const bStar = (u(y) - u(0.5)) / (0.5 * (u(y) - u(1 - y)))
  const bAut = 2 * tsUp(y, s) / (tsUp(y, s) + tsUp(1 - y, s))
  let cBar: number
  if (g(0.5) >= 0) cBar = 0.5
  else {
    const N = 300
    let prev = 0.5, found = NaN
    for (let i = 1; i < N; i++) {
      const c = 0.5 + (y - 0.5) * i / N
      if (g(c) >= 0) { found = c; break }
      prev = c
    }
    if (!Number.isFinite(found)) cBar = y
    else {
      let lo = prev, hi = found
      for (let k = 0; k < 50; k++) { const m = 0.5 * (lo + hi); if (g(m) >= 0) hi = m; else lo = m }
      cBar = hi
    }
  }
  const regime = cBar <= 0.5 ? 'full' : cBar >= y - 1e-9 ? 'autarky' : 'partial'
  return { vAut, cBar, vBar: vB(cBar), bStar, bAut, regime }
}

const tsSol = computed(() => solveTwoState(tsBeta.value, tsYbar.value, tsSigma.value))

// Consumption intervals (22.4.3): type 1 high (state H) and low (state L) endowment.
// cLoH = consumption at which type 1's participation constraint binds in state H.
const tsIntervals = computed(() => {
  const b = tsBeta.value, y = tsYbar.value, s = tsSigma.value, S = tsSol.value
  let cLoH = S.cBar
  if (S.regime === 'full') {
    // lowest constant consumption type 1 accepts with the high endowment: u(c)/(1−β) = u(ȳ) + β v_aut
    const target = (1 - b) * (tsU(y, s) + b * S.vAut)
    let lo = 1e-6, hi = y
    for (let k = 0; k < 60; k++) { const m = 0.5 * (lo + hi); if (tsU(m, s) >= target) hi = m; else lo = m }
    cLoH = hi
  }
  return { H: [cLoH, y] as [number, number], L: [1 - y, 1 - cLoH] as [number, number] }
})

// Pareto frontier P(v) on [v_aut, v_max]. Upper branch from (22.10.3a–b) with c* ∈ [c̄, ȳ];
// lower branch by symmetry (swap the households). With full insurance sustainable the middle
// segment is the constant-consumption first-best u(c)/(1−β), u(1−c)/(1−β).
const tsFrontier = computed(() => {
  const b = tsBeta.value, y = tsYbar.value, s = tsSigma.value, S = tsSol.value
  const u = (c: number) => tsU(c, s)
  if (S.regime === 'autarky') return { pts: [[S.vAut, S.vAut]] as [number, number][], vMax: S.vAut, kink: null as null | [number, number] }
  const cLoH = tsIntervals.value.H[0]
  let WL: number, PL: number, cStart: number
  const mid: [number, number][] = []
  if (S.regime === 'partial') {
    WL = u(1 - cLoH) + b * S.vBar; PL = u(cLoH) + b * S.vBar; cStart = cLoH
  } else {
    const cHi = 1 - cLoH
    WL = u(cHi) / (1 - b); PL = u(1 - cHi) / (1 - b); cStart = cHi
    for (let i = 0; i <= 30; i++) { const c = cLoH + (cHi - cLoH) * i / 30; mid.push([u(c) / (1 - b), u(1 - c) / (1 - b)]) }
  }
  const up: [number, number][] = []
  for (let i = 0; i <= 60; i++) {
    const c = cStart + (y - cStart) * i / 60
    up.push([(0.5 * u(c) + 0.5 * WL) / (1 - 0.5 * b), (0.5 * u(1 - c) + 0.5 * PL) / (1 - 0.5 * b)])
  }
  const low = up.map(([v, p]) => [p, v] as [number, number]).reverse()
  const pts = [...low, ...mid, ...up]
  return { pts, vMax: up[up.length - 1][0], kink: S.regime === 'partial' ? [S.vBar, S.vBar] as [number, number] : null }
})

const tsFrontierSeries = computed((): PlotSeries[] => [
  { name: 'Pareto frontier P(v)', points: tsFrontier.value.pts, color: colors.accent, width: 2.4 },
])
const tsFrontierMarkers = computed((): PlotMarker[] => {
  const F = tsFrontier.value, S = tsSol.value
  const out: PlotMarker[] = [
    { x: S.vAut, y: S.vAut, label: 'autarky', color: colors.muted, r: 4 },
    { x: F.vMax, y: S.vAut, label: 'v_max', color: colors.yellow, r: 4.5 },
  ]
  if (F.kink) out.push({ x: F.kink[0], y: F.kink[1], label: 'kink at v̄', color: colors.magenta, r: 5.5 })
  else if (S.regime === 'full') out.push({ x: S.vBar, y: S.vBar, label: 'full insurance', color: colors.green, r: 5.5 })
  return out
})

// c̄ as a function of β (three regimes)
const tsCbarSeries = computed((): PlotSeries[] => {
  const y = tsYbar.value, s = tsSigma.value
  const hi: [number, number][] = [], lo: [number, number][] = []
  for (let i = 0; i <= 120; i++) {
    const b = 0.05 + 0.94 * i / 120
    const c = solveTwoState(b, y, s).cBar
    hi.push([b, c]); lo.push([b, 1 - c])
  }
  return [
    { name: 'c̄ (high-endowment household)', points: hi, color: colors.accent, width: 2.2 },
    { name: '1 − c̄ (low-endowment household)', points: lo, color: colors.cyan, width: 2.2 },
  ]
})
const tsCbarVlines = computed(() => {
  const S = tsSol.value
  const out: { value: number; label: string; color: string; dashed?: boolean }[] = []
  if (S.bAut > 0.05 && S.bAut < 0.99) out.push({ value: S.bAut, label: 'β_aut', color: colors.muted, dashed: true })
  if (S.bStar > 0.05 && S.bStar < 0.99) out.push({ value: S.bStar, label: 'β*', color: colors.green, dashed: true })
  out.push({ value: tsBeta.value, label: 'β', color: colors.yellow })
  return out
})

// Simulated consumption under the updating rule (22.4.3)
const { seed: tsSeed, uniform: tsUniform } = useSeededRNG(7)
const tsDraws = computed(() => { void tsSeed.value; return tsUniform(40) })
function clip(c: number, [a, z]: [number, number]): number { return Math.min(Math.max(c, a), z) }
const tsPath = computed(() => {
  const I = tsIntervals.value
  const c0 = clip(tsC0.value, [1 - tsYbar.value, tsYbar.value])
  const cons: [number, number][] = [[0, c0]]
  const endow: [number, number][] = []
  let c = c0
  tsDraws.value.forEach((r, t) => {
    const high = r < 0.5
    c = clip(c, high ? I.H : I.L)
    cons.push([t + 1, c])
    endow.push([t + 1, high ? tsYbar.value : 1 - tsYbar.value])
  })
  return { cons, endow }
})
const tsPathSeries = computed((): PlotSeries[] => [
  { name: 'type 1 endowment', points: tsPath.value.endow, color: colors.dim, kind: 'scatter', r: 3 },
  { name: 'type 1 consumption c_t', points: tsPath.value.cons, color: colors.accent, kind: 'step', width: 2.2 },
])
const tsPathBands = computed(() => [
  { from: tsIntervals.value.H[0], to: tsIntervals.value.H[1], color: colors.yellow, axis: 'y' as const },
  { from: tsIntervals.value.L[0], to: tsIntervals.value.L[1], color: colors.cyan, axis: 'y' as const },
])

// ── Worked example 1: solving the two-state example with log utility
const weBeta = ref(0.6)
const weY = ref(0.8)
const weSteps = computed((): ExampleStep[] => {
  const b = weBeta.value, y = weY.value
  const S = solveTwoState(b, y, 1)
  const vAut = S.vAut
  const lhsFull = Math.log(0.5) / (1 - b), rhsFull = Math.log(y) + b * vAut
  const steps: ExampleStep[] = [
    { title: 'Autarky value', text: 'Before the endowment is drawn, each household expects $\\bar y$ or $1-\\bar y$ with probability one half, forever:', latex: `v_{aut} = \\frac{0.5}{1-\\beta}\\left[\\ln\\bar y + \\ln(1-\\bar y)\\right] = \\frac{0.5}{${fmt(1 - b, 2)}}\\left[${fmt(Math.log(y), 4)} ${fmt(Math.log(1 - y), 4)}\\right]`, result: `v_{aut} = ${fmt(vAut, 4)}` },
    { title: 'Is full insurance sustainable?', text: 'Full insurance gives $c = 0.5$ forever. The household with the high endowment must prefer that to defaulting:', latex: `\\frac{\\ln 0.5}{1-\\beta} = ${fmt(lhsFull, 4)} \\quad\\text{vs}\\quad \\ln\\bar y + \\beta v_{aut} = ${fmt(rhsFull, 4)}`, result: lhsFull >= rhsFull ? '\\text{yes: full insurance is sustainable}' : '\\text{no: the high-endowment household would default}' },
    { title: 'Critical discount factor', text: 'Rearranging the same inequality gives the threshold for full insurance in closed form (log utility):', latex: `\\beta^* = \\frac{2\\ln(2\\bar y)}{\\ln\\big(\\bar y/(1-\\bar y)\\big)} = \\frac{2 \\times ${fmt(Math.log(2 * y), 4)}}{${fmt(Math.log(y / (1 - y)), 4)}}`, result: `\\beta^* = ${fmt(S.bStar, 4)}` },
  ]
  if (S.regime === 'full') {
    steps.push({ title: 'Allocation', text: `Since $\\beta = ${fmt(b, 2)} \\ge \\beta^*$, the constraint (22.10.2b) is slack at $\\bar c = 0.5$. The planner sets $\\bar c = 0.5$ and both households consume half the endowment in every state.` })
  } else if (S.regime === 'autarky') {
    steps.push({ title: 'Allocation', text: `Here $\\beta = ${fmt(b, 2)}$ is below $\\beta_{aut} = 2(1-\\bar y) = ${fmt(S.bAut, 3)}$: even a small transfer away from autarky violates (22.10.2b), so $\\bar c = \\bar y$ and there is no risk sharing.` })
  } else {
    steps.push(
      { title: 'Binding participation constraint', text: 'With $\\beta < \\beta^*$, the planner raises $\\bar c$ until (22.10.2b) holds with equality. Using (22.10.1) for $\\bar v$:', latex: `\\ln\\bar c + \\frac{0.5\\beta}{1-\\beta}\\left[\\ln\\bar c + \\ln(1-\\bar c)\\right] = \\ln\\bar y + \\beta v_{aut} = ${fmt(rhsFull, 4)}`, result: `\\bar c = ${fmt(S.cBar, 4)}` },
      { title: 'Interpretation', text: `The household with the high endowment keeps $\\bar c = ${fmt(S.cBar, 4)}$ and hands $\\bar y - \\bar c = ${fmt(y - S.cBar, 4)}$ to the other one. The stationary value is $\\bar v = ${fmt(S.vBar, 4)}$, above $v_{aut} = ${fmt(vAut, 4)}$. The frontier slope just above $\\bar v$ is $-u'(1-\\bar c)/u'(\\bar c) = -\\bar c/(1-\\bar c) = ${fmt(-S.cBar / (1 - S.cBar), 4)}$.` },
    )
  }
  return steps
})

// ── Worked example 2: the updating rule step by step
const we2Seq = ['H', 'H', 'L', 'H', 'L'] as const
const we2Steps = computed((): ExampleStep[] => {
  const I = tsIntervals.value
  const c0 = clip(tsC0.value, [1 - tsYbar.value, tsYbar.value])
  const steps: ExampleStep[] = [
    { title: 'Intervals', text: 'From the sliders in the section above, the consumption intervals of (22.4.3) are', latex: `[\\underline c_H, \\bar c_H] = [${fmt(I.H[0], 4)},\\ ${fmt(I.H[1], 4)}], \\qquad [\\underline c_L, \\bar c_L] = [${fmt(I.L[0], 4)},\\ ${fmt(I.L[1], 4)}]` },
  ]
  let c = c0
  we2Seq.forEach((st, t) => {
    const iv = st === 'H' ? I.H : I.L
    const n = clip(c, iv)
    const why = n > c + 1e-12 ? `$c < \\underline c_${st}$: type 1’s participation constraint binds, consumption rises to the lower bound.`
      : n < c - 1e-12 ? `$c > \\bar c_${st}$: type 2’s participation constraint binds, consumption falls to the upper bound.`
      : 'Inside the interval: no constraint binds, consumption is unchanged.'
    steps.push({ title: `t = ${t + 1}, state ${st}`, text: why, latex: `c_{${t + 1}} = \\min\\{\\max\\{${fmt(c, 4)},\\ ${fmt(iv[0], 4)}\\},\\ ${fmt(iv[1], 4)}\\}`, result: `c_{${t + 1}} = ${fmt(n, 4)}` })
    c = n
  })
  return steps
})

// ── Exercise answers (log utility)
const ex22C = solveTwoState(0.6, 0.8, 1).cBar
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 22</div>
      <h1 class="ch-title">Equilibrium with Recursive Contracts</h1>
      <p class="ch-subtitle">Alvarez-Jermann limited enforcement, endogenous debt limits, asset pricing with frictions</p>
    </header>

    <ChapterIntro
      overview="Chapter 22 develops the recursive approach to long-term contracting under private information or limited commitment. Spear-Srivastava and Thomas-Worrall show that the optimal long-term contract can be characterized by a recursive problem where the agent's continuation utility is the key state variable — replacing the infinite history of reports with a single sufficient statistic."
      :keyIdeas="[
        'The promise-keeping approach: the principal \'promises\' the agent a continuation utility w. Each period, the contract specifies current consumption c(w) and next-period promise w\'(θ) for each type θ. The Pareto frontier P(w) satisfies a Bellman-like equation.',
        'Immiseration (Atkeson-Lucas): with i.i.d. shocks and geometric discounting, the optimal long-term contract involves the agent\'s consumption declining to zero over time — the \'immiseration\' result. Persistent inequality arises endogenously from efficient risk-sharing.',
        'Limited commitment: when agents can default (walk away) or the principal can renege, the contract must satisfy participation constraints each period. This limits the degree of consumption smoothing achievable — constraints bind when realized utility is high or low.',
        'Recursive contracts unify many applications: unemployment insurance (Ch 23), sovereign debt (Ch 26), firm financing — all share the structure of a dynamic principal-agent problem solved by treating continuation utilities as state variables.'
      ]"
    />

    <!-- ══ Section 1: Endogenous Debt Limits ═══════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Competitive Equilibrium with Enforcement Frictions: Endogenous Debt Limits</h2>
      <p class="section-desc">
        Alvarez-Jermann (2000): agents cannot commit to repay debts — only the threat of being
        excluded from future insurance sustains trade. The no-default constraint
        W_contract ≥ W_autarky determines the tightest borrowing limit ā(s) each agent will
        voluntarily honour. As β → 1 the constraint vanishes (ā → −∞, first-best risk sharing);
        below a critical β*, autarky is preferred in the high-income state and financial markets
        partially collapse.
      </p>

      <div class="s1-layout">
        <div class="controls-col">
          <SliderControl label="\beta \text{ (discount)}" :min="0.70" :max="0.99" :step="0.01" v-model="beta1" />
          <SliderControl label="\sigma \text{ (CRRA)}" :min="0.5" :max="4" :step="0.1" v-model="sigmaC" />
          <SliderControl label="y_H \text{ (high)}" :min="1.0" :max="2.5" :step="0.05" v-model="yHi1" />
          <SliderControl label="y_L \text{ (low)}" :min="0.1" :max="0.9" :step="0.05" v-model="yLo1" />
          <SliderControl label="p_H \text{ (prob high)}" :min="0.1" :max="0.9" :step="0.05" v-model="pHi1" />

          <div class="stat-grid">
            <div class="stat-card">
              <span class="stat-label">V_aut(s_Hi)</span>
              <span class="stat-value" :style="{color: colors.yellow}">{{ vAutHi.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">V_aut(s_Lo)</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ vAutLo.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">V_full(Hi=Lo)</span>
              <span class="stat-value" :style="{color: colors.green}">{{ vFullHi.toFixed(3) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">ā(s_Lo)</span>
              <span class="stat-value" :style="{color: colors.accent}">{{ debtLimitLo.toFixed(3) }}</span>
            </div>
          </div>
        </div>

        <svg viewBox="0 0 380 280" style="width:100%; height:auto">
          <!-- Zero line -->
          <line :x1="mg1.left" :y1="zeroY1" :x2="S1W-mg1.right" :y2="zeroY1"
            stroke="#444" stroke-width="1" stroke-dasharray="4,3" />
          <!-- Grid -->
          <line v-for="t in xTicks1" :key="'gx1'+t.v"
            :x1="t.x" :y1="mg1.top" :x2="t.x" :y2="S1H-mg1.bottom"
            stroke="#1e1e1e" stroke-width="0.8" />
          <line v-for="t in yTicks1" :key="'gy1'+t.v"
            :x1="mg1.left" :y1="t.y" :x2="S1W-mg1.right" :y2="t.y"
            stroke="#1e1e1e" stroke-width="0.8" />
          <!-- Debt limit curves -->
          <path :d="svgLoPath" :stroke="colors.cyan" stroke-width="2.5" fill="none" />
          <path :d="svgHiPath" :stroke="colors.yellow" stroke-width="2" fill="none" stroke-dasharray="7,4" />
          <!-- Current β vertical line -->
          <line :x1="curBX1" :y1="mg1.top" :x2="curBX1" :y2="S1H-mg1.bottom"
            :stroke="colors.accent" stroke-width="1.5" stroke-dasharray="5,4" opacity="0.7" />
          <!-- Current values -->
          <circle :cx="curBX1" :cy="curLoY1" r="6" :fill="colors.cyan" />
          <circle :cx="curBX1" :cy="curHiY1" r="6" :fill="colors.yellow" />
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
          <text :x="S1W/2" :y="S1H-4" text-anchor="middle" fill="#aaa" font-size="12">β (discount factor)</text>
          <text :x="14" :y="S1H/2" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,14,${S1H/2})`">ā(s) debt limit</text>
          <!-- Region labels -->
          <text :x="xS1(0.75)" :y="mg1.top+14" text-anchor="middle" :fill="colors.green" font-size="10">ā = 0: autarky</text>
          <text :x="xS1(0.96)" :y="S1H-mg1.bottom-8" text-anchor="middle" :fill="colors.green" font-size="10">First-best</text>
          <!-- Legend -->
          <line :x1="S1W-mg1.right-90" :y1="mg1.top+30" :x2="S1W-mg1.right-70" :y2="mg1.top+30" :stroke="colors.cyan" stroke-width="2.5" />
          <text :x="S1W-mg1.right-66" :y="mg1.top+34" fill="#aaa" font-size="10">ā(s_Lo)</text>
          <line :x1="S1W-mg1.right-90" :y1="mg1.top+46" :x2="S1W-mg1.right-70" :y2="mg1.top+46"
            :stroke="colors.yellow" stroke-width="2" stroke-dasharray="7,4" />
          <text :x="S1W-mg1.right-66" :y="mg1.top+50" fill="#aaa" font-size="10">ā(s_Hi)</text>
        </svg>
      </div>

      <div class="eq-row">
        <EquationCard
          label="No-default constraint"
          :latex="eqNoDefault"
          description="In every date and state, honoring the contract must be worth at least as much as walking away to autarky."
          purpose="Ensures the household never prefers to renege on the contract — the participation constraint that generates the endogenous borrowing limit."
          intuition="Defaulting lets the household keep its current endowment but excludes it from risk sharing forever, leaving it with the autarky value. A contract is self-enforcing only if its continuation value weakly exceeds that autarky value at every date and state. The most promise (or debt) at which the household is exactly indifferent is the maximum sustainable obligation — the next card turns this into a debt limit."
          notation="W^{\text{contract}}(w, s) — value of staying in the contract with promised value (or asset position) w in state s; W^{\text{aut}}(s) — value of defaulting to autarky in state s; w — promised value / asset position carried into the period; s — current endowment state; t — date"
        />
        <EquationCard
          label="Endogenous debt limit"
          :latex="eqDebtLimit"
          description="The tightest asset position at which repaying is still weakly better than defaulting to autarky."
          purpose="Turns the no-default (participation) constraint into an explicit state-contingent borrowing limit, in the spirit of Alvarez and Jermann's decentralization (section 22.15)."
          intuition="The limit is the most negative asset position from which the household still prefers to honor its debts over reverting to autarky; lenders will not extend credit beyond it. Anything that makes autarky more painful — a higher β, more risk aversion σ, or a riskier endowment — lowers ā(s) and so loosens the constraint. Alvarez and Jermann choose these limits 'not too tight': just tight enough to stop default, so the constrained-efficient allocation can be supported by trade in Arrow securities."
          notation="\bar{a}(s) — endogenous borrowing limit in state s; a — asset (Arrow-security) holding; W^{\text{contract}}(a, s) — value of honoring the contract with assets a in state s; W^{\text{aut}}(s) — value of defaulting to autarky in state s; s — current endowment state"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Sustainability (type 1)"
          :latex="eqSustain1"
          tag="22.2.1a"
          description="Type 1's expected gain from the contract over autarky must be non-negative after every history"
          purpose="Type 1's half of the sustainability requirement; (22.2.1b) imposes the same condition on type 2, who consumes 1 − c_t out of the unit aggregate endowment."
          intuition="In bilateral risk sharing without third-party enforcement, either household can walk away and consume its own endowment forever. An allocation is sustainable only if, after every history, each type's discounted utility gain over autarky is non-negative. With both constraints present, full risk sharing usually fails: the lucky household must be compensated to stay in."
          notation="c_t — type 1 consumption at t; y_t — type 1 endowment at t; u(c_t) − u(y_t) — today's gain over autarky; \beta — discount factor; E_t — expectation conditional on the history h_t"
        />
        <EquationCard
          label="Thomas-Worrall Bellman"
          :latex="eqTWBell"
          tag="22.3.1a"
          description="Pareto frontier Q_s(x): planner's type-2 surplus given promised surplus x to type 1"
          color="cyan"
          purpose="The Bellman equation for the Pareto frontier: the planner maximizes type-2 surplus given a promised surplus x to type 1."
          intuition="The promised surplus x replaces the history as the state variable. By tracking only this number (instead of the entire history of reports and allocations), the problem becomes recursive. The Pareto frontier Q(x) is the key object — optimal contracts are points on this frontier."
          notation="Q_s(x) — type 2 surplus over autarky on the Pareto frontier in state s; x — surplus promised to type 1; c — type 1 consumption (type 2 gets 1 − c); \bar{y}_s — type 1 endowment in state s; \chi_j — surplus promised to type 1 next period in state j; \Pi_j — probability of state j; β — discount factor"
        />
        <EquationCard
          label="Participation constraint"
          :latex="eqTWPC"
          tag="22.3.1b"
          description="Type-1 surplus (discounted) must exceed promised value x"
          color="yellow"
          purpose="Promise-keeping constraint for the type 1 agent in the Thomas-Worrall dynamic program: today's surplus over autarky plus discounted expected future surplus must deliver at least the promised x."
          intuition="Values are measured as surpluses over autarky, so u(c) − u(ȳ_s) is today's gain from the contract and χ_j is the surplus promised for tomorrow in state j. The planner can deliver x through consumption now or through promises later; the companion constraints χ_j ≥ 0 and Q_j(χ_j) ≥ 0 (22.3.1c–d) keep both agents from defecting. Trading off these two delivery channels traces out the Pareto frontier Q_s(x)."
          notation="u(c) — type 1 utility from consumption c; u(\bar{y}_s) — type 1 autarky utility in state s; \beta — discount factor; \Pi_j — probability of next-period state j; \chi_j — surplus promised to type 1 in state j; x — surplus currently promised to type 1; S — number of endowment states"
        />
        <EquationCard
          label="Optimal consumption slope"
          :latex="eqParetoCon"
          tag="22.3.5a"
          description="On the Pareto frontier: slope = MRS. Consumption increases with promised value"
          color="accent"
          purpose="First-order condition for consumption: links the slope of the Pareto frontier to the ratio of the two agents' marginal utilities."
          intuition="Raising type 1's promised surplus x by one util costs type 2 exactly the rate at which consumption converts utility between them, u′(1−c)/u′(c). As x rises, c must rise (u′(c) falls, u′(1−c) rises), so the frontier gets steeper and c is an increasing function of x. Inverting this relation gives the consumption interval [c̲_s, c̄_s] that later governs the clipping rule in 22.4.3."
          notation="Q'_s(x) — slope of the Pareto frontier in state s at promised surplus x; u'(c) — type 1 marginal utility; u'(1-c) — type 2 marginal utility (consumes 1 − c); c — type 1 consumption share of the unit endowment"
        />
        <EquationCard
          label="Consumption dynamics"
          :latex="eqConDyn"
          tag="22.4.3"
          description="Consumption is clipped to the state-contingent interval [c̲_j, c̄_j]"
          color="magenta"
          purpose="Describes how the optimal consumption allocation clips to state-specific bounds — the limited commitment analogue of the Euler equation."
          intuition="Without limited commitment, consumption would follow the complete-markets rule. With limited commitment, when a participation constraint binds (lucky agent wants to defect), consumption is 'clipped' at the constraint level. This creates history-dependence: past lucky states permanently raise consumption."
          notation="c_j — type 1 consumption next period if state j occurs; c — type 1 consumption this period; \underline{c}_j — lower bound, where type 1's participation constraint binds; \bar{c}_j — upper bound, where type 2's participation constraint binds; j — next-period endowment state"
        />
      </div>

      <div class="insight-box">
        <strong>Key result:</strong> The equilibrium allocations look like Arrow-Debreu complete markets
        but with the additional constraint a_t ≥ ā(s_t). At β → 1 the constraint is never binding —
        full risk sharing is self-enforcing because the future gain from insurance outweighs the
        current gain from default. Below the critical β*, the high-income agent prefers to default
        rather than transfer wealth, so the debt limit collapses to ā = 0 (financial autarky).
      </div>
    </section>

    <!-- ══ Section 2: Asset Pricing with Frictions ══════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Asset Pricing with Enforcement Frictions: The Liquidity Premium</h2>
      <p class="section-desc">
        Limited enforcement drives a wedge between the frictionless risk-free rate (1/β) and the
        equilibrium rate under limited enforcement. The binding no-default constraint acts like
        a Lagrange multiplier in the Euler equation, reducing the interest rate agents are willing
        to accept. This liquidity premium grows with income variance and risk-aversion.
      </p>

      <div class="s2-layout">
        <div class="controls-s2">
          <SliderControl label="\beta \text{ (discount)}" :min="0.70" :max="0.99" :step="0.01" v-model="beta2" />
          <SliderControl label="\sigma \text{ (CRRA)}" :min="0.5" :max="5" :step="0.1" v-model="sigmaC2" />
          <SliderControl label="\sigma_y \text{ (income std)}" :min="0.05" :max="0.8" :step="0.05" v-model="yStd" />
          <SliderControl label="p_L \text{ (prob low)}" :min="0.05" :max="0.5" :step="0.05" v-model="pLo2" />

          <div class="stat-grid">
            <div class="stat-card">
              <span class="stat-label">R_f (complete mkts)</span>
              <span class="stat-value" :style="{color: colors.cyan}">{{ rfComplete.toFixed(4) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">R_f (limited enf.)</span>
              <span class="stat-value" :style="{color: colors.accent}">{{ rfLE2.toFixed(4) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Liquidity premium</span>
              <span class="stat-value" :style="{color: colors.yellow}">{{ liquidityPremium.toFixed(4) }}</span>
            </div>
            <div class="stat-card">
              <span class="stat-label">Equity prem (LE)</span>
              <span class="stat-value" :style="{color: colors.magenta}">{{ equityPremiumLE.toFixed(4) }}</span>
            </div>
          </div>
        </div>

        <svg viewBox="0 0 440 260" style="width:100%; height:auto">
          <!-- Grid -->
          <line v-for="t in xTicks2" :key="'gx2'+t.v"
            :x1="t.x" :y1="mg2.top" :x2="t.x" :y2="S2H-mg2.bottom"
            stroke="#1e1e1e" stroke-width="0.8" />
          <line v-for="t in yTicks2" :key="'gy2'+t.v"
            :x1="mg2.left" :y1="t.y" :x2="S2W-mg2.right" :y2="t.y"
            stroke="#1e1e1e" stroke-width="0.8" />
          <!-- R_f curves -->
          <path :d="cmPath" :stroke="colors.cyan" stroke-width="2.5" fill="none" />
          <path :d="lePath"  :stroke="colors.accent" stroke-width="2.5" fill="none" />
          <path :d="autPath" :stroke="colors.dim" stroke-width="1.5" fill="none" stroke-dasharray="5,4" />
          <!-- Liquidity premium shading between CM and LE -->
          <path
            :d="cmPath + ' ' + lePath.split('M').slice(-1)[0].split('L').reverse().map((s,i) => (i===0?'L':' L')+s).join('')"
            :fill="colors.yellow" opacity="0.06" />
          <!-- Current β vertical -->
          <line :x1="curBX2" :y1="mg2.top" :x2="curBX2" :y2="S2H-mg2.bottom"
            :stroke="colors.accent" stroke-width="1.5" stroke-dasharray="5,4" opacity="0.7" />
          <!-- Current value dots -->
          <circle :cx="curBX2" :cy="curCMY" r="6" :fill="colors.cyan" />
          <circle :cx="curBX2" :cy="curLEY" r="6" :fill="colors.accent" />
          <circle :cx="curBX2" :cy="curAUY" r="5" :fill="colors.dim" />
          <!-- Axes -->
          <line :x1="mg2.left" :y1="S2H-mg2.bottom" :x2="S2W-mg2.right" :y2="S2H-mg2.bottom" stroke="#555" stroke-width="1.5" />
          <line :x1="mg2.left" :y1="mg2.top" :x2="mg2.left" :y2="S2H-mg2.bottom" stroke="#555" stroke-width="1.5" />
          <g v-for="t in xTicks2" :key="'tx2'+t.v">
            <text :x="t.x" :y="S2H-mg2.bottom+14" text-anchor="middle" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <g v-for="t in yTicks2" :key="'ty2'+t.v">
            <text :x="mg2.left-6" :y="t.y+4" text-anchor="end" fill="#888" font-size="10">{{ t.v }}</text>
          </g>
          <text :x="S2W/2" :y="S2H-4" text-anchor="middle" fill="#aaa" font-size="12">β (discount factor)</text>
          <text :x="mg2.left-46" :y="S2H/2" text-anchor="middle" fill="#aaa" font-size="12"
            :transform="`rotate(-90,${mg2.left-46},${S2H/2})`">R_f (gross rate)</text>
          <!-- Legend -->
          <line :x1="270" :y1="mg2.top+10" :x2="290" :y2="mg2.top+10" :stroke="colors.cyan" stroke-width="2.5" />
          <text x="294" :y="mg2.top+14" fill="#aaa" font-size="10">Complete mkts</text>
          <line :x1="270" :y1="mg2.top+26" :x2="290" :y2="mg2.top+26" :stroke="colors.accent" stroke-width="2.5" />
          <text x="294" :y="mg2.top+30" fill="#aaa" font-size="10">Limited enforcement</text>
          <line :x1="270" :y1="mg2.top+42" :x2="290" :y2="mg2.top+42" :stroke="colors.dim" stroke-width="1.5" stroke-dasharray="5,4" />
          <text x="294" :y="mg2.top+46" fill="#aaa" font-size="10">Autarky</text>
        </svg>
      </div>

      <div class="eq-row">
        <EquationCard
          label="Euler equation with constraint"
          :latex="eqEuler"
          description="Intertemporal condition for a household facing an endogenous borrowing limit."
          purpose="Shows how a binding no-default constraint drives a wedge between today's marginal utility and the discounted return on saving."
          intuition="When the household would like to borrow more against future income but its debt limit binds, μ_t > 0 and current marginal utility exceeds βR_f times future marginal utility: it consumes less today than an unconstrained Euler equation prescribes. When the limit is slack, μ_t = 0 and the standard Euler equation holds. In equilibrium the unconstrained agents price assets (22.15.3), and their eagerness to save pushes R_f below 1/β."
          notation="u'(c_t) — marginal utility of consumption at t; u'(c_{t+1}) — next-period marginal utility; \beta — discount factor; R_f — gross risk-free rate; \mu_t — multiplier on the borrowing (no-default) constraint, positive only when it binds"
        />
        <EquationCard
          label="Liquidity premium"
          :latex="eqLiqPrem"
          description="Limited enforcement lowers the risk-free rate below its complete-markets value 1/β."
          purpose="States Alvarez and Jermann's result that participation constraints depress the equilibrium risk-free rate relative to a complete-markets economy."
          intuition="Agents who would like to sell claims on their high-income states are blocked by their borrowing limits, so the supply of those securities shrinks while unconstrained buyers compete for them, bidding prices up and yields down. In L&S's two-state example (β = 0.85) the risk-free rate is 1.0146 versus 1/β = 1.1765 under complete markets. The effect is stronger the tighter the constraints, i.e. lower β or riskier endowments — the same direction as in the Bewley models of Ch. 18."
          notation="R_f^{\text{LE}} — gross risk-free rate under limited enforcement; R_f^{\text{CM}} — gross risk-free rate under complete markets with full enforcement; \beta — discount factor"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Pareto frontier slope (envelope)"
          :latex="eqParetoCon"
          tag="22.3.5a"
          description="Q'_s(x) = −u'(1−c)/u'(c): slope of the Pareto frontier equals MRS"
          color="green"
          purpose="Connects the contract's Pareto frontier to marginal rates of substitution, the object that also prices assets in the decentralized economy."
          intuition="Along the frontier, the cost to type 2 of giving type 1 one more util equals the ratio of their marginal utilities. Under full risk sharing this ratio would be constant across states and dates; with limited enforcement it jumps whenever a participation constraint binds. Those jumps add volatility to the stochastic discount factor, which is how Alvarez and Jermann generate lower risk-free rates and larger risk premia than complete markets."
          notation="Q'_s(x) — slope of the Pareto frontier in state s; x — surplus promised to type 1; u'(c) — type 1 marginal utility; u'(1-c) — type 2 marginal utility; c — type 1 consumption"
        />
      </div>

      <div class="insight-box">
        <strong>Asset pricing implication:</strong> The no-default constraint introduces a positive
        Lagrange multiplier μ_t into the Euler equation whenever the constraint binds. This
        drives the equilibrium interest rate <em>below</em> 1/β, creating a liquidity premium.
        The equity premium rises under limited enforcement because agents require compensation
        for the risk of hitting the constraint at the worst possible time (low income state).
        This provides a partial resolution to the equity premium puzzle without departing from
        rational expectations.
      </div>

      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 21 Thomas-Worrall:</strong> The outside option W_aut(s) here is the autarky
          value from Ch. 21's bilateral insurance problem — the no-default constraint and the
          participation constraint are the same object in different model environments.
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 17 Self-Insurance:</strong> When enforcement completely fails (β small),
          the equilibrium collapses to autarky — each agent self-insures by accumulating
          precautionary savings as in the Bewley-Hugget model of Ch. 17–18.
        </div>
      </div>
    </section>

    <!-- ══ Section 3: Two-state example (§22.10) ══════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Two-State Example: Amnesia Overwhelms Memory <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        The example of §22.10. Type 1 receives ȳ or 1 − ȳ with probability ½ each (i.i.d.); type 2 receives the rest of a unit
        endowment. Neither household can commit, so the planner looks for the cheapest stationary allocation (c̄, 1 − c̄) that the
        household with the high endowment does not walk away from. The left chart is the whole Pareto frontier of sustainable
        values; the right chart shows how c̄ depends on patience. Utility is u(c) = (c<sup>1−σ</sup> − 1)/(1 − σ), with σ = 1 meaning ln c.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'\\overline{v} = \\frac{.5}{1-\\beta}\\left[u(\\bar c) + u(1-\\bar c)\\right]'" label="Stationary continuation value" tag="22.10.1" color="cyan"
          purpose="Ex ante value of the stationary allocation in which whoever holds the high endowment consumes c̄ and the other consumes 1 − c̄."
          intuition="Each period the household is the lucky one with probability one half, so it gets u(c̄) or u(1 − c̄) with equal odds. The promise-keeping constraints make the values of both households identical, so one number v̄ summarises the allocation."
          notation="\overline{v} — stationary continuation value; \bar c — consumption of the household holding the high endowment; \beta — discount factor; u — period utility" />
        <EquationCard :latex="'u(\\bar c) + \\beta \\overline{v} - \\left[u(\\bar y) + \\beta v_{aut}\\right] \\geq 0'" label="Participation of the lucky household" tag="22.10.2b" color="yellow"
          purpose="The household that just drew the high endowment ȳ must prefer c̄ plus the continuation value v̄ to defaulting and living in autarky."
          intuition="The planner maximises the other household’s value u(1 − c̄) + βv̄ (22.10.2a), which pushes c̄ down toward ½. This constraint stops it. If it is slack at c̄ = ½, full insurance is sustainable; otherwise c̄ is set where it holds with equality."
          notation="\bar y — high endowment; v_{aut} — ex ante autarky value; \bar c, \overline{v} — stationary allocation and value" />
        <EquationCard :latex="'\\hat{v} = .5[u(c^*) + \\beta \\hat{v}] + .5[u(1 - \\bar{c}) + \\beta \\overline{v}]'" label="Frontier above v̄" tag="22.10.3a" color="accent"
          purpose="Delivers a promise v̂ > v̄ to type 1: consume c* ∈ [c̄, ȳ] while the endowment stays high, then return to the stationary allocation at the first low draw."
          intuition="The first low draw erases the extra promise: from then on the allocation is the same as for anyone else. That is the amnesia of the title. Varying c* from c̄ to ȳ traces the frontier from v̄ up to v_max, where type 2 is pushed down to its autarky value."
          notation="\hat v — promised value to type 1; c^* — type 1 consumption while its endowment stays high; \bar c, \overline{v} — stationary allocation and value" />
        <EquationCard :latex="'\\text{if } c \\leq \\underline{c}_{\\max}:\\; c^{\\prime} \\in [c,\\, \\underline{c}_{\\max}] \\quad\\text{and}\\quad \\lim_{t\\to\\infty} c_t = \\underline{c}_{\\max}'" label="Temporary imperfect risk sharing" tag="22.6.3a" color="green"
          purpose="When a first-best sustainable allocation exists (the consumption intervals overlap), consumption moves monotonically and stops once the extreme state has occurred."
          intuition="In the simulation below, set β above β*. The intervals for the two states overlap; after one clip, consumption lands in the overlap and never moves again. With β below β* the intervals are disjoint and consumption jumps between c̄ and 1 − c̄ forever (22.6.4)."
          notation="c — current consumption of type 1; c' — next period consumption; \underline{c}_{\max} — largest lower bound of the consumption intervals" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="tsBeta" :min="0.2" :max="0.95" :step="0.01" label="\beta" />
          <SliderControl v-model="tsYbar" :min="0.55" :max="0.95" :step="0.01" label="\bar y" />
          <SliderControl v-model="tsSigma" :min="0.5" :max="4" :step="0.1" label="\sigma" />
          <SliderControl v-model="tsC0" :min="0.05" :max="0.95" :step="0.01" label="c_0" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><span class="stat-label">c̄ (lucky household)</span><span class="stat-val" :style="{ color: colors.accent }">{{ fmt(tsSol.cBar, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">regime</span><span class="stat-val" :style="{ color: tsSol.regime === 'full' ? colors.green : tsSol.regime === 'partial' ? colors.yellow : colors.red }">{{ tsSol.regime === 'full' ? 'full insurance' : tsSol.regime === 'partial' ? 'partial insurance' : 'autarky only' }}</span></div>
        </div>
        <div class="stats-col">
          <div class="stat-card"><span class="stat-label">β* (full insurance if β ≥ β*)</span><span class="stat-val" :style="{ color: colors.green }">{{ tsSol.bStar >= 1 ? 'above 1 (never)' : fmt(tsSol.bStar, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">β_aut (autarky only if β ≤ β_aut)</span><span class="stat-val" :style="{ color: colors.muted }">{{ fmt(tsSol.bAut, 4) }}</span></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="tsFrontierSeries" :markers="tsFrontierMarkers" diagonal
          x-label="v (type 1 value)" y-label="P(v) (type 2 value)" title="Pareto frontier of sustainable values" legend="none" :x-decimals="2" :y-decimals="2" />
        <PlotXY :series="tsCbarSeries" :vlines="tsCbarVlines" :y-domain="[0, 1]"
          x-label="β (discount factor)" y-label="consumption" title="Stationary allocation vs patience (22.10.2)" legend="bottom-right" />
      </div>
      <PlotXY :series="tsPathSeries" :bands="tsPathBands" :y-domain="[0, 1.2]" :width="1000" :height="300"
        x-label="t" y-label="type 1 consumption" title="Updating rule (22.4.3): yellow band = interval in state H, cyan band = interval in state L" legend="top-right" />
      <div class="insight-box">
        <strong>Reading the charts:</strong> with the default β = 0.6, ȳ = 0.8 and log utility, the constraint binds (β_aut = 0.4 &lt; β &lt; β* ≈ 0.678).
        The frontier has a kink at (v̄, v̄): its slope is −u′(c̄)/u′(1 − c̄) &gt; −1 on the left and −u′(1 − c̄)/u′(c̄) &lt; −1 on the right.
        The simulated path forgets c<sub>0</sub> at the first draw that clips it and then alternates between c̄ and 1 − c̄.
        Raise β above β* and the frontier becomes smooth, the bands overlap, and consumption settles at a constant.
      </div>
    </section>

    <!-- ══ Worked examples ═══════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Solving the two-state example with log utility" reference="§22.10"
        problem="Let $u(c) = \ln c$. Type 1 gets $\bar y$ or $1 - \bar y$ with probability $0.5$ each, type 2 the rest. Decide whether full insurance is sustainable and, if not, find the stationary consumption $\bar c$ of the household holding the high endowment."
        :steps="weSteps"
        conclusion="The threshold $\beta^*$ falls as $\bar y$ rises: more endowment risk makes autarky worse, so more risk sharing can be sustained. Between $\beta_{aut} = 2(1-\bar y)$ and $\beta^*$ the planner offers partial insurance; $\bar c$ is decreasing in $\beta$.">
        <SliderControl v-model="weBeta" :min="0.2" :max="0.95" :step="0.01" label="\beta" />
        <SliderControl v-model="weY" :min="0.55" :max="0.95" :step="0.01" label="\bar y" />
      </WorkedExample>
      <WorkedExample title="Applying the updating rule (22.4.3)" reference="§22.4.1"
        problem="Start type 1 at consumption $c_0$ (slider) and feed in the endowment sequence H, H, L, H, L, where H means type 1 holds $\bar y$. At each date, keep consumption unless it lies outside that state’s interval, in which case move it to the nearest endpoint."
        :steps="we2Steps"
        conclusion="Once a participation constraint binds, the previous consumption level no longer matters. With disjoint intervals (partial insurance) this happens at every change of state, so the allocation depends only on the current endowment. That is the sense in which amnesia overwhelms memory.">
        <SliderControl v-model="tsC0" :min="0.05" :max="0.95" :step="0.01" label="c_0" />
      </WorkedExample>
    </section>

    <!-- ══ Exercises ═════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="22.A" title="Autarky value" difficulty="easy" reference="§22.10"
        prompt="In the two-state example with $u(c) = \ln c$, $\beta = 0.9$ and $\bar y = 0.8$, compute the ex ante autarky value $v_{aut} = \frac{0.5}{1-\beta}[u(\bar y) + u(1-\bar y)]$."
        :answer="0.5 / 0.1 * (Math.log(0.8) + Math.log(0.2))" answer-label="$v_{aut} =$"
        :hints="['$\\ln 0.8 = -0.2231$ and $\\ln 0.2 = -1.6094$.']"
        :solution="['$v_{aut} = 5 \\times (-0.2231 - 1.6094) = 5 \\times (-1.8326) \\approx -9.163$.']" />
      <ExerciseCard number="22.B" title="When is full insurance sustainable?" difficulty="medium" reference="§22.10"
        prompt="Log utility, $\bar y = 0.75$. Find the smallest discount factor $\beta^*$ at which full insurance ($\bar c = 0.5$) satisfies the participation constraint (22.10.2b)."
        :answer="2 * Math.log(1.5) / Math.log(3)" answer-label="$\beta^* =$"
        :hints="['Full insurance gives $\\ln 0.5/(1-\\beta)$. Compare it with $\\ln\\bar y + \\beta v_{aut}$.', 'Multiply by $1-\\beta$: $\\ln 0.5 \\ge (1-\\beta)\\ln\\bar y + 0.5\\beta[\\ln\\bar y + \\ln(1-\\bar y)]$. This is linear in $\\beta$.']"
        :solution="['Multiplying the constraint by $1-\\beta$ gives $\\ln 0.5 - \\ln\\bar y \\ge 0.5\\beta[\\ln(1-\\bar y) - \\ln\\bar y]$.', 'Both brackets are negative, so $\\beta \\ge \\beta^* = \\dfrac{2\\ln(2\\bar y)}{\\ln(\\bar y/(1-\\bar y))}$.', 'With $\\bar y = 0.75$: $\\beta^* = 2\\ln 1.5/\\ln 3 = 0.8109/1.0986 \\approx 0.7381$.']" />
      <ExerciseCard number="22.C" title="Partial insurance" difficulty="hard" reference="eq. 22.10.2b"
        prompt="Log utility, $\beta = 0.6$, $\bar y = 0.8$. Full insurance is not sustainable here. Find $\bar c \in (0.5, 0.8)$ at which (22.10.2b) holds with equality, using $\bar v = \frac{0.5}{1-\beta}[\ln\bar c + \ln(1-\bar c)]$."
        :answer="ex22C" answer-label="$\bar c =$"
        :hints="['The right side is $\\ln 0.8 + 0.6\\,v_{aut}$ with $v_{aut} = 1.25(\\ln 0.8 + \\ln 0.2) = -2.2907$.', 'The left side is $\\ln\\bar c + 0.75[\\ln\\bar c + \\ln(1-\\bar c)]$. Solve numerically, e.g. by bisection between 0.5 and 0.7.']"
        :solution="['Right side: $\\ln 0.8 + 0.6 \\times (-2.2907) = -0.2231 - 1.3744 = -1.5976$.', 'Left side: $f(\\bar c) = 1.75\\ln\\bar c + 0.75\\ln(1-\\bar c)$. At $0.5$: $f = -1.7329$ (too low). At $0.6$: $f = -1.5812$ (too high).', 'Bisection gives $\\bar c \\approx 0.5852$. The lucky household gives up $0.8 - 0.5852 = 0.2148$ of its endowment each time it draws $\\bar y$. The other root of the equation is $\\bar c = \\bar y$ (autarky).']" />
      <ExerciseCard number="22.D" title="Slope at the kink" difficulty="easy" reference="§22.10.1"
        prompt="With log utility and $\bar c = 0.6$, compute the slope $dP/dv$ of the Pareto frontier just to the right of the kink at $\bar v$, i.e. $-u'(1-\bar c)/u'(\bar c)$."
        :answer="-0.6 / 0.4" answer-label="$dP/dv =$"
        :hints="['With $u = \\ln c$, $u\'(c) = 1/c$.']"
        :solution="['$-u\'(1-\\bar c)/u\'(\\bar c) = -(1/0.4)/(1/0.6) = -\\bar c/(1-\\bar c) = -1.5$.', 'To the left of $\\bar v$ the slope is the reciprocal, $-0.4/0.6 = -0.667$. The two differ, so the frontier has a kink at $\\bar v$ whenever $\\bar c > 0.5$.']" />
      <ExerciseCard number="22.E" title="No risk sharing at all" difficulty="medium" reference="§22.4.4"
        prompt="With log utility, a small transfer away from autarky is sustainable only if $\beta[u'(1-\bar y) + u'(\bar y)] > 2u'(\bar y)$. For $\bar y = 0.7$, find the threshold $\beta_{aut}$ below which autarky is the only sustainable allocation."
        :answer="2 * (1 - 0.7)" answer-label="$\beta_{aut} =$"
        :hints="['Transfer $\\varepsilon$ from the lucky household: it loses $u\'(\\bar y)\\varepsilon$ today and gains $\\frac{\\beta}{1-\\beta}\\cdot 0.5[u\'(1-\\bar y) - u\'(\\bar y)]\\varepsilon$ in expectation later.', 'With $u\'(c) = 1/c$ the threshold simplifies to $2(1-\\bar y)$.']"
        :solution="['The lucky household accepts the transfer if $\\frac{0.5\\beta}{1-\\beta}[u\'(1-\\bar y) - u\'(\\bar y)] > u\'(\\bar y)$, i.e. $\\beta[u\'(1-\\bar y) + u\'(\\bar y)] > 2u\'(\\bar y)$.', 'With log utility: $\\beta_{aut} = \\dfrac{2/\\bar y}{1/\\bar y + 1/(1-\\bar y)} = 2(1-\\bar y) = 0.6$.']" />
      <ExerciseCard number="22.F" title="What does the past matter for?" difficulty="medium" reference="§22.6"
        prompt="In the two-state example with $\beta_{aut} < \beta < \beta^*$ (partial insurance), which statement describes type 1’s consumption in the long run?"
        :choices="['It converges to 0.5 once both endowment states have occurred.', 'It depends only on the current endowment: $\\bar c$ when type 1 holds $\\bar y$ and $1 - \\bar c$ otherwise.', 'It drifts down to zero (immiseration).', 'It stays at its initial level $c_0$ forever.']"
        :correct-choice="1"
        :solution="['With partial insurance the intervals $[1-\\bar y, 1-\\bar c]$ and $[\\bar c, \\bar y]$ are disjoint, so every change of state clips consumption to an endpoint.', 'After the first low draw consumption is $1-\\bar c$ in state L and $\\bar c$ in state H, whatever happened before (22.6.4). Option A describes the case $\\beta \\ge \\beta^*$; immiseration belongs to the private-information models of Chapter 21.']" />
    </section>

  <EquationDrawer :chapter="22" />

  </div>
</template>

<style scoped>
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.section { display: flex; flex-direction: column; gap: 16px; }
.section-title { font-size: 17px; font-weight: 600; color: var(--text); }
.section-desc  { font-size: 13px; color: var(--muted); margin: 0; line-height: 1.6; }

.s1-layout { display: flex; gap: 1.5rem; align-items: flex-start; }
.controls-col { flex: 0 0 220px; display: flex; flex-direction: column; gap: 0.6rem; }

.s2-layout { display: flex; gap: 1.5rem; align-items: flex-start; flex-wrap: wrap; }
.controls-s2 { flex: 0 0 220px; display: flex; flex-direction: column; gap: 0.6rem; }

.stat-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 0.4rem; margin-top: 0.4rem; }
.stat-card {
  background: #181818; border: 1px solid #2a2a2a; border-radius: 6px;
  padding: 0.4rem 0.6rem; display: flex; flex-direction: column; gap: 0.1rem;
}
.stat-label { font-size: 0.72rem; color: #666; }
.stat-value { font-size: 0.92rem; font-weight: 700; font-variant-numeric: tabular-nums; }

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
.section-badge { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; margin-left: 8px; vertical-align: middle; }
.controls-row { display: flex; gap: 24px; align-items: flex-start; flex-wrap: wrap; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; min-width: 280px; flex: 1 1 320px; }
.stats-col { display: flex; flex-direction: column; gap: 8px; min-width: 190px; }
.stat-val { font-size: 16px; font-family: monospace; font-weight: 600; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
.crosslink-sep  { width: 1px; background: #333; align-self: stretch; flex-shrink: 0; }
</style>