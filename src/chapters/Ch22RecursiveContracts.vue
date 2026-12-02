<script setup lang="ts">
// Chapter 22: Equilibrium with Recursive Contracts
// Two-sided lack of commitment (Thomas–Worrall, Kocherlakota), the two-state example of §22.10,
// and its decentralization with endogenous borrowing constraints (Kehoe–Levine, Alvarez–Jermann, §22.14–22.15)
import { ref, computed } from 'vue'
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

// ── General-model equations (§22.2–22.4), shown with the two-state example ──
const eqSustain1  = 'u(c_t)-u(y_t)+\\beta E_t\\sum_{j=1}^{\\infty}\\beta^{j-1}[u(c_{t+j})-u(y_{t+j})]\\geq 0'
const eqTWBell    = 'Q_s(x) = \\max_{c,\\{\\chi_j\\}}\\left\\{u(1-c)-u(1-\\bar{y}_s)+\\beta\\sum_{j=1}^S \\Pi_j Q_j(\\chi_j)\\right\\}'
const eqTWPC      = 'u(c)-u(\\bar{y}_s)+\\beta\\sum_{j=1}^S \\Pi_j \\chi_j \\geq x'
const eqParetoCon = 'Q^\\prime_s(x) = -\\dfrac{u^\\prime(1-c)}{u^\\prime(c)}'
const eqConDyn    = 'c_j = \\begin{cases}\\underline{c}_j & \\text{if }c<\\underline{c}_j,\\\\ c & \\text{if }c\\in[\\underline{c}_j,\\bar{c}_j],\\\\ \\bar{c}_j & \\text{if }c>\\bar{c}_j\\end{cases}'

// ═══════════════════════════════════════════════════════════════
// SECTION 1: TWO-STATE EXAMPLE — AMNESIA OVERWHELMS MEMORY (§22.10, §22.4, §22.6)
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
  // g is concave with g(ȳ) = 0 and g'(ȳ) < 0 exactly when β > β_aut, so on (½, ȳ) g changes sign
  // at most once: bisection on its sign finds c̄ even when c̄ is very close to ȳ.
  let cBar: number
  let regime: TwoStateSol['regime']
  if (g(0.5) >= 0) { cBar = 0.5; regime = 'full' }
  else if (b <= bAut) { cBar = y; regime = 'autarky' }
  else {
    let lo = 0.5, hi = y
    for (let k = 0; k < 60; k++) { const m = 0.5 * (lo + hi); if (g(m) >= 0) hi = m; else lo = m }
    cBar = hi; regime = 'partial'
  }
  return { vAut, cBar, vBar: vB(cBar), bStar, bAut, regime }
}

const tsSol = computed(() => solveTwoState(tsBeta.value, tsYbar.value, tsSigma.value))

