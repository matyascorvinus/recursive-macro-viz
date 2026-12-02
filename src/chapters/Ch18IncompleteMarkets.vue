<script setup lang="ts">
/**
 * Chapter 18: Incomplete Markets (Aiyagari)
 * Visualizations:
 *   1. Aiyagari Equilibrium — VFI policy functions + stationary wealth distribution
 *   2. Wealth Inequality — Lorenz curve, Gini coefficient, precautionary savings wedge
 */

import { ref, computed, watch, shallowRef, onBeforeUnmount } from 'vue'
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
// MODEL PARAMETERS
// ═══════════════════════════════════════════════════════════════

const beta   = ref(0.96)
const r      = ref(0.04)
const sigma  = ref(2.0)
const yHi    = ref(1.5)
const pHH    = ref(0.90)   // P(hi|hi)
const aBorrow = ref(-0.5)  // borrowing limit (negative = allows borrowing)

// Derived low income: normalize so E[y] = 1
// y_lo = (2 - y_hi * π_hi) / π_lo  where π_hi = (1-p_LL)/(2-p_HH-p_LL)
// For simplicity: y_lo = 2 - y_hi (symmetric around 1)
const yLo = computed(() => Math.max(0.05, 2 - yHi.value))

// ═══════════════════════════════════════════════════════════════
// VFI SOLVER
// ═══════════════════════════════════════════════════════════════

const N_A  = 60
const A_MAX = 6.0

interface VFIResult {
  aGrid: number[]
  polLo: number[]   // a'(a, y_lo) — index into aGrid
  polHi: number[]   // a'(a, y_hi)
  cLo:   number[]   // c(a, y_lo)
  cHi:   number[]   // c(a, y_hi)
  distLo: number[]  // stationary distribution mass, low income
  distHi: number[]  // stationary distribution mass, high income
}

function crra(c: number, sig: number): number {
  if (c <= 1e-10) return -1e15
  return sig === 1 ? Math.log(c) : (Math.pow(c, 1 - sig) - 1) / (1 - sig)
}

function solveVFI(
  betaV: number, rV: number, sigV: number,
  yLoV: number, yHiV: number,
  pHHv: number, aMinV: number,
  maxIter = 300
): VFIResult {
  // Income Markov: 0=lo, 1=hi
  // P(lo|lo) = pLL, P(hi|hi) = pHH
  // Symmetric: pLL ≈ pHH for simplicity
  const pLL = pHHv  // symmetric persistence
  const P = [
    [pLL,      1 - pLL],   // from lo
    [1 - pHHv, pHHv   ],   // from hi
  ]
  const Y = [yLoV, yHiV]

  // Asset grid
  const aLo = Math.max(-2, aMinV)
  const aGrid: number[] = Array.from({ length: N_A }, (_, i) => aLo + (i / (N_A - 1)) * (A_MAX - aLo))

  // Borrowing constraint index: first a >= aMinV
  const bIdx = Math.max(0, aGrid.findIndex(a => a >= aMinV))

  // Value function: V[yi][ai]
  let V: number[][] = [new Array(N_A).fill(0), new Array(N_A).fill(0)]
  const polIdx: number[][] = [new Array(N_A).fill(bIdx), new Array(N_A).fill(bIdx)]

  const TOL = 1e-5

  for (let iter = 0; iter < maxIter; iter++) {
    let maxErr = 0
    const newV: number[][] = [new Array(N_A), new Array(N_A)]

    for (let yi = 0; yi < 2; yi++) {
      for (let ai = 0; ai < N_A; ai++) {
        const wealth = (1 + rV) * aGrid[ai] + Y[yi]
        let best = -Infinity
        let bestApi = bIdx

        // Monotone search: start from previous policy (Howard improvement hint)
        const startApi = Math.max(bIdx, polIdx[yi][ai] > 0 ? polIdx[yi][ai] - 1 : bIdx)

        for (let api = startApi; api < N_A; api++) {
          const c = wealth - aGrid[api]
          if (c <= 0) break  // c must be positive; further api only worse (grid is increasing)

          const EV = P[yi][0] * V[0][api] + P[yi][1] * V[1][api]
          const val = crra(c, sigV) + betaV * EV

          if (val > best) {
            best = val
            bestApi = api
          } else if (api > startApi + 2) {
            // Concavity: once value starts declining, stop
            break
          }
        }

        newV[yi][ai] = best
        polIdx[yi][ai] = bestApi
        maxErr = Math.max(maxErr, Math.abs(newV[yi][ai] - V[yi][ai]))
      }
    }

    V = newV
    if (maxErr < TOL) break
  }

  // Policy functions: a'(a, y) and c(a, y)
  const polLo = polIdx[0].map(api => aGrid[api])
  const polHi = polIdx[1].map(api => aGrid[api])
  const cLo   = aGrid.map((a, ai) => (1 + rV) * a + Y[0] - aGrid[polIdx[0][ai]])
  const cHi   = aGrid.map((a, ai) => (1 + rV) * a + Y[1] - aGrid[polIdx[1][ai]])

  // ── Stationary distribution via iteration ──────────────────
  // μ[yi][ai] = mass at (yi, ai)
  let mu: number[][] = [new Array(N_A).fill(0.5 / N_A), new Array(N_A).fill(0.5 / N_A)]

  for (let dIter = 0; dIter < 2000; dIter++) {
    const newMu: number[][] = [new Array(N_A).fill(0), new Array(N_A).fill(0)]

    for (let yi = 0; yi < 2; yi++) {
      for (let ai = 0; ai < N_A; ai++) {
        if (mu[yi][ai] < 1e-15) continue
        const api = polIdx[yi][ai]
        for (let yj = 0; yj < 2; yj++) {
          newMu[yj][api] += P[yi][yj] * mu[yi][ai]
        }
      }
    }

    // Check convergence
    let distErr = 0
    for (let yi = 0; yi < 2; yi++)
      for (let ai = 0; ai < N_A; ai++)
        distErr = Math.max(distErr, Math.abs(newMu[yi][ai] - mu[yi][ai]))

    mu = newMu
    if (distErr < 1e-7) break
  }

  // Normalize
  const total = mu[0].reduce((s, v) => s + v, 0) + mu[1].reduce((s, v) => s + v, 0)
  const distLo = mu[0].map(v => v / total)
  const distHi = mu[1].map(v => v / total)

  return { aGrid, polLo, polHi, cLo, cHi, distLo, distHi }
}

// Reactive VFI result (recomputed on parameter change)
const vfiResult = computed(() =>
  solveVFI(
    beta.value, r.value, sigma.value,
    yLo.value, yHi.value,
    pHH.value, aBorrow.value
  )
)

// Aggregate savings K = Σ a · μ(a)
const aggK = computed(() => {
  const { aGrid, distLo, distHi } = vfiResult.value
  return aGrid.reduce((s, a, i) => s + a * (distLo[i] + distHi[i]), 0)
})

// ═══════════════════════════════════════════════════════════════
// SECTION 1: POLICY FUNCTIONS + DISTRIBUTION
// ═══════════════════════════════════════════════════════════════

// Policy function chart
const pfW = 400, pfH = 280
const pfM = { top: 12, right: 14, bottom: 40, left: 52 }
const pfIW = pfW - pfM.left - pfM.right
const pfIH = pfH - pfM.top  - pfM.bottom

const pfXSc = computed(() => {
  const { aGrid } = vfiResult.value
  return d3.scaleLinear().domain([aGrid[0], aGrid[N_A - 1]]).range([0, pfIW])
})
const pfYSc = computed(() => {
  const { aGrid } = vfiResult.value
  return d3.scaleLinear().domain([aGrid[0], aGrid[N_A - 1]]).range([pfIH, 0])
})
const pfXTicks = computed(() => pfXSc.value.ticks(5))
const pfYTicks = computed(() => pfYSc.value.ticks(5))

type PfPt = { a: number; ap: number }
const pfLineGen = d3.line<PfPt>()

const polLoPath = computed(() => {
  const { aGrid, polLo } = vfiResult.value
  const pts: PfPt[] = aGrid.map((a, i) => ({ a, ap: polLo[i] }))
  return pfLineGen.x(d => pfXSc.value(d.a)).y(d => pfYSc.value(d.ap))(pts) ?? ''
})
const polHiPath = computed(() => {
  const { aGrid, polHi } = vfiResult.value
  const pts: PfPt[] = aGrid.map((a, i) => ({ a, ap: polHi[i] }))
  return pfLineGen.x(d => pfXSc.value(d.a)).y(d => pfYSc.value(d.ap))(pts) ?? ''
})

// 45-degree line
const fortyFivePath = computed(() => {
  const { aGrid } = vfiResult.value
  const lo = aGrid[0], hi = aGrid[N_A - 1]
  return `M${pfXSc.value(lo)},${pfYSc.value(lo)} L${pfXSc.value(hi)},${pfYSc.value(hi)}`
})

// Buffer-stock target: intersection of polLo with 45° (where a'=a for low income)
const bufferTarget = computed(() => {
  const { aGrid, polLo } = vfiResult.value
  for (let i = 0; i < N_A - 1; i++) {
    if (polLo[i] <= aGrid[i] && polLo[i + 1] >= aGrid[i + 1]) {
      // Linear interpolation
      return (aGrid[i] + aGrid[i + 1]) / 2
    }
    if (polLo[i] >= aGrid[i] && polLo[i + 1] <= aGrid[i + 1]) {
      return (aGrid[i] + aGrid[i + 1]) / 2
    }
  }
  return aGrid[Math.floor(N_A / 3)]
})

// Wealth distribution histogram chart
const dhW = 400, dhH = 220
const dhM = { top: 12, right: 14, bottom: 40, left: 52 }
const dhIW = dhW - dhM.left - dhM.right
const dhIH = dhH - dhM.top  - dhM.bottom

// Marginal distribution over a: sum over income states
const margDist = computed(() => {
  const { distLo, distHi } = vfiResult.value
  return distLo.map((v, i) => v + distHi[i])
})

const dhXSc = computed(() => {
  const { aGrid } = vfiResult.value
  return d3.scaleLinear().domain([aGrid[0], aGrid[N_A - 1]]).range([0, dhIW])
})
const dhYSc = computed(() => {
  const maxM = d3.max(margDist.value) ?? 0.1
  return d3.scaleLinear().domain([0, maxM * 1.1]).range([dhIH, 0])
})
const dhXTicks = computed(() => dhXSc.value.ticks(5))
const dhYTicks = computed(() => dhYSc.value.ticks(4))

