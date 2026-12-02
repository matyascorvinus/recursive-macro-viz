<script setup lang="ts">
/**
 * Chapter 10: Ricardian Equivalence
 * Visualizations:
 *   1. Tax-Bond Equivalence — intertemporal budget line identical across financing regimes (flagship)
 *   2. Borrowing Constraints Break RE — constrained vs unconstrained optimal (c1*, c2*) as τ1 varies
 */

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

// ═══════════════════════════════════════════════════════════════
// SHARED PARAMETERS
// ═══════════════════════════════════════════════════════════════

const r  = ref(0.05)
const G1 = ref(0.20)
const G2 = ref(0.20)
const w1 = ref(1.00)
const w2 = ref(1.00)

// ═══════════════════════════════════════════════════════════════
// SECTION 1: TAX-BOND EQUIVALENCE
// ═══════════════════════════════════════════════════════════════

// Government budget constraints:
//   Tax-financed:  τ1 + τ2/(1+r) = G1 + G2/(1+r)
//   Bond-financed: τ1=0, b = G1, τ2 = (1+r)·b + G2 → same PV
// Household's intertemporal budget: c1 + c2/(1+r) = (w1-τ1) + (w2-τ2)/(1+r)
// Under either regime: = w1 + w2/(1+r) - G1 - G2/(1+r)  (same!)

// PV of government spending
const pvG = computed(() => G1.value + G2.value / (1 + r.value))
// Household wealth (net of taxes, same under both regimes)
const pvW = computed(() => w1.value + w2.value / (1 + r.value) - pvG.value)

// Budget line endpoints: c2 = (1+r)*(pvW - c1)
// At c1=0: c2 = (1+r)*pvW
// At c2=0: c1 = pvW
const blMax1 = computed(() => Math.max(pvW.value, 0.01))
const blMax2 = computed(() => Math.max(pvW.value * (1 + r.value), 0.01))

// Optimal consumption (log utility, β=1 for simplicity):
// c1* = pvW / 2 ... actually c1* = pvW/(1 + β*(1+r)^-1), use β=1/(1+r) for unit slope
// For display use symmetric split: c1* = pvW/2, c2* = (1+r)*pvW/2
const optC1 = computed(() => pvW.value / 2)
const optC2 = computed(() => (1 + r.value) * pvW.value / 2)

// Tax-financed regime's period-1 tax
const tau1Tax  = computed(() => G1.value)
const tau1Bond = 0  // bond-financed: no period-1 tax

// SVG layout
const reMargin = { top: 24, right: 30, bottom: 52, left: 56 }
const reW = 440, reH = 380
const reIW = reW - reMargin.left - reMargin.right
const reIH = reH - reMargin.top  - reMargin.bottom

const c1Max = computed(() => Math.max(blMax1.value * 1.4, 0.5))
const c2Max = computed(() => Math.max(blMax2.value * 1.4, 0.5))

const xSc1 = computed(() => d3.scaleLinear([0, c1Max.value], [0, reIW]))
const ySc1 = computed(() => d3.scaleLinear([0, c2Max.value], [reIH, 0]))

const xTicks1 = computed(() => xSc1.value.ticks(5))
const yTicks1 = computed(() => ySc1.value.ticks(5))

// Budget line path (same for both regimes — that's the point!)
const blPath = computed(() => {
  const x0 = xSc1.value(0)
  const y0 = ySc1.value(blMax2.value)
  const x1 = xSc1.value(blMax1.value)
  const y1 = ySc1.value(0)
  return `M${x0},${y0} L${x1},${y1}`
})

// Indifference curve through optimum (log utility)
const icPath = computed(() => {
  const U = Math.log(optC1.value) + Math.log(optC2.value)
  const pts: string[] = []
  const N = 80
  for (let i = 1; i <= N; i++) {
    const c1 = (i / N) * blMax1.value * 1.2
    const c2 = Math.exp(U - Math.log(c1))
    if (!isFinite(c2) || c2 > c2Max.value * 1.1) continue
    pts.push(`${pts.length === 0 ? 'M' : 'L'}${xSc1.value(c1)},${ySc1.value(c2)}`)
  }
  return pts.join(' ')
})

const optX1 = computed(() => xSc1.value(optC1.value))
const optY1 = computed(() => ySc1.value(optC2.value))

// Endowment points under each regime (before re-trading)
const endt_tax_x  = computed(() => xSc1.value(Math.max(w1.value - tau1Tax.value, 0)))
const endt_tax_y  = computed(() => ySc1.value(Math.max(w2.value - G2.value, 0)))
const endt_bond_x = computed(() => xSc1.value(Math.max(w1.value - tau1Bond, 0)))
const endt_bond_y = computed(() => ySc1.value(Math.max(w2.value - G2.value - (1 + r.value) * G1.value, 0)))

// ═══════════════════════════════════════════════════════════════
// SECTION 2: BORROWING CONSTRAINTS BREAK RE
// ═══════════════════════════════════════════════════════════════

const aBar = ref(0.20)  // borrowing limit: c1 ≤ w1 - τ1 + ā (can borrow up to ā)
const tau1Sweep = ref(0.00)  // controllable τ1 for bond-financed scenario (0 = full bond, G1 = full tax)

// Under bond finance with constraint τ1 = tau1Sweep:
//   disposable income period 1: y1 = w1 - tau1Sweep
//   budget: c1 + c2/(1+r) = y1 + y2/(1+r)  where y2 = w2 - tau2
//   tau2 = (G1 - tau1Sweep)*(1+r) + G2
//   y2 = w2 - (G1 - tau1Sweep)*(1+r) - G2
//   pvHH = y1 + y2/(1+r) = w1 + w2/(1+r) - G1 - G2/(1+r)  (same PV)
// Unconstrained optimum: c1_unc = pvHH/2
// Constrained: c1_con = min(c1_unc, y1 + aBar)

const y1 = computed(() => w1.value - tau1Sweep.value)
const tau2BC = computed(() => (G1.value - tau1Sweep.value) * (1 + r.value) + G2.value)
const y2 = computed(() => w2.value - tau2BC.value)
const pvHH = computed(() => y1.value + y2.value / (1 + r.value))

const c1Unc = computed(() => Math.max(pvHH.value / 2, 0))
const c2Unc = computed(() => Math.max((1 + r.value) * pvHH.value / 2, 0))

const c1Con = computed(() => Math.min(c1Unc.value, y1.value + aBar.value))
const c2Con = computed(() => {
  const rem = pvHH.value - c1Con.value
  return Math.max(rem * (1 + r.value), 0)
})

const isBound = computed(() => c1Con.value < c1Unc.value - 0.001)

// Chart: τ1 sweep from 0 to G1, show c1_unc, c1_con
const bcW = 400, bcH = 300
const bcMargin = { top: 20, right: 24, bottom: 48, left: 56 }
const bcIW = bcW - bcMargin.left - bcMargin.right
const bcIH = bcH - bcMargin.top  - bcMargin.bottom

const tau1Range = computed(() => {
  const N = 60
  return Array.from({ length: N + 1 }, (_, i) => (i / N) * G1.value)
})

function computeC1(t1: number, rv: number, g1: number, g2: number, ww1: number, ww2: number, ab: number): { unc: number; con: number } {
  const yy1 = ww1 - t1
  const t2 = (g1 - t1) * (1 + rv) + g2
  const yy2 = ww2 - t2
  const pv = yy1 + yy2 / (1 + rv)
  const unc = Math.max(pv / 2, 0)
  const con = Math.min(unc, yy1 + ab)
  return { unc, con }
}

