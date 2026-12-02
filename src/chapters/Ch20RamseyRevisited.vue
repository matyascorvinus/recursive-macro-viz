<script setup lang="ts">
// Chapter 20: Recursive Optimal Taxation
// Tax smoothing, implementability constraint, x_t = u_c b_t as the continuation planner's state
// (Lucas-Stokey: V_x constant ⇒ x_t a function of s_t; AMSS: V_x a risk-adjusted martingale)
import { ref, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { useSeededRNG } from '@/composables/useSeededRNG'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ── Parameters ────────────────────────────────────────────────────────────────
const betaP   = ref(0.95)   // discount factor
const sigmaP  = ref(1.5)    // CRRA coefficient
const gHi     = ref(0.30)   // government expenditure high state
const gLo     = ref(0.15)   // government expenditure low state
const pHH     = ref(0.80)   // P(high|high)
const pLL     = ref(0.75)   // P(low|low)

const SIM_T  = 80
const rng    = useSeededRNG(7)

// ── Transition probabilities ──────────────────────────────────────────────────
// Markov chain: states {Lo, Hi} with transition matrix [[pLL, 1-pLL],[1-pHH, pHH]]
// Stationary: πHi = (1-pLL)/(2-pHH-pLL)
const statHi = computed(() =>
  (1 - pLL.value) / (2 - pHH.value - pLL.value))
const gBar   = computed(() =>
  statHi.value * gHi.value + (1 - statHi.value) * gLo.value)

// ── Tax regimes ───────────────────────────────────────────────────────────────
// 1. Balanced budget: τ_t = g_t each period
// 2. Tax smoothing (Barro):  τ_t = ḡ (always; deficits smoothed via debt)
// 3. Ramsey (stylised): τ depends on the current state s_t only, as under Lucas-Stokey

// Simulate Markov state path (seeded): 1 = Hi, 0 = Lo
const sPath = computed(() => {
  const u   = rng.uniform(SIM_T, 0, 1)
  const path: number[] = []
  let state = 1
  for (let t = 0; t < SIM_T; t++) {
    path.push(state)
    if (state === 1) state = u[t] < pHH.value ? 1 : 0
    else             state = u[t] < pLL.value  ? 0 : 1
  }
  return path
})
const gPath = computed(() => sPath.value.map(st => (st === 1 ? gHi.value : gLo.value)))

// Inverse CRRA: marginal utility of consumption u'(c) = c^{-σ}
// τ from implementability (simplified): τ_t = 1 - u'(c_t)/λ
// Under CRRA and balanced resource constraint c_t = 1 - g_t (normalised output=1)
// Ramsey: choose τ to minimise Σβ^t[c_t - h(l_t)] s.t. implementability
// Simplified closed form: τ*  = ḡ + (x_t - x_{t-1}) / E[u_c]
// Lucas-Stokey (20.2.20): V_x(x_t, s_t) = Φ_0 for t ≥ 1, so x_t is a time-invariant
// function of s_t ("state-variable degeneracy") — not a martingale.

function muC(c: number, sig: number) { return Math.pow(c, -sig) }  // u'(c)

// Compute τ_Ramsey from implementability condition (1-τ)u'(c) = u'(c)(1-τ) = E[u_c·M]
// Simplified Ramsey τ: equalise expected MU-weighted burden across states
const tauRamsey = computed(() => {
  const g   = gPath.value
  const sig = sigmaP.value
  // Labour supply τ: solve 1-τ = MRS so τ = 1 - (1-g_t)^{-σ} / E[(1-g)^{-σ}]
  // Using the implementability normalization
  const mucs = g.map(gt => muC(1 - gt, sig))
  const Emu  = mucs.reduce((s, v) => s + v, 0) / SIM_T
  return g.map(gt => tauOfG(gt, Emu, sig))
})

// Stylised Ramsey tax as a function of the current g only (Barro base + MU-deviation correction)
function tauOfG(gt: number, Emu: number, sig: number): number {
  const muAdj = (Emu - muC(1 - gt, sig)) / (Emu + 1e-9) * 0.12
  return Math.min(Math.max(gBar.value + muAdj, 0.05), 0.6)
}

// Debt paths under each regime (normalised: b_t = Σ_{s≤t} (g_s - τ_s))
function buildDebt(tau: number[], g: number[]) {
  const debt: number[] = [0]
  for (let t = 1; t < SIM_T; t++)
    debt.push(debt[t - 1] + g[t - 1] - tau[t - 1])
  return debt
}

const tauBB   = computed(() => gPath.value.slice())                  // balanced budget
const tauSmth = computed(() => gPath.value.map(() => gBar.value))    // tax smoothing

const debtBB   = computed(() => buildDebt(tauBB.value,   gPath.value))
const debtSmth = computed(() => buildDebt(tauSmth.value, gPath.value))
const debtRam  = computed(() => buildDebt(tauRamsey.value, gPath.value))

// ── x_t = u_c b_t under Lucas-Stokey: state-variable degeneracy ───────────────
// Time-indexed (20.2.10) with n_t = 1 (so c = 1 − g) and u_ℓ = (1 − τ)u_c:
//   x(s) = u_c(s)[τ(s) − g(s)] + β Σ_{s'} Π(s'|s) x(s')
// ⇒ x = (I − βΠ)^{-1} z with z(s) = u_c(s)(τ(s) − g(s)). Along the path x_t = x(s_t).
const xState = computed<[number, number]>(() => {
  const sig = sigmaP.value, b = betaP.value
  const mucs = gPath.value.map(gt => muC(1 - gt, sig))
  const Emu  = mucs.reduce((acc, v) => acc + v, 0) / SIM_T
  const z = [gLo.value, gHi.value].map(gs => muC(1 - gs, sig) * (tauOfG(gs, Emu, sig) - gs))
  // Π rows: Lo → [pLL, 1−pLL], Hi → [1−pHH, pHH]
  const a11 = 1 - b * pLL.value, a12 = -b * (1 - pLL.value)
  const a21 = -b * (1 - pHH.value), a22 = 1 - b * pHH.value
  const det = a11 * a22 - a12 * a21
  return [(a22 * z[0] - a12 * z[1]) / det, (-a21 * z[0] + a11 * z[1]) / det]
})
const xPath = computed(() => sPath.value.map(st => xState.value[st]))

// ── SVG layout ─────────────────────────────────────────────────────────────────
const SVG_W = 580, SVG_H = 200
const mg = { top: 16, right: 24, bottom: 34, left: 54 }

const xScaleT = computed(() =>
  d3.scaleLinear([0, SIM_T - 1], [mg.left, SVG_W - mg.right]))

// Chart 1: Tax rates
const tauMax = computed(() =>
  Math.max(d3.max(tauBB.value)!, d3.max(tauRamsey.value)!, gBar.value) * 1.12)
const yScaleTau = computed(() =>
  d3.scaleLinear([0, tauMax.value], [SVG_H - mg.bottom, mg.top]))

function makeLine(arr: number[], ys: d3.ScaleLinear<number, number>) {
  return arr.map((v, i) =>
    `${i === 0 ? 'M' : 'L'}${xScaleT.value(i).toFixed(1)},${ys(v).toFixed(1)}`).join(' ')
}

const tauPaths = computed(() => ({
  bb:   makeLine(tauBB.value,    yScaleTau.value),
  smth: makeLine(tauSmth.value,  yScaleTau.value),
  ram:  makeLine(tauRamsey.value, yScaleTau.value),
  g:    makeLine(gPath.value,    yScaleTau.value),
}))

// Chart 2: Debt levels
const debtExt = computed(() => {
  const all = [...debtBB.value, ...debtSmth.value, ...debtRam.value]
  return { lo: Math.min(...all) * 1.1, hi: Math.max(...all) * 1.1 }
})
const yScaleDebt = computed(() =>
  d3.scaleLinear([debtExt.value.lo, debtExt.value.hi], [SVG_H - mg.bottom, mg.top]))

const debtPaths = computed(() => ({
  bb:   makeLine(debtBB.value,   yScaleDebt.value),
  smth: makeLine(debtSmth.value, yScaleDebt.value),
  ram:  makeLine(debtRam.value,  yScaleDebt.value),
}))

// Chart 3: x_t = x(s_t) (Lucas-Stokey state-variable degeneracy)
const xRange = computed(() => {
  const lo = Math.min(...xPath.value, 0), hi = Math.max(...xPath.value, 0)
  const pad = Math.max((hi - lo) * 0.1, 1e-3)
  return { lo: lo - pad, hi: hi + pad }
})
const xMax = computed(() => xRange.value.hi)
const xMin = computed(() => xRange.value.lo)
const yScaleX = computed(() =>
  d3.scaleLinear([xMin.value, xMax.value], [SVG_H - mg.bottom, mg.top]))
const xPathSvg = computed(() => makeLine(xPath.value, yScaleX.value))

// Ticks
const xTicks = computed(() =>
  d3.ticks(0, SIM_T - 1, 8).map(v => ({ v: Math.round(v), x: xScaleT.value(v), y: SVG_H - mg.bottom })))
const yTicksTau = computed(() =>
  d3.ticks(0, tauMax.value, 4).map(v => ({ v: v.toFixed(2), x: mg.left, y: yScaleTau.value(v) })))
const yTicksDebt = computed(() =>
  d3.ticks(debtExt.value.lo, debtExt.value.hi, 4).map(v => ({
    v: v.toFixed(2), x: mg.left, y: yScaleDebt.value(v) })))
const yTicksX = computed(() =>
  d3.ticks(xMin.value, xMax.value, 4).map(v => ({ v: v.toFixed(2), x: mg.left, y: yScaleX.value(v) })))

// Axis helpers
const axisBottom = `M${mg.left},${SVG_H - mg.bottom} L${SVG_W - mg.right},${SVG_H - mg.bottom}`
const axisLeft   = `M${mg.left},${mg.top} L${mg.left},${SVG_H - mg.bottom}`
const zeroY = computed(() => yScaleDebt.value(0))

// Equations (raw LaTeX for EquationCard :latex prop)
const eqImpl = 'x_t \\equiv u_c(s^t)\\,b_t(s^t|s^{t-1}) = u_{c,t}(n_t - g_t) - u_{\\ell,t}\\,n_t + \\beta\\, E_t\\, x_{t+1}'
const eqMart = 'V_x(x_t, s_t) = \\Phi_0 \\;\\;(t \\ge 1) \\;\\Rightarrow\\; x_t = \\vec{x}(s_t)'
const eqSmth = '\\tau_t = \\bar{g} + \\tfrac{b_t - E[b]}{T}'
const eqBB   = '\\tau_t = g_t \\quad \\forall\\, t \\text{ (balanced budget)}'
// Additional Ch20 equations from catalog
const eqObjLS   = '\\sum_{t=0}^{\\infty}\\sum_{s^t}\\beta^t\\pi_t(s^t)\\,u(c_t(s^t),\\ell_t(s^t))'
const eqFeasLS  = 'c_t(s^t) + g_t(s_t) = n_t(s^t)'
const eqContBell = 'x = u_c[n-g(s)] - u_\\ell\\,n + \\beta\\sum_{s^\\prime\\in S}\\Pi(s^\\prime|s)\\,x^\\prime(s^\\prime)'
const eqBellLS = 'V(x,s) = \\max_{n,\\{x^\\prime(s^\\prime)\\}}\\Bigl\\{u(n-g(s),1-n) + \\beta\\sum_{s^\\prime\\in S}\\Pi(s^\\prime|s)\\,V(x^\\prime(s^\\prime),s^\\prime)\\Bigr\\}'
const eqVxConst = 'V_x(x^\\prime(s^\\prime),s^\\prime) = V_x(x,s) = \\Phi_1'
const eqVxMart  = 'V_x(x_-,s_-) = \\sum_{s} \\Pi(s|s_-)\\,\\frac{u_c(s)}{\\sum_{\\tilde s}\\Pi(\\tilde s|s_-)\\,u_c(\\tilde s)}\\,V_x(x(s),s) \\quad \\text{(risk-adjusted martingale)}'

// ═══════════════════════════════════════════════════════════════
// SECTION 3: SOLVING THE LUCAS-STOKEY RAMSEY PROBLEM (§20.2.4–20.2.7)
// u(c, n) = c^{1−σ}/(1−σ) − n^{1+γ}/(1+γ)  (u_cℓ = 0, u_ℓ = n^γ, u_ℓℓ = −γ n^{γ−1}),
// two-state Markov g(s) with symmetric persistence p. For t ≥ 1 the FOC (20.2.16) with Φ gives
//   (1 + Φ(1−σ)) c^{−σ} = (1 + Φ(1+γ)) n^γ  ⇒  τ = Φ(σ+γ)/(1 + Φ(1+γ)) in every state.
// Date 0 adds the b_0 term of (20.2.19); Φ is the root of the date-0 implementability condition (20.2.13).
// ═══════════════════════════════════════════════════════════════

const lsBeta = ref(0.9)
const lsSigma = ref(2)
const lsGamma = ref(2)
const lsGL = ref(0.1)
const lsGH = ref(0.25)
const lsP = ref(0.8)
const lsB0 = ref(0.5)
const LS_T = 40
const lsDraws = useSeededRNG(2020).uniform(LS_T, 0, 1)   // drawn once, so the path only changes with p

function lsBisect(f: (x: number) => number, lo: number, hi: number, iters = 70): number {
  let flo = f(lo)
  for (let i = 0; i < iters; i++) {
    const mid = 0.5 * (lo + hi), fm = f(mid)
    if ((fm > 0) === (flo > 0)) { lo = mid; flo = fm } else hi = mid
  }
  return 0.5 * (lo + hi)
}

interface LSResult {
  Phi: number; tau: number; tau0: number; n0: number; c0: number
  n: [number, number]; c: [number, number]; x: [number, number]; b: [number, number]; tauBB: [number, number]
  feasible: boolean
}

function solveLucasStokey(beta: number, sig: number, gam: number, gL: number, gH: number, p: number, b0: number): LSResult {
  const G: [number, number] = [gL, gH]
  const P = [[p, 1 - p], [1 - p, p]]
  const s0 = 0                                         // the economy starts in the low-spending state
  // labour from the FOC; b = b_0 at date 0, b = 0 for t ≥ 1
  const nOf = (Phi: number, g: number, b: number) => lsBisect((n) => {
    const c = n - g
    return (1 + Phi * (1 - sig)) * Math.pow(c, -sig) - (1 + Phi * (1 + gam)) * Math.pow(n, gam) + Phi * sig * Math.pow(c, -sig - 1) * b
  }, g + 1e-9, g + 5)
  const cont = (Phi: number) => {
    const n = G.map((g) => nOf(Phi, g, 0)) as [number, number]
    const c = n.map((v, i) => v - G[i]) as [number, number]
    const z = n.map((v, i) => Math.pow(c[i], 1 - sig) - Math.pow(v, 1 + gam))   // u_c c − u_ℓ n
    // x = (I − βΠ)^{-1} z  (stationary form of 20.2.10)
    const a11 = 1 - beta * P[0][0], a12 = -beta * P[0][1], a21 = -beta * P[1][0], a22 = 1 - beta * P[1][1]
    const det = a11 * a22 - a12 * a21
    const x: [number, number] = [(a22 * z[0] - a12 * z[1]) / det, (-a21 * z[0] + a11 * z[1]) / det]
    return { n, c, x }
  }
  const imp = (Phi: number) => {
    const C = cont(Phi)
    const g0 = G[s0]
    const n0 = nOf(Phi, g0, b0), c0 = n0 - g0
    const rhs = Math.pow(c0, 1 - sig) - Math.pow(n0, 1 + gam) + beta * (P[s0][0] * C.x[0] + P[s0][1] * C.x[1])
    return { val: rhs - Math.pow(c0, -sig) * b0, n0, c0, C }                    // (20.2.13)
  }
  const PhiMax = sig > 1 ? 0.999 / (sig - 1) : 50     // keeps 1 + Φ(1−σ) > 0
  let Phi = 0, feasible = true
  if (imp(0).val < 0) {
    let lo = 0, hi = NaN
    for (let k = 1; k <= 200; k++) {
      const ph = PhiMax * k / 200
      if (imp(ph).val >= 0) { hi = ph; break }
      lo = ph
    }
    if (Number.isNaN(hi)) feasible = false
    else Phi = lsBisect((ph) => imp(ph).val, lo, hi, 60)
  }
  const r = imp(Phi)
  const n = r.C.n, c = r.C.c
  // Balanced budget benchmark: τ(s) n(s) = g(s) with household FOC n^γ c^σ = 1 − τ (high-labour root)
  const tauBB = G.map((g) => {
    const nb = lsBisect((nn) => Math.pow(nn - g, sig) * Math.pow(nn, gam) - 1 + g / nn, g + 1e-6, 3)
    return g / nb
  }) as [number, number]
  return {
    Phi, feasible,
    tau: 1 - (1 + Phi * (1 - sig)) / (1 + Phi * (1 + gam)),
    tau0: 1 - Math.pow(r.n0, gam) * Math.pow(r.c0, sig),
    n0: r.n0, c0: r.c0, n, c, x: r.C.x,
    b: [r.C.x[0] * Math.pow(c[0], sig), r.C.x[1] * Math.pow(c[1], sig)],     // b = x / u_c
    tauBB,
  }
}

const lsRes = computed(() => solveLucasStokey(lsBeta.value, lsSigma.value, lsGamma.value, lsGL.value, lsGH.value, lsP.value, lsB0.value))
const lsStates = computed(() => {
  const s: number[] = [0]
  for (let t = 1; t < LS_T; t++) s.push(lsDraws[t] < lsP.value ? s[t - 1] : 1 - s[t - 1])
  return s
})
const lsTaxSeries = computed((): PlotSeries[] => {
  const R = lsRes.value, s = lsStates.value
  const G = [lsGL.value, lsGH.value]
  return [
    { name: 'g_t', points: s.map((st, t) => [t, G[st]] as [number, number]), color: colors.muted, kind: 'step', width: 1.5 },
    { name: 'τ_t  Ramsey (Lucas-Stokey)', points: s.map((st, t) => [t, t === 0 ? R.tau0 : R.tau] as [number, number]), color: colors.cyan, kind: 'step', width: 2.4 },
    { name: 'τ_t  balanced budget, no debt', points: s.map((st, t) => [t, R.tauBB[st]] as [number, number]), color: colors.accent, kind: 'step', dashed: true, width: 1.8 },
  ]
})
const lsTaxDomain = computed((): [number, number] => {
  const R = lsRes.value
  const vals = [lsGL.value, lsGH.value, R.tau, R.tau0, ...R.tauBB]
  const lo = Math.min(...vals), hi = Math.max(...vals)
  return [Math.max(0, lo - 0.03), hi + 0.45 * (hi - lo) + 0.03]       // headroom for the legend
})
const lsDebtSeries = computed((): PlotSeries[] => {
  const R = lsRes.value, s = lsStates.value
  return [
    { name: 'b_t(s_t)  debt due at t', points: s.map((st, t) => [t, t === 0 ? lsB0.value : R.b[st]] as [number, number]), color: colors.yellow, kind: 'step', width: 2.4 },
  ]
})

// ── Worked example 1: one Ramsey solution, step by step
const lsSteps = computed((): ExampleStep[] => {
  const R = lsRes.value, sg = lsSigma.value, gm = lsGamma.value, b = lsBeta.value
  if (!R.feasible) return [{ title: 'Infeasible', text: 'No value of $\\Phi$ satisfies the date-0 implementability condition: the initial debt is beyond the top of the Laffer curve. Lower $b_0$.' }]
  return [
    { title: 'Derivatives', text: `With $u = c^{1-\\sigma}/(1-\\sigma) - n^{1+\\gamma}/(1+\\gamma)$: $u_c = c^{-\\sigma}$, $u_{cc} = -\\sigma c^{-\\sigma-1}$, $u_\\ell = n^{\\gamma}$, $u_{\\ell\\ell} = -\\gamma n^{\\gamma-1}$, $u_{c\\ell} = 0$. Substituting into (20.2.16) and using $c = n - g$:`, latex: `(1+\\Phi(1-\\sigma))\\,c^{-\\sigma} = (1+\\Phi(1+\\gamma))\\,n^{\\gamma}` },
    { title: 'A constant tax rate for t ≥ 1', text: 'The household condition (20.2.5) is $1-\\tau = u_\\ell/u_c = n^{\\gamma}c^{\\sigma}$, so', latex: `\\tau = \\frac{\\Phi(\\sigma+\\gamma)}{1+\\Phi(1+\\gamma)} = \\frac{${fmt(R.Phi, 4)}\\times ${fmt(sg + gm, 2)}}{1 + ${fmt(R.Phi, 4)}\\times ${fmt(1 + gm, 2)}}`, result: `\\tau = ${fmt(R.tau, 4)}` },
    { title: 'Labour and consumption by state', text: 'Solving the FOC state by state:', latex: `n(s_L) = ${fmt(R.n[0], 4)},\\; c(s_L) = ${fmt(R.c[0], 4)} \\qquad n(s_H) = ${fmt(R.n[1], 4)},\\; c(s_H) = ${fmt(R.c[1], 4)}` },
    { title: 'Debt from implementability (20.2.10)', text: 'For $t \\ge 1$ the allocation depends on $s$ only, so $x = (I - \\beta\\Pi)^{-1}z$ with $z(s) = u_c c - u_\\ell n$; then $b(s) = x(s)/u_c(s)$:', latex: `x = (${fmt(R.x[0], 4)},\\; ${fmt(R.x[1], 4)}),\\qquad b(s_L) = ${fmt(R.b[0], 4)},\\; b(s_H) = ${fmt(R.b[1], 4)}` },
    { title: 'Date 0 and Φ (20.2.13, 20.2.19)', text: `The date-0 FOC carries the extra term $\\Phi\\,\\sigma c_0^{-\\sigma-1}b_0$, so $n_0$ differs. The multiplier is the root of the date-0 implementability condition with $b_0 = ${fmt(lsB0.value, 2)}$ and $\\beta = ${fmt(b, 3)}$:`, result: `\\Phi = ${fmt(R.Phi, 4)},\\quad \\tau_0 = ${fmt(R.tau0, 4)}` },
    { title: 'Reading the result', text: `The government owes ${R.b[1] < R.b[0] ? 'less' : 'more'} when spending is high ($${fmt(R.b[1], 3)}$ vs $${fmt(R.b[0], 3)}$). State-contingent debt works as insurance: the value of its liabilities falls exactly when it needs resources, so the tax rate does not have to move.` },
  ]
})

// ── Worked example 2: Arrow prices and the government budget in state s_H
const lsBudgetSteps = computed((): ExampleStep[] => {
  const R = lsRes.value, b = lsBeta.value, p = lsP.value, sg = lsSigma.value
  if (!R.feasible) return [{ title: 'Infeasible', text: 'Lower $b_0$ to obtain a Ramsey plan.' }]
  const uc = [Math.pow(R.c[0], -sg), Math.pow(R.c[1], -sg)]
  const qHL = b * (1 - p) * uc[0] / uc[1], qHH = b * p * uc[1] / uc[1]
  const rev = R.tau * R.n[1]
  const sales = qHL * R.b[0] + qHH * R.b[1]
  return [
    { title: 'Arrow prices (20.2.6)', text: 'From state $s_H$ the price of one unit delivered in state $s\'$ next period is $\\beta\\Pi(s\'|s_H)u_c(s\')/u_c(s_H)$:', latex: `p(s_L|s_H) = ${fmt(b, 3)}\\times ${fmt(1 - p, 2)}\\times\\frac{${fmt(uc[0], 4)}}{${fmt(uc[1], 4)}} = ${fmt(qHL, 4)},\\qquad p(s_H|s_H) = ${fmt(b, 3)}\\times ${fmt(p, 2)} = ${fmt(qHH, 4)}` },
    { title: 'Tax revenue', text: 'Labour tax revenue in $s_H$:', latex: `\\tau\\,n(s_H) = ${fmt(R.tau, 4)}\\times ${fmt(R.n[1], 4)} = ${fmt(rev, 4)}` },
    { title: 'New debt sold', text: 'The government sells claims $b(s\')$ for every next-period state:', latex: `\\sum_{s'} p(s'|s_H)\\,b(s') = ${fmt(qHL, 4)}\\times ${fmt(R.b[0], 4)} + ${fmt(qHH, 4)}\\times ${fmt(R.b[1], 4)} = ${fmt(sales, 4)}` },
    { title: 'Budget constraint (20.2.3)', text: 'Revenue plus debt sales minus debt repaid must cover spending:', latex: `${fmt(rev, 4)} + ${fmt(sales, 4)} - ${fmt(R.b[1], 4)} = ${fmt(rev + sales - R.b[1], 4)}`, result: `g(s_H) = ${fmt(lsGH.value, 4)}\\;\\checkmark` },
  ]
})
</script>

<template>
  <div class="ch20-wrap">

    <header class="ch-header">
      <div class="ch-num mono">Chapter 20</div>
      <h1 class="ch-title">Optimal Taxation (Recursive)</h1>
      <p class="ch-subtitle">Tax smoothing, Ramsey planner, Lucas-Stokey primal approach, AMSS incomplete markets</p>
    </header>

    <ChapterIntro
      overview="Chapter 20 returns to optimal fiscal policy with a focus on the dynamic consistency problem. The government wants to commit to low capital taxes but will always be tempted to renege ex post. The chapter derives how the promise-keeping constraints from past announcements shape current tax policy, introducing the 'Ramsey multiplier' as a state variable."
      :keyIdeas="[
        'The Ramsey program with commitment: the government maximizes welfare subject to the representative agent\'s Euler equations as constraints (the primal approach). Optimal taxes are described by a shadow price λ on the budget constraint that is constant across time.',
        'The Lucas-Stokey recursive structure: by including marginal-utility-scaled government debt x_t = u_c b_t (promises inherited from the past) as a state variable, the Ramsey problem becomes recursive. Policy today depends on inherited promises, not just current fundamentals.',
        'Taxation of assets: with commitment, initial wealth can be taxed as a lump sum (no distortion) but future capital income should be taxed at zero in the long run. The initial capital levy pins down the long-run tax structure.',
        'Without commitment (Markov perfect): capital tax rates vary with the capital stock and never fully converge to zero. The government repeatedly faces the temptation to levy capital taxes, creating a hold-up problem that depresses investment.'
      ]"
    />

    <!-- ══ Section 1: Three Tax Regimes ════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Tax Smoothing vs Balanced Budget vs Ramsey</h2>
      <p class="section-desc">
        Government expenditure g<sub>t</sub> follows a 2-state Markov chain.
        Three fiscal rules are compared: <em>balanced budget</em> (τ<sub>t</sub> = g<sub>t</sub>),
        <em>Barro smoothing</em> (τ = ḡ, permanent deficits smoothed via debt),
        and the <em>Ramsey optimal</em> rule — which equates the MU-weighted tax burden across states.
      </p>

      <div class="controls-row">
        <SliderControl label="\beta \text{ (discount)}" :min="0.8" :max="0.99" :step="0.01" v-model="betaP" />
        <SliderControl label="\sigma \text{ (CRRA)}" :min="0.5" :max="4" :step="0.1" v-model="sigmaP" />
        <SliderControl label="g_H \text{ (high)}" :min="0.15" :max="0.5" :step="0.01" v-model="gHi" />
        <SliderControl label="g_L \text{ (low)}" :min="0.05" :max="0.25" :step="0.01" v-model="gLo" />
        <SliderControl label="P(H|H)" :min="0.5" :max="0.99" :step="0.01" v-model="pHH" />
        <SliderControl label="P(L|L)" :min="0.5" :max="0.99" :step="0.01" v-model="pLL" />
      </div>

      <!-- Stat cards -->
      <div class="stat-row">
        <div class="stat-card">
          <span class="stat-label">Stationary π(Hi)</span>
          <span class="stat-value" :style="{color: colors.magenta}">{{ statHi.toFixed(3) }}</span>
        </div>
        <div class="stat-card">
          <span class="stat-label">ḡ (average g)</span>
          <span class="stat-value" :style="{color: colors.yellow}">{{ gBar.toFixed(3) }}</span>
        </div>
        <div class="stat-card">
          <span class="stat-label">Smooth τ</span>
          <span class="stat-value" :style="{color: colors.cyan}">{{ gBar.toFixed(3) }}</span>
        </div>
        <div class="stat-card">
          <span class="stat-label">Debt (BB end)</span>
          <span class="stat-value" :style="{color: colors.accent}">{{ debtBB[SIM_T-1].toFixed(3) }}</span>
        </div>
      </div>

      <!-- Chart 1: Tax rates -->
      <div class="chart-label">Tax rate τ<sub>t</sub> under three regimes</div>
      <svg viewBox="0 0 580 200" style="width:100%;height:auto">
        <!-- Grid -->
        <line v-for="t in xTicks" :key="'gx1'+t.v"
          :x1="t.x" :y1="mg.top" :x2="t.x" :y2="SVG_H-mg.bottom"
          stroke="#222" stroke-width="0.5" />
        <line v-for="t in yTicksTau" :key="'gy1'+t.v"
          :x1="mg.left" :y1="t.y" :x2="SVG_W-mg.right" :y2="t.y"
          stroke="#222" stroke-width="0.5" />
        <!-- g_t fill -->
        <path :d="tauPaths.g" :stroke="colors.dim" stroke-width="1" fill="none" stroke-dasharray="3,3" opacity="0.6" />
        <!-- τ lines -->
        <path :d="tauPaths.bb"   :stroke="colors.magenta" stroke-width="1.6" fill="none" />
        <path :d="tauPaths.smth" :stroke="colors.cyan"    stroke-width="2"   fill="none" stroke-dasharray="6,3" />
        <path :d="tauPaths.ram"  :stroke="colors.accent"  stroke-width="1.8" fill="none" stroke-dasharray="3,2" />
        <!-- Axes -->
        <path :d="axisBottom" stroke="#555" stroke-width="1.5" fill="none" />
        <path :d="axisLeft"   stroke="#555" stroke-width="1.5" fill="none" />
        <g v-for="t in xTicks" :key="'tx1'+t.v">
          <text :x="t.x" :y="SVG_H-mg.bottom+13" text-anchor="middle" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicksTau" :key="'ty1'+t.v">
          <text :x="mg.left-6" :y="t.y+4" text-anchor="end" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="mg.left-40" :y="SVG_H/2+4" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg.left-40},${SVG_H/2})`">τ_t</text>
        <!-- Legend -->
        <line x1="400" y1="22" x2="418" y2="22" :stroke="colors.magenta" stroke-width="1.6" />
        <text x="422" y="26" fill="#ccc" font-size="10">Balanced Budget</text>
        <line x1="400" y1="36" x2="418" y2="36" :stroke="colors.cyan" stroke-width="2" stroke-dasharray="5,3" />
        <text x="422" y="40" fill="#ccc" font-size="10">Smoothing (τ=ḡ)</text>
        <line x1="400" y1="50" x2="418" y2="50" :stroke="colors.accent" stroke-width="1.8" stroke-dasharray="3,2" />
        <text x="422" y="54" fill="#ccc" font-size="10">Ramsey</text>
        <line x1="400" y1="64" x2="418" y2="64" :stroke="colors.dim" stroke-width="1" stroke-dasharray="3,3" />
        <text x="422" y="68" fill="#ccc" font-size="10">g_t</text>
      </svg>

      <!-- Chart 2: Debt levels -->
      <div class="chart-label">Cumulative debt b<sub>t</sub> = Σ<sub>s&lt;t</sub>(g<sub>s</sub> − τ<sub>s</sub>)</div>
      <svg viewBox="0 0 580 200" style="width:100%;height:auto">
        <line v-for="t in xTicks" :key="'gx2'+t.v"
          :x1="t.x" :y1="mg.top" :x2="t.x" :y2="SVG_H-mg.bottom"
          stroke="#222" stroke-width="0.5" />
        <line v-for="t in yTicksDebt" :key="'gy2'+t.v"
          :x1="mg.left" :y1="t.y" :x2="SVG_W-mg.right" :y2="t.y"
          stroke="#222" stroke-width="0.5" />
        <!-- Zero line -->
        <line :x1="mg.left" :y1="zeroY" :x2="SVG_W-mg.right" :y2="zeroY"
          stroke="#444" stroke-width="1.2" stroke-dasharray="4,3" />
        <path :d="debtPaths.bb"   :stroke="colors.magenta" stroke-width="1.6" fill="none" />
        <path :d="debtPaths.smth" :stroke="colors.cyan"    stroke-width="2"   fill="none" stroke-dasharray="6,3" />
        <path :d="debtPaths.ram"  :stroke="colors.accent"  stroke-width="1.8" fill="none" stroke-dasharray="3,2" />
        <path :d="axisBottom" stroke="#555" stroke-width="1.5" fill="none" />
        <path :d="axisLeft"   stroke="#555" stroke-width="1.5" fill="none" />
        <g v-for="t in xTicks" :key="'tx2'+t.v">
          <text :x="t.x" :y="SVG_H-mg.bottom+13" text-anchor="middle" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicksDebt" :key="'ty2'+t.v">
          <text :x="mg.left-6" :y="t.y+4" text-anchor="end" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="mg.left-40" :y="SVG_H/2+4" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg.left-40},${SVG_H/2})`">debt b_t</text>
        <text :x="SVG_W/2" :y="SVG_H-1" text-anchor="middle" fill="#aaa" font-size="11">Period t</text>
      </svg>

      <div class="eq-row">
        <EquationCard
          label="Balanced Budget"
          :latex="eqBB"
          description="Benchmark rule: the government never borrows, so taxes track spending one-for-one."
          purpose="Serves as the no-debt benchmark against which tax smoothing and the Ramsey plan are compared in the chart above."
          intuition="With no borrowing, every spending shock passes straight into the tax rate, so τ_t inherits the full volatility of the g_t Markov chain. Because distortion costs are convex in the tax rate, this volatility is costly: raising the high-state tax by a point hurts more than cutting the low-state tax by a point helps. In the charts its debt path (magenta) stays at zero while its tax path is as jagged as spending itself."
          notation="\tau_t — labor tax rate at date t; g_t — government purchases at date t"
        />
        <EquationCard
          label="Tax Smoothing"
          :latex="eqSmth"
          description="Barro-style rule: tax at the average spending level and let debt absorb the deviations."
          purpose="Represents Barro's (1979) tax-smoothing prescription, the intuitive precursor to the Ramsey results of Lucas-Stokey and AMSS."
          intuition="Setting τ near average spending ḡ equalizes marginal distortions across dates, so debt rises in high-g states and falls in low-g states. The correction term (b_t − E[b])/T nudges taxes to keep debt from wandering off; as T grows the rule approaches pure smoothing. Raising the persistence sliders P(H|H), P(L|L) lengthens spending regimes and makes the debt swings in the chart larger."
          notation="\tau_t — tax rate; \bar{g} — stationary mean of government spending; b_t — government debt at t; E[b] — average debt level; T — horizon over which debt deviations are amortized"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Household objective (Lucas-Stokey)"
          :latex="eqObjLS"
          tag="20.2.1"
          description="Ramsey planner maximises household welfare over histories sᵗ"
          purpose="The Ramsey planner maximizes the representative household's welfare over all possible histories of aggregate shocks."
          intuition="The Ramsey planner internalizes that tax rates affect equilibrium prices and quantities. The 'primal approach' (Lucas-Stokey) solves for allocations directly, then backs out the tax rates — avoiding the need to optimize over tax rates explicitly."
          notation="β — discount factor; u(c,1-n) — period utility; s^t — shock history; π_t(s^t) — probability of history; c_t, n_t — consumption and labor at history s^t"
        />
        <EquationCard
          label="Feasibility (resource constraint)"
          :latex="eqFeasLS"
          tag="20.2.2"
          description="Private + government consumption equals labour n_t"
          color="cyan"
          purpose="The aggregate resource constraint: total output (labor n_t) must equal private consumption plus government spending."
          intuition="In this simplified model with only labor, resource feasibility requires c_t + g_t = n_t. Combined with the implementability constraint, this pins down the set of allocations a Ramsey planner can implement — the primal approach reduces the problem to choosing (c,n) sequences directly."
          notation="c_t — consumption; g_t — government spending; n_t — labor supply; g_t — exogenous government spending"
        />
        <EquationCard
          label="Continuation Ramsey Bellman equation"
          :latex="eqBellLS"
          tag="20.2.9"
          description="Value of a time t ≥ 1 continuation Ramsey planner who inherits the promise x"
          color="yellow"
          purpose="Recursive form of the Lucas-Stokey Ramsey problem for dates t ≥ 1: the state is (x, s), and the planner chooses labor n today and one debt promise x′(s′) for each state tomorrow, subject to implementability (20.2.10)."
          intuition="As in the Ch. 19 Stackelberg problem, the Ramsey plan is split into two subproblems. A continuation planner at t ≥ 1 must deliver the marginal-utility-scaled debt x it was handed; it does so by choosing today's allocation and a vector of state-contingent promises x′(s′) for its successor. The time 0 planner instead faces (b_0, s_0) — the difference in state variables is the recursive signature of time inconsistency (§20.2.8)."
          notation="V(x,s) — value of a continuation Ramsey plan; x — inherited marginal-utility-scaled debt; s — current Markov state; n — labor; g(s) — government purchases; u(c, 1−n) — period utility with c = n − g(s); \beta — discount factor; \Pi(s'|s) — transition probability; x'(s') — promise handed to next period's planner"
        />
        <EquationCard
          label="First-order + envelope conditions"
          :latex="eqVxConst"
          tag="20.2.17"
          description="The shadow value of promised debt is the same today and in every state tomorrow"
          color="accent"
          purpose="Combines the first-order condition for each promise x′(s′) (20.2.15) with the envelope condition V_x(x, s) = Φ_1: the marginal value of x equals the implementability multiplier in every state."
          intuition="With complete markets the planner can issue a separate promise for each s′, so it equalises the marginal cost of debt across all next-period states and across time. Nothing about the realised s′ changes V_x — spending shocks are fully absorbed by state-contingent debt. Together with the time 0 condition (20.2.18) this yields Φ_0 = Φ_1 and V_x(x_t, s_t) = Φ_0 for all t ≥ 1 (20.2.20)."
          notation="V_x — derivative of the continuation value with respect to x (shadow value of promised debt); x, x'(s') — current and next-period marginal-utility-scaled debt; s, s' — current and next Markov state; \Phi_1 — multiplier on implementability (20.2.10)"
        />
      </div>
    </section>

    <!-- ══ Section 2: x_t Martingale and Implementability ═════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Implementability &amp; the Martingale State Variable</h2>
      <p class="section-desc">
        The continuation Ramsey planner's state is marginal-utility-scaled debt
        x<sub>t</sub> = u<sub>c</sub>(s<sup>t</sup>)b<sub>t</sub>(s<sup>t</sup>|s<sup>t−1</sup>), the expected discounted
        value of future primary surpluses in utility units. Under <strong>Lucas-Stokey</strong> complete markets
        the multiplier is constant, V<sub>x</sub>(x<sub>t</sub>, s<sub>t</sub>) = Φ<sub>0</sub> (20.2.20), so x<sub>t</sub>
        collapses to a time-invariant function of the current state s<sub>t</sub> — <em>state-variable degeneracy</em>,
        not a martingale. Under <strong>AMSS</strong> (only a risk-free bond) that degeneracy fails: V<sub>x</sub>
        becomes a risk-adjusted <strong>martingale</strong> (20.3.13), so the history of shocks matters and taxes
        inherit near-unit-root persistence. The chart shows the Lucas-Stokey case: x<sub>t</sub> = x(s<sub>t</sub>)
        computed from (20.2.10) with the stylised Ramsey tax of Section 1.
      </p>

      <!-- x_t path -->
      <div class="chart-label">x<sub>t</sub> = x(s<sub>t</sub>) — MU-scaled debt under Lucas-Stokey (jumps only with the Markov state)</div>
      <svg viewBox="0 0 580 200" style="width:100%;height:auto">
        <line v-for="t in xTicks" :key="'gx3'+t.v"
          :x1="t.x" :y1="mg.top" :x2="t.x" :y2="SVG_H-mg.bottom"
          stroke="#222" stroke-width="0.5" />
        <line v-for="t in yTicksX" :key="'gy3'+t.v"
          :x1="mg.left" :y1="t.y" :x2="SVG_W-mg.right" :y2="t.y"
          stroke="#222" stroke-width="0.5" />
        <!-- x path -->
        <path :d="xPathSvg" :stroke="colors.green" stroke-width="2" fill="none" />
        <path :d="axisBottom" stroke="#555" stroke-width="1.5" fill="none" />
        <path :d="axisLeft"   stroke="#555" stroke-width="1.5" fill="none" />
        <g v-for="t in xTicks" :key="'tx3'+t.v">
          <text :x="t.x" :y="SVG_H-mg.bottom+13" text-anchor="middle" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <g v-for="t in yTicksX" :key="'ty3'+t.v">
          <text :x="mg.left-6" :y="t.y+4" text-anchor="end" fill="#999" font-size="10">{{ t.v }}</text>
        </g>
        <text :x="mg.left-40" :y="SVG_H/2+4" text-anchor="middle" fill="#aaa" font-size="11"
          :transform="`rotate(-90,${mg.left-40},${SVG_H/2})`">x_t</text>
        <text :x="SVG_W/2" :y="SVG_H-1" text-anchor="middle" fill="#aaa" font-size="11">Period t</text>
      </svg>

      <div class="eq-row">
        <EquationCard
          label="Implementability (date-t form of 20.2.10)"
          :latex="eqImpl"
          purpose="Date-t form of implementability condition (20.2.10): marginal-utility-scaled debt must equal today's primary surplus in utility units plus the expected value of the debt promised for tomorrow."
          intuition="Using the household's first-order condition u_ℓ = (1 − τ)u_c, the term u_c(n − g) − u_ℓn equals u_c(τn − g), the primary surplus valued at today's marginal utility. Iterating forward, x_t is the expected discounted utility value of all future surpluses. With complete markets E_t x_{t+1} = Σ Π(s′|s)x′(s′) is built from one promise per state, which is what lets the Lucas-Stokey planner make x_{t+1} depend only on s_{t+1}. The chart sets n = 1 and solves this equation state by state."
          notation="x_t — marginal-utility-scaled government debt; u_c(s^t) — marginal utility of consumption at history s^t; b_t(s^t|s^{t-1}) — state-contingent debt due at s^t; u_{c,t}, u_{\ell,t} — marginal utilities of consumption and leisure at t; n_t — labor; g_t — government purchases; β — discount factor; E_t — expectation over s_{t+1}"
        />
        <EquationCard
          label="State-variable degeneracy (Lucas-Stokey)"
          :latex="eqMart"
          tag="20.2.20"
          purpose="States the Lucas-Stokey result of §20.2.7: from t = 1 on, the shadow value of debt V_x is pinned at the time 0 multiplier Φ_0, so x_t is a time-invariant function of the current state."
          intuition="Because (20.2.17) and (20.2.18) give Φ_0 = Φ_1, V_x never moves after date 0. When V is concave in x, a constant V_x(x, s) = Φ_0 can be inverted for x as a function of s alone: debt and taxes inherit no dependence on past shocks, so they are not martingales (a constant V_x is only trivially one). Contrast AMSS (below), where without state-contingent debt V_x itself must absorb shocks and becomes a risk-adjusted martingale."
          notation="V_x — shadow value of marginal-utility-scaled debt; x_t — MU-scaled debt at t; s_t — Markov state at t; \Phi_0 — time 0 multiplier on implementability; \vec{x}(s) — vector of debt levels, one per state, solving (16.12.14) at Φ = Φ_0"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Continuation Ramsey Bellman"
          :latex="eqContBell"
          tag="20.2.10"
          description="Bellman for continuation planner: x is MU-weighted government debt as state variable"
          color="green"
          purpose="The single implementability constraint facing a time t ≥ 1 continuation Ramsey planner: it links inherited marginal-utility-weighted debt x to today's surplus and tomorrow's state-contingent promises x′(s′)."
          intuition="x = u_c·b is government debt valued in today's marginal utility. It must be covered by today's primary surplus in utility units, u_c(n−g) − u_ℓn (the household budget evaluated at equilibrium prices), plus the expected discounted value of state-contingent debt issued for tomorrow. Because complete markets let the planner choose a separate x′(s′) for every s′, debt can be made to absorb spending shocks state by state — the source of Lucas-Stokey state-variable degeneracy, where x_t depends only on s_t."
          notation="x — marginal-utility-weighted government debt inherited today; u_c — marginal utility of consumption; u_\ell — marginal utility of leisure; n — labor supply; g(s) — government purchases in state s; \beta — discount factor; \Pi(s'|s) — Markov transition probability; x'(s') — debt promise for next-period state s'"
        />
        <EquationCard
          label="Risk-adjusted martingale (AMSS)"
          :latex="eqVxMart"
          description="V_x is a non-positive martingale under incomplete markets — taxes inherit unit root"
          color="magenta"
          purpose="Describes how the marginal value of debt V_x evolves when the government can trade only a risk-free bond (AMSS), replacing the constant multiplier of the Lucas-Stokey model."
          intuition="With only a risk-free bond the planner cannot make debt state contingent, so the shadow cost of debt V_x must move with every spending shock. The book's version (20.3.13) says V_x is a martingale under a 'twisted' measure that reweights next-period states by u_c(s)/E[u_c]; the risk-free rate R enters through the household Euler equation 1 = βR·E[u_c′]/u_c. Under quasi-linear utility V_x ≤ 0 converges almost surely to zero, so the government eventually accumulates enough assets to drive the labor tax to zero."
          notation="V_x — derivative of the continuation value with respect to x (shadow cost of debt); x, x' — current and next-period MU-weighted debt; s, s' — current and next Markov state; \beta — discount factor; R — gross risk-free interest rate; \mathbb{E} — conditional expectation"
        />
      </div>

      <div class="insight-box">
        <strong>Degeneracy vs. martingale:</strong> With complete markets (Lucas-Stokey) state-contingent
        debt absorbs every spending shock, V<sub>x</sub> stays at Φ<sub>0</sub>, and x<sub>t</sub> and the tax rate
        are functions of s<sub>t</sub> alone — they revert as soon as the state does. With only a risk-free
        bond (AMSS, 2002) that insurance is gone: V<sub>x</sub> is a risk-adjusted martingale (20.3.13), so
        spending shocks have <em>persistent</em> effects on debt and on the tax rate, as in Barro's
        random-walk tax-smoothing model.
      </div>

      <!-- Cross-link -->
      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 19 Stackelberg:</strong> The <em>augmented-state LQ</em> representation
          appends the forward-looking costate μ<sub>t</sub> (Lagrange multiplier on implementability)
          to the state vector. This converts the Ramsey problem into a standard dynamic programme — the
          core trick of recursive optimal taxation.
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 25 Chang:</strong> In the Roman monetary model, x<sub>t</sub> maps to the
          emperor's reputation w<sub>t</sub>. Debasement episodes (fiscal shocks) create permanent
          shifts in the sustainable-policy set Ω — the monetary analogue of AMSS tax-rate drift.
        </div>
      </div>
    </section>

    <!-- ══ Section 3: Lucas-Stokey Ramsey plan, solved ══ -->
    <section class="viz-section">
      <h2 class="section-title">Solving the Lucas-Stokey Ramsey Plan <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        The panels above are stylised. Here the Ramsey problem of §20.2 is solved exactly for
        u(c, n) = c<sup>1−σ</sup>/(1−σ) − n<sup>1+γ</sup>/(1+γ) (hours normalised so that they are close to 1), with government spending
        following a two-state Markov chain and the economy starting in the low-spending state with debt b<sub>0</sub>.
        For t ≥ 1 the first-order condition (20.2.16) holds with the same multiplier Φ in every state, which for this utility makes the
        labour tax rate constant. State-contingent debt does the adjusting: it falls in the high-spending state.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'(1+\\Phi)(u_c - u_\\ell) + \\Phi\\left[n(u_{\\ell\\ell} - u_{\\ell c}) + (n-g)(u_{cc} - u_{c\\ell})\\right] = 0'" label="20.2.16 — Ramsey FOC for t ≥ 1" tag="20.2.16" color="cyan"
          purpose="Determines labour n(s) in each state given the multiplier Φ on the implementability condition."
          intuition="With Φ = 0 (lump-sum taxes available) this is u_c = u_ℓ: no distortion. The bracket measures how much an extra unit of labour changes the household's valuation of the government's surplus. With the CRRA–isoelastic utility used here it reduces to (1+Φ(1−σ))c^{−σ} = (1+Φ(1+γ))n^γ, so 1 − τ = n^γc^σ is the same in every state."
          notation="Φ — multiplier on implementability; u_c, u_ℓ — marginal utilities of consumption and leisure; u_cc, u_ℓℓ, u_cℓ — second derivatives; n — labour; g — government spending" />
        <EquationCard :latex="'u_c b_0 = u_c\\left[n_0 - g_0\\right] - u_\\ell n_0 + \\beta \\sum_{s_1} \\Pi(s_1|s_0)\\, x\'(s_1)'" label="20.2.13 — Date-0 implementability" tag="20.2.13" color="yellow"
          purpose="Pins down Φ: the initial debt has to be backed by the date-0 surplus plus the value of continuation debt."
          intuition="A larger b_0 needs a larger Φ (a larger excess burden) and higher taxes. Beyond the top of the Laffer curve no Φ works."
          notation="b_0 — initial debt; n_0, g_0 — date-0 labour and spending; x'(s_1) — continuation MU-scaled debt; Π — transition matrix" />
        <EquationCard :latex="'p_{t+1}(s_{t+1}|s^t) = \\beta\\,\\Pi(s_{t+1}|s_t)\\,\\frac{u_c(s^{t+1})}{u_c(s^t)}'" label="20.2.6 — Arrow prices" tag="20.2.6" color="accent"
          purpose="Prices of one-period state-contingent claims, used to value the government's portfolio."
          intuition="Claims paying in the high-spending state are expensive when consumption is low there. The government sells fewer of them, so its debt is lower in that state."
          notation="p_{t+1} — Arrow security price; β — discount factor; Π — transition probabilities; u_c — marginal utility of consumption" />
      </div>
      <div class="controls-row ls-controls">
        <div class="slider-grid">
          <SliderControl v-model="lsBeta" :min="0.9" :max="0.98" :step="0.005" label="\beta" />
          <SliderControl v-model="lsSigma" :min="1" :max="3" :step="0.1" label="\sigma" />
          <SliderControl v-model="lsGamma" :min="1" :max="3" :step="0.1" label="\gamma" />
          <SliderControl v-model="lsP" :min="0.5" :max="0.95" :step="0.05" label="p \text{ (persistence)}" />
          <SliderControl v-model="lsGL" :min="0.05" :max="0.15" :step="0.01" label="g_L" />
          <SliderControl v-model="lsGH" :min="0.2" :max="0.35" :step="0.01" label="g_H" />
          <SliderControl v-model="lsB0" :min="0" :max="2" :step="0.05" label="b_0" />
        </div>
        <div class="stat-row ls-stats">
          <div class="stat-card"><span class="stat-label">Φ (excess burden)</span><span class="stat-value" :style="{ color: colors.yellow }">{{ lsRes.feasible ? fmt(lsRes.Phi, 4) : 'n/a' }}</span></div>
          <div class="stat-card"><span class="stat-label">τ for t ≥ 1</span><span class="stat-value" :style="{ color: colors.cyan }">{{ fmt(lsRes.tau, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">τ₀</span><span class="stat-value" :style="{ color: colors.cyan }">{{ fmt(lsRes.tau0, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">b(s_L) / b(s_H)</span><span class="stat-value" :style="{ color: colors.accent }">{{ fmt(lsRes.b[0], 3) }} / {{ fmt(lsRes.b[1], 3) }}</span></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="lsTaxSeries" x-label="t" y-label="rate / level" title="Tax rate: Ramsey vs balanced budget" :x-decimals="0" legend="top-right" :y-domain="lsTaxDomain" />
        <PlotXY :series="lsDebtSeries" :hlines="[{ value: 0, color: colors.muted }]" x-label="t" y-label="b_t" title="State-contingent debt due at t" :x-decimals="0" legend="top-right" />
      </div>
      <div class="insight-box">
        The Ramsey tax rate is flat after date 0 while the balanced-budget rate jumps with every change in spending. The government
        keeps the tax rate constant by owing less in high-spending states, which is the insurance that complete markets provide.
        The date-0 rate differs from later rates because the planner also taxes the initial debt holders through u<sub>c</sub>(s<sub>0</sub>).
      </div>
    </section>

    <!-- ══ Worked examples ══ -->
    <section class="viz-section">
      <h2 class="section-title">Worked Examples</h2>
      <div class="we-stack">
        <WorkedExample title="Computing the Ramsey plan" reference="§20.2.4–20.2.7"
          problem="Using the sliders in the section above, derive the Ramsey tax rate, the allocation in each state, the state-contingent debt and the multiplier $\Phi$."
          :steps="lsSteps"
          conclusion="The whole plan for $t \ge 1$ is a function of the current state only (state-variable degeneracy, 20.2.20). With this utility function even the tax rate is the same in every state, so all the adjustment to spending shocks goes through the value of government debt." />
        <WorkedExample title="Checking the government budget in the high-spending state" reference="eqs. 20.2.3, 20.2.6"
          problem="Take the Ramsey plan above. In state $s_H$ the government collects labour taxes, repays $b(s_H)$ and sells a new portfolio of Arrow securities. Verify that its budget constraint holds."
          :steps="lsBudgetSteps"
          conclusion="The budget balances state by state with a constant tax rate. The government finances the high-spending period partly by owing less: its debt was written so that it pays out less exactly when spending is high." />
      </div>
    </section>

    <!-- ══ Exercises ══ -->
    <section class="viz-section">
      <h2 class="section-title">Exercises</h2>
      <div class="we-stack">
        <ExerciseCard number="20.A" title="Tax rate from the multiplier" difficulty="easy" reference="eqs. 20.2.5, 20.2.16"
          prompt="With $u = c^{1-\sigma}/(1-\sigma) - n^{1+\gamma}/(1+\gamma)$, $\sigma = 2$, $\gamma = 2$, the Ramsey multiplier is $\Phi = 0.1$. Compute the labour tax rate $\tau = \Phi(\sigma+\gamma)/(1+\Phi(1+\gamma))$ for $t \ge 1$."
          :answer="0.1 * 4 / 1.3" answer-label="$\tau =$"
          :hints="['The FOC gives $1 - \\tau = n^{\\gamma}c^{\\sigma} = (1+\\Phi(1-\\sigma))/(1+\\Phi(1+\\gamma))$.']"
          :solution="['$1 - \\tau = (1 - 0.1)/(1 + 0.3) = 0.9/1.3 = 0.6923$.', 'So $\\tau = 0.4/1.3 \\approx 0.3077$.']" />
        <ExerciseCard number="20.B" title="An Arrow price" difficulty="easy" reference="eq. 20.2.6"
          prompt="$\beta = 0.95$, $\Pi(s'|s) = 0.3$, $u_c(s) = 1.2$ today and $u_c(s') = 1.5$ in state $s'$. What is the price today of a claim to one unit of consumption in state $s'$ next period?"
          :answer="0.95 * 0.3 * 1.5 / 1.2" answer-label="$p(s'|s) =$"
          :hints="['$p = \\beta\\Pi(s\'|s)u_c(s\')/u_c(s)$.']"
          :solution="['$p = 0.95 \\times 0.3 \\times 1.5/1.2 = 0.285 \\times 1.25 = 0.35625$.', 'The claim costs more than $\\beta\\Pi = 0.285$ because consumption is scarcer (marginal utility higher) in $s\'$.']" />
        <ExerciseCard number="20.C" title="Marginal-utility-scaled debt" difficulty="medium" reference="eq. 20.2.10"
          prompt="In a two-state economy with $\beta = 0.9$ and $\Pi = \begin{bmatrix} 0.8 & 0.2 \\ 0.2 & 0.8\end{bmatrix}$, the Ramsey allocation for $t \ge 1$ gives $z(s) = u_c c - u_\ell n$ equal to $z(s_L) = 0.10$ and $z(s_H) = -0.05$. Compute $x(s_L)$ from $x = z + \beta\Pi x$."
          :answer="(0.28 * 0.1 - 0.18 * 0.05) / (0.28 * 0.28 - 0.18 * 0.18)" answer-label="$x(s_L) =$"
          :hints="['$I - \\beta\\Pi = \\begin{bmatrix} 0.28 & -0.18 \\\\ -0.18 & 0.28\\end{bmatrix}$.', 'Its determinant is $0.28^2 - 0.18^2 = 0.046$.']"
          :solution="['$x = (I-\\beta\\Pi)^{-1}z$ with $(I-\\beta\\Pi)^{-1} = \\frac{1}{0.046}\\begin{bmatrix} 0.28 & 0.18 \\\\ 0.18 & 0.28\\end{bmatrix}$.', '$x(s_L) = (0.28 \\times 0.10 + 0.18 \\times (-0.05))/0.046 = 0.019/0.046 \\approx 0.4130$. Similarly $x(s_H) = (0.018 - 0.014)/0.046 \\approx 0.0870$.']" />
        <ExerciseCard number="20.D" title="Complete versus incomplete markets" difficulty="easy" reference="§20.2.7, §20.3.4"
          prompt="Spending rises to $g_H$ for several periods and then returns to $g_L$ for good. Which statement about the Ramsey tax rate for $t \ge 1$ is correct?"
          :choices="['In both Lucas-Stokey and AMSS the tax rate returns to its old value once spending is back at $g_L$.', 'In Lucas-Stokey the tax rate is a function of the current state, so it returns to its old value; in AMSS the multiplier is a risk-adjusted martingale and the tax rate can stay permanently different.', 'In Lucas-Stokey the tax rate follows a random walk; in AMSS it depends only on the current state.', 'In both models the tax rate follows a random walk.']"
          :correct-choice="1"
          :solution="['With complete markets $V_x(x_t, s_t) = \\Phi_0$ for all $t \\ge 1$ (20.2.20), so $x_t$, $n_t$ and $\\tau_t$ depend on $s_t$ alone.', 'With only a risk-free bond the multiplier obeys (20.3.13): it moves with each shock and inherits a unit-root-like persistence, so a temporary spending episode can leave taxes and debt permanently changed.']" />
        <ExerciseCard number="20.E" title="State-contingent debt from an allocation" difficulty="hard" reference="eq. 20.2.10"
          prompt="Let $u = \ln c - n^2/2$, $\beta = 0.9$, $\Pi(s|s) = 0.8$, $g_L = 0.1$, $g_H = 0.25$. The Ramsey plan for $t \ge 1$ has $n(s_L) = 0.9$ and $n(s_H) = 1.0$. Compute the debt $b(s_H)$ the government owes when spending is high."
          :answer="(0.18 * 0.19 / (0.28 * 0.28 - 0.18 * 0.18)) * 0.75" answer-label="$b(s_H) =$"
          :hints="['$z(s) = u_c c - u_\\ell n = 1 - n^2$ for this utility, so $z(s_L) = 0.19$ and $z(s_H) = 0$.', 'Solve $x = (I - \\beta\\Pi)^{-1}z$, then $b = x/u_c = x\\,c$.']"
          :solution="['$u_c c = 1$ and $u_\\ell n = n^2$, so $z = (0.19, 0)$.', 'With $(I-\\beta\\Pi)^{-1} = \\frac{1}{0.046}\\begin{bmatrix} 0.28 & 0.18 \\\\ 0.18 & 0.28\\end{bmatrix}$: $x(s_H) = 0.18 \\times 0.19/0.046 = 0.7435$ (and $x(s_L) = 1.1565$).', '$c(s_H) = 1.0 - 0.25 = 0.75$, so $b(s_H) = 0.7435 \\times 0.75 \\approx 0.5576$, against $b(s_L) = 1.1565 \\times 0.8 = 0.9252$. Debt is lower when spending is high.']" />
      </div>
    </section>

  <EquationDrawer :chapter="20" />

  </div>
</template>

<style scoped>
.ch20-wrap { padding: 1rem 1.5rem; }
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
  margin: 0 0 1rem;
  line-height: 1.55;
}

.controls-row {
  display: flex;
  gap: 1rem;
  flex-wrap: wrap;
  margin-bottom: 0.9rem;
}

.stat-row {
  display: flex;
  gap: 0.75rem;
  flex-wrap: wrap;
  margin-bottom: 1rem;
}
.stat-card {
  background: #181818;
  border: 1px solid #2a2a2a;
  border-radius: 6px;
  padding: 0.45rem 0.75rem;
  display: flex;
  flex-direction: column;
  gap: 0.1rem;
  min-width: 110px;
}
.stat-label { font-size: 0.74rem; color: #777; }
.stat-value { font-size: 1.05rem; font-weight: 700; font-variant-numeric: tabular-nums; }

.chart-label {
  font-size: 0.82rem;
  color: #888;
  text-align: center;
  margin-bottom: 4px;
}

.eq-row {
  display: flex;
  flex-wrap: wrap;
  gap: 0.6rem;
  margin: 0.8rem 0;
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
  margin-bottom: 1rem;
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
}
.crosslink-icon { font-size: 1.4rem; color: v-bind('colors.accent'); flex-shrink: 0; }
.crosslink-sep { width: 1px; background: #333; align-self: stretch; flex-shrink: 0; }
.section-badge { font-size: 10px; font-weight: 700; color: var(--accent); background: color-mix(in srgb, var(--accent) 12%, transparent); border: 1px solid var(--accent); border-radius: 4px; padding: 2px 7px; margin-left: 8px; vertical-align: middle; }
.ls-controls { gap: 1.5rem; align-items: flex-start; margin: 1rem 0; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 0.75rem 1.25rem; flex: 2; min-width: 300px; }
.ls-stats { flex: 1; min-width: 240px; flex-direction: column; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin: 12px 0; }
.we-stack { display: flex; flex-direction: column; gap: 16px; }
</style>