// Bar width in SVG units
const barW = computed(() => {
  const { aGrid } = vfiResult.value
  return dhXSc.value(aGrid[1]) - dhXSc.value(aGrid[0])
})

// ═══════════════════════════════════════════════════════════════
// SECTION 2: INEQUALITY — LORENZ CURVE + GINI
// ═══════════════════════════════════════════════════════════════

// Build Lorenz curve from marginal distribution
// Sort (a, mass) by wealth level, compute cumulative population share and wealth share
const lorenzData = computed(() => {
  const { aGrid } = vfiResult.value
  const marg = margDist.value

  // Shift wealth to be positive for Lorenz (add |min| if negative)
  const aMin = aGrid[0]
  const shift = aMin < 0 ? -aMin + 0.01 : 0
  const totalWealth = aGrid.reduce((s, a, i) => s + (a + shift) * marg[i], 0)

  if (totalWealth <= 0) return [{ popShare: 0, wealthShare: 0 }, { popShare: 1, wealthShare: 1 }]

  let cumPop = 0, cumWealth = 0
  const pts: Array<{ popShare: number; wealthShare: number }> = [{ popShare: 0, wealthShare: 0 }]

  // Already sorted by aGrid (ascending)
  for (let i = 0; i < N_A; i++) {
    cumPop    += marg[i]
    cumWealth += (aGrid[i] + shift) * marg[i]
    pts.push({ popShare: cumPop, wealthShare: cumWealth / totalWealth })
  }

  return pts
})

// Gini coefficient: 1 - 2 · ∫Lorenz(p)dp ≈ 1 - 2 · Σ trapezoid areas
const gini = computed(() => {
  const pts = lorenzData.value
  let area = 0
  for (let i = 1; i < pts.length; i++) {
    const dx = pts[i].popShare - pts[i - 1].popShare
    area += dx * (pts[i].wealthShare + pts[i - 1].wealthShare) / 2
  }
  return Math.max(0, Math.min(1, 1 - 2 * area))
})

// Complete markets benchmark: all wealth at same level → Gini = 0
// Lorenz chart
const lcW = 380, lcH = 300
const lcM = { top: 12, right: 14, bottom: 42, left: 54 }
const lcIW = lcW - lcM.left - lcM.right
const lcIH = lcH - lcM.top  - lcM.bottom

const lcXSc = d3.scaleLinear().domain([0, 1]).range([0, lcIW])
const lcYSc = d3.scaleLinear().domain([0, 1]).range([lcIH, 0])
const lcXTicks = lcXSc.ticks(5)
const lcYTicks = lcYSc.ticks(5)

type LcPt = { popShare: number; wealthShare: number }
const lcLineGen = d3.line<LcPt>()
const lorenzPath = computed(() =>
  lcLineGen
    .x(d => lcXSc(d.popShare))
    .y(d => lcYSc(d.wealthShare))(lorenzData.value) ?? ''
)
// 45° line = perfect equality
const equalityPath = `M${lcXSc(0)},${lcYSc(0)} L${lcXSc(1)},${lcYSc(1)}`

// Precautionary savings wedge: r_Aiyagari - r_complete_markets
// In complete markets, r = 1/β - 1 (steady state with no risk)
const rCompMkt = computed(() => 1 / beta.value - 1)
const precautWedge = computed(() => rCompMkt.value - r.value)

// Bottom 50% wealth share from Lorenz curve
const bottom50Share = computed(() => {
  const pts = lorenzData.value
  const p50 = pts.find(p => p.popShare >= 0.5)
  return p50 ? (p50.wealthShare * 100).toFixed(1) + '%' : 'n/a'
})

// Suppress unused warning for watch — used to force recomputation signal
watch([beta, r, sigma, yHi, pHH, aBorrow], () => { /* recompute via computed */ })

// ═══════════════════════════════════════════════════════════════
// SECTION 3: NONSTOCHASTIC SAVINGS WHEN β(1+r) < 1 (§18.4)
// CRRA u(c) = c^{1−σ}/(1−σ), constant labour income ws = 1.
// Euler (18.4.3): c_{t+1} = g c_t with g = [β(1+r)]^{1/σ} < 1 until the
// debt limit a_T = −φ binds; afterwards c_t = ℓ = ws − rφ (18.4.4).
// c_0 and T are pinned down by the present-value budget (18.4.5).
// ═══════════════════════════════════════════════════════════════

const dsBeta = ref(0.95)
const dsR = ref(0.02)
const dsSigma = ref(2)
const dsA0 = ref(5)
const dsPhi = ref(2)
const DS_WS = 1
const DS_H = 80

interface DetSavingsPath {
  g: number; ell: number; T: number; c0: number
  sumA: number; sumB: number   // Σ g^t (1+r)^{-(t+1)} and Σ (1+r)^{-(t+1)}, t = 0..T−1
  cPrevT: number               // c_{T−1}
  c: number[]; a: number[]
}

function detSavingsPath(beta: number, r: number, sig: number, a0: number, phi: number, ws: number, H: number): DetSavingsPath {
  const R = 1 + r
  const g = Math.pow(beta * R, 1 / sig)
  const ell = ws - r * phi
  let T = 0, c0 = ell, sumA = 0, sumB = 0, cPrevT = NaN
  if (a0 > -phi + 1e-12) {
    let A = 0, B = 0
    for (let k = 1; k <= 3000; k++) {
      A += Math.pow(g, k - 1) / Math.pow(R, k)
      B += 1 / Math.pow(R, k)
      const c = (a0 + ws * B + phi / Math.pow(R, k)) / A
      const cl = c * Math.pow(g, k - 1)
      // a_{T−1} > −φ ⇔ c_{T−1} > ℓ, and (18.4.2) at T−1 ⇔ c_{T−1} ≤ ℓ/g
      if (cl > ell - 1e-12 && cl <= ell / g + 1e-12) { T = k; c0 = c; sumA = A; sumB = B; cPrevT = cl; break }
    }
  }
  const c: number[] = []
  const a: number[] = [a0]
  for (let t = 0; t < H; t++) {
    const ct = t < T ? c0 * Math.pow(g, t) : ell
    c.push(ct)
    a.push(t + 1 >= T ? -phi : R * a[t] + ws - ct)
  }
  return { g, ell, T, c0, sumA, sumB, cPrevT, c, a }
}

const dsPath = computed(() => detSavingsPath(dsBeta.value, dsR.value, dsSigma.value, dsA0.value, dsPhi.value, DS_WS, DS_H))
// Benchmark β(1+r) = 1 at the same r: consumption constant at ws + r a_0, assets constant
const dsFlatC = computed(() => DS_WS + dsR.value * dsA0.value)

const dsConsSeries = computed((): PlotSeries[] => [
  { name: 'c_t  (β(1+r) < 1)', points: dsPath.value.c.map((v, t) => [t, v] as [number, number]), color: colors.accent, width: 2.4 },
  { name: 'β(1+r) = 1 benchmark', points: [[0, dsFlatC.value], [DS_H - 1, dsFlatC.value]], color: colors.muted, dashed: true },
])
const dsAssetSeries = computed((): PlotSeries[] => [
  { name: 'a_t', points: dsPath.value.a.map((v, t) => [t, v] as [number, number]), color: colors.cyan, width: 2.4 },
  { name: 'β(1+r) = 1 benchmark', points: [[0, dsA0.value], [DS_H, dsA0.value]], color: colors.muted, dashed: true },
])
const dsVlines = computed(() => (dsPath.value.T > 0 && dsPath.value.T <= DS_H ? [{ value: dsPath.value.T, label: 'T', color: colors.yellow }] : []))

// ═══════════════════════════════════════════════════════════════
// SECTION 4: AIYAGARI GENERAL EQUILIBRIUM  E a(r) = K(r)  (§18.6, 18.9, 18.15.1)
// Two-state symmetric income chain s ∈ {1−e, 1+e} (so N = E s = 1), CRRA σ,
// Cobb-Douglas firm (18.15.3a,b). Household problem solved by the endogenous
// grid method; stationary distribution by iterating λ forward (18.2.4) with
// mass split between neighbouring grid points. Debounced: ~50–100 ms per solve.
// ═══════════════════════════════════════════════════════════════

const geBeta = ref(0.96)
const geSigma = ref(2)
const geE = ref(0.4)
const geP = ref(0.9)
const geB = ref(0)
const GE_ALPHA = 0.36
const GE_DELTA = 0.08
const GE_NA = 90
const GE_AMAX = 100
const GE_XMAX = 25

const geDemandK = (r: number) => Math.pow(GE_ALPHA / (r + GE_DELTA), 1 / (1 - GE_ALPHA))   // N = 1
const geWage = (r: number) => (1 - GE_ALPHA) * Math.pow(geDemandK(r), GE_ALPHA)
// (18.5.4): φ = min{b, s̲ w / r}; for r ≤ 0 the natural limit is infinite, so φ = b
const gePhi = (r: number, w: number, e: number, b: number) => (r > 0 ? Math.min(b, (1 - e) * w / r) : b)