const bcData = computed(() => {
  return tau1Range.value.map(t1 => ({
    t1,
    ...computeC1(t1, r.value, G1.value, G2.value, w1.value, w2.value, aBar.value)
  }))
})

const bcXSc = computed(() => d3.scaleLinear([0, G1.value || 0.01], [0, bcIW]))
const bcC1Min = computed(() => 0)
const bcC1Max = computed(() => Math.max(...bcData.value.map(d => d.unc), 0.01) * 1.1)
const bcYSc = computed(() => d3.scaleLinear([bcC1Min.value, bcC1Max.value], [bcIH, 0]))

const bcXTicks = computed(() => bcXSc.value.ticks(5))
const bcYTicks = computed(() => bcYSc.value.ticks(5))

const bcUncPath = computed(() => {
  return bcData.value.map((d, i) =>
    `${i === 0 ? 'M' : 'L'}${bcXSc.value(d.t1)},${bcYSc.value(d.unc)}`
  ).join(' ')
})
const bcConPath = computed(() => {
  return bcData.value.map((d, i) =>
    `${i === 0 ? 'M' : 'L'}${bcXSc.value(d.t1)},${bcYSc.value(d.con)}`
  ).join(' ')
})

const curX   = computed(() => bcXSc.value(tau1Sweep.value))
const curUncY = computed(() => bcYSc.value(c1Unc.value))
const curConY = computed(() => bcYSc.value(c1Con.value))

// ═══════════════════════════════════════════════════════════════
// SECTION 3: TWO BORROWING LIMITS — EXAMPLES 1–4 OF §10.2 (βR = 1, b_0 = 0)
// ═══════════════════════════════════════════════════════════════

type BlCase = 'hl' | 'lh' | 'grow'
const blCase = ref<BlCase>('lh')
const blCases: { id: BlCase; label: string }[] = [
  { id: 'hl', label: 'Ex. 1: y_h, y_l, y_h, …' },
  { id: 'lh', label: 'Ex. 2: y_l, y_h, y_l, …' },
  { id: 'grow', label: 'Ex. 3–4: y_t = λ^t' },
]
const blBeta = ref(0.95)
const blYh = ref(1.0)
const blYl = ref(0.5)
const blLam = ref(1.03)
const blT = 16

interface BlPath { y: number[]; cZ: number[]; bZ: number[]; cN: number[]; bN: number[]; bbar: number[] }

// Closed-form solutions from §10.2.1–10.2.2 with βR = 1. cZ/bZ: b_{t+1} ≥ 0; cN/bN: natural debt limit only.
function blAt(kind: BlCase, t: number, b: number, yh: number, yl: number, lam: number) {
  if (kind === 'hl') {
    const c = (yh + b * yl) / (1 + b)
    const bb = t % 2 === 1 ? (yh - yl) / (1 + b) : 0
    return { y: t % 2 === 0 ? yh : yl, cZ: c, bZ: bb, cN: c, bN: bb, bbar: -(t % 2 === 0 ? yh + b * yl : yl + b * yh) / (1 - b * b) }
  }
  if (kind === 'lh') {
    return {
      y: t % 2 === 0 ? yl : yh,
      cZ: t === 0 ? yl : (yh + b * yl) / (1 + b),
      bZ: t >= 2 && t % 2 === 0 ? (yh - yl) / (1 + b) : 0,
      cN: (yl + b * yh) / (1 + b),
      bN: t % 2 === 1 ? -(yh - yl) / (1 + b) : 0,
      bbar: -(t % 2 === 0 ? yl + b * yh : yh + b * yl) / (1 - b * b),
    }
  }
  const y = Math.pow(lam, t)
  return { y, cZ: y, bZ: 0, cN: (1 - b) / (1 - lam * b), bN: (1 - y) / (1 - b * lam), bbar: -y / (1 - b * lam) }
}

const blSol = computed((): BlPath => {
  const out: BlPath = { y: [], cZ: [], bZ: [], cN: [], bN: [], bbar: [] }
  for (let t = 0; t <= blT; t++) {
    const p = blAt(blCase.value, t, blBeta.value, blYh.value, blYl.value, blLam.value)
    out.y.push(p.y); out.cZ.push(p.cZ); out.bZ.push(p.bZ); out.cN.push(p.cN); out.bN.push(p.bN); out.bbar.push(p.bbar)
  }
  return out
})

// Consumption-equivalent welfare cost of b ≥ 0 relative to the natural limit, with u = ln c
const blWelfareCost = computed(() => {
  const b = blBeta.value
  let wZ = 0, wN = 0, disc = 1
  for (let t = 0; t < 3000 && disc > 1e-14; t++) {
    const p = blAt(blCase.value, t, b, blYh.value, blYl.value, blLam.value)
    wZ += disc * Math.log(p.cZ)
    wN += disc * Math.log(p.cN)
    disc *= b
  }
  return 1 - Math.exp((1 - b) * (wZ - wN))
})

const blTs = Array.from({ length: blT + 1 }, (_, t) => t)
const blConsSeries = computed((): PlotSeries[] => {
  const p = blSol.value
  return [
    { name: 'endowment y_t', points: blTs.map(t => [t, p.y[t]]), color: colors.muted, kind: 'scatter', r: 3.5 },
    { name: 'c_t with b ≥ 0', points: blTs.map(t => [t, p.cZ[t]]), color: colors.magenta, width: 2.2 },
    { name: 'c_t, natural limit', points: blTs.map(t => [t, p.cN[t]]), color: colors.cyan, dashed: true, width: 2.2 },
  ]
})
function padDomain(series: PlotSeries[], top: number, bottom: number): [number, number] {
  const ys = series.flatMap(s => s.points.map(p => p[1])).filter(Number.isFinite)
  const lo = Math.min(...ys), hi = Math.max(...ys)
  const span = Math.max(hi - lo, 0.1)
  return [lo - bottom * span, hi + top * span]
}
const blConsDomain = computed(() => padDomain(blConsSeries.value, 0.45, 0.05))
const blAssetDomain = computed(() => padDomain(blAssetSeries.value, 0.08, 0.5))
const blAssetSeries = computed((): PlotSeries[] => {
  const p = blSol.value
  const s: PlotSeries[] = [
    { name: 'b_t with b ≥ 0', points: blTs.map(t => [t, p.bZ[t]]), color: colors.magenta, width: 2.2 },
    { name: 'b_t, natural limit', points: blTs.map(t => [t, p.bN[t]]), color: colors.cyan, width: 2.2 },
  ]
  if (blCase.value === 'grow') s.push({ name: 'natural debt limit b̃_t', points: blTs.map(t => [t, p.bbar[t]]), color: colors.yellow, dashed: true })
  return s
})

// ═══════════════════════════════════════════════════════════════
// SECTION 4: PROPOSITION 1 — A DEBT-FINANCED TAX CUT (§10.3)
// Constant y, g; βR = 1; B_0 = b_0 = 0; baseline τ_t = g.
// Alternative: τ̂_0 = g − Δ, τ̂_t = g for 1 ≤ t < k, τ̂_t = g + δ for t ≥ k, δ = Δ(R − 1)R^{k−1}.
// ═══════════════════════════════════════════════════════════════

const tcDelta = ref(0.10)
const tcK = ref(5)
const tcBeta = ref(0.95)
const tcY = 1.0
const tcG = 0.2
const tcT = 20