// Consumption intervals (22.4.3): type 1 high (state H) and low (state L) endowment.
// cLoH = consumption at which type 1's participation constraint binds in state H.
// Lowest consumption type 1 can be held to while holding the high endowment (lower end of the
// state-H interval). With partial insurance it is c̄; with full insurance it is the constant c at
// which u(c)/(1−β) = u(ȳ) + β v_aut.
function lowestHighC(b: number, y: number, s: number, S: TwoStateSol): number {
  if (S.regime !== 'full') return S.cBar
  const target = (1 - b) * (tsU(y, s) + b * S.vAut)
  let lo = 1e-6, hi = y
  for (let k = 0; k < 60; k++) { const m = 0.5 * (lo + hi); if (tsU(m, s) >= target) hi = m; else lo = m }
  return hi
}
const tsIntervals = computed(() => {
  const cLoH = lowestHighC(tsBeta.value, tsYbar.value, tsSigma.value, tsSol.value)
  const y = tsYbar.value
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

// ═══════════════════════════════════════════════════════════════
// SECTIONS 2–3: DECENTRALIZATION OF THE TWO-STATE EXAMPLE (§22.14–22.15)
// Arrow securities (22.15.1) with not-too-tight limits a(X') ≥ B^i(X') (22.15.2), priced by
// q(X'|X) = max_i β u'(c^i_{+1})/u'(c^i) Π(X'|X) (22.15.3); R = 1/Σ_{X'} q(X'|X).
// State H: type 1 holds ȳ; state L: type 1 holds 1 − ȳ. Stationary allocation from solveTwoState.
// ═══════════════════════════════════════════════════════════════

interface AJMarket {
  sol: TwoStateSol
  mrs: number      // u'(1−c̄)/u'(c̄): MRS of the household whose endowment falls
  qStay: number    // q(H|H) = q(L|L)
  qSwitch: number  // q(L|H) = q(H|L)
  R: number        // gross risk-free rate 1/(qStay + qSwitch)
  Raut: number     // rate implied by (22.15.3) at the autarky allocation
  BH: number       // type 1's not-too-tight limit on claims paying in state H
  BL: number       // type 1's limit on claims paying in state L
  aH: number       // type 1's equilibrium claims entering state H (a_L = −a_H)
  binds: boolean   // B(H) binds in the stationary equilibrium
}

function ajMarket(b: number, y: number, s: number): AJMarket {
  const sol = solveTwoState(b, y, s)
  const c = sol.cBar
  const mrs = tsUp(1 - c, s) / tsUp(c, s)
  const qStay = 0.5 * b
  const qSwitch = 0.5 * b * mrs
  const R = 1 / (qStay + qSwitch)
  const Raut = 1 / (0.5 * b * (1 + tsUp(1 - y, s) / tsUp(y, s)))
  let BH: number, aH: number
  if (sol.regime === 'full') {
    // cheapest plan that gives the household in H its autarky value: constant consumption cLo forever
    const cLo = lowestHighC(b, y, s, sol)
    BH = cLo - y + 0.5 * b * (2 * cLo - 1) / (1 - b)
    aH = 0.5 - y            // equal division: consume ½ forever
  } else {
    // stationary allocation: the household entering H is exactly at its limit
    BH = (c - y) / (1 - qStay + qSwitch)
    aH = BH
  }
  // cheapest plan from L worth autarky: consume 1 − ȳ while L lasts, then enter H holding B(H)
  const BL = qSwitch * BH / (1 - qStay)
  return { sol, mrs, qStay, qSwitch, R, Raut, BH, BL, aH, binds: sol.regime !== 'full' }
}

const BETA_GRID = Array.from({ length: 121 }, (_, i) => 0.2 + 0.75 * i / 120)
function regimeVlines(S: TwoStateSol, b: number) {
  const out: { value: number; label: string; color: string; dashed?: boolean }[] = []
  if (S.bAut > 0.2 && S.bAut < 0.95) out.push({ value: S.bAut, label: 'β_aut', color: colors.muted, dashed: true })
  if (S.bStar > 0.2 && S.bStar < 0.95) out.push({ value: S.bStar, label: 'β*', color: colors.green, dashed: true })
  out.push({ value: b, label: 'β', color: colors.yellow })
  return out
}

// ── Section 2: endogenous debt limits
const dlBeta = ref(0.6)
const dlYbar = ref(0.8)
const dlSigma = ref(1.0)
const dlM = computed(() => ajMarket(dlBeta.value, dlYbar.value, dlSigma.value))
const dlSeries = computed((): PlotSeries[] => {
  const y = dlYbar.value, s = dlSigma.value
  const bh: [number, number][] = [], bl: [number, number][] = [], ah: [number, number][] = []
  for (const b of BETA_GRID) {
    const M = ajMarket(b, y, s)
    bh.push([b, M.BH]); bl.push([b, M.BL]); ah.push([b, M.aH])
  }
  return [
    { name: 'B(H) limit, type 1 rich', points: bh, color: colors.yellow, width: 2.4 },
    { name: 'B(L) limit, type 1 poor', points: bl, color: colors.cyan, width: 2.2 },
    { name: 'a(H) held in equilibrium', points: ah, color: colors.accent, width: 2, dashed: true },
  ]
})
const dlVlines = computed(() => regimeVlines(dlM.value.sol, dlBeta.value))

// ── Section 3: asset pricing
const apBeta = ref(0.6)
const apYbar = ref(0.8)
const apSigma = ref(1.0)
const apM = computed(() => ajMarket(apBeta.value, apYbar.value, apSigma.value))
const apSeries = computed((): PlotSeries[] => {
  const y = apYbar.value, s = apSigma.value
  const cm: [number, number][] = [], le: [number, number][] = []
  for (const b of BETA_GRID) {
    cm.push([b, 1 / b]); le.push([b, ajMarket(b, y, s).R])
  }
  return [
    { name: '1/β (full enforcement)', points: cm, color: colors.cyan, width: 2, dashed: true },
    { name: 'R, limited commitment', points: le, color: colors.accent, width: 2.4 },
  ]
})
const apVlines = computed(() => regimeVlines(apM.value.sol, apBeta.value))
const apMarkers = computed((): PlotMarker[] => [{ x: apBeta.value, y: apM.value.R, color: colors.accent, r: 5 }])

// ── Exercise answers (log utility)
const ex22C = solveTwoState(0.6, 0.8, 1).cBar
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 22</div>
      <h1 class="ch-title">Equilibrium with Recursive Contracts</h1>
      <p class="ch-subtitle">Two-sided lack of commitment, the interval updating rule, endogenous borrowing constraints and the risk-free rate</p>
    </header>

    <ChapterIntro
      overview="Chapter 22 studies risk sharing between two households who cannot commit: either can walk away to autarky at any date, so an allocation must be sustainable after every history (22.2.1). Thomas and Worrall write the constrained-efficient contract recursively with the surplus promised to one household as the state (22.3.1); its solution keeps consumption constant unless it leaves a state-dependent interval (22.4.3). Kehoe–Levine and Alvarez–Jermann then decentralize the allocation with Arrow securities and endogenous borrowing limits, which push the risk-free rate below 1/β (22.15)."
      :keyIdeas="[
        'Sustainability is two-sided: each household compares the contract with eating its own endowment forever, so both participation constraints can bind (22.2.1, 22.3.1c–d). Measuring values as surpluses over autarky turns them into simple bounds on promises.',
        'The updating rule (22.4.3): next period consumption is last period consumption clipped to the interval of the new state. The intervals are ordered by the endowment (22.4.4) and contain it (22.4.9).',
        'Full insurance is sustainable if and only if all the intervals share a point (22.6). Otherwise risk sharing is permanently imperfect; in the two-state example consumption depends only on the current endowment, c̄ or 1 − c̄ (amnesia overwhelms memory, §22.10).',
        'Decentralization (§22.14–22.15): Arrow securities with not-too-tight limits, set where a household is indifferent between repaying and autarky, support the efficient allocation. Prices are the larger of the two marginal rates of substitution (22.15.3), so when a constraint binds the risk-free rate is below 1/β.'
      ]"
    />

    <!-- ══ Section 1: Two-sided lack of commitment; two-state example (§22.2–22.10) ══ -->
    <section class="section">
      <h2 class="section-title">Sustainable Risk Sharing and the Two-State Example: Amnesia Overwhelms Memory</h2>
      <p class="section-desc">
        Two households share a unit endowment each period: type 1 gets y<sub>t</sub>, type 2 gets 1 − y<sub>t</sub>, with y<sub>t</sub> i.i.d.
        over S values ȳ<sub>1</sub> &lt; … &lt; ȳ<sub>S</sub>. There is no outside enforcer, so either household can walk away and eat its own
        endowment forever. An allocation is <em>sustainable</em> if, after every history, both prefer staying (22.2.1). Thomas and Worrall make the
        constrained-efficient problem recursive by using the surplus x promised to type 1 as the state (22.3.1); the first-order conditions turn
        into a simple updating rule for consumption (22.4.3).
      </p>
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
          intuition="The promised surplus x replaces the history as the state variable. Type 1's participation constraint becomes χ_j ≥ 0 and type 2's becomes Q_j(χ_j) ≥ 0 (22.3.1c–d), so both constraints are simple bounds on next period's promise."
          notation="Q_s(x) — type 2 surplus over autarky on the Pareto frontier in state s; x — surplus promised to type 1; c — type 1 consumption (type 2 gets 1 − c); \bar{y}_s — type 1 endowment in state s; \chi_j — surplus promised to type 1 next period in state j; \Pi_j — probability of state j; β — discount factor"
        />
        <EquationCard
          label="Promise keeping"
          :latex="eqTWPC"
          tag="22.3.1b"
          description="Type 1's surplus today plus discounted expected future surplus must deliver the promised x"
          color="yellow"
          purpose="Promise-keeping constraint for type 1 in the Thomas-Worrall dynamic program."
          intuition="Values are measured as surpluses over autarky, so u(c) − u(ȳ_s) is today's gain from the contract and χ_j is the surplus promised for tomorrow in state j. The planner can deliver x through consumption now or through promises later; trading off these two channels traces out the Pareto frontier Q_s(x)."
          notation="u(c) — type 1 utility from consumption c; u(\bar{y}_s) — type 1 autarky utility in state s; \beta — discount factor; \Pi_j — probability of next-period state j; \chi_j — surplus promised to type 1 in state j; x — surplus currently promised to type 1; S — number of endowment states"
        />
        <EquationCard
          label="Frontier slope"
          :latex="eqParetoCon"
          tag="22.3.5a"
          description="On the Pareto frontier the slope equals minus the ratio of marginal utilities"
          color="accent"
          purpose="First-order condition for consumption: links the slope of the Pareto frontier to the ratio of the two households' marginal utilities."
          intuition="Raising type 1's promised surplus x by one util costs type 2 the rate at which consumption converts utility between them, u′(1−c)/u′(c). As x rises, c must rise, so c is an increasing function of x. Combined with (22.3.5b), consumption stays put unless a multiplier on a participation constraint is positive, which gives the interval rule (22.4.3)."
          notation="Q'_s(x) — slope of the Pareto frontier in state s at promised surplus x; u'(c) — type 1 marginal utility; u'(1-c) — type 2 marginal utility (consumes 1 − c); c — type 1 consumption share of the unit endowment"
        />
        <EquationCard
          label="Updating rule"
          :latex="eqConDyn"
          tag="22.4.3"
          description="Consumption is clipped to the state-contingent interval [c̲_j, c̄_j]"
          color="magenta"
          purpose="Describes how the optimal consumption allocation moves: it changes only when a participation constraint binds, and then by the least amount needed."
          intuition="If last period's consumption c lies inside next state's interval, no constraint binds and c is kept. If c is below the interval, type 1 would walk away, so c rises to c̲_j; if above, type 2 would walk away, so c falls to c̄_j. The intervals are ordered by the endowment (22.4.4) and contain it (22.4.9)."
          notation="c_j — type 1 consumption next period if state j occurs; c — type 1 consumption this period; \underline{c}_j — lower bound, where type 1's participation constraint binds; \bar{c}_j — upper bound, where type 2's participation constraint binds; j — next-period endowment state"
        />
      </div>
      <p class="section-desc">
        <strong>The two-state example (§22.10).</strong> Type 1 receives ȳ or 1 − ȳ with probability ½ each (i.i.d.); type 2 receives the rest of a unit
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

    <!-- ══ Section 2: Endogenous borrowing constraints (§22.14–22.15) ═══════════ -->
    <section class="section">
      <h2 class="section-title">Decentralization: Endogenous Borrowing Constraints</h2>
      <p class="section-desc">
        Kehoe and Levine (§22.14) and Alvarez and Jermann (§22.15) show that the constrained-efficient allocation is a competitive equilibrium
        with a complete set of one-period Arrow securities (22.15.1) if each household faces state-contingent borrowing limits
        a(X′) ≥ B<sup>i</sup>(X′) (22.15.2). Alvarez and Jermann choose the limits <em>not too tight</em>: B<sup>i</sup>(X′) is the debt at which a
        household entering state X′ is exactly indifferent between repaying and defaulting to autarky. Here the limits are computed for the
        two-state example of the section above: prices come from (22.15.3) evaluated at the stationary allocation (c̄, 1 − c̄), and each limit is the
        cost, at those prices, of the cheapest consumption plan that is still worth the autarky value. State H means type 1 holds ȳ; by symmetry
        type 2's limits are the same with H and L swapped.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'c + \\sum_{X\'} Q(X\'|X)\\, a(X\') \\leq y^i(y) + a'" label="Budget constraint" tag="22.15.1" color="cyan"
          purpose="Each period the household spends its endowment plus the Arrow securities it holds on consumption and on claims that pay in each state X′ next period."
          intuition="With a complete set of one-period Arrow securities, any state-contingent transfer the planner prescribes can be arranged by trading claims. What stops a household from borrowing heavily against its good states is only the limit in (22.15.2)."
          notation="c — consumption; Q(X'|X) — price today of one unit of consumption in state X' tomorrow; a(X') — claims bought (sold if negative) that pay in X'; a — claims held entering today; y^i(y) — household i's endowment" />
        <EquationCard :latex="'a(X\') \\geq B^i(X\')'" label="Endogenous borrowing constraint" tag="22.15.2" color="yellow"
          purpose="Caps how much household i can owe in each state next period."
          intuition="Alvarez and Jermann set B^i(X') so that V^i(B^i(X'), X') equals the autarky value in X': a household at its limit is just willing to repay. Any looser limit would invite default; any tighter one would forgo risk sharing that is in fact self-enforcing."
          notation="a(X') — claims held entering state X'; B^i(X') — household i's borrowing limit for state X' (negative: a debt)" />
        <EquationCard :latex="'V^i(a, X) = \\max_{c,\\, a(X\') \\geq B^i(X\')} \\left\\{ u(c) + \\beta \\sum_{X\'} V^i[a(X\'), X\']\\, \\Pi(X\'|X) \\right\\}'" label="Household Bellman equation" color="accent"
          purpose="The household's problem in the decentralized economy (unnumbered in §22.15), subject to (22.15.1) and (22.15.2)."
          intuition="The not-too-tight limit solves V^i(B^i(X'), X') = u(y^i(X')) + βv_aut. In the two-state example that value is reached by the cheapest plan the participation constraint allows: in state H, the stationary allocation (or, with full insurance, the lowest constant consumption type 1 accepts); in state L, eating the endowment until the first H."
          notation="V^i(a, X) — value of household i holding claims a in state X; \Pi(X'|X) — transition probability; \beta — discount factor" />
        <EquationCard :latex="'\\begin{aligned} B(H) &= \\frac{\\bar c - \\bar y}{1 - q(H|H) + q(L|H)} \\\\ B(L) &= \\frac{q(H|L)\\, B(H)}{1 - q(L|L)} \\end{aligned}'" label="Limits in the two-state example (partial insurance)" color="green"
          purpose="Closed form for the not-too-tight limits when β_aut < β < β*, derived on this page from (22.15.1) and the stationary allocation of (22.10.2)."
          intuition="With partial insurance the household entering H is exactly at its limit: it eats c̄, sells ȳ − c̄, and owes B(H) whenever it is rich. Stacking the budget constraints for H and L (holdings are a(L) = −a(H) by symmetry) gives B(H). From L, the cheapest plan worth autarky is to eat 1 − ȳ until the first H and then enter H at the limit B(H), which gives B(L). With full insurance (β ≥ β*) the H plan is the constant consumption at the bottom of the H interval instead, and no limit binds."
          notation="\bar c — consumption of the household holding ȳ; q(·|·) — Arrow prices from (22.15.3); q(H|H) = q(L|L) = β/2; q(L|H) = q(H|L) = (β/2) u'(1-\bar c)/u'(\bar c)" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="dlBeta" :min="0.2" :max="0.95" :step="0.01" label="\beta" />
          <SliderControl v-model="dlYbar" :min="0.55" :max="0.95" :step="0.01" label="\bar y" />
          <SliderControl v-model="dlSigma" :min="0.5" :max="4" :step="0.1" label="\sigma" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><span class="stat-label">B(H) (type 1, entering its rich state)</span><span class="stat-val" :style="{ color: colors.yellow }">{{ fmt(dlM.BH, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">B(L) (type 1, entering its poor state)</span><span class="stat-val" :style="{ color: colors.cyan }">{{ fmt(dlM.BL, 4) }}</span></div>
        </div>
        <div class="stats-col">
          <div class="stat-card"><span class="stat-label">a(H) held in equilibrium</span><span class="stat-val" :style="{ color: colors.accent }">{{ fmt(dlM.aH, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">regime</span><span class="stat-val" :style="{ color: dlM.sol.regime === 'full' ? colors.green : dlM.sol.regime === 'partial' ? colors.yellow : colors.red }">{{ dlM.sol.regime === 'full' ? 'full insurance: B(H) slack' : dlM.sol.regime === 'partial' ? 'partial: B(H) binds' : 'autarky: B = 0' }}</span></div>
        </div>
      </div>
      <PlotXY :series="dlSeries" :vlines="dlVlines" :width="1000" :height="340" :x-domain="[0.2, 0.95]"
        x-label="β (discount factor)" y-label="claims (units of consumption)" title="Not-too-tight borrowing limits and equilibrium holdings of type 1" legend="bottom-left" />
      <div class="insight-box">
        <strong>Reading the chart:</strong> below β<sub>aut</sub> no transfer is self-enforcing, so both limits are zero and nobody trades.
        Between β<sub>aut</sub> and β* the household that holds ȳ sits exactly at its limit: with the defaults (β = 0.6, ȳ = 0.8, log utility)
        it enters state H owing B(H) = −0.1912, while B(L) = −0.1156 does not bind (it actually holds +0.1912 entering L).
        Above β* the equal-division first-best (consume ½) costs a(H) = ½ − ȳ, which is strictly inside the limit, so no constraint binds.
        The limits loosen without bound as β → 1, because exclusion from future insurance becomes an ever larger punishment.
      </div>
    </section>

    <!-- ══ Section 3: Asset pricing (22.15.3) ════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Asset Pricing with Participation Constraints: A Low Risk-Free Rate</h2>
      <p class="section-desc">
        In the Alvarez–Jermann equilibrium an Arrow security is priced by the household that values it most, the one whose borrowing
        constraint does not bind (22.15.3). In the two-state example, when the state stays the same nobody's consumption changes, so
        q(H|H) = β/2. When it switches, the household whose endowment falls goes from c̄ to 1 − c̄ and values the claim at
        (β/2) u′(1 − c̄)/u′(c̄) &gt; β/2. The risk-free rate is R = 1/[q(H|H) + q(L|H)]. There is no aggregate risk, so with full enforcement
        R = 1/β; with limited commitment the binding constraints make claims on the switch state scarce and R falls below 1/β.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'q(X\'|X) = \\max_{i=1,2}\\; \\beta\\, \\frac{u\'(c^i_{+1}, X\')}{u\'(c^i, X)}\\, \\Pi(X\'|X)'" label="Pricing kernel" tag="22.15.3" color="accent"
          purpose="Arrow-security prices in the decentralized economy, computed directly from the allocation that solves the planning problem."
          intuition="A household whose borrowing limit binds would like to sell more claims on X′ than it may, so its marginal rate of substitution is below the price. The unconstrained household is on its Euler equation and sets the price, which is therefore the larger of the two MRSs."
          notation="q(X'|X) — price of one unit of consumption in state X' next period; c^i, c^i_{+1} — household i's consumption today and in X'; \Pi(X'|X) — transition probability; \beta — discount factor" />
        <EquationCard :latex="'R(y) = \\frac{1}{\\sum_{y\'} q(y\'|y)}'" label="Risk-free rate" color="cyan"
          purpose="Gross one-period risk-free rate implied by the Arrow prices (unnumbered, §22.16 exercise)."
          intuition="A risk-free bond pays one unit in every state, so its price is the sum of the Arrow prices. In the two-state example R = 1/[β/2 + (β/2) u′(1 − c̄)/u′(c̄)], the same in both states."
          notation="R(y) — gross risk-free rate when the endowment state is y; q(y'|y) — Arrow price of a claim paying in state y'" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="apBeta" :min="0.2" :max="0.95" :step="0.01" label="\beta" />
          <SliderControl v-model="apYbar" :min="0.55" :max="0.95" :step="0.01" label="\bar y" />
          <SliderControl v-model="apSigma" :min="0.5" :max="4" :step="0.1" label="\sigma" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><span class="stat-label">q(H|H) = β/2</span><span class="stat-val" :style="{ color: colors.cyan }">{{ fmt(apM.qStay, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">q(L|H) = (β/2)·u′(1−c̄)/u′(c̄)</span><span class="stat-val" :style="{ color: colors.yellow }">{{ fmt(apM.qSwitch, 4) }}</span></div>
        </div>
        <div class="stats-col">
          <div class="stat-card"><span class="stat-label">R (limited commitment)</span><span class="stat-val" :style="{ color: colors.accent }">{{ fmt(apM.R, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">1/β − R</span><span class="stat-val" :style="{ color: colors.magenta }">{{ fmt(1 / apBeta - apM.R, 4) }}</span></div>
        </div>
      </div>
      <PlotXY :series="apSeries" :vlines="apVlines" :markers="apMarkers" :width="1000" :height="340" :x-domain="[0.2, 0.95]"
        x-label="β (discount factor)" y-label="gross risk-free rate" title="Risk-free rate: complete markets vs limited commitment" legend="top-right" />
      <div class="insight-box">
        <strong>Reading the chart:</strong> above β* full insurance is self-enforcing, marginal-utility ratios never move, and R = 1/β.
        Between β<sub>aut</sub> and β* the constraint binds and R &lt; 1/β: with the defaults c̄ = 0.5852, q(L|H) = 0.4233 and
        R = 1.3825 against 1/β = 1.6667. As β falls toward β<sub>aut</sub>, c̄ rises toward ȳ and R falls all the way to exactly 1 at
        β<sub>aut</sub> (that is the definition of β<sub>aut</sub>: β[u′(ȳ) + u′(1 − ȳ)] = 2u′(ȳ)). Below β<sub>aut</sub> there is no trade and R is the
        shadow rate of the household that would like to save. So R is not monotone in β, and it always lies below 1/β when a participation
        constraint binds. There is no aggregate risk in this economy, so there is no equity premium to speak of; the effect of limited
        commitment shows up entirely in the level of the risk-free rate.
      </div>

      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 21 Incentives and Insurance:</strong> there only the villagers could walk away and the moneylender could commit, so the
          participation constraint was one-sided and consumption could only ratchet up. Making it two-sided gives the interval rule (22.4.3).
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 18 Incomplete Markets:</strong> Bewley economies also have R &lt; 1/β, but there the borrowing limit is exogenous and
          only a risk-free asset trades. Here markets are complete and the limits are set by the value of autarky.
        </div>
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
        :solution="['With partial insurance the intervals $[1-\\bar y, 1-\\bar c]$ and $[\\bar c, \\bar y]$ are disjoint, so every change of state clips consumption to an endpoint.', 'After the first low draw consumption is $1-\\bar c$ in state L and $\\bar c$ in state H, whatever happened before (22.6.4). Option A is wrong twice: it ignores that partial insurance never settles, and even when $\\beta \\ge \\beta^*$ consumption settles at the point of the overlap of the intervals nearest to $c_0$, which need not be 0.5 (22.6.3). Immiseration belongs to the private-information models of Chapter 21.']" />
      <ExerciseCard number="22.G" title="The risk-free rate with a binding constraint" difficulty="medium" reference="eq. 22.15.3"
        prompt="Log utility, $\beta = 0.6$, $\bar y = 0.8$, so that $\bar c \approx 0.5852$ (Exercise 22.C). Use the pricing kernel (22.15.3) to compute the gross risk-free rate $R = 1/[q(H|H) + q(L|H)]$ and compare it with $1/\beta$."
        :answer="2 * (1 - ex22C) / 0.6" answer-label="$R =$"
        :hints="['If the state stays H, neither household changes consumption, so both MRSs equal $\\beta/2$.', 'If it switches to L, type 1 goes from $\\bar c$ to $1-\\bar c$; its MRS $(\\beta/2)\\,\\bar c/(1-\\bar c)$ is the larger one.']"
        :solution="['$q(H|H) = 0.3$ and $q(L|H) = 0.3 \\times 0.5852/0.4148 = 0.4233$.', 'With log utility $q(H|H) + q(L|H) = (\\beta/2)/(1-\\bar c)$, so $R = 2(1-\\bar c)/\\beta = 0.8296/0.6 \\approx 1.3825$.', 'That is below $1/\\beta = 1.6667$: the household whose endowment is about to fall would like to buy more insurance than the other household can credibly sell, which bids up the price of claims on the switch state.']" />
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



.stat-card {
  background: #181818; border: 1px solid #2a2a2a; border-radius: 6px;
  padding: 0.4rem 0.6rem; display: flex; flex-direction: column; gap: 0.1rem;
}
.stat-label { font-size: 0.72rem; color: #666; }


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
.controls-row { display: flex; gap: 24px; align-items: flex-start; flex-wrap: wrap; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; min-width: 280px; flex: 1 1 320px; }
.stats-col { display: flex; flex-direction: column; gap: 8px; min-width: 190px; }
.stat-val { font-size: 16px; font-family: monospace; font-weight: 600; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
.crosslink-sep  { width: 1px; background: #333; align-self: stretch; flex-shrink: 0; }
</style>