function geHousehold(r: number, w: number, beta: number, sig: number, e: number, p: number, phi: number): { Ea: number; top: number } {
  const NA = GE_NA, S0 = w * (1 - e), S1 = w * (1 + e), R = 1 + r
  const grid = new Float64Array(NA)
  for (let i = 0; i < NA; i++) { const x = i / (NA - 1); grid[i] = -phi + (GE_AMAX + phi) * x * x }
  const C0 = new Float64Array(NA), C1 = new Float64Array(NA)
  for (let i = 0; i < NA; i++) {
    C0[i] = Math.max(1e-3, r * grid[i] + S0 + 0.1 * (grid[i] + phi))
    C1[i] = Math.max(1e-3, r * grid[i] + S1 + 0.1 * (grid[i] + phi))
  }
  const eA = new Float64Array(NA), eC = new Float64Array(NA)
  const mu0 = new Float64Array(NA), mu1 = new Float64Array(NA)
  const N0 = new Float64Array(NA), N1 = new Float64Array(NA)
  for (let it = 0; it < 1500; it++) {
    for (let j = 0; j < NA; j++) { mu0[j] = Math.pow(C0[j], -sig); mu1[j] = Math.pow(C1[j], -sig) }
    let err = 0
    for (let s = 0; s < 2; s++) {
      const ps = s === 0 ? p : 1 - p                 // P(s' = lo | s)
      const Ss = s === 0 ? S0 : S1
      const out = s === 0 ? N0 : N1, old = s === 0 ? C0 : C1
      // Euler equation on the grid of a': c = [β(1+r) E u'(c')]^{-1/σ}
      for (let j = 0; j < NA; j++) {
        const c = Math.pow(beta * R * (ps * mu0[j] + (1 - ps) * mu1[j]), -1 / sig)
        eC[j] = c
        eA[j] = (c + grid[j] - Ss) / R
      }
      let k = 0
      for (let i = 0; i < NA; i++) {
        const a = grid[i]
        let c: number
        if (a <= eA[0]) c = R * a + Ss - grid[0]                   // borrowing limit binds
        else {
          while (k < NA - 2 && eA[k + 1] < a) k++
          c = eC[k] + (a - eA[k]) / (eA[k + 1] - eA[k]) * (eC[k + 1] - eC[k])
        }
        out[i] = c
        const d = Math.abs(c - old[i]); if (d > err) err = d
      }
    }
    C0.set(N0); C1.set(N1)
    if (err < 1e-6) break
  }
  // Stationary distribution (18.2.4)
  const L = new Int32Array(2 * NA), W = new Float64Array(2 * NA)
  for (let s = 0; s < 2; s++) for (let i = 0; i < NA; i++) {
    const C = s ? C1 : C0
    let ap = R * grid[i] + (s ? S1 : S0) - C[i]
    ap = Math.min(Math.max(ap, grid[0]), grid[NA - 1])
    let lo = 0, hi = NA - 1
    while (hi - lo > 1) { const m = (lo + hi) >> 1; if (grid[m] <= ap) lo = m; else hi = m }
    L[s * NA + i] = lo
    W[s * NA + i] = (grid[lo + 1] - ap) / (grid[lo + 1] - grid[lo])
  }
  let lam = new Float64Array(2 * NA).fill(0.5 / NA), nxt = new Float64Array(2 * NA)
  for (let it = 0; it < 4000; it++) {
    nxt.fill(0)
    for (let s = 0; s < 2; s++) {
      const ps = s === 0 ? p : 1 - p
      for (let i = 0; i < NA; i++) {
        const m = lam[s * NA + i]; if (m === 0) continue
        const l = L[s * NA + i], q = W[s * NA + i], toLo = m * ps, toHi = m * (1 - ps)
        nxt[l] += toLo * q; nxt[l + 1] += toLo * (1 - q)
        nxt[NA + l] += toHi * q; nxt[NA + l + 1] += toHi * (1 - q)
      }
    }
    let d = 0
    for (let k = 0; k < 2 * NA; k++) { const x = Math.abs(nxt[k] - lam[k]); if (x > d) d = x }
    const tmp = lam; lam = nxt; nxt = tmp
    if (d < 1e-9) break
  }
  let Ea = 0
  for (let i = 0; i < NA; i++) Ea += (lam[i] + lam[NA + i]) * grid[i]
  return { Ea, top: lam[NA - 1] + lam[2 * NA - 1] }
}

interface GeResult {
  supply: [number, number][]; demand: [number, number][]
  table: { r: number; Ea: number; K: number }[]
  rStar: number | null; kStar: number; wStar: number; phiStar: number
  rho: number; k0: number; rLo: number
}

function solveAiyagariGE(beta: number, sig: number, e: number, p: number, b: number): GeResult {
  const rho = 1 / beta - 1
  const rLo = -0.01, rHi = rho - 0.0003
  // Truncation at the top of the asset grid only ever understates E a(r); it happens when E a(r) is
  // diverging as r → ρ, so a truncated point is treated as excess supply but is not plotted.
  const excess = (r: number) => {
    const w = geWage(r)
    const o = geHousehold(r, w, beta, sig, e, p, gePhi(r, w, e, b))
    const K = geDemandK(r)
    return { Ea: o.Ea, K, ok: o.top < 1e-4, pos: o.top >= 1e-4 || o.Ea > K }
  }
  const table: { r: number; Ea: number; K: number }[] = []
  const NR = 11
  let rStar: number | null = null
  let prev: { r: number; pos: boolean } | null = null
  let after = 0
  for (let k = 0; k < NR; k++) {
    const x = k / (NR - 1)
    const r = rHi - (rHi - rLo) * (1 - x) * (1 - x)     // denser near ρ, where E a(r) bends up
    const o = excess(r)
    if (o.ok) table.push({ r, Ea: o.Ea, K: o.K })
    if (rStar === null && prev && !prev.pos && o.pos) {
      let lo = prev.r, hi = r
      for (let it = 0; it < 7; it++) {
        const mid = 0.5 * (lo + hi)
        if (excess(mid).pos) hi = mid; else lo = mid
      }
      rStar = 0.5 * (lo + hi)
    }
    // Past the crossing, keep a few points to draw E a(r) bending up toward ρ, then stop
    if (rStar !== null && (!o.ok || o.Ea > GE_XMAX || ++after >= 3)) break
    prev = { r, pos: o.pos }
  }
  const demand: [number, number][] = []
  for (let i = 0; i <= 60; i++) {
    const r = rLo + (rho + 0.004 - rLo) * i / 60
    demand.push([geDemandK(r), r])
  }
  const kStar = rStar === null ? NaN : geDemandK(rStar)
  const wStar = rStar === null ? NaN : geWage(rStar)
  return {
    supply: table.filter((t) => t.Ea <= GE_XMAX).map((t) => [t.Ea, t.r] as [number, number]),
    demand: demand.filter(([K]) => K <= GE_XMAX),
    table, rStar, kStar, wStar,
    phiStar: rStar === null ? NaN : gePhi(rStar, wStar, e, b),
    rho, k0: geDemandK(rho), rLo,
  }
}

const geRes = shallowRef<GeResult | null>(null)
let geTimer: ReturnType<typeof setTimeout> | null = null
function scheduleGE(delay: number) {
  if (geTimer) clearTimeout(geTimer)
  geTimer = setTimeout(() => {
    geRes.value = solveAiyagariGE(geBeta.value, geSigma.value, geE.value, geP.value, geB.value)
    geTimer = null
  }, delay)
}
scheduleGE(0)
watch([geBeta, geSigma, geE, geP, geB], () => scheduleGE(150))
onBeforeUnmount(() => { if (geTimer) clearTimeout(geTimer) })

const geSeries = computed((): PlotSeries[] => {
  const g = geRes.value
  if (!g) return []
  return [
    { name: 'E a(r)  household supply', points: g.supply, color: colors.cyan, width: 2.4 },
    { name: 'K(r)  firm demand', points: g.demand, color: colors.accent, width: 2.4 },
  ]
})
const geMarkers = computed((): PlotMarker[] => {
  const g = geRes.value
  if (!g) return []
  const out: PlotMarker[] = [{ x: g.k0, y: g.rho, label: 'K₀ (complete mkts)', color: colors.muted, r: 4.5 }]
  if (g.rStar !== null) out.push({ x: g.kStar, y: g.rStar, label: 'r*, K*', color: colors.yellow, r: 6 })
  return out
})
const geXDomain = computed((): [number, number] => {
  const g = geRes.value
  const xmin = g && g.supply.length ? Math.min(0, ...g.supply.map((p) => p[0])) : 0
  return [xmin, GE_XMAX]
})

// ── Worked example 1: the deterministic path, step by step
const dsSteps = computed((): ExampleStep[] => {
  const o = dsPath.value
  const r = dsR.value, phi = dsPhi.value, b = dsBeta.value, sg = dsSigma.value, a0 = dsA0.value
  const steps: ExampleStep[] = [
    { title: 'Long-run consumption (18.4.4)', text: 'Once the household is stuck at the limit it pays interest on the maximal debt forever:', latex: `\\ell = ws - r\\phi = 1 - ${fmt(r, 3)}\\times ${fmt(phi, 2)} = ${fmt(o.ell, 4)}`, result: `\\ell = ${fmt(o.ell, 4)}` },
    { title: 'Feasibility of the limit (18.4.6)', text: `Nonnegative consumption at the limit requires $\\phi \\le ws/r = ${fmt(1 / r, 2)}$. With $\\phi = ${fmt(phi, 2)}$ the condition holds.` },
    { title: 'Euler equation (18.4.3)', text: 'While the limit is slack, $u\'(c) = c^{-\\sigma}$ turns (18.4.3) into constant geometric decline:', latex: `c_{t+1} = [\\beta(1+r)]^{1/\\sigma} c_t = (${fmt(b, 3)}\\times ${fmt(1 + r, 3)})^{1/${fmt(sg, 1)}}\\,c_t = ${fmt(o.g, 5)}\\,c_t` },
  ]
  if (o.T === 0) {
    steps.push({ title: 'Already at the limit', text: `Initial assets $a_0 = ${fmt(a0, 2)}$ equal $-\\phi$, so $T = 0$ and $c_t = \\ell$ from the start.` })
    return steps
  }
  steps.push(
    { title: 'Date the limit binds', text: `Let $T$ be the first date with $a_T = -\\phi$. Then $a_{T-1} > -\\phi$ means $c_{T-1} > \\ell$, and (18.4.2) at $T-1$ means $c_{T-1}^{-\\sigma} \\ge \\beta(1+r)\\ell^{-\\sigma}$, i.e. $c_{T-1} \\le \\ell/g = ${fmt(o.ell / o.g, 4)}$.` },
    { title: 'Present-value budget (18.4.5)', text: `With $c_t = c_0 g^t$ for $t < T$ and $a_T = -\\phi$, (18.4.5) gives $c_0$ for each candidate $T$. Trying $T = 1, 2, \\dots$, the first one that satisfies the previous step is $T = ${o.T}$:`, latex: `c_0 = \\frac{a_0 + ws\\sum_{t=0}^{T-1}(1+r)^{-(t+1)} + \\phi(1+r)^{-T}}{\\sum_{t=0}^{T-1} g^t(1+r)^{-(t+1)}} = \\frac{${fmt(a0, 2)} + ${fmt(o.sumB, 4)} + ${fmt(phi * Math.pow(1 + r, -o.T), 4)}}{${fmt(o.sumA, 4)}}`, result: `c_0 = ${fmt(o.c0, 4)},\\quad c_{T-1} = ${fmt(o.cPrevT, 4)} \\in (${fmt(o.ell, 4)},\\,${fmt(o.ell / o.g, 4)}]` },
    { title: 'Interpretation', text: `Consumption falls from $${fmt(o.c0, 3)}$ to $\\ell = ${fmt(o.ell, 3)}$ over ${o.T} periods, and assets run down from $${fmt(a0, 2)}$ to $-\\phi = ${fmt(-phi, 2)}$. With $\\beta(1+r) = 1$ the household would instead consume $ws + ra_0 = ${fmt(dsFlatC.value, 3)}$ forever and keep $a_0$.` },
  )
  return steps
})