const tcR = computed(() => 1 / tcBeta.value)
const tcDeltaLater = computed(() => tcDelta.value * (tcR.value - 1) * Math.pow(tcR.value, tcK.value - 1))
const tcBLong = computed(() => Math.pow(tcR.value, tcK.value) * tcDelta.value)
const tcTauHat = (t: number) => (t === 0 ? tcG - tcDelta.value : t < tcK.value ? tcG : tcG + tcDeltaLater.value)
const tcBHat = (t: number) => (t === 0 ? 0 : t <= tcK.value ? Math.pow(tcR.value, t) * tcDelta.value : tcBLong.value)
// PV of τ̂ − τ, summed to (numerical) infinity, should be zero
const tcPVGap = computed(() => {
  let s = 0, disc = 1
  for (let t = 0; t < 4000 && disc > 1e-14; t++) { s += disc * (tcTauHat(t) - tcG); disc *= tcBeta.value }
  return s
})
// With b ≥ 0 the household can hold b̂_t = B̂_t only if B̂_t ≥ 0 (Δ ≥ 0); otherwise it consumes after-tax income
const tcPropHolds = computed(() => tcDelta.value >= 0)
const tcPVGapText = computed(() => fmt(Math.abs(tcPVGap.value) < 1e-10 ? 0 : tcPVGap.value, 6))
const tcPropText = computed(() => (tcPropHolds.value ? 'Yes (b̂ ≥ 0)' : 'No: needs b̂ < 0'))
const tcTs = Array.from({ length: tcT + 1 }, (_, t) => t)

const tcFiscalSeries = computed((): PlotSeries[] => [
  { name: 'τ_t (baseline)', points: tcTs.map(t => [t, tcG]), color: colors.muted, kind: 'step', dashed: true },
  { name: 'τ̂_t (tax cut)', points: tcTs.map(t => [t, tcTauHat(t)]), color: colors.accent, kind: 'step', width: 2.2 },
  { name: 'B̂_t = b̂_t (debt)', points: tcTs.map(t => [t, tcBHat(t)]), color: colors.yellow, width: 2.2 },
])
const tcConsSeries = computed((): PlotSeries[] => [
  { name: 'c_t, natural limit', points: tcTs.map(t => [t, tcY - tcG]), color: colors.cyan, width: 2.2 },
  { name: 'c_t with b ≥ 0', points: tcTs.map(t => [t, tcPropHolds.value ? tcY - tcG : tcY - tcTauHat(t)]), color: colors.magenta, kind: 'step', dashed: true, width: 2.2 },
])
const tcMarkers = computed((): PlotMarker[] => [{ x: tcK.value, y: tcBLong.value, label: 'B̂_k = R^k Δ', color: colors.yellow, r: 4 }])

// ═══════════════════════════════════════════════════════════════
// SECTION 5: WORKED EXAMPLES
// ═══════════════════════════════════════════════════════════════

const weYl = ref(0.5)
const weYh = ref(1.0)
const weBeta = ref(0.95)
const ex2Steps = computed((): ExampleStep[] => {
  const yl = weYl.value, yh = weYh.value, b = weBeta.value
  const pv = (yl + b * yh) / (1 - b * b)
  const cN = (yl + b * yh) / (1 + b)
  const b1 = -(yh - yl) / (1 + b)
  const bbar1 = -(yh + b * yl) / (1 - b * b)
  const cZ = (yh + b * yl) / (1 + b)
  const wZ = (1 - b) * Math.log(yl) + b * Math.log(cZ)
  const loss = 1 - Math.exp(wZ - Math.log(cN))
  return [
    { title: 'Present value of the endowment', text: 'With $\\beta R = 1$ the Euler equation gives constant consumption when only the natural debt limit applies. Discount the endowment stream $y_l, y_h, y_l, \\dots$:', latex: `\\sum_{t=0}^{\\infty}\\beta^t y_t = \\frac{y_l + \\beta y_h}{1-\\beta^2} = \\frac{${fmt(yl, 2)} + ${fmt(b, 2)}\\times ${fmt(yh, 2)}}{1 - ${fmt(b, 2)}^2} = ${fmt(pv, 4)}` },
    { title: 'Constant consumption', text: 'Set $\\bar c/(1-\\beta)$ equal to that present value:', latex: `\\bar c = (1-\\beta)\\,${fmt(pv, 4)} = \\frac{y_l + \\beta y_h}{1+\\beta}`, result: `\\bar c = ${fmt(cN, 4)}` },
    { title: 'Borrowing in period 0', text: 'The budget constraint (10.2.2) at $t = 0$ with $b_0 = 0$ is $\\bar c + \\beta b_1 = y_l$, so', latex: `b_1 = \\frac{y_l - \\bar c}{\\beta} = -\\frac{y_h - y_l}{1+\\beta} = ${fmt(b1, 4)}`, result: `b_1 = ${fmt(b1, 4)} \\;>\\; \\tilde b_1 = ${fmt(bbar1, 3)}` },
    { title: 'Impose b ≥ 0', text: `The smooth plan needs $b_1 < 0$, which the constraint forbids. The household consumes its endowment, $c_0 = y_l = ${fmt(yl, 2)}$, and $u'(c_0) > \\beta R\\, u'(c_1)$, so by (10.2.6b) $b_1 = 0$. From $t = 1$ on it faces Example 1 (high endowment first):`, latex: `c_t = \\frac{y_h + \\beta y_l}{1+\\beta} = ${fmt(cZ, 4)}, \\quad t \\ge 1`, result: `c_0 = ${fmt(yl, 4)},\\; c_{t\\ge1} = ${fmt(cZ, 4)}` },
    { title: 'Welfare cost (log utility)', text: 'With $u = \\ln c$, the constant consumption share $\\omega$ that the household would give up under the natural limit to be as well off as under $b \\ge 0$ solves $\\ln((1-\\omega)\\bar c) = (1-\\beta)\\ln y_l + \\beta \\ln c_1$:', latex: `\\omega = 1 - \\exp\\big[(1-\\beta)\\ln ${fmt(yl, 2)} + \\beta\\ln ${fmt(cZ, 4)} - \\ln ${fmt(cN, 4)}\\big]`, result: `\\omega = ${fmt(loss * 100, 3)}\\%` },
  ]
})