// ── Worked example 2: reading off the Aiyagari equilibrium
const geSteps = computed((): ExampleStep[] => {
  const g = geRes.value
  if (!g) return [{ title: 'Computing', text: 'The equilibrium is being computed.' }]
  const steps: ExampleStep[] = [
    { title: 'Complete-markets benchmark (18.8.1)', text: 'With full insurance the stationary optimum sets the net marginal product of capital equal to the discount rate $\\rho = 1/\\beta - 1$:', latex: `\\rho = ${fmt(g.rho, 4)},\\qquad K_0 = \\left(\\frac{\\alpha}{\\rho+\\delta}\\right)^{1/(1-\\alpha)} = \\left(\\frac{0.36}{${fmt(g.rho + GE_DELTA, 4)}}\\right)^{1/0.64} = ${fmt(g.k0, 3)}` },
    { title: 'Demand for capital (18.15.3a)', text: 'Firms rent capital until $\\alpha (K/N)^{\\alpha-1} - \\delta = r$. With $N = 1$:', latex: 'K(r) = \\left(\\frac{\\alpha}{r+\\delta}\\right)^{1/(1-\\alpha)},\\qquad w(r) = (1-\\alpha)K(r)^{\\alpha}' },
  ]
  const tb = g.table
  const brk = g.rStar === null ? -1 : tb.findIndex((t, i) => i + 1 < tb.length && t.r <= (g.rStar as number) && tb[i + 1].r > (g.rStar as number))
  if (brk >= 0) {
    const t0 = tb[brk], t1 = tb[brk + 1]
    steps.push({ title: 'Supply of capital', text: 'For each $r$ the household problem is solved and the stationary distribution is iterated to convergence. Two grid points bracket the crossing:', latex: `r = ${fmt(t0.r, 4)}:\\; E a = ${fmt(t0.Ea, 3)} < K = ${fmt(t0.K, 3)} \\qquad r = ${fmt(t1.r, 4)}:\\; E a = ${fmt(t1.Ea, 3)} > K = ${fmt(t1.K, 3)}` })
  }
  if (g.rStar === null) {
    steps.push({ title: 'No crossing found', text: 'On the grid of interest rates used here the supply curve did not cross the demand curve. Try a smaller income risk or a larger $\\beta$.' })
    return steps
  }
  steps.push(
    { title: 'Market clearing (18.9.1)', text: 'Bisection on $E a(r) - K(r)$ inside the bracket gives', latex: `r^* = ${fmt(g.rStar, 4)},\\quad K^* = ${fmt(g.kStar, 3)},\\quad w^* = ${fmt(g.wStar, 3)},\\quad \\phi = \\min\\{b,\\,\\underline{s}w^*/r^*\\} = ${fmt(g.phiStar, 3)}`, result: `r^* = ${fmt(g.rStar * 100, 2)}\\%\\; < \\;\\rho = ${fmt(g.rho * 100, 2)}\\%` },
    { title: 'Precautionary capital', text: `Uninsured risk makes households hold $K^*/K_0 - 1 = ${fmt((g.kStar / g.k0 - 1) * 100, 1)}\\%$ more capital than the complete-markets optimum, and the interest rate is ${fmt((g.rho - g.rStar) * 100, 2)} percentage points lower.` },
  )
  return steps
})
</script>

<template>
  <div class="chapter-page">
    <header class="ch-header">
      <div class="ch-num mono">Chapter 18</div>
      <h1 class="ch-title">Incomplete Markets (Aiyagari)</h1>
      <p class="ch-subtitle">Buffer-stock saving, stationary wealth distribution, Lorenz curve, Gini</p>
    </header>

    <ChapterIntro
      overview="Chapter 18 studies general equilibrium with incomplete asset markets. When agents cannot fully insure against idiosyncratic risk, prices and allocations differ systematically from the Arrow-Debreu benchmark. The chapter covers the Bewley-Aiyagari model (incomplete markets with capital), constrained efficiency, and the welfare costs of market incompleteness."
      :keyIdeas="[
        'Aiyagari (1994) equilibrium: the interest rate r is endogenously lower than the discount rate ρ in the incomplete markets steady state. Precautionary saving creates excess capital demand, pushing r down — sometimes dramatically below the complete-markets rate.',
        'Constrained inefficiency: with incomplete markets, the competitive equilibrium is generally not constrained Pareto efficient. The government can, in principle, improve welfare with asset market interventions even when it faces the same information and market frictions.',
        'Huggett (1993) pure exchange version: agents trade a single bond in zero net supply. The equilibrium interest rate adjusts to clear the bond market. Lower r forces agents to self-insure more with precautionary saving — the model endogenizes the precautionary premium.',
        'Welfare costs of incompleteness: the consumption equivalent welfare loss from missing insurance markets is typically small (Lucas 1987 estimates 0.1% of consumption) for aggregate risk, but much larger for idiosyncratic risk where consumption volatility is high.'
      ]"
    />

    <!-- ═══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: AIYAGARI EQUILIBRIUM -->
    <!-- ═══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">
        Aiyagari Equilibrium: Policy Functions &amp; Distribution
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        Households face idiosyncratic income risk y_t ∈ {y_lo, y_hi} and cannot insure against it.
        They self-insure by accumulating precautionary savings. Value function iteration yields policy
        a'(a, y); the stationary distribution μ(a, y) aggregates to capital K = ∫ a dμ.
        Buffer-stock target: where policy crosses the 45° line under low income.
      </p>

      <div class="eq-row">
        <EquationCard
          :latex="'V(a,y) = \\max_{a\'\\geq\\underline{a}}\\left\\{u(c) + \\beta\\sum_{y\'}\\Pi(y,y\')\\,V(a\',y\')\\right\\}'"
          label="Bellman equation"
          description="c = (1+r)a + y − a' ≥ 0; borrowing limit a' ≥ ā"
          purpose="The individual optimization problem in the Aiyagari model: choose saving a' to maximize utility plus continuation value."
          intuition="This is essentially Ch17's Bellman but in general equilibrium: r and w are now endogenous prices determined by aggregate capital K = ∫a dμ. The key difference from complete markets is that there is no insurance against idiosyncratic income shocks s_t."
          notation="V(a,y) — value function; a' — next-period assets; ā — borrowing floor; u(c) — period utility; β — discount factor; Π(y,y') — income transition; r,w — equilibrium interest rate and wage"
        />
        <EquationCard
          :latex="'K = \\int a\\,d\\mu(a,y), \\quad r = f\'(K) - \\delta'"
          label="Aiyagari equilibrium"
          :color="colors.yellow"
          :highlight="true"
          description="Aggregate K clears capital market; partial equilibrium here: r exogenous"
          purpose="Defines the general equilibrium: aggregate capital equals the mean of the stationary wealth distribution, and prices clear markets."
          intuition="In complete markets, r = 1/β - 1. With incomplete markets and precautionary saving, households want to save more — excess demand for assets drives r down below 1/β - 1. The equilibrium r* is determined by the fixed-point condition K = ∫a dμ."
          notation="K — aggregate capital; μ(a,y) — stationary wealth distribution; r = f'(K) - δ — equilibrium interest rate; f'(K) — marginal product of capital; δ — depreciation"
        />
        <EquationCard
          :latex="'r^{\\text{CM}} = \\frac{1}{\\beta}-1 > r^{\\text{Aiyagari}}'"
          label="Precautionary savings wedge"
          :color="colors.cyan"
          description="Uninsured risk → over-saving → lower equilibrium r"
          purpose="Shows that the incomplete-markets interest rate lies strictly below the complete-markets rate — the 'precautionary wedge.'"
          intuition="At r^CM = 1/β - 1, agents have zero net saving in the complete-markets model. But with uninsurable risk, they want positive precautionary savings even at that rate. The market must lower r to clear — the lower r^ is the hallmark of Aiyagari equilibrium."
          notation="r^CM — complete markets interest rate; r^Aiyagari — incomplete markets equilibrium rate; β — discount factor"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          latex="c_t + a_{t+1} = (1+r)\,a_t + w\,s_t"
          label="18.2.2 — Budget constraint"
          tag="18.2.2"
          description="Household budget: consumption plus next-period assets equals wealth plus labor income"
          :color="colors.cyan"
          purpose="The household's flow budget constraint in the Aiyagari model with labor income."
          intuition="Labor income w·s_t varies with idiosyncratic productivity s_t while the interest rate r is aggregate. Because s_t is not insurable, this equation directly links consumption to individual luck — the fundamental source of wealth inequality in the model."
          notation="c_t — consumption; a_{t+1} — next-period assets; r — interest rate; a_t — current assets; w — wage rate; s_t — idiosyncratic productivity"
        />
        <EquationCard
          latex="\lambda_{t+1}(a',s') = \sum_s \sum_{\{a:\,a'=g(a,s)\}} \lambda_t(a,s)\,\mathcal{P}(s,s')"
          label="18.2.4 — Distribution dynamics"
          tag="18.2.4"
          description="Law of motion for the joint wealth-employment distribution; fixed point = stationary distribution"
          :color="colors.yellow"
          :highlight="true"
          purpose="Describes how the cross-sectional distribution of assets and income evolves over time."
          intuition="The distribution λ_{t+1} is a linear mapping of λ_t via the optimal policy g(a,s) and the Markov transition 𝒫(s,s'). In steady state, λ_t = λ_{t+1} — the distribution is invariant. This fixed-point equation characterizes the stationary wealth distribution."
          notation="λ_t(a,s) — cross-sectional density; g(a,s) — optimal saving policy; 𝒫(s,s') — income transition; a' — next-period assets; s' — next income state"
        />
        <EquationCard
          latex="u'(c_t) \geq \beta(1+r)\,E_t u'(c_{t+1}), \quad = \text{ if } a_{t+1} > \underline{a}"
          label="18.4.2 — Euler with constraint"
          tag="18.4.2"
          description="Nonstochastic-income Euler inequality: holds with equality unless the borrowing limit a_{t+1} = −φ binds"
          :color="colors.magenta"
          purpose="First-order condition for saving under a borrowing limit: an equality when the household holds assets above the limit, an inequality when it is pinned at the limit."
          intuition="With β(1+r) < 1 the household is impatient relative to the market return, so absent risk consumption declines over time until it hits the borrowing limit and stays there. Income risk adds a precautionary motive that keeps assets off the limit most of the time. In the policy-function chart, the region where a' sits flat at the floor is where this condition holds with strict inequality — tightening \underline{a} enlarges that region and increases bunching at the constraint."
          notation="u'(c_t) — marginal utility of consumption; β — discount factor; r — net interest rate; E_t — conditional expectation; c_{t+1} — next-period consumption; a_{t+1} — assets carried into t+1; \underline{a} — borrowing limit (−φ in the book)"
        />
        <EquationCard
          latex="w = \frac{\partial F(K,N)}{\partial N}, \quad r = \frac{\partial F(K,N)}{\partial K} - \delta"
          label="18.2.5 — Factor prices"
          tag="18.2.5"
          description="Aiyagari equilibrium: factor prices from aggregate production function F(K,N)"
          purpose="Condition (a) of a stationary Aiyagari equilibrium: competitive firms pay labour and capital their marginal products, linking household prices to aggregate capital."
          intuition="Households take w and r as given when solving their savings problem; the firm side closes the model by pricing factors off the aggregate stock K = ∫a dλ. More precautionary saving raises K, which lowers the marginal product of capital and hence r and raises w. Equilibrium is the r at which the capital households want to hold equals the capital firms demand at that r."
          notation="w — wage rate; r — net interest (rental rate less depreciation); F(K,N) — aggregate production function; K — aggregate capital; N — aggregate effective labour; δ — depreciation rate"
        />
      </div>

      <div class="slider-grid">
        <SliderControl v-model="beta"    :min="0.88" :max="0.99" :step="0.005" label="\beta" />
        <SliderControl v-model="r"       :min="0.01" :max="0.08" :step="0.005" label="r \text{ (interest rate)}" />
        <SliderControl v-model="sigma"   :min="0.5"  :max="5.0"  :step="0.1"   label="\sigma \text{ (CRRA)}" />
        <SliderControl v-model="yHi"     :min="1.1"  :max="2.5"  :step="0.05"  label="y_H \text{ (income variance)}" />
        <SliderControl v-model="pHH"     :min="0.50" :max="0.98" :step="0.01"  label="P(H|H) \text{ (persistence)}" />
        <SliderControl v-model="aBorrow" :min="-1.5" :max="0.0"  :step="0.05"  label="\underline{a} \text{ (borrow limit)}" />
      </div>

      <div class="chart-row">
        <!-- Policy function chart -->
        <div class="chart-panel">
          <div class="chart-title">Savings policy a'(a,y) vs 45° line</div>
          <svg viewBox="0 0 400 280" style="width:100%; height:auto">
            <g :transform="`translate(${pfM.left},${pfM.top})`">
              <line v-for="t in pfXTicks" :key="`pfxg${t}`"
                :x1="pfXSc(t)" :x2="pfXSc(t)" y1="0" :y2="pfIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in pfYTicks" :key="`pfyg${t}`"
                x1="0" :x2="pfIW" :y1="pfYSc(t)" :y2="pfYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- 45° line -->
              <path :d="fortyFivePath" fill="none" stroke="var(--muted)"
                stroke-width="1.5" stroke-dasharray="5,4" opacity="0.6" />

              <!-- Policy functions -->
              <path :d="polLoPath" fill="none" :stroke="colors.accent" stroke-width="2.5" />
              <path :d="polHiPath" fill="none" :stroke="colors.cyan"   stroke-width="2.5" />

              <!-- Buffer-stock target marker -->
              <line :x1="pfXSc(bufferTarget)" :x2="pfXSc(bufferTarget)" y1="0" :y2="pfIH"
                :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />
              <text :x="pfXSc(bufferTarget)+3" y="12" font-size="9" :fill="colors.yellow">
                a*={{ bufferTarget.toFixed(2) }}
              </text>

              <g :transform="`translate(0,${pfIH})`">
                <line x1="0" :x2="pfIW" stroke="var(--border)" />
                <text v-for="t in pfXTicks" :key="`pfxt${t}`"
                  :x="pfXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="pfIW/2" y="32" text-anchor="middle" font-size="10" fill="var(--muted)">current assets a</text>
              </g>
              <g>
                <line x1="0" x2="0" y1="0" :y2="pfIH" stroke="var(--border)" />
                <text v-for="t in pfYTicks" :key="`pfyt${t}`"
                  x="-6" :y="pfYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text x="-40" :y="pfIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-40,${pfIH/2})`">next period a'</text>
              </g>

              <!-- Legend -->
              <g :transform="`translate(${pfIW - 104}, 4)`">
                <rect width="104" height="42" fill="var(--panel)" rx="3" opacity="0.92" />
                <line x1="6" y1="12" x2="22" y2="12" :stroke="colors.accent" stroke-width="2" />
                <text x="26" y="15" font-size="9" fill="var(--muted)">y = y_lo={{ yLo.toFixed(2) }}</text>
                <line x1="6" y1="28" x2="22" y2="28" :stroke="colors.cyan" stroke-width="2" />
                <text x="26" y="31" font-size="9" fill="var(--muted)">y = y_hi={{ yHi.toFixed(2) }}</text>
              </g>
            </g>
          </svg>
          <p class="chart-note">
            Red line (low income) crosses 45° at buffer-stock target a* ≈ {{ bufferTarget.toFixed(2) }}.
            High-income agents (cyan) dissave more aggressively below a*.
            Tighten borrowing limit ā to see kink and bunching at constraint.
          </p>
        </div>

        <!-- Wealth distribution -->
        <div class="chart-panel">
          <div class="chart-title">Stationary wealth distribution μ(a) — marginal over income states</div>
          <svg viewBox="0 0 400 220" style="width:100%; height:auto">
            <g :transform="`translate(${dhM.left},${dhM.top})`">
              <line v-for="t in dhXTicks" :key="`dhxg${t}`"
                :x1="dhXSc(t)" :x2="dhXSc(t)" y1="0" :y2="dhIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in dhYTicks" :key="`dhyg${t}`"
                x1="0" :x2="dhIW" :y1="dhYSc(t)" :y2="dhYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- Bars -->
              <rect
                v-for="(mass, i) in margDist"
                :key="`bar${i}`"
                :x="dhXSc(vfiResult.aGrid[i]) - barW/2"
                :y="dhYSc(mass)"
                :width="Math.max(1, barW - 1)"
                :height="dhIH - dhYSc(mass)"
                :fill="colors.cyan"
                opacity="0.7"
              />

              <!-- Buffer-stock marker -->
              <line :x1="dhXSc(bufferTarget)" :x2="dhXSc(bufferTarget)" y1="0" :y2="dhIH"
                :stroke="colors.yellow" stroke-width="1.5" stroke-dasharray="4,3" opacity="0.8" />

              <g :transform="`translate(0,${dhIH})`">
                <line x1="0" :x2="dhIW" stroke="var(--border)" />
                <text v-for="t in dhXTicks" :key="`dhxt${t}`"
                  :x="dhXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="dhIW/2" y="32" text-anchor="middle" font-size="10" fill="var(--muted)">wealth a</text>
              </g>
              <g>
                <line x1="0" x2="0" y1="0" :y2="dhIH" stroke="var(--border)" />
                <text v-for="t in dhYTicks" :key="`dhyt${t}`"
                  x="-6" :y="dhYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(3) }}</text>
                <text x="-40" :y="dhIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-40,${dhIH/2})`">mass μ(a)</text>
              </g>
            </g>
          </svg>
          <p class="chart-note">
            Mass concentrates near the buffer-stock target. Fat right tail emerges with
            high income persistence (high pHH). Yellow line = target a*.
          </p>
        </div>
      </div>

      <!-- Aggregate stats -->
      <div class="stats-grid-4">
        <div class="stat-card">
          <div class="stat-label">Aggregate K = ∫a dμ</div>
          <div class="stat-val" :style="{ color: colors.cyan }">{{ aggK.toFixed(3) }}</div>
        </div>
        <div class="stat-card">
          <div class="stat-label">Buffer-stock target a*</div>
          <div class="stat-val" :style="{ color: colors.yellow }">{{ bufferTarget.toFixed(3) }}</div>
        </div>
        <div class="stat-card">
          <div class="stat-label">y_lo (low income)</div>
          <div class="stat-val" :style="{ color: colors.accent }">{{ yLo.toFixed(2) }}</div>
        </div>
        <div class="stat-card">
          <div class="stat-label">y_hi (high income)</div>
          <div class="stat-val" :style="{ color: colors.magenta }">{{ yHi.toFixed(2) }}</div>
        </div>
      </div>
    </section>

    <!-- ═══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: WEALTH INEQUALITY -->
    <!-- ═══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Wealth Inequality: Lorenz Curve &amp; Gini</h2>
      <p class="section-desc">
        The stationary distribution induces wealth inequality even though agents are ex-ante identical.
        The Lorenz curve lies below the 45° equality line; the Gini coefficient measures the area
        between them. Incomplete markets generate endogenous inequality via luck in the income process.
        The precautionary savings wedge r_CM − r_Aiyagari measures aggregate over-saving relative to
        the complete-markets benchmark.
      </p>

      <div class="eq-row">
        <EquationCard
          :latex="'G = 1 - 2\\int_0^1 L(p)\\,dp \\approx 1 - 2\\sum_i \\Delta p_i \\cdot \\frac{L_i + L_{i-1}}{2}'"
          label="Gini coefficient"
          description="0 = perfect equality, 1 = one agent owns everything"
          purpose="Summarises the inequality of the stationary wealth distribution in one number, computed from the Lorenz curve by the trapezoid rule."
          intuition="The Lorenz curve L(p) gives the wealth share of the poorest fraction p of households; under perfect equality L(p) = p and its integral is ½, so G = 0. The further the curve sags below the 45° line, the smaller the area under it and the larger G. In the Aiyagari model inequality comes purely from luck: larger income dispersion (y_hi) or more persistent shocks (pHH) spread out wealth and raise the Gini."
          notation="G — Gini coefficient; L(p) — Lorenz curve: share of wealth held by the poorest fraction p; p — cumulative population share; \Delta p_i — population share of bin i; L_i — cumulative wealth share up to bin i"
        />
        <EquationCard
          :latex="'r^{\\text{CM}} - r^{\\text{Ai}} = \\underbrace{\\tfrac{1}{\\beta}-1}_{\\text{no risk}} - r > 0'"
          label="Precautionary savings wedge"
          :color="colors.magenta"
          :highlight="true"
          description="Uninsured risk lowers equilibrium r below complete-markets benchmark"
          purpose="Measures the gap between the complete-markets interest rate (the rate of time preference) and the incomplete-markets rate — the size of aggregate precautionary over-saving."
          intuition="Without risk, steady-state asset demand is determinate only at r = ρ = 1/β − 1; with uninsurable income risk, asset demand explodes as r approaches ρ, so markets must clear at r < ρ. The wedge therefore grows with the amount of uninsurable risk and with risk aversion σ, and falls as borrowing limits loosen. In the panel, r is a slider, so the stat shown is simply 1/β − 1 − r for the chosen values."
          notation="r^{\text{CM}} — complete-markets interest rate; r^{\text{Ai}} — Aiyagari (incomplete-markets) interest rate; β — discount factor; r — interest rate in the simulation"
        />
      </div>

      <div class="eq-grid">
        <EquationCard
          latex="a_t \geq -\frac{\underline{s}\,w}{r}"
          label="18.5.2 — Natural debt limit"
          tag="18.5.2"
          description="Natural borrowing limit: cannot borrow more than PV of minimum future income"
          :color="colors.cyan"
          purpose="Derives the loosest borrowing limit consistent with repaying debt for sure, by requiring the present-value budget to hold almost surely with c_t ≥ 0."
          intuition="If the household must be able to repay along every income path, the worst path — the lowest employment state forever — sets the limit: the perpetuity value s̲w/r of minimum labour income. Because the bound is computed for the worst case rather than in expectation, debt is risk-free. A higher r shrinks the PV of future income and tightens the natural limit; if s̲ = 0 the household cannot borrow at all."
          notation="a_t — assets held at t (negative = debt); \underline{s} — lowest labour endowment (employment) state; w — wage rate; r — net interest rate"
        />
        <EquationCard
          latex="v(z_t, s_t) = \max_{\hat{a}_{t+1}\geq 0}\left\{u(z_t - \hat{a}_{t+1}) + \beta\,E\,v(z_{t+1}, s_{t+1})\right\}"
          label="18.5.6 — Aiyagari Bellman"
          tag="18.5.6"
          description="Single-state-variable formulation: z_t = ws_t + (1+r)a_t + φ (disposable resources incl. borrowing capacity) captures all relevant info when s is i.i.d."
          :color="colors.yellow"
          purpose="Recasts the household problem in terms of disposable resources z_t and shifted assets â_{t+1} = a_{t+1} + φ ≥ 0, so the borrowing constraint becomes a simple nonnegativity constraint."
          intuition="Cash-on-hand z_t bundles current labour income, gross asset income and borrowing capacity, so it is all the household needs to know about its budget. With i.i.d. shocks s_t has no predictive value and drops out — the value and policy functions depend on z_t alone. Shifting by φ means any debt limit, natural or ad hoc, is handled the same way, and the kink in the policy function occurs where â_{t+1} = 0."
          notation="v(z_t,s_t) — value function; z_t — disposable resources (cash-on-hand); s_t — employment/endowment state; \hat{a}_{t+1} — assets plus borrowing capacity, a_{t+1} + φ; u — period utility; β — discount factor; E — expectation over s_{t+1}"
        />
        <EquationCard
          latex="\phi = \min\!\left\{b,\,\frac{\underline{s}\,w}{r}\right\}"
          label="18.5.4 — Ad hoc debt limit"
          tag="18.5.4"
          description="Aiyagari: tighter of exogenous limit b and natural borrowing constraint"
          :color="colors.magenta"
          purpose="Specifies the borrowing limit a_t ≥ −φ that Aiyagari imposes: the tighter of an arbitrary ad hoc limit b and the natural debt limit."
          intuition="The natural limit only guarantees repayment; actual credit markets may lend much less, which b captures. A smaller φ forces households to hold more of their buffer as positive assets, which raises precautionary saving, raises aggregate K and lowers r. With b below s̲w/r the ad hoc limit binds and the natural limit is irrelevant — the case the borrow-limit slider explores."
          notation="φ — maximum debt allowed (borrowing limit a_t ≥ −φ); b — ad hoc debt limit parameter; \underline{s} — lowest employment state; w — wage rate; r — net interest rate"
        />
      </div>

      <div class="chart-row">
        <!-- Lorenz curve -->
        <div class="chart-panel">
          <div class="chart-title">Lorenz curve — incomplete markets (cyan) vs perfect equality (dashed)</div>
          <svg viewBox="0 0 380 300" style="width:100%; height:auto">
            <g :transform="`translate(${lcM.left},${lcM.top})`">
              <line v-for="t in lcXTicks" :key="`lcxg${t}`"
                :x1="lcXSc(t)" :x2="lcXSc(t)" y1="0" :y2="lcIH"
                stroke="var(--border)" stroke-width="1" />
              <line v-for="t in lcYTicks" :key="`lcyg${t}`"
                x1="0" :x2="lcIW" :y1="lcYSc(t)" :y2="lcYSc(t)"
                stroke="var(--border)" stroke-width="1" />

              <!-- Shaded Gini area -->
              <path
                :d="lorenzPath + ` L${lcXSc(1)},${lcYSc(0)} L${lcXSc(0)},${lcYSc(0)} Z`"
                :fill="colors.cyan" opacity="0.08"
              />
              <path
                :d="`M${lcXSc(0)},${lcYSc(0)} L${lcXSc(1)},${lcYSc(1)} L${lcXSc(1)},${lcYSc(0)} Z`"
                fill="var(--text)" opacity="0.04"
              />

              <!-- Perfect equality line -->
              <path :d="equalityPath" fill="none" stroke="var(--muted)"
                stroke-width="1.5" stroke-dasharray="5,4" opacity="0.6" />

              <!-- Lorenz curve -->
              <path :d="lorenzPath" fill="none" :stroke="colors.cyan" stroke-width="2.5" />

              <!-- Gini annotation -->
              <text :x="lcIW * 0.35" :y="lcIH * 0.55" text-anchor="middle"
                font-size="11" :fill="colors.yellow" font-weight="700">
                Gini = {{ gini.toFixed(3) }}
              </text>

              <g :transform="`translate(0,${lcIH})`">
                <line x1="0" :x2="lcIW" stroke="var(--border)" />
                <text v-for="t in lcXTicks" :key="`lcxt${t}`"
                  :x="lcXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text :x="lcIW/2" y="32" text-anchor="middle" font-size="10" fill="var(--muted)">population share</text>
              </g>
              <g>
                <line x1="0" x2="0" y1="0" :y2="lcIH" stroke="var(--border)" />
                <text v-for="t in lcYTicks" :key="`lcyt${t}`"
                  x="-6" :y="lcYSc(t)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ t.toFixed(1) }}</text>
                <text x="-42" :y="lcIH/2" text-anchor="middle" font-size="10" fill="var(--muted)"
                  :transform="`rotate(-90,-42,${lcIH/2})`">wealth share</text>
              </g>
            </g>
          </svg>
          <p class="chart-note">
            Cyan curve = Lorenz under incomplete markets. Shaded region between Lorenz and 45° line
            equals Gini/2. Higher income variance (y_hi) or persistence (pHH) → wider gap → higher Gini.
          </p>
        </div>

        <!-- Inequality stats -->
        <div class="stats-col" style="min-width:210px">
          <div class="stat-card highlight-card">
            <div class="stat-label">Gini coefficient</div>
            <div class="stat-val" :style="{ color: colors.yellow }">{{ gini.toFixed(4) }}</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Complete markets r_CM = 1/β−1</div>
            <div class="stat-val" :style="{ color: colors.muted }">{{ (rCompMkt*100).toFixed(2) }}%</div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Aiyagari r (set exogenously)</div>
            <div class="stat-val" :style="{ color: colors.cyan }">{{ (r*100).toFixed(2) }}%</div>
          </div>
          <div class="stat-card highlight-card">
            <div class="stat-label">Precautionary wedge r_CM − r</div>
            <div class="stat-val" :style="{ color: colors.magenta }">
              {{ (precautWedge * 100).toFixed(2) }}pp
            </div>
          </div>
          <div class="stat-card">
            <div class="stat-label">y_hi / y_lo ratio</div>
            <div class="stat-val" :style="{ color: colors.accent }">
              {{ (yHi / yLo).toFixed(2) }}×
            </div>
          </div>
          <div class="stat-card">
            <div class="stat-label">Bottom 50% wealth share</div>
            <div class="stat-val">{{ bottom50Share }}</div>
          </div>
        </div>
      </div>
    </section>

    <!-- Cross-link -->
    <div class="crosslink-card">
      <div class="crosslink-header">
        <span class="crosslink-icon">→</span>
        <span class="crosslink-label">Incomplete Markets in the Roman Monetary Model</span>
      </div>
      <p class="crosslink-body">
        The Aiyagari model illustrates that even without aggregate shocks, idiosyncratic risk
        generates precautionary saving that depresses equilibrium returns. In the Roman model
        (Ch 25), debasement acted as an idiosyncratic shock to silver holders — those unlucky
        enough to hold coins before a debasement episode suffered capital losses. The resulting
        distrust (lower θ_t) compresses the sustainable policy set Ω, mirroring how higher
        income variance shifts the Lorenz curve outward.
      </p>
      <div class="crosslink-badges">
        <span class="xlink-badge">Ch 17: Self-insurance</span>
        <span class="xlink-badge">Ch 21: Incentives</span>
        <span class="xlink-badge">Ch 25: Chang model</span>
      </div>
    </div>


    <!-- SECTION 3: NONSTOCHASTIC SAVINGS WITH A DEBT LIMIT -->
    <section class="section">
      <h2 class="section-title">Impatience Without Risk: Running Down to the Debt Limit <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        §18.4 removes income risk to isolate what β(1 + r) &lt; 1 does. Labour income is constant at ws = 1 and utility is CRRA.
        The household's consumption falls geometrically until it has borrowed up to the limit a = −φ, and from then on it consumes
        ℓ = ws − rφ forever. The date T at which the limit starts to bind and the initial consumption level c₀ both follow from the
        present-value budget. Without risk, long-run asset demand is therefore −φ whenever r &lt; ρ.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'u\'(c_{t+1}) = \\frac{1}{\\beta(1+r)}\\,u\'(c_t)'" label="18.4.3 — Unconstrained Euler equation" tag="18.4.3" :color="colors.accent"
          purpose="Holds at every date at which the household is not yet at its debt limit."
          intuition="With β(1+r) < 1 marginal utility has to rise every period, so consumption falls. With CRRA utility it falls at the constant factor g = [β(1+r)]^{1/σ}; a larger σ makes the decline slower."
          notation="u'(c) — marginal utility; β — discount factor; r — net interest rate; c_t — consumption at t" />
        <EquationCard :latex="'c_t = \\ell = ws - r\\phi'" label="18.4.4 — Consumption at the limit" tag="18.4.4" :color="colors.yellow"
          purpose="The level at which consumption settles once the household is permanently at a = −φ."
          intuition="The household rolls over its maximal debt φ and pays the interest rφ out of labour income every period. A looser limit (larger φ) lets it consume more early on and forces it to consume less forever after."
          notation="ℓ — long-run consumption; w s — labour income; r — interest rate; φ — debt limit" />
        <EquationCard :latex="'a_0 = \\sum_{t=0}^{\\infty}\\frac{c_t - ws}{(1+r)^{t+1}}'" label="18.4.5 — Present-value budget" tag="18.4.5" :color="colors.cyan"
          purpose="Ties initial assets to the whole consumption path; it pins down c₀ and the date T at which the limit binds."
          intuition="Split the sum at T: before T consumption is c₀gᵗ, from T on it is ℓ and the household owes φ. For each candidate T the budget gives one c₀; the right T is the one at which c_{T−1} lies between ℓ and ℓ/g."
          notation="a_0 — initial assets; c_t — consumption; w s — labour income; r — interest rate" />
        <EquationCard :latex="'\\phi \\le \\frac{ws}{r}'" label="18.4.6 — Largest admissible debt" tag="18.4.6" :color="colors.magenta"
          purpose="Nonnegative consumption at the limit requires that interest on the debt not exceed labour income."
          intuition="ws/r is the present value of labour income from next period on. With φ above it, the interest bill alone would exceed income and ℓ would be negative."
          notation="φ — debt limit; w s — labour income; r — interest rate" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="dsBeta" :min="0.9" :max="0.96" :step="0.005" label="\beta" />
          <SliderControl v-model="dsR" :min="0.005" :max="0.04" :step="0.005" label="r" />
          <SliderControl v-model="dsSigma" :min="0.5" :max="4" :step="0.1" label="\sigma" />
          <SliderControl v-model="dsA0" :min="0" :max="10" :step="0.5" label="a_0" />
          <SliderControl v-model="dsPhi" :min="0" :max="5" :step="0.25" label="\phi" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">growth factor g = [β(1+r)]^(1/σ)</div><div class="stat-val" :style="{ color: colors.accent }">{{ fmt(dsPath.g, 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">initial consumption c₀</div><div class="stat-val" :style="{ color: colors.cyan }">{{ fmt(dsPath.c0, 4) }}</div></div>
          <div class="stat-card"><div class="stat-label">limit binds from T =</div><div class="stat-val" :style="{ color: colors.yellow }">{{ dsPath.T }}</div></div>
          <div class="stat-card"><div class="stat-label">long-run consumption ℓ</div><div class="stat-val" :style="{ color: colors.magenta }">{{ fmt(dsPath.ell, 4) }}</div></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="dsConsSeries" :hlines="[{ value: dsPath.ell, label: 'ℓ = ws − rφ', color: colors.magenta }]" :vlines="dsVlines"
          x-label="t" y-label="consumption c_t" title="Consumption path (18.4.3–18.4.4)" legend="top-right" :x-decimals="0" />
        <PlotXY :series="dsAssetSeries" :hlines="[{ value: -dsPhi, label: '−φ', color: colors.magenta }]" :vlines="dsVlines"
          x-label="t" y-label="assets a_t" title="Assets run down to −φ" legend="top-right" :x-decimals="0" />
      </div>
      <p class="chart-note" style="max-width: 740px">
        Only the final approach to the limit is visible when T is large; with σ = 4, β = 0.96 and r = 0.04 the decline is so slow that T is several hundred periods.
      </p>
    </section>

    <!-- SECTION 4: AIYAGARI GENERAL EQUILIBRIUM -->
    <section class="section">
      <h2 class="section-title">General Equilibrium: E a(r) = K(r) <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        The panels above take r as given. Here r is determined. For each r the household problem is solved (income s ∈ {1 − e, 1 + e},
        persistence P(s'=s|s) = p) and the stationary distribution gives average assets E a(r). Firms with F(K, N) = K^0.36 N^0.64 and
        δ = 0.08 demand K(r). Average assets rise without bound as r approaches ρ = 1/β − 1, so the curves cross below ρ and the
        equilibrium capital stock exceeds the complete-markets level K₀.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'E a(r) = K(r)'" label="18.9.1 — Aiyagari equilibrium" tag="18.9.1" :color="colors.yellow" :highlight="true"
          purpose="A stationary equilibrium interest rate equates the average asset holdings of households to the capital stock that firms demand."
          intuition="E a(r) slopes up and diverges as r → ρ because with β(1+r) close to one the precautionary motive makes asset holdings grow without bound. K(r) slopes down. The crossing is unique in this example."
          notation="E a(r) — mean of the stationary asset distribution at interest rate r; K(r) — capital demanded by firms" />
        <EquationCard :latex="'\\hat r = \\alpha\\left(\\frac{K}{N}\\right)^{\\alpha-1},\\quad w = (1-\\alpha)\\left(\\frac{K}{N}\\right)^{\\alpha}'" label="18.15.3a–b — Factor prices" tag="18.15.3a" :color="colors.accent"
          purpose="Marginal products of capital and labour for Cobb-Douglas technology; the net return is r = r̂ − δ."
          intuition="Inverting r = α(K/N)^{α−1} − δ gives the demand curve K(r). The wage enters the household problem and the natural debt limit, so it moves with r too."
          notation="r̂ — rental rate; w — wage; K — capital; N — efficiency labour (here 1); α — capital share" />
        <EquationCard :latex="'F_K(K_0, N) - \\delta = \\rho'" label="18.8.1 — Complete-markets capital" tag="18.8.1" :color="colors.muted"
          purpose="Capital in the stationary optimum when idiosyncratic risk can be fully insured."
          intuition="With complete markets the interest rate equals the discount rate ρ. The gap K* − K₀ is the extra capital accumulated as a buffer against uninsured risk."
          notation="F_K — marginal product of capital; K_0 — optimal capital; δ — depreciation; ρ = 1/β − 1 — discount rate" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="geBeta" :min="0.94" :max="0.97" :step="0.005" label="\beta" />
          <SliderControl v-model="geSigma" :min="1" :max="4" :step="0.25" label="\sigma" />
          <SliderControl v-model="geE" :min="0.2" :max="0.5" :step="0.05" label="e \text{ (income risk)}" />
          <SliderControl v-model="geP" :min="0.6" :max="0.9" :step="0.05" label="p \text{ (persistence)}" />
          <SliderControl v-model="geB" :min="0" :max="2" :step="0.25" label="b \text{ (ad hoc debt limit)}" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">ρ = 1/β − 1</div><div class="stat-val" :style="{ color: colors.muted }">{{ geRes ? fmt(geRes.rho * 100, 2) + '%' : '…' }}</div></div>
          <div class="stat-card"><div class="stat-label">equilibrium r*</div><div class="stat-val" :style="{ color: colors.yellow }">{{ geRes && geRes.rStar !== null ? fmt(geRes.rStar * 100, 2) + '%' : '…' }}</div></div>
          <div class="stat-card"><div class="stat-label">K* vs K₀</div><div class="stat-val" :style="{ color: colors.cyan }">{{ geRes && geRes.rStar !== null ? fmt(geRes.kStar, 2) + ' vs ' + fmt(geRes.k0, 2) : '…' }}</div></div>
          <div class="stat-card"><div class="stat-label">debt limit φ at r*</div><div class="stat-val" :style="{ color: colors.magenta }">{{ geRes && geRes.rStar !== null ? fmt(geRes.phiStar, 3) : '…' }}</div></div>
        </div>
      </div>
      <div class="ge-row">
        <PlotXY :series="geSeries" :markers="geMarkers" :hlines="geRes ? [{ value: geRes.rho, label: 'ρ = 1/β − 1', color: colors.muted }] : []"
          :x-domain="geXDomain" :y-domain="geRes ? [geRes.rLo, geRes.rho + 0.006] : [-0.01, 0.05]"
          x-label="capital / average assets" y-label="interest rate r" title="Supply and demand for capital (Fig. 18.6.1 style)"
          legend="bottom-right" :y-decimals="3" />
        <p class="chart-note">
          Each supply point solves the household problem by the endogenous grid method on 90 asset points and iterates the
          distribution (18.2.4) to a fixed point; the crossing is refined by bisection. The solve runs once you stop moving a slider.
          More income risk (e), more persistence (p), more risk aversion (σ) or a tighter debt limit (smaller b) shift E a(r) to the right and lower r*.
        </p>
      </div>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="When does the debt limit start to bind?" reference="§18.4"
        problem="Using the parameters set by the sliders in the nonstochastic-savings section, with $ws = 1$ and $u(c) = c^{1-\sigma}/(1-\sigma)$, find long-run consumption, the rate at which consumption falls, the date $T$ at which the household reaches $a_T = -\phi$, and initial consumption $c_0$."
        :steps="dsSteps"
        conclusion="Without risk, an impatient household ($\beta(1+r) < 1$) always ends at the debt limit, whatever its initial wealth. Wealth only affects how long the run-down takes. This is why, in the deterministic case, the long-run demand for assets is $-\phi$ for every $r < \rho$." />
      <WorkedExample title="Locating the Aiyagari equilibrium" reference="§18.6, §18.9"
        problem="Using the income process, preferences and debt limit set by the sliders in the general-equilibrium section ($\alpha = 0.36$, $\delta = 0.08$, $N = 1$), compute the complete-markets capital stock, then find the interest rate at which average household assets equal the capital that firms demand."
        :steps="geSteps"
        conclusion="Market incompleteness pushes the interest rate below the rate of time preference and the capital stock above the complete-markets level. In Aiyagari's calibration the effect on r is modest for moderate risk and grows quickly with persistence and risk aversion." />
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="18.A" title="Natural debt limit" difficulty="easy" reference="eq. 18.5.2"
        prompt="The lowest labour endowment is $\underline{s} = 0.5$, the wage is $w = 1.2$ and the interest rate is $r = 0.04$. Compute the natural debt limit $\underline{s}w/r$."
        :answer="0.5 * 1.2 / 0.04" answer-label="$\underline{s}w/r =$" :answer-decimals="2"
        :hints="['The worst case is to earn $\\underline{s}w$ forever; the limit is the value of that perpetuity.']"
        :solution="['If the household must repay on every income path, the binding path is the one with $s_t = \\underline{s}$ forever.', 'The present value of $\\underline{s}w$ received from next period on, discounted at $r$, is $\\underline{s}w/r = 0.6/0.04 = 15$. The household can never owe more than 15.']" />
      <ExerciseCard number="18.B" title="Consumption at the debt limit" difficulty="easy" reference="eq. 18.4.4"
        prompt="A household with constant labour income $ws = 1$ faces $r = 0.04$ and a debt limit $\phi = 5$. With $\beta(1+r) < 1$ and no risk, what is its consumption once it has reached the limit?"
        :answer="1 - 0.04 * 5" answer-label="$\ell =$"
        :hints="['At the limit $a_t = a_{t+1} = -\\phi$. Plug that into $c_t + a_{t+1} = (1+r)a_t + ws$.']"
        :solution="['With $a_t = a_{t+1} = -\\phi$ the budget gives $c_t = ws - (1+r)\\phi + \\phi = ws - r\\phi$.', '$\\ell = 1 - 0.04 \\times 5 = 0.8$. The household pays $0.2$ of interest every period on its debt of 5.']" />
      <ExerciseCard number="18.C" title="How fast does consumption fall?" difficulty="medium" reference="eq. 18.4.3"
        prompt="With $u(c) = c^{1-\sigma}/(1-\sigma)$, $\sigma = 2$, $\beta = 0.95$ and $r = 0.03$, and assuming the debt limit does not bind before date 10, compute the ratio $c_{10}/c_0$."
        :answer="Math.pow(0.95 * 1.03, 5)" answer-label="$c_{10}/c_0 =$"
        :hints="['(18.4.3) with $u\'(c) = c^{-\\sigma}$ gives $c_{t+1}/c_t = [\\beta(1+r)]^{1/\\sigma}$.', 'Raise that factor to the 10th power: $[\\beta(1+r)]^{10/\\sigma} = 0.9785^{5}$.']"
        :solution="['From (18.4.3), $c_{t+1}^{-\\sigma} = c_t^{-\\sigma}/[\\beta(1+r)]$, so $c_{t+1} = [\\beta(1+r)]^{1/\\sigma}c_t$.', '$\\beta(1+r) = 0.95 \\times 1.03 = 0.9785$, so $g = 0.9785^{1/2} = 0.98919$ and $c_{10}/c_0 = g^{10} = 0.9785^{5} \\approx 0.8970$. Consumption falls by about 10% over ten periods.']" />
      <ExerciseCard number="18.D" title="Capital demand in Aiyagari's model" difficulty="medium" reference="eq. 18.15.3a"
        prompt="Technology is $F(K,N) = K^{\alpha}N^{1-\alpha}$ with $\alpha = 0.36$, $\delta = 0.08$ and $N = 1$. How much capital do firms demand at the net interest rate $r = 0.03$?"
        :answer="Math.pow(0.36 / 0.11, 1 / 0.64)" answer-label="$K(0.03) =$"
        :hints="['Set $\\alpha K^{\\alpha-1} - \\delta = r$ and solve for $K$.', '$K = (\\alpha/(r+\\delta))^{1/(1-\\alpha)} = (0.36/0.11)^{1/0.64}$.']"
        :solution="['The firm rents capital until its net marginal product equals $r$: $0.36\\,K^{-0.64} = 0.03 + 0.08 = 0.11$.', '$K = (0.36/0.11)^{1/0.64} = 3.2727^{1.5625} \\approx 6.376$. The implied wage is $w = 0.64 \\times 6.376^{0.36} \\approx 1.247$.']" />
      <ExerciseCard number="18.E" title="Long-run asset demand without risk" difficulty="easy" reference="§18.4"
        prompt="Labour income is constant, there is a debt limit $a_t \ge -\phi$, and the household starts with $a_0 > -\phi$. If $r < \rho = 1/\beta - 1$, what is the household's asset holding in the long run?"
        :choices="['$a_0$: it keeps its initial wealth', '$-\\phi$: it ends up at the debt limit', 'It accumulates assets without bound', 'It depends on whether $a_0$ is above or below zero']"
        :correct-choice="1"
        :solution="['With $r < \\rho$ we have $\\beta(1+r) < 1$, so by (18.4.3) consumption falls every period while the limit is slack.', 'Consumption cannot fall forever below income without assets hitting the floor, so after finitely many periods $a_t = -\\phi$ and $c_t = \\ell = ws - r\\phi$. Only when $r = \\rho$ does the household keep $a_0$. Income risk is what changes this picture in the Aiyagari model: with risk, average assets can be positive even when $r < \\rho$.']" />
      <ExerciseCard number="18.F" title="Initial consumption on the way to the limit" difficulty="hard" reference="eq. 18.4.5"
        prompt="Log utility, $\beta = 0.9$, $r = 0.04$, $ws = 1$, debt limit $\phi = 0$ and initial assets $a_0 = 2$. Find the first date $T$ at which $a_T = 0$, and then the initial consumption level $c_0$."
        :answer="(2 + (1 - Math.pow(1.04, -8)) / 0.04) * 1.04 * 0.1 / (1 - Math.pow(0.9, 8))" answer-label="$c_0 =$"
        :hints="['With log utility $g = \\beta(1+r) = 0.936$ and $\\ell = 1$. The last unconstrained consumption must satisfy $1 < c_{T-1} \\le 1/g = 1.0684$.', 'For a candidate $T$, (18.4.5) gives $c_0 = [a_0 + \\sum_{t=0}^{T-1}1.04^{-(t+1)}]\\,/\\sum_{t=0}^{T-1}g^t 1.04^{-(t+1)}$, which simplifies to $c_0 = [2 + (1-1.04^{-T})/0.04]\\times 1.04 \\times 0.1/(1-0.9^T)$ because $g/1.04 = \\beta$.', 'Try $T = 7$ and $T = 8$.']"
        :solution="['Because $g/(1+r) = \\beta$, the denominator of the budget is $\\sum_{t=0}^{T-1}\\beta^t/(1+r) = (1-\\beta^T)/[(1+r)(1-\\beta)]$, so $c_0(T) = [a_0 + (1-1.04^{-T})/0.04]\\,(1.04)(0.1)/(1-0.9^T)$.', '$T = 7$: $c_0 = 1.5952$ and $c_6 = 1.5952 \\times 0.936^6 = 1.0727 > 1.0684$, which violates the Euler inequality (18.4.2) at the date the limit starts to bind.', '$T = 8$: $(1-1.04^{-8})/0.04 = 6.7327$, so $c_0 = 8.7327 \\times 0.104/0.56953 = 1.5947$, and $c_7 = 1.5947 \\times 0.936^7 = 1.0037$, which lies in $(1, 1.0684]$. So $T = 8$ and $c_0 \\approx 1.5947$.']" />
    </section>

  <EquationDrawer :chapter="18" />
  </div>
</template>

<style scoped>
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.section { display: flex; flex-direction: column; gap: 18px; }
.section-title { font-size: 16px; font-weight: 700; color: var(--text); display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.section-badge { font-size: 10px; font-weight: 700; color: var(--accent); background: color-mix(in srgb, var(--accent) 12%, transparent); border: 1px solid var(--accent); border-radius: 4px; padding: 2px 7px; }
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; max-width: 740px; }
.eq-row { display: flex; gap: 12px; flex-wrap: wrap; }
.eq-row > * { flex: 1; min-width: 220px; }
.eq-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 12px; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; max-width: 560px; }
.chart-row { display: flex; gap: 24px; flex-wrap: wrap; align-items: flex-start; }
.stats-col { display: flex; flex-direction: column; gap: 10px; }
.stats-grid-4 { display: grid; grid-template-columns: repeat(4, 1fr); gap: 10px; }
@media (max-width: 700px) { .stats-grid-4 { grid-template-columns: 1fr 1fr; } }
.stat-card { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 14px; display: flex; flex-direction: column; gap: 4px; }
.stat-card.highlight-card { border-left: 3px solid var(--yellow); }
.stat-label { font-size: 11px; color: var(--muted); }
.stat-val { font-size: 18px; font-weight: 700; color: var(--text); font-family: var(--font-mono); }
.chart-panel { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius-lg); padding: 14px; display: flex; flex-direction: column; gap: 8px; }
.chart-title { font-size: 11px; color: var(--muted); font-weight: 600; letter-spacing: 0.04em; }
.chart-note { font-size: 12px; color: var(--dim); line-height: 1.5; margin: 0; max-width: 400px; }
.crosslink-card { background: var(--card); border: 1px solid var(--border); border-left: 3px solid var(--cyan); border-radius: var(--radius); padding: 14px 18px; display: flex; flex-direction: column; gap: 8px; }
.crosslink-header { display: flex; align-items: center; gap: 8px; }
.crosslink-icon { font-size: 16px; color: var(--cyan); }
.crosslink-label { font-size: 13px; font-weight: 700; color: var(--cyan); }
.crosslink-body { font-size: 13px; color: var(--muted); line-height: 1.6; margin: 0; }
.crosslink-badges { display: flex; gap: 8px; flex-wrap: wrap; }
.xlink-badge { font-size: 11px; padding: 2px 9px; background: color-mix(in srgb, var(--cyan) 12%, transparent); border: 1px solid var(--cyan); border-radius: 20px; color: var(--cyan); }
.mono { font-family: var(--font-mono); }
.controls-row { display: flex; gap: 24px; flex-wrap: wrap; align-items: flex-start; }
.controls-row .slider-grid { flex: 1; min-width: 300px; }
.controls-row .stats-col { min-width: 220px; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin-top: 12px; }
.ge-row { display: grid; grid-template-columns: minmax(340px, 2fr) minmax(200px, 1fr); gap: 20px; align-items: center; }
@media (max-width: 760px) { .ge-row { grid-template-columns: 1fr; } }
</style>