const weDelta = ref(0.10)
const weK = ref(5)
const weR = ref(1.05)
const tcSteps = computed((): ExampleStep[] => {
  const D = weDelta.value, k = weK.value, R = weR.value
  const d = D * (R - 1) * Math.pow(R, k - 1)
  const Bk = Math.pow(R, k) * D
  return [
    { title: 'Size of the later tax increase', text: `The government cuts the period-0 tax by $\\Delta = ${fmt(D, 2)}$ and raises taxes by a constant $\\delta$ from $t = k = ${k}$ on. Equal present values (10.3.6) require $\\Delta = \\delta \\sum_{t\\ge k} R^{-t} = \\delta\\,R^{1-k}/(R-1)$:`, latex: `\\delta = \\Delta (R-1) R^{k-1} = ${fmt(D, 2)} \\times ${fmt(R - 1, 2)} \\times ${fmt(R, 2)}^{${k - 1}}`, result: `\\delta = ${fmt(d, 5)}` },
    { title: 'Debt from the budget constraint (10.3.1)', text: 'With $B_0 = 0$ and $B_{t+1} = R(B_t + g_t - \\tau_t)$, the deficit $\\Delta$ at $t=0$ becomes debt that rolls over at rate $R$ until taxes rise:', latex: `\\hat B_1 = R\\Delta = ${fmt(R * D, 4)}, \\qquad \\hat B_k = R^k\\Delta = ${fmt(Bk, 4)}` },
    { title: 'Debt is then constant', text: 'From $t = k$ on, the surplus $\\delta$ pays exactly the interest:', latex: `\\hat B_{t+1} = R(\\hat B_k - \\delta) = ${fmt(R, 2)}(${fmt(Bk, 4)} - ${fmt(d, 5)}) = ${fmt(R * (Bk - d), 4)}` },
    { title: 'Check (10.3.8)', text: 'Debt equals the present value of future surpluses:', latex: `\\sum_{j\\ge0} R^{-j}\\delta = \\frac{\\delta R}{R-1} = ${fmt(d * R / (R - 1), 4)} = \\hat B_k` },
    { title: 'Household side (10.3.7)', text: `Consumption is unchanged, so $\\hat b_t - b_t = \\hat B_t - B_t$: the household saves the whole tax cut in government bonds and holds $${fmt(Bk, 4)}$ of them from $t = ${k}$ on. Since $\\hat b_t \\ge 0$, the allocation stays feasible even under the no-borrowing constraint, so Proposition 2 applies too.` },
  ]
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 10</div>
      <h1 class="ch-title">Ricardian Equivalence</h1>
      <p class="ch-subtitle">Tax timing irrelevance, borrowing constraints, and the limits of debt neutrality</p>
    </header>

    <ChapterIntro
      overview="Chapter 10 asks whether it matters whether the government finances spending with taxes today or bonds (taxes tomorrow). Under Ricardian equivalence, it does not: rational agents see through the timing of taxes and adjust saving to offset government borrowing. The chapter derives conditions for and against equivalence and connects to the government budget constraint."
      :keyIdeas="[
        'Ricardian equivalence: if agents have infinite horizons (or operative bequests), lump-sum taxes today vs. deficit-financed taxes later have the same effect. Agents save the tax cut to pay future taxes — government debt is \'net wealth\' only in appearance.',
        'Equivalence fails with: distortionary taxes (income vs. lump-sum), borrowing constraints (some agents can\'t smooth consumption), finite horizons (future taxes fall on different people), or uncertainty about future tax incidence.',
        'The government\'s intertemporal budget constraint Σ β^t g_t = Σ β^t τ_t requires that the present value of spending equals the present value of taxes. Ricardian equivalence says only this present value matters, not the timing.',
        'The Barro (1974) model restores equivalence in OLG settings via bequests: if parents care about children\'s utility, their optimal bequest effectively links generations into an infinite-horizon dynasty.'
      ]"
    />

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: TAX-BOND EQUIVALENCE                           -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        Tax vs. Bond Finance: Identical Budget Sets
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        With lump-sum taxes and perfect capital markets, switching from tax-finance (τ<sub>1</sub> = G<sub>1</sub>)
        to bond-finance (τ<sub>1</sub> = 0, debt repaid with τ<sub>2</sub>) leaves the household's intertemporal
        budget line unchanged. The optimal (c<sub>1</sub>*, c<sub>2</sub>*) is unaffected — Ricardian Equivalence.
        The two endowment points differ but lie on the same budget line.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="\sum_{t=0}^{\infty} \beta^t u(c_t)"
          label="10.2.1 — Household utility"
          tag="10.2.1"
          description="Infinitely lived agent; Ricardian household internalises government's intertemporal constraint"
          purpose="The representative household maximizes the present value of utility over an infinite horizon."
          intuition="The infinite horizon (or equivalently, operative bequest motive) is what makes Ricardian equivalence hold. With a finite horizon, future tax burdens fall on different people, breaking the neutrality result."
          notation="β — discount factor; u(c_t) — period utility; c_t — consumption at time t"
        />
        <EquationCard
          latex="B_t + g_t = \tau_t + R^{-1} B_{t+1}"
          label="10.3.1 — Government budget constraint"
          tag="10.3.1"
          description="Period-by-period: outstanding debt + spending = tax revenue + new debt"
          :color="colors.accent"
          purpose="States that government spending plus debt repayment must equal tax revenue plus new borrowing each period."
          intuition="This is the flow budget constraint — it must hold period by period. Ricardian equivalence follows from the intertemporal version: the present value of taxes must equal the present value of spending, regardless of the timing of borrowing."
          notation="B_t — government debt (bonds outstanding); g_t — government spending; τ_t — tax revenue; R — gross interest rate on bonds"
        />
        <EquationCard
          latex="\sum_{t=0}^{\infty} R^{-t}\hat{\tau}_t = \sum_{t=0}^{\infty} R^{-t}\tau_t"
          label="10.3.6 — RE proposition"
          tag="10.3.6"
          description="Any rearrangement with same PV of taxes leaves consumption unchanged — Ricardian Equivalence"
          :highlight="true"
          :color="colors.cyan"
          purpose="States that two tax policies with the same present value produce identical allocations — the timing of taxes is irrelevant."
          intuition="If the government cuts taxes today and raises them tomorrow (in present value terms), rational households save the tax cut to pay the future bill. Private saving rises exactly to offset public dis-saving — national saving is unchanged."
          notation="R — gross return; τ_t — taxes in period t; τ̂_t — alternative tax schedule; PV(τ) — present value of taxes"
        />
      </div>

      <div class="eq-row">
        <EquationCard
          :latex="'c_1 + \\dfrac{c_2}{1+r} = w_1 + \\dfrac{w_2}{1+r} - G_1 - \\dfrac{G_2}{1+r}'"
          label="Household budget (both regimes)"
          purpose="The household's lifetime budget constraint: lifetime consumption cannot exceed lifetime after-tax income."
          intuition="Whether the government taxes now or borrows and taxes later, this equation is identical — confirming Ricardian equivalence. The household faces the same intertemporal budget regardless of how the government finances its spending."
          notation="c_1, c_2 — period 1 and 2 consumption; w_1, w_2 — wages; r — real interest rate; G_1, G_2 — government spending (both periods)"
        />
        <EquationCard
          :latex="'\\tau_1 + \\dfrac{\\tau_2}{1+r} = G_1 + \\dfrac{G_2}{1+r}'"
          label="Govt. intertemporal constraint"
          :highlight="true"
          :color="colors.accent"
          description="PV of taxes = PV of spending regardless of timing"
          purpose="The government's present-value budget constraint: spending must be financed by taxes in present value terms."
          intuition="This is the intertemporal analogue of the flow budget constraint. It makes clear that deficits must eventually be repaid with surpluses — there is no free lunch. Under Ricardian equivalence, households internalize this exactly."
          notation="τ_1, τ_2 — taxes in periods 1 and 2; r — real interest rate; G_1, G_2 — government spending"
        />
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="r"  :min="0.01" :max="0.20" :step="0.01" label="r" />
          <SliderControl v-model="G1" :min="0.05" :max="0.50" :step="0.05" label="G_1" />
          <SliderControl v-model="G2" :min="0.05" :max="0.50" :step="0.05" label="G_2" />
          <SliderControl v-model="w1" :min="0.50" :max="2.00" :step="0.10" label="w_1" />
          <SliderControl v-model="w2" :min="0.50" :max="2.00" :step="0.10" label="w_2" />
        </div>

        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">PV of Govt. Spending</div>
            <div class="stat-val" :style="{ color: colors.magenta }">{{ pvG.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Household Wealth (net)</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ pvW.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Optimal c₁* = c₂*/(1+r)</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ optC1.toFixed(4) }} / {{ optC2.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">τ₁ (tax) vs 0 (bond)</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ tau1Tax.toFixed(3) }} vs {{ tau1Bond.toFixed(3) }}</div>
          </div>
        </div>
      </div>

      <div class="chart-center">
        <svg viewBox="0 0 440 380" style="width:100%;height:auto;overflow:visible">
          <g :transform="`translate(${reMargin.left},${reMargin.top})`">
            <!-- Grid -->
            <line v-for="t in xTicks1" :key="'rx'+t"
              :x1="xSc1(t)" y1="0" :x2="xSc1(t)" :y2="reIH"
              stroke="#333" stroke-width="0.5" />
            <line v-for="t in yTicks1" :key="'ry'+t"
              x1="0" :y1="ySc1(t)" :x2="reIW" :y2="ySc1(t)"
              stroke="#333" stroke-width="0.5" />

            <!-- Budget line (identical for both regimes) -->
            <path :d="blPath" fill="none" :stroke="colors.accent" stroke-width="2.5" />

            <!-- Indifference curve -->
            <path :d="icPath" fill="none" :stroke="colors.muted" stroke-width="1.5" stroke-dasharray="5,3" />

            <!-- Optimal point -->
            <circle :cx="optX1" :cy="optY1" r="8" :fill="colors.yellow" stroke="#0d0d0d" stroke-width="2" />
            <text :x="optX1 + 12" :y="optY1 - 10" fill="#e0e0e0" font-size="12" font-family="monospace">
              (c₁*, c₂*)
            </text>

            <!-- Tax-finance endowment -->
            <circle :cx="endt_tax_x" :cy="endt_tax_y" r="6" :fill="colors.cyan" stroke="#0d0d0d" stroke-width="1.5" />
            <text :x="endt_tax_x + 9" :y="endt_tax_y + 4" fill="#bbb" font-size="10">Tax ω</text>

            <!-- Bond-finance endowment -->
            <circle :cx="endt_bond_x" :cy="endt_bond_y" r="6" :fill="colors.magenta" stroke="#0d0d0d" stroke-width="1.5" />
            <text :x="endt_bond_x + 9" :y="endt_bond_y + 4" fill="#bbb" font-size="10">Bond ω</text>

            <!-- RE label -->
            <text :x="reIW/2" y="14" text-anchor="middle" :fill="colors.green" font-size="12" font-weight="600">
              ← Same budget line! RE holds →
            </text>

            <!-- Axes -->
            <line x1="0" :y1="reIH" :x2="reIW" :y2="reIH" stroke="#888" stroke-width="1.5" />
            <line x1="0" y1="0" x2="0" :y2="reIH" stroke="#888" stroke-width="1.5" />
            <g v-for="t in xTicks1" :key="'rxl'+t" :transform="`translate(${xSc1(t)},${reIH})`">
              <line y2="5" stroke="#888" />
              <text y="18" text-anchor="middle" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <g v-for="t in yTicks1" :key="'ryl'+t" :transform="`translate(0,${ySc1(t)})`">
              <line x2="-5" stroke="#888" />
              <text x="-10" dy="4" text-anchor="end" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <text :x="reIW/2" :y="reIH + 42" text-anchor="middle" fill="#bbb" font-size="13">c₁ (period-1 consumption)</text>
            <text :x="-40" :y="reIH/2" text-anchor="middle" fill="#bbb" font-size="13" :transform="`rotate(-90,-40,${reIH/2})`">c₂ (period-2 consumption)</text>

            <!-- Legend -->
            <g transform="translate(8,28)">
              <line x1="0" y1="8" x2="22" y2="8" :stroke="colors.accent" stroke-width="2.5" />
              <text x="26" y="12" fill="#bbb" font-size="11">Budget line (identical)</text>
              <circle cx="11" cy="24" r="5" :fill="colors.cyan" />
              <text x="26" y="28" fill="#bbb" font-size="11">Tax-finance endowment</text>
              <circle cx="11" cy="40" r="5" :fill="colors.magenta" />
              <text x="26" y="44" fill="#bbb" font-size="11">Bond-finance endowment</text>
              <circle cx="11" cy="56" r="7" :fill="colors.yellow" />
              <text x="26" y="60" fill="#bbb" font-size="11">Optimum (c₁*, c₂*)</text>
            </g>
          </g>
        </svg>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: BORROWING CONSTRAINTS BREAK RE                 -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Failure Mode: Borrowing Constraints Break RE</h2>
      <p class="section-desc">
        When households face a borrowing constraint c<sub>1</sub> ≤ y<sub>1</sub> + ā, shifting taxes to the future
        (reducing τ<sub>1</sub>) raises disposable income today and relaxes the constraint —
        constrained consumption rises toward the unconstrained RE benchmark (it can never exceed it). Ricardian
        equivalence fails only while the constraint binds: the gap between the constrained (red)
        and unconstrained (grey) c<sub>1</sub> shows the breakdown.
      </p>

      <div class="eq-row">
        <EquationCard
          :latex="'c_1 \\leq y_1 + \\bar{a} \\;\\Rightarrow\\; \\text{RE breaks}'"
          label="Borrowing constraint"
          :highlight="true"
          :color="colors.magenta"
          purpose="Replaces the natural borrowing limit with an ad hoc one: period-1 consumption cannot exceed disposable income plus a borrowing allowance ā."
          intuition="Ricardian equivalence (Proposition 1) needs only the present value of taxes to matter, which is true under the natural debt limit. With this tighter constraint the timing of taxes matters whenever the constraint binds. Cutting τ_1 and financing it with debt raises y_1 = w_1 − τ_1 and relaxes the constraint, so c_1 rises even though lifetime wealth is unchanged. If the constraint is slack before and after the tax change, equivalence survives (the restricted Proposition 2)."
          notation="c_1 — period-1 consumption; y_1 — period-1 disposable income w_1 − τ_1; \bar{a} — maximum period-1 borrowing"
        />
        <EquationCard
          :latex="'c_1^{\\text{con}} = \\min\\!\\left(c_1^{\\text{unc}},\\; y_1 + \\bar{a}\\right)'"
          label="Constrained optimum"
          :color="colors.cyan"
          purpose="The household's period-1 choice under the borrowing limit: the Ricardian optimum if it is affordable, otherwise the corner where the limit binds."
          intuition="With log utility and β = 1 as in this panel, c_1^unc is half of after-tax lifetime wealth, so it does not depend on how G_1 is financed. While y_1 + ā < c_1^unc, consumption sits at the corner and moves one-for-one with a cut in τ_1, a marginal propensity to consume of 1 out of the tax cut. Once the debt-financed cut is large enough for the constraint to stop binding, c_1 stays flat at c_1^unc: the red curve meets the grey one and Ricardian equivalence returns. Whatever wealth is left goes to period-2 consumption."
          notation="c_1^{\text{con}} — period-1 consumption under the borrowing limit; c_1^{\text{unc}} — unconstrained (Ricardian) period-1 consumption; y_1 — period-1 disposable income; \bar{a} — borrowing limit"
        />
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="aBar"       :min="0.00" :max="0.50" :step="0.02" label="\bar{a}" />
          <SliderControl v-model="tau1Sweep"  :min="0.00" :max="G1"   :step="0.01" label="\tau_1\text{ (bond vs tax)}" />
        </div>

        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">Unconstrained c₁</div>
            <div class="stat-val" :style="{ color: colors.muted }">{{ c1Unc.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Constrained c₁</div>
            <div class="stat-val" :style="{ color: colors.magenta }">{{ c1Con.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">RE Gap (c₁ᶜᵒⁿ - c₁ᵘⁿᶜ)</div>
            <div class="stat-val" :style="{ color: isBound ? colors.yellow : colors.green }">
              {{ (c1Con - c1Unc).toFixed(4) }}
            </div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Constraint binding?</div>
            <div class="stat-val" :style="{ color: isBound ? colors.magenta : colors.green }">
              {{ isBound ? 'YES — RE fails' : 'No — RE holds' }}
            </div>
          </div>
        </div>
      </div>

      <div class="chart-center">
        <svg viewBox="0 0 400 300" style="width:100%;height:auto;overflow:visible">
          <g :transform="`translate(${bcMargin.left},${bcMargin.top})`">
            <!-- Grid -->
            <line v-for="t in bcXTicks" :key="'bx'+t"
              :x1="bcXSc(t)" y1="0" :x2="bcXSc(t)" :y2="bcIH"
              stroke="#333" stroke-width="0.5" />
            <line v-for="t in bcYTicks" :key="'by'+t"
              x1="0" :y1="bcYSc(t)" :x2="bcIW" :y2="bcYSc(t)"
              stroke="#333" stroke-width="0.5" />

            <!-- Unconstrained (RE) line -->
            <path :d="bcUncPath" fill="none" :stroke="colors.muted" stroke-width="2" stroke-dasharray="6,3" />

            <!-- Constrained line -->
            <path :d="bcConPath" fill="none" :stroke="colors.magenta" stroke-width="2.5" />

            <!-- Current τ1 vertical -->
            <line :x1="curX" y1="0" :x2="curX" :y2="bcIH"
              :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="4,3" />
            <circle :cx="curX" :cy="curUncY" r="5" :fill="colors.muted" stroke="#0d0d0d" stroke-width="1.5" />
            <circle :cx="curX" :cy="curConY" r="5" :fill="colors.magenta" stroke="#0d0d0d" stroke-width="1.5" />

            <!-- Axes -->
            <line x1="0" :y1="bcIH" :x2="bcIW" :y2="bcIH" stroke="#888" stroke-width="1.5" />
            <line x1="0" y1="0" x2="0" :y2="bcIH" stroke="#888" stroke-width="1.5" />
            <g v-for="t in bcXTicks" :key="'bxl'+t" :transform="`translate(${bcXSc(t)},${bcIH})`">
              <line y2="5" stroke="#888" />
              <text y="18" text-anchor="middle" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <g v-for="t in bcYTicks" :key="'byl'+t" :transform="`translate(0,${bcYSc(t)})`">
              <line x2="-5" stroke="#888" />
              <text x="-10" dy="4" text-anchor="end" fill="#999" font-size="11">{{ t.toFixed(2) }}</text>
            </g>
            <text :x="bcIW/2" :y="bcIH + 40" text-anchor="middle" fill="#bbb" font-size="13">τ₁ (period-1 tax: 0=bond, G₁=tax)</text>
            <text :x="-42" :y="bcIH/2" text-anchor="middle" fill="#bbb" font-size="13" :transform="`rotate(-90,-42,${bcIH/2})`">c₁ (period-1 consumption)</text>

            <!-- Legend -->
            <g :transform="`translate(8, 6)`">
              <line x1="0" y1="8" x2="22" y2="8" :stroke="colors.muted" stroke-width="2" stroke-dasharray="6,3" />
              <text x="26" y="12" fill="#bbb" font-size="11">Unconstrained (RE holds)</text>
              <line x1="0" y1="24" x2="22" y2="24" :stroke="colors.magenta" stroke-width="2.5" />
              <text x="26" y="28" fill="#bbb" font-size="11">Constrained (RE breaks)</text>
            </g>
          </g>
        </svg>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 3: TWO BORROWING LIMITS (§10.2, EXAMPLES 1–4)     -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">No Borrowing vs the Natural Debt Limit <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Section 10.2 compares two restrictions on a household with βR = 1 and b<sub>0</sub> = 0: no borrowing
        (b<sub>t+1</sub> ≥ 0) and the much looser natural debt limit b̃<sub>t</sub>, the present value of the whole future
        endowment. Under the natural limit consumption is constant. Under b ≥ 0 it is constant only if the household never
        wants to borrow. Pick one of the book's examples; every path below is the closed-form solution.
      </p>

      <div class="eq-row">
        <EquationCard :latex="'\\tilde{b}_t = -\\sum_{j=0}^{\\infty} R^{-j} y_{t+j}'" label="10.2.3 — Natural debt limit" tag="10.2.3"
          :color="colors.yellow"
          purpose="The largest debt the household could repay if it consumed nothing from t on."
          intuition="With u′(0) = ∞ the household never gets near this limit, so imposing b_t ≥ b̃_t (10.2.5) is the same as imposing only the transversality condition. It moves with the endowment: a growing endowment supports a growing debt."
          notation="\tilde{b}_t — natural debt limit; y_{t+j} — future endowment; R — gross interest rate" />
        <EquationCard :latex="'u^{\\prime}(c_t) \\ge \\beta R\\, u^{\\prime}(c_{t+1}),\\quad u^{\\prime}(c_t) > \\beta R\\, u^{\\prime}(c_{t+1}) \\Rightarrow b_{t+1} = 0'" label="10.2.6a–b — Euler inequality with b ≥ 0" tag="10.2.6a"
          :color="colors.magenta"
          purpose="Optimality under the no-borrowing constraint: the Euler equation can hold as a strict inequality, but only when the constraint binds."
          intuition="With βR = 1 a strict inequality means c_t < c_{t+1}: the household would like to move consumption forward by borrowing and cannot. That is why consumption rises with the endowment in Examples 2 and 3."
          notation="u' — marginal utility; β — discount factor; R — gross return; b_{t+1} — assets carried into t+1" />
        <EquationCard :latex="'\\hat c = \\frac{1-\\beta}{1-\\lambda\\beta},\\qquad b_t = \\frac{1-\\lambda^t}{1-\\beta\\lambda}'" label="10.2.7 — Example 4: growing endowment" tag="10.2.7"
          :color="colors.cyan"
          purpose="With y_t = λ^t, 1 < λ < 1/β and only the natural debt limit, consumption is constant and the household borrows more every period."
          intuition="b_t is negative and falls without bound, but always stays above the natural limit −λ^t/(1 − βλ): the debt grows more slowly than the endowment that services it."
          notation="λ — gross growth rate of the endowment; \hat{c} — constant consumption; b_t — assets (negative = debt)" />
      </div>

      <div class="case-row">
        <button v-for="c in blCases" :key="c.id" class="case-btn" :class="{ active: blCase === c.id }" @click="blCase = c.id">{{ c.label }}</button>
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="blBeta" :min="0.80" :max="0.95" :step="0.01" label="\beta = 1/R" />
          <SliderControl v-if="blCase !== 'grow'" v-model="blYh" :min="0.8" :max="2.0" :step="0.05" label="y_h" />
          <SliderControl v-if="blCase !== 'grow'" v-model="blYl" :min="0.1" :max="0.8" :step="0.05" label="y_l" />
          <SliderControl v-if="blCase === 'grow'" v-model="blLam" :min="1.00" :max="1.04" :step="0.005" label="\lambda" />
        </div>
        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">c₀ with b ≥ 0 / natural limit</div>
            <div class="stat-val" :style="{ color: colors.magenta }">{{ fmt(blSol.cZ[0], 4) }} / {{ fmt(blSol.cN[0], 4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Natural debt limit b̃₀</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ fmt(blSol.bbar[0], 3) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Welfare cost of b ≥ 0 (u = ln c, % of c)</div>
            <div class="stat-val" :style="{ color: blWelfareCost > 1e-9 ? colors.accent : colors.green }">{{ fmt(blWelfareCost * 100, 3) }}%</div>
          </div>
        </div>
      </div>

      <div class="two-charts">
        <PlotXY :series="blConsSeries" :y-domain="blConsDomain" x-label="t" y-label="consumption, endowment" title="Consumption under the two limits" legend="top-right" :x-decimals="0" />
        <PlotXY :series="blAssetSeries" :y-domain="blAssetDomain" :hlines="[{ value: 0, color: colors.dim }]" x-label="t" y-label="b_t (assets; < 0 is debt)" title="Asset holdings" legend="bottom-left" :x-decimals="0" />
      </div>
      <p class="section-desc note">
        Example 1 (high endowment first): the household saves in high periods and b ≥ 0 never binds, so both plans coincide.
        Example 2 (low first): the smooth plan needs b₁ &lt; 0, so with b ≥ 0 the household eats y<sub>l</sub> at t = 0 and then
        follows Example 1. Example 3: with b ≥ 0 and a growing endowment, c<sub>t</sub> = y<sub>t</sub> forever. Example 4: under the
        natural limit, c is constant and debt grows like (10.2.7). For the alternating endowments the natural debt limit
        is far below the plotted assets, so it is reported only in the stat card.
      </p>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 4: PROPOSITION 1 — A DEBT-FINANCED TAX CUT        -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Proposition 1 Over Time: A Debt-Financed Tax Cut <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Start from a balanced budget, τ<sub>t</sub> = g, with B<sub>0</sub> = b<sub>0</sub> = 0, constant endowment y = 1, g = 0.2 and βR = 1.
        The government cuts the period-0 tax by Δ and from period k on raises taxes by δ = Δ(R − 1)R<sup>k−1</sup>, which keeps the
        present value of taxes unchanged (10.3.6). Under the natural debt limit the household buys all the new debt and consumption does not move.
        With b ≥ 0 this still works for a tax cut (b̂<sub>t</sub> = B̂<sub>t</sub> ≥ 0), but a negative Δ (a tax increase now, cuts later)
        would require the household to borrow, so consumption follows after-tax income and equivalence fails.
      </p>

      <div class="eq-row">
        <EquationCard :latex="'B_t = \\sum_{j=0}^{\\infty} R^{-j}(\\tau_{t+j} - g_{t+j})'" label="10.3.2 — Debt = PV of surpluses" tag="10.3.2"
          :color="colors.yellow"
          purpose="Iterating the government budget constraint (10.3.1) forward and using the no-Ponzi condition: debt outstanding is backed by future primary surpluses."
          intuition="In the chart the debt B̂_t grows at rate R while no surplus is run, then stays at R^kΔ once the extra tax δ pays exactly the interest on it."
          notation="B_t — government debt due at t; τ_t — taxes; g_t — purchases; R — gross interest rate" />
        <EquationCard :latex="'\\hat b_t = \\sum_{j=0}^{\\infty} R^{-j}(c_{t+j} + \\hat\\tau_{t+j} - y_{t+j}),\\quad \\hat B_t = \\sum_{j=0}^{\\infty} R^{-j}(\\hat\\tau_{t+j} - g_{t+j})'" label="10.3.7–10.3.8 — The new equilibrium" tag="10.3.7"
          :color="colors.cyan"
          purpose="Proposition 1: with the same consumption and a tax path of equal present value, household assets and government debt both adjust."
          intuition="With c_t = y − g and B_0 = b_0 = 0, the two formulas give b̂_t = B̂_t: every bond the government sells is bought by the household out of the tax cut. Private saving rises one-for-one with public dissaving."
          notation="\hat{b}_t — household assets under the new tax path; \hat{B}_t — new government debt; \hat{\tau}_t — new taxes; c_t — unchanged consumption" />
      </div>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="tcDelta" :min="-0.15" :max="0.15" :step="0.01" label="\Delta" />
          <SliderControl v-model="tcK" :min="1" :max="10" :step="1" label="k" />
          <SliderControl v-model="tcBeta" :min="0.90" :max="0.98" :step="0.01" label="\beta = 1/R" />
        </div>
        <div class="stats-col">
          <div class="stat-card">
            <div class="stat-label">Later tax increase δ</div>
            <div class="stat-val" :style="{ color: colors.accent }">{{ fmt(tcDeltaLater, 5) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Long-run debt B̂ = Rᵏ Δ</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ fmt(tcBLong, 4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">PV(τ̂) − PV(τ)</div>
            <div class="stat-val" :style="{ color: colors.green }">{{ tcPVGapText }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Equivalence under b ≥ 0?</div>
            <div class="stat-val" :style="{ color: tcPropHolds ? colors.green : colors.magenta }">{{ tcPropText }}</div>
          </div>
        </div>
      </div>

      <div class="two-charts">
        <PlotXY :series="tcFiscalSeries" :markers="tcMarkers" :hlines="[{ value: 0, color: colors.dim }]" x-label="t" y-label="taxes, debt" title="Taxes and government debt" legend="bottom-right" :x-decimals="0" />
        <PlotXY :series="tcConsSeries" x-label="t" y-label="c_t" title="Household consumption" legend="bottom-right" :x-decimals="0" :y-domain="[0.55, 1.05]" />
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- WORKED EXAMPLES                                           -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Example 2: low endowment first" reference="§10.2.1–10.2.2"
        problem="A household with $\beta R = 1$ and $b_0 = 0$ receives $y_l, y_h, y_l, y_h, \dots$ with $y_h > y_l$. Find consumption under the natural debt limit, show why the plan breaks the no-borrowing constraint, find the constrained plan, and measure the welfare cost with log utility."
        :steps="ex2Steps"
        conclusion="The constraint binds only once, at $t = 0$. After the first high-endowment period the household always has savings to draw on, so consumption is constant from $t = 1$, but at the higher level $(y_h + \beta y_l)/(1+\beta)$ because it started by consuming less.">
        <SliderControl v-model="weYl" :min="0.1" :max="0.9" :step="0.05" label="y_l" />
        <SliderControl v-model="weYh" :min="1.0" :max="2.0" :step="0.05" label="y_h" />
        <SliderControl v-model="weBeta" :min="0.80" :max="0.98" :step="0.01" label="\beta" />
      </WorkedExample>
      <WorkedExample title="Tracking a debt-financed tax cut" reference="Proposition 1, §10.3"
        problem="Purchases are constant, $B_0 = b_0 = 0$ and $\beta R = 1$. The government cuts the period-0 tax by $\Delta$, borrows, and raises taxes by a constant $\delta$ from period $k$ on. Find $\delta$, the debt path, and what the household does."
        :steps="tcSteps"
        conclusion="Only the present value of taxes enters the household budget. The tax cut changes the composition of saving (more private, less public) and leaves consumption, and so national saving, unchanged.">
        <SliderControl v-model="weDelta" :min="0.01" :max="0.20" :step="0.01" label="\Delta" />
        <SliderControl v-model="weK" :min="1" :max="10" :step="1" label="k" />
        <SliderControl v-model="weR" :min="1.01" :max="1.10" :step="0.01" label="R" />
      </WorkedExample>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- EXERCISES                                                 -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="10.A" title="Smoothing an alternating endowment" difficulty="easy" reference="§10.2.1, Example 1"
        prompt="A household with $\beta R = 1$, $\beta = 0.95$ and $b_0 = 0$ receives $y_h = 1, y_l = 0.5, y_h, y_l, \dots$ (high first). Find its constant consumption $\bar c$."
        :answer="(1 + 0.95 * 0.5) / 1.95" answer-label="$\bar c =$"
        :hints="['Present value of the endowment: $(y_h + \\beta y_l)/(1-\\beta^2)$.', 'Set $\\bar c/(1-\\beta)$ equal to it.']"
        :solution="['$\\bar c = (1-\\beta)\\,\\dfrac{y_h + \\beta y_l}{1-\\beta^2} = \\dfrac{y_h + \\beta y_l}{1+\\beta} = \\dfrac{1 + 0.475}{1.95} \\approx 0.7564$.', 'The household saves $b_1 = (y_h - y_l)/(1+\\beta) \\approx 0.2564$ in each high period and spends it in the next low one, so the constraint $b \\ge 0$ never binds.']" />
      <ExerciseCard number="10.B" title="Natural debt limit with growth" difficulty="easy" reference="eq. 10.2.3"
        prompt="The endowment is $y_t = \lambda^t$ with $\lambda = 1.02$, $\beta = 0.95$ and $R = 1/\beta$. Compute the natural debt limit $\tilde b_0$ at $t = 0$."
        :answer="-1 / (1 - 0.95 * 1.02)" answer-label="$\tilde b_0 =$" :answer-decimals="3"
        :hints="['$\\tilde b_0 = -\\sum_{j\\ge0} R^{-j}\\lambda^j = -\\sum_j (\\beta\\lambda)^j$.']"
        :solution="['With $R^{-1} = \\beta$, the sum is geometric with ratio $\\beta\\lambda = 0.969 < 1$.', '$\\tilde b_0 = -1/(1-0.969) = -1/0.031 \\approx -32.26$. The household could in principle owe about 32 times its current endowment.']" />
      <ExerciseCard number="10.C" title="Debt after ten periods" difficulty="medium" reference="eq. 10.2.7, Example 4"
        prompt="Same economy ($\lambda = 1.02$, $\beta = 0.95$, $b_0 = 0$), with only the natural debt limit imposed. Compute the household's asset position $b_{10}$."
        :answer="(1 - Math.pow(1.02, 10)) / (1 - 0.95 * 1.02)" answer-label="$b_{10} =$"
        :hints="['Use $b_t = (1-\\lambda^t)/(1-\\beta\\lambda)$.', '$1.02^{10} \\approx 1.2190$.']"
        :solution="['$b_{10} = (1 - 1.02^{10})/(1 - 0.969) = (1 - 1.21899)/0.031 \\approx -7.064$.', 'It is negative (debt) and well above the natural limit at $t = 10$, $-\\lambda^{10}/(1-\\beta\\lambda) = -1.21899/0.031 \\approx -39.32$. Consumption stays at $\\hat c = 0.05/0.031 \\approx 1.613$.']" />
      <ExerciseCard number="10.D" title="Paying for a tax cut" difficulty="medium" reference="eq. 10.3.6"
        prompt="With $R = 1.05$ the government cuts the period-0 tax by $\Delta = 0.1$ and finances it by a permanent tax increase $\delta$ starting at $t = 5$, leaving the present value of taxes unchanged. Find $\delta$."
        :answer="0.1 * 0.05 * Math.pow(1.05, 4)" answer-label="$\delta =$" :answer-decimals="5"
        :hints="['$\\sum_{t\\ge5} R^{-t} = R^{-5}\\cdot R/(R-1)$.', 'Solve $\\Delta = \\delta R^{-4}/(R-1)$.']"
        :solution="['Equal present values: $\\Delta = \\delta \\sum_{t \\ge 5} R^{-t} = \\delta\\,\\dfrac{R^{-4}}{R-1}$.', '$\\delta = \\Delta (R-1) R^4 = 0.1 \\times 0.05 \\times 1.21551 \\approx 0.006078$.', 'Check: the debt reaches $R^5\\Delta = 0.12763$ at $t = 5$, and $\\delta = (R-1)/R \\times 0.12763$ is exactly the interest due on it each period.']" />
      <ExerciseCard number="10.E" title="When does Proposition 2 fail?" difficulty="medium" reference="Proposition 2, §10.3.1"
        prompt="A household faces $b_{t+1} \ge 0$ and in the initial equilibrium holds $b_t = 0$ for all $t$. Which present-value-neutral change in the timing of taxes changes its consumption?"
        :choices="['A tax cut today financed by government debt and higher taxes later.', 'A tax increase today, with the proceeds used to cut taxes later.', 'Neither: Ricardian equivalence always holds when the present value of taxes is unchanged.', 'Both: any change in tax timing breaks equivalence under b ≥ 0.']"
        :correct-choice="1"
        :solution="['By (10.3.7), keeping consumption unchanged requires $\\hat b_t = b_t + \\sum_{j \\ge 0} R^{-j}(\\hat\\tau_{t+j} - \\tau_{t+j})$.', 'A tax cut today makes the future tax change positive, so $\\hat b_t \\ge 0$: the household holds the new government debt and nothing changes.', 'A tax increase today lowers future taxes, so the household would need $\\hat b_t < 0$. Borrowing is ruled out, so it consumes less today. Proposition 2 requires $\\hat b_t \\ge 0$, and that is what fails here.']" />
      <ExerciseCard number="10.F" title="Welfare cost of the no-borrowing constraint" difficulty="hard" reference="§10.2.1, Example 2"
        prompt="Log utility, $\beta = 0.95 = 1/R$, $b_0 = 0$, endowment $y_l = 0.5, y_h = 1, y_l, \dots$ (low first). What percentage $\omega$ of constant consumption under the natural debt limit would the household give up to be as well off as it is under $b_{t+1} \ge 0$? Answer in percent."
        :answer="100 * (1 - Math.exp(0.05 * Math.log(0.5) + 0.95 * Math.log(1.475 / 1.95) - Math.log(1.45 / 1.95)))" answer-label="$\omega$ (%) =" :answer-decimals="3"
        :hints="['Natural limit: $\\bar c = (y_l + \\beta y_h)/(1+\\beta)$. With $b \\ge 0$: $c_0 = y_l$, then $c = (y_h + \\beta y_l)/(1+\\beta)$.', 'Multiply lifetime utilities by $1-\\beta$: compare $\\ln((1-\\omega)\\bar c)$ with $(1-\\beta)\\ln c_0 + \\beta\\ln c_1$.']"
        :solution="['Natural limit: $\\bar c = 1.45/1.95 = 0.74359$, so $(1-\\beta)V = \\ln 0.74359 = -0.29625$.', 'No borrowing: $c_0 = 0.5$, $c_t = 1.475/1.95 = 0.75641$ for $t \\ge 1$, so $(1-\\beta)V = 0.05\\ln 0.5 + 0.95\\ln 0.75641 = -0.03466 - 0.26521 = -0.29987$.', '$\\ln(1-\\omega) = -0.29987 + 0.29625 = -0.00362$, so $\\omega \\approx 0.36\\%$. The cost is small because the constraint binds in a single period.']" />
    </section>

  <EquationDrawer :chapter="10" />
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
.stat-val { font-size: 17px; font-family: monospace; font-weight: 600; }
.chart-center { display: flex; justify-content: center; margin-top: 16px; }
.mono { font-family: monospace; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
.case-row { display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 16px; }
.case-btn { background: var(--panel); border: 1px solid var(--border); border-radius: 4px; padding: 4px 10px; font-size: 12px; color: var(--muted); cursor: pointer; }
.case-btn.active { background: var(--accent); border-color: var(--accent); color: #fff; }
.note { margin-top: 12px; font-size: 13px; }
</style>