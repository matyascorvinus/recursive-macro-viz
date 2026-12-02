<script setup lang="ts">
/**
 * Chapter 4: Practical Dynamic Programming
 * Visualizations:
 *   1. Algorithm Race — VFI vs Modified PI (k-step) vs Full Howard PI on Brock-Mirman
 *   2. Grid Accuracy Explorer — uniform vs Chebyshev nodes, log-log error vs N
 */

import { ref, computed, watch, onUnmounted } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import StepAnimator from '@/components/StepAnimator.vue'
import { useAnimation } from '@/composables/useAnimation'
import { colors } from '@/theme/anthropic'
import { renderMath } from '@/composables/useMath'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ── Shared Brock-Mirman Parameters ────────────────────────────
const beta  = ref(0.95)
const alpha = ref(0.36)
const A     = ref(1.0)
const gridN = ref(80)
const kMin  = 0.01
const kMax  = 4.0

function linspace(lo: number, hi: number, n: number): number[] {
  return Array.from({ length: n }, (_, i) => lo + (i / (n - 1)) * (hi - lo))
}

const grid = computed(() => linspace(kMin, kMax, gridN.value))

// Analytic solution (Brock-Mirman closed form)
const F_star = computed(() => alpha.value / (1 - alpha.value * beta.value))
const E_star = computed(() => {
  const F = F_star.value
  const b = beta.value
  const al = alpha.value
  const Av = A.value
  // v(k) = (1−β)^{-1} { ln[A(1−αβ)] + βF ln(Aαβ) } + F ln k   (L&S §3.1.2)
  return (Math.log(Av * (1 - al * b)) + F * b * Math.log(al * b * Av)) / (1 - b)
})
const vAnalytic = computed(() =>
  grid.value.map((k) => E_star.value + F_star.value * Math.log(Math.max(k, 1e-10)))
)

// ═══════════════════════════════════════════════════════════════
// SECTION 1: ALGORITHM RACE
// ═══════════════════════════════════════════════════════════════

const mpiK = ref(20)  // evaluation steps per improvement cycle

// Per-algorithm state
const vfiV   = ref<number[]>([])
const mpiV   = ref<number[]>([])
const piV    = ref<number[]>([])
const vfiErrors = ref<number[]>([])
const mpiErrors = ref<number[]>([])
const piErrors  = ref<number[]>([])
const vfiIter = ref(0)
const mpiIter = ref(0)
const piIter  = ref(0)

// ── Core subroutines ──────────────────────────────────────────

/** Bellman operator: returns new V, policy (index array), sup-norm error */
function bellmanStep(V: number[], g: number[]): { newV: number[]; policy: number[]; err: number } {
  const n = g.length
  const newV = new Array<number>(n)
  const policy = new Array<number>(n)
  const al = alpha.value
  const b = beta.value
  const Av = A.value

  for (let i = 0; i < n; i++) {
    let bestVal = -Infinity
    let bestJ = 0
    const out = Av * Math.pow(g[i], al)
    for (let j = 0; j < n; j++) {
      const c = out - g[j]
      if (c <= 1e-10) continue
      const val = Math.log(c) + b * V[j]
      if (val > bestVal) { bestVal = val; bestJ = j }
    }
    newV[i] = isFinite(bestVal) ? bestVal : V[i]
    policy[i] = bestJ
  }

  let err = 0
  for (let i = 0; i < n; i++) err = Math.max(err, Math.abs(newV[i] - V[i]))
  return { newV, policy, err }
}

/** One policy evaluation step: V_{n+1}(i) = r(i,σ(i)) + β V_n(σ(i)) */
function policyEvalStep(V: number[], policy: number[], g: number[]): number[] {
  const n = g.length
  const newV = new Array<number>(n)
  const al = alpha.value
  const b = beta.value
  const Av = A.value
  for (let i = 0; i < n; i++) {
    const j = policy[i]
    const c = Av * Math.pow(g[i], al) - g[j]
    newV[i] = c > 1e-10 ? Math.log(c) + b * V[j] : V[i]
  }
  return newV
}

/** Converge policy evaluation: run up to maxEval steps until ε < tol */
function evaluatePolicy(
  V: number[], policy: number[], g: number[],
  maxEval: number, tol = 1e-10
): number[] {
  let v = V
  for (let s = 0; s < maxEval; s++) {
    const v2 = policyEvalStep(v, policy, g)
    let evalErr = 0
    for (let i = 0; i < v.length; i++) evalErr = Math.max(evalErr, Math.abs(v2[i] - v[i]))
    v = v2
    if (evalErr < tol) break
  }
  return v
}

/** sup-norm error between two vectors */
function supNorm(a: number[], b: number[]): number {
  let err = 0
  for (let i = 0; i < a.length; i++) err = Math.max(err, Math.abs(a[i] - b[i]))
  return err
}

function resetRace() {
  const n = gridN.value
  vfiV.value   = new Array<number>(n).fill(0)
  mpiV.value   = new Array<number>(n).fill(0)
  piV.value    = new Array<number>(n).fill(0)
  vfiErrors.value = []
  mpiErrors.value = []
  piErrors.value  = []
  vfiIter.value = 0
  mpiIter.value = 0
  piIter.value  = 0
}

const TOL = 1e-6

const raceAnim = useAnimation({
  maxIter: 300,
  frameMs: 90,
  onStep: () => {
    const g = grid.value
    let anyRunning = false

    // VFI — one Bellman step
    if ((vfiErrors.value.at(-1) ?? Infinity) > TOL) {
      const prev = vfiV.value
      const { newV, err } = bellmanStep(prev, g)
      vfiV.value = newV
      vfiErrors.value = [...vfiErrors.value, err]
      vfiIter.value++
      anyRunning = true
    }

    // Modified PI — one improvement + k evaluation steps
    if ((mpiErrors.value.at(-1) ?? Infinity) > TOL) {
      const prev = mpiV.value
      const { newV: improved, policy } = bellmanStep(prev, g)
      const evaluated = evaluatePolicy(improved, policy, g, mpiK.value - 1)
      const err = supNorm(evaluated, prev)
      mpiV.value = evaluated
      mpiErrors.value = [...mpiErrors.value, err]
      mpiIter.value++
      anyRunning = true
    }

    // Full Howard PI — one improvement + full convergence
    if ((piErrors.value.at(-1) ?? Infinity) > TOL) {
      const prev = piV.value
      const { newV: improved, policy } = bellmanStep(prev, g)
      const evaluated = evaluatePolicy(improved, policy, g, 500, 1e-12)
      const err = supNorm(evaluated, prev)
      piV.value = evaluated
      piErrors.value = [...piErrors.value, err]
      piIter.value++
      anyRunning = true
    }

    return anyRunning
  },
})

watch([beta, alpha, A, gridN], () => {
  raceAnim.reset()
  resetRace()
})

onUnmounted(() => raceAnim.reset())

// ── Race chart geometry ───────────────────────────────────────
const W = 520
const H = 280
const Hconv = 200
const m = { t: 12, r: 20, b: 36, l: 52 }
const iW = W - m.l - m.r
const iH = H - m.t - m.b
const iHc = Hconv - m.t - m.b

// Value function chart scales
const xSc = computed(() => d3.scaleLinear().domain([kMin, kMax]).range([0, iW]))
const ySc = computed(() => {
  const allV = [...vfiV.value, ...vAnalytic.value].filter(isFinite)
  const [lo, hi] = d3.extent(allV) as [number, number]
  return d3.scaleLinear().domain([lo * 1.02, hi * 0.98]).range([iH, 0]).nice()
})

function makePath(vals: number[]): string {
  const g = grid.value
  const line = d3.line<number>()
    .x((_, i) => xSc.value(g[i]))
    .y((v) => ySc.value(v))
    .defined((v) => isFinite(v))
    .curve(d3.curveBasis)
  return line(vals) ?? ''
}

const xTicks = computed(() => xSc.value.ticks(5))
const yTicks = computed(() => ySc.value.ticks(5))

// Multi-series convergence chart
const convXSc = computed(() => {
  const maxLen = Math.max(vfiErrors.value.length, mpiErrors.value.length, piErrors.value.length, 1)
  return d3.scaleLinear().domain([0, maxLen]).range([0, iW])
})
const convYSc = computed(() => {
  const allErrs = [...vfiErrors.value, ...mpiErrors.value, ...piErrors.value].filter(v => v > 0)
  const lo = d3.min(allErrs) ?? 1e-8
  const hi = d3.max(allErrs) ?? 1
  return d3.scaleLog().domain([Math.min(lo, TOL * 0.5), hi * 2]).range([iHc, 0]).clamp(true)
})
const convXTicks = computed(() => convXSc.value.ticks(6))
const convYTicks = computed(() => convYSc.value.ticks(4))

function makeConvPath(errors: number[]): string {
  if (errors.length < 2) return ''
  const line = d3.line<number>()
    .x((_, i) => convXSc.value(i))
    .y((v) => convYSc.value(Math.max(v, 1e-15)))
    .curve(d3.curveMonotoneX)
  return line(errors) ?? ''
}

// Speed multiplier display
const speedVFI_MPI = computed(() => {
  const vDone = vfiErrors.value.at(-1) !== undefined && vfiErrors.value.at(-1)! <= TOL
  const mDone = mpiErrors.value.at(-1) !== undefined && mpiErrors.value.at(-1)! <= TOL
  if (!vDone || !mDone) return null
  return (vfiIter.value / Math.max(mpiIter.value, 1)).toFixed(1)
})
const speedVFI_PI = computed(() => {
  const vDone = vfiErrors.value.at(-1) !== undefined && vfiErrors.value.at(-1)! <= TOL
  const pDone = piErrors.value.at(-1) !== undefined && piErrors.value.at(-1)! <= TOL
  if (!vDone || !pDone) return null
  return (vfiIter.value / Math.max(piIter.value, 1)).toFixed(1)
})

// ═══════════════════════════════════════════════════════════════
// SECTION 2: GRID ACCURACY EXPLORER
// ═══════════════════════════════════════════════════════════════

const accuracyNvals = [8, 12, 16, 20, 30, 40, 50, 65, 80, 100]

function chebyshevNodes(lo: number, hi: number, n: number): number[] {
  return Array.from({ length: n }, (_, i) => {
    // Standard Chebyshev zeros mapped to [lo, hi]
    const x = Math.cos(Math.PI * (2 * (i + 1) - 1) / (2 * n))
    return (lo + hi) / 2 + (hi - lo) / 2 * x
  }).sort((a, b) => a - b)
}

function computeVFIError(
  testGrid: number[],
  fullAlpha: number, fullBeta: number, fullA: number
): number {
  const n = testGrid.length
  const F = fullAlpha / (1 - fullAlpha * fullBeta)
  const E = (
    Math.log(fullA * (1 - fullAlpha * fullBeta)) +
    F * fullBeta * Math.log(fullAlpha * fullBeta * fullA)
  ) / (1 - fullBeta)

  // VFI to convergence
  let V = new Array<number>(n).fill(0)
  for (let iter = 0; iter < 400; iter++) {
    const newV = new Array<number>(n)
    let err = 0
    for (let i = 0; i < n; i++) {
      let best = -Infinity
      const out = fullA * Math.pow(testGrid[i], fullAlpha)
      for (let j = 0; j < n; j++) {
        const c = out - testGrid[j]
        if (c <= 1e-10) continue
        const val = Math.log(c) + fullBeta * V[j]
        if (val > best) best = val
      }
      newV[i] = isFinite(best) ? best : V[i]
      err = Math.max(err, Math.abs(newV[i] - V[i]))
    }
    V = newV
    if (err < 1e-10) break
  }

  // Sup-norm error vs analytic at grid points
  let maxErr = 0
  for (let i = 0; i < n; i++) {
    const vA = E + F * Math.log(Math.max(testGrid[i], 1e-10))
    maxErr = Math.max(maxErr, Math.abs(V[i] - vA))
  }
  return maxErr
}

// Precompute accuracy curves (reactive to param changes)
const gridAccuracy = computed((): { N: number; uniformErr: number; chebErr: number }[] => {
  const al = alpha.value
  const b  = beta.value
  const Av = A.value
  return accuracyNvals.map((N) => {
    const uniformGrid = linspace(kMin + 0.01, kMax, N)
    const chebGrid    = chebyshevNodes(kMin + 0.01, kMax, N)
    return {
      N,
      uniformErr: computeVFIError(uniformGrid, al, b, Av),
      chebErr:    computeVFIError(chebGrid,    al, b, Av),
    }
  })
})

// Chart for grid accuracy
const accW = 560
const accH = 300
const accM = { t: 12, r: 20, b: 36, l: 64 }
const accIW = accW - accM.l - accM.r
const accIH = accH - accM.t - accM.b

const accXSc = computed(() =>
  d3.scaleLog().domain([accuracyNvals[0], accuracyNvals[accuracyNvals.length - 1]]).range([0, accIW])
)
const accYSc = computed(() => {
  const allErrs = gridAccuracy.value.flatMap((d) => [d.uniformErr, d.chebErr]).filter((v) => v > 0)
  const lo = d3.min(allErrs) ?? 1e-8
  const hi = d3.max(allErrs) ?? 1
  return d3.scaleLog().domain([lo * 0.5, hi * 2]).range([accIH, 0]).clamp(true)
})
const accXTicks = computed(() => accXSc.value.ticks(6))
const accYTicks = computed(() => accYSc.value.ticks(5))

function makeAccPath(key: 'uniformErr' | 'chebErr'): string {
  const data = gridAccuracy.value.filter((d) => d[key] > 0)
  if (data.length < 2) return ''
  const line = d3.line<{ N: number; uniformErr: number; chebErr: number }>()
    .x((d) => accXSc.value(d.N))
    .y((d) => accYSc.value(d[key]))
    .curve(d3.curveMonotoneX)
  return line(data) ?? ''
}

// ═══════════════════════════════════════════════════════════════
// SECTION 4: HOWARD POLICY ITERATION ON A SAVINGS PROBLEM (§4.4, §4.6.1)
// c + a' = (1+r)a + w s,  a' ≥ 0,  s ∈ {1 (employed), b (unemployed)},  P = [[0.95, 0.05], [0.5, 0.5]], w = 1
// CRRA utility. State space: 60-point asset grid × 2 employment states.
// Evaluate: solve (I − βP_g)v = c_g (4.4.5); improve: greedy policy w.r.t. v; stop when the policy repeats.
// ═══════════════════════════════════════════════════════════════
const sfBeta = ref(0.96)
const sfR = ref(0.02)
const sfSigma = ref(2)
const sfB = ref(0.2)
const SF_N = 60
const SF_AMAX = 12
const SF_P: [[number, number], [number, number]] = [[0.95, 0.05], [0.5, 0.5]]
const sfGrid = Array.from({ length: SF_N }, (_, i) => SF_AMAX * (i / (SF_N - 1)) ** 2)

const sfSolution = computed(() => {
  const beta = sfBeta.value, r = sfR.value, sig = sfSigma.value
  const S = [1, sfB.value]
  const N = SF_N, n = 2 * N, a = sfGrid
  const isLog = Math.abs(sig - 1) < 1e-9
  const u = (c: number) => (isLog ? Math.log(c) : (Math.pow(c, 1 - sig) - 1) / (1 - sig))
  // period utility table U[row*N + j] for choosing a' = a_j in state row = s*N + i (−∞ if infeasible)
  const U = new Float64Array(n * N)
  for (let s = 0; s < 2; s++) for (let i = 0; i < N; i++) {
    const cash = (1 + r) * a[i] + S[s]
    for (let j = 0; j < N; j++) {
      const c = cash - a[j]
      U[(s * N + i) * N + j] = c > 0 ? u(c) : -Infinity
    }
  }
  const g = new Int32Array(n) // start from a' = 0 everywhere
  let v = new Float64Array(n), vn = new Float64Array(n)
  const residuals: number[] = []
  let iters = 0
  for (; iters < 50; iters++) {
    // policy evaluation (4.4.5): iterate v ← c_g + βP_g v until the change is below 1e-10
    for (let step = 0; step < 6000; step++) {
      let d = 0
      for (let s = 0; s < 2; s++) {
        const p0 = beta * SF_P[s][0], p1 = beta * SF_P[s][1]
        for (let i = 0; i < N; i++) {
          const row = s * N + i, j = g[row]
          const x = U[row * N + j] + p0 * v[j] + p1 * v[N + j]
          const e = Math.abs(x - v[row]); if (e > d) d = e
          vn[row] = x
        }
      }
      const t = v; v = vn; vn = t
      if (d < 1e-10 * (1 - beta)) break
    }
    // policy improvement: greedy policy with respect to v_{P_n}
    let changed = 0, bErr = 0
    for (let s = 0; s < 2; s++) {
      const P0 = SF_P[s][0], P1 = SF_P[s][1]
      for (let i = 0; i < N; i++) {
        const row = s * N + i
        let best = -Infinity, bj = 0
        for (let j = 0; j < N; j++) {
          const uu = U[row * N + j]
          if (uu === -Infinity) break
          const val = uu + beta * (P0 * v[j] + P1 * v[N + j])
          if (val > best) { best = val; bj = j }
        }
        if (bj !== g[row]) { changed++; g[row] = bj }
        bErr = Math.max(bErr, best - v[row])
      }
    }
    residuals.push(bErr)
    if (changed === 0) { iters++; break }
  }
  // stationary distribution over (s, a) under the final policy
  let mu = new Float64Array(n), mn = new Float64Array(n)
  mu[0] = 1
  for (let t = 0; t < 4000; t++) {
    mn.fill(0)
    for (let s = 0; s < 2; s++) for (let i = 0; i < N; i++) {
      const m = mu[s * N + i]
      if (m === 0) continue
      const j = g[s * N + i]
      mn[j] += m * SF_P[s][0]
      mn[N + j] += m * SF_P[s][1]
    }
    let d = 0
    for (let k = 0; k < n; k++) d = Math.max(d, Math.abs(mn[k] - mu[k]))
    const tmp = mu; mu = mn; mn = tmp
    if (d < 1e-12) break
  }
  let meanA = 0, atZero = 0, topHit = false
  for (let s = 0; s < 2; s++) for (let i = 0; i < N; i++) {
    const m = mu[s * N + i]
    meanA += m * a[i]
    if (i === 0) atZero += m
    if (g[s * N + i] === N - 1 && m > 1e-6) topHit = true
  }
  let aTop = 0
  for (let i = 0; i < N; i++) if (mu[i] + mu[N + i] > 1e-6) aTop = a[i]
  return { g, v, residuals, iters, mu, meanA, atZero, topHit, aTop }
})

const sfPolicySeries = computed((): PlotSeries[] => {
  const { g } = sfSolution.value
  const emp: [number, number][] = [], unemp: [number, number][] = []
  for (let i = 0; i < SF_N; i++) {
    emp.push([sfGrid[i], sfGrid[g[i]]])
    unemp.push([sfGrid[i], sfGrid[g[SF_N + i]]])
  }
  return [
    { name: "a'(a, employed)", points: emp, color: colors.accent, width: 2 },
    { name: "a'(a, unemployed)", points: unemp, color: colors.cyan, width: 2 },
  ]
})
const sfCdfSeries = computed((): PlotSeries[] => {
  const { mu } = sfSolution.value
  const pts: [number, number][] = []
  let cum = 0
  for (let i = 0; i < SF_N; i++) {
    cum += mu[i] + mu[SF_N + i]
    pts.push([sfGrid[i], cum])
  }
  return [{ name: 'Pr(a ≤ x)', points: pts, color: colors.yellow, kind: 'step', width: 2 }]
})
const sfResidualSeries = computed((): PlotSeries[] => [
  { name: 'log10 max Bellman residual', points: sfSolution.value.residuals.map((e, i) => [i + 1, Math.log10(Math.max(e, 1e-16))] as [number, number]), color: colors.magenta, width: 2 },
  { name: '', points: sfSolution.value.residuals.map((e, i) => [i + 1, Math.log10(Math.max(e, 1e-16))] as [number, number]), color: colors.magenta, kind: 'scatter', r: 3 },
])

// ═══════════════════════════════════════════════════════════════
// SECTION 5: CHEBYSHEV POLYNOMIAL APPROXIMATION (§4.7.2)
// Interpolate f(k) = ln k (the shape of the Brock–Mirman value function) at the m = n+1 zeros of T_{n+1}
// on [k_lo, 4]:  f̂(k) = Σ_{j=0}^{n} c_j T_j(z(k)),  z = 2(k − k_lo)/(4 − k_lo) − 1
// ═══════════════════════════════════════════════════════════════
const chDeg = ref(5)
const chLo = ref(0.1)
const CH_HI = 4
const CH_MAXDEG = 20

function chebFit(n: number, lo: number, hi: number) {
  const m = n + 1
  const z = Array.from({ length: m }, (_, i) => -Math.cos(((2 * (i + 1) - 1) * Math.PI) / (2 * m)))
  const x = z.map((zz) => lo + ((zz + 1) * (hi - lo)) / 2)
  const f = x.map((xx) => Math.log(xx))
  const c = new Array<number>(n + 1).fill(0)
  for (let j = 0; j <= n; j++) {
    let s = 0
    for (let i = 0; i < m; i++) s += f[i] * Math.cos(j * Math.acos(z[i]))
    c[j] = ((j === 0 ? 1 : 2) / m) * s
  }
  const evalAt = (k: number) => {
    const zz = Math.max(-1, Math.min(1, (2 * (k - lo)) / (hi - lo) - 1))
    // Clenshaw-free direct recursion T_{j+1} = 2zT_j − T_{j−1}
    let t0 = 1, t1 = zz, sum = c[0] + (n >= 1 ? c[1] * zz : 0)
    for (let j = 2; j <= n; j++) {
      const t2 = 2 * zz * t1 - t0
      sum += c[j] * t2
      t0 = t1; t1 = t2
    }
    return sum
  }
  return { x, f, c, evalAt }
}
const chFine = computed(() => Array.from({ length: 300 }, (_, i) => chLo.value + ((CH_HI - chLo.value) * i) / 299))
const chCurrent = computed(() => chebFit(chDeg.value, chLo.value, CH_HI))
const chMaxErr = (n: number) => {
  const fit = chebFit(n, chLo.value, CH_HI)
  let e = 0
  for (const k of chFine.value) e = Math.max(e, Math.abs(fit.evalAt(k) - Math.log(k)))
  return e
}
const chFitSeries = computed((): PlotSeries[] => {
  const fit = chCurrent.value
  return [
    { name: 'ln k', points: chFine.value.map((k) => [k, Math.log(k)] as [number, number]), color: colors.muted, width: 1.5, dashed: true },
    { name: `degree-${chDeg.value} Chebyshev interpolant`, points: chFine.value.map((k) => [k, fit.evalAt(k)] as [number, number]), color: colors.accent, width: 2 },
    { name: 'nodes', points: fit.x.map((k, i) => [k, fit.f[i]] as [number, number]), color: colors.yellow, kind: 'scatter', r: 3.5 },
  ]
})
const chErrData = computed(() => Array.from({ length: CH_MAXDEG }, (_, i) => [i + 1, Math.log10(Math.max(chMaxErr(i + 1), 1e-16))] as [number, number]))
const chErrSeries = computed((): PlotSeries[] => [
  { name: 'log10 max |f̂ − f|', points: chErrData.value, color: colors.cyan, width: 2 },
  { name: '', points: chErrData.value, color: colors.cyan, kind: 'scatter', r: 3 },
])
const chErrNow = computed(() => Math.pow(10, chErrData.value[chDeg.value - 1][1]))

// ── Worked example 1: Howard's algorithm by hand on a machine-replacement problem (4.4.3–4.4.6)
// States: 1 = new machine (return 10, wears out w.p. 0.3), 2 = worn (return 4).
// In state 2 the owner can keep running (stay worn) or pay R to replace (new next period).
const mrBeta = ref(0.9)
const mrR = ref(8)
function mrEvaluate(replace: boolean, b: number, R: number) {
  // v1 = 10 + b(0.7 v1 + 0.3 v2);  v2 = replace ? (4 − R + b v1) : (4 + b v2)
  if (!replace) {
    const v2 = 4 / (1 - b)
    const v1 = (10 + b * 0.3 * v2) / (1 - 0.7 * b)
    return { v1, v2 }
  }
  // substitute v2 = 4 − R + b v1 into the first equation
  const v1 = (10 + 0.3 * b * (4 - R)) / (1 - 0.7 * b - 0.3 * b * b)
  return { v1, v2: 4 - R + b * v1 }
}
const machineSteps = computed((): ExampleStep[] => {
  const b = mrBeta.value, R = mrR.value
  const p0 = mrEvaluate(false, b, R)
  const keep0 = 4 + b * p0.v2, rep0 = 4 - R + b * p0.v1
  const improve = rep0 > keep0
  const steps: ExampleStep[] = [
    { title: 'Start with a policy: never replace', text: 'Under this policy the transition matrix and return vector are', latex: `P_0 = \\begin{bmatrix} 0.7 & 0.3 \\\\ 0 & 1 \\end{bmatrix}, \\qquad c_{P_0} = \\begin{bmatrix} 10 \\\\ 4 \\end{bmatrix}` },
    { title: 'Evaluate it (4.4.5)', text: 'Solve $(I - \\beta P_0)v = c_{P_0}$. The second row gives $v_2 = 4/(1-\\beta)$; then the first row gives $v_1$:', latex: `v_2 = \\frac{4}{${fmt(1 - b, 3)}} = ${fmt(p0.v2, 3)}, \\qquad v_1 = \\frac{10 + ${fmt(0.3 * b, 3)}\\,v_2}{1 - ${fmt(0.7 * b, 3)}} = ${fmt(p0.v1, 3)}` },
    { title: 'Improve: compare actions in state 2', text: 'Keep running: $4 + \\beta v_2$. Replace: $4 - R + \\beta v_1$.', latex: `\\text{keep} = ${fmt(keep0, 3)}, \\qquad \\text{replace} = 4 - ${fmt(R, 1)} + ${fmt(b, 2)}\\times ${fmt(p0.v1, 3)} = ${fmt(rep0, 3)}`, result: improve ? '\\text{new policy: replace in state 2}' : '\\text{no improvement: never replacing is optimal}' },
  ]
  if (improve) {
    const p1 = mrEvaluate(true, b, R)
    const keep1 = 4 + b * p1.v2, rep1 = 4 - R + b * p1.v1
    steps.push(
      { title: 'Evaluate the new policy', text: 'Now $P_1 = \\begin{bmatrix} 0.7 & 0.3 \\\\ 1 & 0 \\end{bmatrix}$ and $c_{P_1} = (10,\\, 4 - R)\'$. Substituting $v_2 = 4 - R + \\beta v_1$ into the first row:', latex: `v_1 = \\frac{10 + ${fmt(0.3 * b, 3)}(4 - ${fmt(R, 1)})}{1 - ${fmt(0.7 * b, 3)} - ${fmt(0.3 * b * b, 4)}} = ${fmt(p1.v1, 3)}, \\qquad v_2 = ${fmt(p1.v2, 3)}` },
      { title: 'Improve again', text: rep1 >= keep1 ? 'Replacing is still better in state 2, so the policy does not change and the algorithm stops.' : 'Keeping is better again; the algorithm would switch back. (This cannot happen: policy iteration never makes values fall.)', latex: `\\text{keep} = ${fmt(keep1, 3)}, \\qquad \\text{replace} = ${fmt(rep1, 3)}`, result: `\\text{gain in state 2: } ${fmt(p1.v2 - p0.v2, 3)}` },
    )
  }
  return steps
})

// ── Worked example 2: expected utility of a consumption Markov chain and the cost of fluctuations (§4.6.1, §4.6.3)
const euCh = ref(1.1)
const euCl = ref(0.9)
const euStay = ref(0.8)
const euBeta = ref(0.95)
const euSteps = computed((): ExampleStep[] => {
  const ch = euCh.value, cl = euCl.value, p = euStay.value, b = euBeta.value
  const u1 = Math.log(ch), u2 = Math.log(cl)
  const m11 = 1 - b * p, m12 = -b * (1 - p), m21 = -b * (1 - p), m22 = 1 - b * p
  const det = m11 * m22 - m12 * m21
  const v1 = (m22 * u1 - m12 * u2) / det, v2 = (-m21 * u1 + m11 * u2) / det
  const Ec = 0.5 * (ch + cl)
  const vbar = Math.log(Ec) / (1 - b)
  const lam = Ec / Math.exp(0.5 * (u1 + u2)) - 1
  return [
    { title: 'The chain', text: `Consumption is $c_h$ or $c_l$ and stays in the same state with probability $p = ${fmt(p, 2)}$, so both states have stationary probability one half. With $u = \\ln c$:`, latex: `P = \\begin{bmatrix} ${fmt(p, 2)} & ${fmt(1 - p, 2)} \\\\ ${fmt(1 - p, 2)} & ${fmt(p, 2)} \\end{bmatrix}, \\qquad u = \\begin{bmatrix} \\ln ${fmt(ch, 2)} \\\\ \\ln ${fmt(cl, 2)} \\end{bmatrix} = \\begin{bmatrix} ${fmt(u1, 4)} \\\\ ${fmt(u2, 4)} \\end{bmatrix}` },
    { title: 'Expected discounted utility (4.4.5)', text: 'For a fixed process, $v = E\\sum_t \\beta^t u(c_t)$ solves $(I - \\beta P)v = u$:', latex: `\\begin{bmatrix} ${fmt(m11, 4)} & ${fmt(m12, 4)} \\\\ ${fmt(m21, 4)} & ${fmt(m22, 4)} \\end{bmatrix} v = u \\;\\Rightarrow\\; v = \\begin{bmatrix} ${fmt(v1, 4)} \\\\ ${fmt(v2, 4)} \\end{bmatrix}` },
    { title: 'Average over the stationary distribution', text: 'Because $\\pi\'P = \\pi\'$, the average $\\pi\'v$ equals $\\pi\'u/(1-\\beta)$; persistence affects the conditional values but not this average.', latex: `\\tfrac12(v_1 + v_2) = ${fmt(0.5 * (v1 + v2), 4)} = \\frac{\\tfrac12(${fmt(u1, 4)} + ${fmt(u2, 4)})}{${fmt(1 - b, 2)}}` },
    { title: 'Compare with smooth consumption', text: `A constant stream at the mean $E c = ${fmt(Ec, 3)}$ is worth $\\ln(Ec)/(1-\\beta) = ${fmt(vbar, 4)}$. Find the proportional increase $\\lambda$ in the fluctuating stream that makes the household indifferent: $\\ln(1+\\lambda)/(1-\\beta) + \\pi\'v = \\bar v$.`, latex: `\\lambda = \\frac{E c}{\\exp(E \\ln c)} - 1 = \\frac{${fmt(Ec, 3)}}{${fmt(Math.exp(0.5 * (u1 + u2)), 5)}} - 1`, result: `\\lambda = ${fmt(100 * lam, 3)}\\%` },
  ]
})
</script>

<template>
  <div class="chapter-page">
    <!-- Header -->
    <header class="ch-header">
      <div class="ch-num mono">Chapter 4</div>
      <h1 class="ch-title">Practical Dynamic Programming</h1>
      <p class="ch-subtitle">
        Algorithm efficiency: VFI vs Howard Policy Iteration vs Modified PI.
        Grid accuracy: uniform vs Chebyshev nodes.
        <span class="text-accent">Same model as Ch. 3 — now comparing how we solve it.</span>
      </p>
    </header>

    <ChapterIntro
      overview="Chapter 4 bridges theory and computation. It covers the nuts and bolts of numerically solving Bellman equations: discretizing state spaces, interpolation, root-finding for Euler equations, and convergence diagnostics. The chapter also discusses when analytic solutions exist (log utility + Cobb-Douglas capital)."
      :keyIdeas="[
        'Discretizing the state space converts the functional equation into a finite-dimensional fixed-point problem solvable by matrix operations — the foundation of almost all computational macroeconomics.',
        'The curse of dimensionality: doubling the number of state variables squares the number of grid points needed. With n state variables and m grid points each, the state space has m^n points — unworkable beyond 3-4 states without special methods.',
        'Euler equation methods bypass the value function and solve the first-order condition directly, often with far fewer iterations. They rely on the envelope theorem and are the workhorse of modern DSGE computation.',
        'Log utility and Cobb-Douglas production yield a closed-form solution where the policy function is a linear fraction of wealth — useful as a benchmark to verify numerical algorithms.'
      ]"
    />

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 1: ALGORITHM RACE                                -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Algorithm Race: VFI vs Modified PI vs Howard PI
        <span class="section-badge">FLAGSHIP VISUALIZATION</span>
      </h2>
      <p class="section-desc">
        All three algorithms start from V₀ = 0 and solve the same Brock-Mirman problem.
        VFI applies the Bellman operator once per step. Modified PI applies it once, then
        evaluates the policy k times. Howard PI evaluates until full convergence per improvement.
        Watch how dramatically fewer outer iterations PI requires.
      </p>

      <!-- Key equations -->
      <div class="eq-grid">
        <EquationCard
          latex="(TV)(k) = \max_{k'} \left\{ \ln(Ak^\alpha - k') + \beta V(k') \right\}"
          label="Bellman Operator T (VFI)"
          tag="4.2.1"
          description="One application of T per iteration. Convergence rate = β."
          :highlight="true"
          purpose="Decomposes the infinite-horizon problem into a single-period optimization plus a continuation value, giving a functional equation for V."
          intuition="The key insight of dynamic programming: if V* is the true value function, then V*(k) satisfies this equation. Conversely, any solution to this equation is V*. VFI exploits this by iterating T[V] until convergence."
          notation="V(k) — value function given capital k; k' — next-period capital; A — total factor productivity; α — capital share; β — discount factor"
        />
        <EquationCard
          latex="(T_\sigma^k V)(i) = r(i,\sigma(i)) + \beta V(\sigma(i)), \quad k\text{ times}"
          label="Policy Evaluation Step (Modified PI)"
          tag="4.3.2"
          description="After improving the policy, evaluate it k times before the next improvement. k=1 recovers VFI, k=∞ gives full PI."
          color="var(--cyan)"
          purpose="Updates the value estimate by repeatedly applying the current policy without changing it, trading off evaluation cost against iteration count."
          intuition="More evaluation steps (larger k) give a better value estimate before the next policy improvement, reducing the total number of outer iterations. k=∞ solves the policy exactly and yields quadratic convergence."
          notation="T_σ — policy evaluation operator for policy σ; k — number of evaluation steps; r(i,σ(i)) — period return; β — discount factor; V — current value estimate"
        />
        <EquationCard
          latex="V_\sigma = (I - \beta P_\sigma)^{-1} r_\sigma"
          label="Full Policy Evaluation (Howard PI)"
          tag="4.3.5"
          description="Solve the linear system exactly after each policy improvement. 5–8 outer iterations typically suffice."
          color="var(--yellow)"
          purpose="Computes the exact value of a fixed policy by solving a linear system, enabling the next policy improvement to start from the true value."
          intuition="Evaluating a policy exactly is equivalent to summing the geometric series of discounted returns. Since (I-βP_σ) is invertible when β < 1, the solution is direct. This eliminates all inner-loop error and gives Howard PI its speed advantage."
          notation="V_σ — value vector under policy σ; I — identity matrix; β — discount factor; P_σ — transition matrix under σ; r_σ — period-return vector under σ"
        />
      </div>

      <!-- Parameters -->
      <div class="params-grid">
        <SliderControl v-model="beta"  :min="0.80" :max="0.99" :step="0.005" label="\beta" />
        <SliderControl v-model="alpha" :min="0.20" :max="0.60" :step="0.01"  label="\alpha" />
        <SliderControl v-model="A"     :min="0.5"  :max="3.0"  :step="0.05"  label="A \text{ (TFP)}" />
        <SliderControl v-model="gridN" :min="20"   :max="150"  :step="5"     label="N \text{ (grid)}" :decimals="0" />
        <SliderControl v-model="mpiK"  :min="1"    :max="100"  :step="1"     label="k \text{ (eval steps)}" :decimals="0" />
      </div>

      <!-- Animation controls -->
      <StepAnimator
        :state="raceAnim.state.value"
        :iter="raceAnim.iter.value"
        :maxIter="300"
        @play="raceAnim.play()"
        @pause="raceAnim.pause()"
        @step="raceAnim.step()"
        @reset="() => { raceAnim.reset(); resetRace() }"
      />

      <!-- Speed summary cards (shown after convergence) -->
      <div class="speed-cards" v-if="speedVFI_PI !== null">
        <div class="speed-card">
          <span class="speed-num accent">{{ vfiIter }}</span>
          <span class="speed-label">VFI iterations</span>
        </div>
        <div class="speed-card">
          <span class="speed-num cyan">{{ mpiIter }}</span>
          <span class="speed-label">Modified PI (k={{ mpiK }}) improvements</span>
          <span class="speed-ratio">{{ speedVFI_MPI }}× fewer outer iterations</span>
        </div>
        <div class="speed-card">
          <span class="speed-num yellow">{{ piIter }}</span>
          <span class="speed-label">Howard PI improvements</span>
          <span class="speed-ratio">{{ speedVFI_PI }}× fewer outer iterations</span>
        </div>
      </div>

      <!-- Charts row -->
      <div class="charts-row">
        <!-- Value function comparison -->
        <div class="chart-panel">
          <div class="chart-label">Value Function V(k) — all three vs V*</div>
          <svg viewBox="0 0 520 280" style="width:100%; height:auto">
            <g :transform="`translate(${m.l},${m.t})`">
              <line v-for="t in xTicks" :key="'vxg-'+t"
                :x1="xSc(t)" :x2="xSc(t)" :y1="0" :y2="iH"
                stroke="var(--border)" />
              <line v-for="y in yTicks" :key="'vyg-'+y"
                :x1="0" :x2="iW" :y1="ySc(y)" :y2="ySc(y)"
                stroke="var(--border)" />

              <!-- Analytic (dashed white) -->
              <path :d="makePath(vAnalytic)" fill="none"
                stroke="var(--text)" stroke-width="1" stroke-dasharray="5 3" opacity="0.4" />

              <!-- Three algorithms -->
              <path :d="makePath(vfiV)"  fill="none" stroke="var(--accent)" stroke-width="2.5" opacity="0.9" />
              <path :d="makePath(mpiV)"  fill="none" stroke="var(--cyan)"   stroke-width="2"   opacity="0.85" />
              <path :d="makePath(piV)"   fill="none" stroke="var(--yellow)" stroke-width="2"   opacity="0.85" />

              <!-- Legend -->
              <g transform="translate(4,4)">
                <rect x="0" y="0" width="118" height="66" rx="3" fill="var(--panel)" opacity="0.92" />
                <line x1="5" x2="20" y1="12" y2="12" stroke="var(--text)"   stroke-width="1" stroke-dasharray="5 3" opacity="0.5"/>
                <text x="24" y="15" font-size="9" fill="var(--dim)">V* (analytic)</text>
                <line x1="5" x2="20" y1="26" y2="26" stroke="var(--accent)" stroke-width="2.5"/>
                <text x="24" y="29" font-size="9" fill="var(--muted)">VFI</text>
                <line x1="5" x2="20" y1="40" y2="40" stroke="var(--cyan)"   stroke-width="2"/>
                <text x="24" y="43" font-size="9" fill="var(--muted)">Modified PI (k={{ mpiK }})</text>
                <line x1="5" x2="20" y1="54" y2="54" stroke="var(--yellow)" stroke-width="2"/>
                <text x="24" y="57" font-size="9" fill="var(--muted)">Howard PI (full)</text>
              </g>

              <g :transform="`translate(0,${iH})`">
                <line :x2="iW" stroke="var(--border)" />
                <text v-for="t in xTicks" :key="'vxt-'+t"
                  :x="xSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
                <text :x="iW/2" y="30" text-anchor="middle" font-size="9" fill="var(--muted)">k (capital)</text>
              </g>
              <g>
                <line :y2="iH" stroke="var(--border)" />
                <text v-for="y in yTicks" :key="'vyt-'+y"
                  x="-5" :y="ySc(y)+4" text-anchor="end" font-size="9" fill="var(--dim)">{{ y.toFixed(1) }}</text>
              </g>
            </g>
          </svg>
        </div>

        <!-- Iteration counters sidebar -->
        <div class="iter-sidebar">
          <div class="iter-block" v-for="(item, idx) in [
            { label: 'VFI', iter: vfiIter, err: vfiErrors.at(-1), color: colors.accent },
            { label: `Mod. PI (k=${mpiK})`, iter: mpiIter, err: mpiErrors.at(-1), color: colors.cyan },
            { label: 'Howard PI', iter: piIter, err: piErrors.at(-1), color: colors.yellow },
          ]" :key="idx" :style="{ '--alg-color': item.color }">
            <div class="iter-label">{{ item.label }}</div>
            <div class="iter-num mono">{{ item.iter }}</div>
            <div class="iter-err mono" v-if="item.err != null">{{ item.err.toExponential(1) }}</div>
            <div class="iter-done" v-if="item.err != null && item.err <= TOL">✓ converged</div>
          </div>
        </div>
      </div>

      <!-- Multi-series convergence chart -->
      <div class="chart-panel">
        <div class="chart-label">Convergence sup‖ΔV‖ — all three algorithms (log scale)</div>
        <svg viewBox="0 0 780 200" style="width:100%; height:auto">
          <g :transform="`translate(${m.l},${m.t})`">
            <!-- Grid -->
            <line v-for="y in convYTicks" :key="'cyg-'+y"
              :x1="0" :x2="iW * 1.5" :y1="convYSc(y)" :y2="convYSc(y)"
              stroke="var(--border)" />
            <!-- Tolerance line -->
            <line :x1="0" :x2="iW * 1.5"
              :y1="convYSc(TOL)" :y2="convYSc(TOL)"
              stroke="var(--green)" stroke-dasharray="4 3" opacity="0.6" />
            <text :x="iW * 1.5 + 2" :y="convYSc(TOL) + 4"
              font-size="9" fill="var(--green)">tol</text>

            <!-- Three convergence paths -->
            <path :d="makeConvPath(vfiErrors)"  fill="none" stroke="var(--accent)" stroke-width="2" />
            <path :d="makeConvPath(mpiErrors)"  fill="none" stroke="var(--cyan)"   stroke-width="2" />
            <path :d="makeConvPath(piErrors)"   fill="none" stroke="var(--yellow)" stroke-width="2" />

            <!-- Axes -->
            <g :transform="`translate(0,${iHc})`">
              <line :x2="iW * 1.5" stroke="var(--border)" />
              <text v-for="t in convXTicks" :key="'cxt-'+t"
                :x="convXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
              <text :x="iW * 0.75" y="30" text-anchor="middle" font-size="9" fill="var(--muted)">outer iteration</text>
            </g>
            <g>
              <line :y2="iHc" stroke="var(--border)" />
              <text v-for="y in convYTicks" :key="'cyt-'+y"
                x="-5" :y="convYSc(y)+4" text-anchor="end" font-size="8" fill="var(--dim)">{{ y.toExponential(0) }}</text>
            </g>
          </g>
        </svg>
      </div>

      <!-- Insight -->
      <div class="insight-box">
        <div class="insight-label">Why Policy Iteration is Faster</div>
        <p>
          VFI converges at rate β = {{ beta.toFixed(3) }} per iteration — a contraction, but slow when β is near 1.
          Howard PI solves <em>any</em> fixed policy exactly (in O(N) evaluation steps), so each outer iteration
          is geometrically more informative. The result: <strong>quadratic convergence</strong> near the fixed point,
          vs linear for VFI. Modified PI (k = {{ mpiK }}) interpolates between the two.
        </p>
        <p class="mt-8">
          <strong>Practical takeaway:</strong> For DSGE-scale problems (N ≥ 500 grid points per state dimension),
          Modified PI with k ≈ 20 is typically optimal — cheap evaluation steps, dramatically fewer outer iterations.
        </p>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 2: GRID ACCURACY EXPLORER                        -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Grid Accuracy Explorer</h2>
      <p class="section-desc">
        For fixed β and α, compare the approximation error ‖V_numerical − V*‖∞ at grid points
        as a function of N. Chebyshev nodes concentrate points near the boundaries (where the
        log function curves most), suppressing Runge's phenomenon.
      </p>

      <div class="eq-grid">
        <EquationCard
          latex="x_i^{\text{Cheb}} = \frac{a+b}{2} + \frac{b-a}{2} \cos\!\left(\frac{(2i-1)\pi}{2N}\right), \quad i = 1,\ldots,N"
          label="Chebyshev Nodes"
          tag="4.5.2"
          description="Zeros of the N-th Chebyshev polynomial, mapped to [a,b]. Dense near endpoints, sparse in middle — opposite of intuition, but optimal for smooth functions."
          color="var(--cyan)"
          purpose="Places grid nodes at locations that minimize the maximum interpolation error for smooth functions on [a,b]."
          intuition="Uniform grids over-sample the interior and under-sample the edges where functions curve most. Chebyshev nodes correct this by clustering near the boundaries, halving the approximation error with each added node exponentially fast."
          notation="x_i^Cheb — i-th Chebyshev node; a, b — interval endpoints; N — number of nodes; i — node index"
        />
        <EquationCard
          latex="\|V_N - V^*\|_\infty \sim \mathcal{O}(N^{-2}) \text{ (uniform)}, \quad e^{-cN} \text{ (Chebyshev)}"
          label="Decay Rates"
          tag="4.5.5"
          description="Algebraic decay for uniform grids, exponential for Chebyshev — visible as the steeper slope on the log-log chart."
          purpose="Bounds the discretization error as a function of grid size N, showing how quickly the numerical solution converges to the true value function."
          intuition="Algebraic O(N^{-2}) decay for uniform grids means doubling N halves the error twice. Exponential e^{-cN} decay for Chebyshev means each added node provides a constant multiplicative improvement — far superior for smooth value functions."
          notation="V_N — numerical value function on N-point grid; V* — true value function; N — number of grid points; c — decay constant depending on function smoothness"
        />
      </div>

      <!-- Log-log accuracy chart -->
      <div class="chart-panel">
        <div class="chart-label">‖V_N − V*‖∞ at grid points  vs  N  (log-log)</div>
        <svg viewBox="0 0 560 300" style="width:100%; height:auto">
          <g :transform="`translate(${accM.l},${accM.t})`">
            <!-- Grid -->
            <line v-for="t in accXTicks" :key="'axg-'+t"
              :x1="accXSc(t)" :x2="accXSc(t)" :y1="0" :y2="accIH"
              stroke="var(--border)" />
            <line v-for="y in accYTicks" :key="'ayg-'+y"
              :x1="0" :x2="accIW" :y1="accYSc(y)" :y2="accYSc(y)"
              stroke="var(--border)" />

            <!-- Uniform grid error -->
            <path :d="makeAccPath('uniformErr')" fill="none" stroke="var(--accent)" stroke-width="2.5" />
            <circle
              v-for="d in gridAccuracy" :key="'ua-'+d.N"
              :cx="accXSc(d.N)" :cy="accYSc(Math.max(d.uniformErr, 1e-15))"
              r="4" :fill="colors.accent"
            />

            <!-- Chebyshev grid error -->
            <path :d="makeAccPath('chebErr')" fill="none" stroke="var(--cyan)" stroke-width="2.5" />
            <circle
              v-for="d in gridAccuracy" :key="'ca-'+d.N"
              :cx="accXSc(d.N)" :cy="accYSc(Math.max(d.chebErr, 1e-15))"
              r="4" :fill="colors.cyan"
            />

            <!-- Legend -->
            <g transform="translate(4,4)">
              <rect x="0" y="0" width="130" height="38" rx="3" fill="var(--panel)" opacity="0.92" />
              <line x1="5" x2="20" y1="12" y2="12" stroke="var(--accent)" stroke-width="2.5" />
              <circle cx="12" cy="12" r="4" :fill="colors.accent" />
              <text x="26" y="15" font-size="9" fill="var(--muted)">Uniform grid</text>
              <line x1="5" x2="20" y1="26" y2="26" stroke="var(--cyan)" stroke-width="2.5" />
              <circle cx="12" cy="26" r="4" :fill="colors.cyan" />
              <text x="26" y="29" font-size="9" fill="var(--muted)">Chebyshev nodes</text>
            </g>

            <!-- Axes -->
            <g :transform="`translate(0,${accIH})`">
              <line :x2="accIW" stroke="var(--border)" />
              <text v-for="t in accXTicks" :key="'axt-'+t"
                :x="accXSc(t)" y="16" text-anchor="middle" font-size="9" fill="var(--dim)">{{ t }}</text>
              <text :x="accIW/2" y="30" text-anchor="middle" font-size="9" fill="var(--muted)">N (grid points)</text>
            </g>
            <g>
              <line :y2="accIH" stroke="var(--border)" />
              <text v-for="y in accYTicks" :key="'ayt-'+y"
                x="-5" :y="accYSc(y)+4" text-anchor="end" font-size="8" fill="var(--dim)">{{ y.toExponential(0) }}</text>
            </g>
          </g>
        </svg>
      </div>

      <!-- Insight -->
      <div class="insight-box">
        <div class="insight-label">The Curse of Dimensionality</div>
        <p>
          With one state variable, N = 100 grid points gives machine-precision errors in milliseconds.
          With <em>d</em> state variables, a full-grid approach requires N<sup>d</sup> points —
          N = 100, d = 3 means 10⁶ points; d = 5 means 10¹⁰. This is the curse of dimensionality.
        </p>
        <p class="mt-8">
          Chebyshev approximation (and its extensions: sparse grids, polynomial chaos) are the primary
          tools for escaping it in practice. For the DSGE models in Ch. 7–15 with 3–8 state variables,
          perturbation methods (log-linearization) are the most common workaround.
        </p>
      </div>
    </section>

    <!-- ══════════════════════════════════════════════════════════ -->
    <!-- SECTION 3: HOWARD IMPROVEMENT THEORY                     -->
    <!-- ══════════════════════════════════════════════════════════ -->
    <section class="section">
      <h2 class="section-title">Howard Improvement Algorithm — Theory</h2>
      <p class="section-desc">
        The policy improvement algorithm is a form of Newton's method applied to the Bellman operator.
        Each outer iteration solves a linear system, yielding quadratic convergence near the optimum.
      </p>
      <div class="eq-grid">
        <EquationCard
          latex="v_{P} = \max_{P \in \mathcal{M}} \left\{ c_P + \beta P v_P \right\}"
          label="Bellman Equation (Matrix Form)"
          tag="4.4.1"
          description="The value vector v_P satisfies this fixed-point equation. The Bellman operator T maps v to the RHS."
          :highlight="true"
          purpose="Expresses the Bellman equation in matrix form, making the linear-system structure of policy evaluation explicit."
          intuition="Writing v = c_P + βP_σ v as a linear system (I-βP_σ)v = c_P reveals that solving for V under a fixed policy is a simple matrix inversion — no optimization required. This is the key that makes Howard PI fast."
          notation="v_P — value vector; c_P — period-return vector; β — discount factor; P — transition matrix; ℳ — set of admissible policies"
        />
        <EquationCard
          latex="(I - \beta P_n)\, v_{P_n} = c_{P_n}"
          label="Policy Evaluation (Linear System)"
          tag="4.4.3"
          description="Given policy σ_n, evaluate it exactly by solving this linear system. This is the inner loop of Howard PI."
          color="var(--cyan)"
          purpose="Computes the exact value of a fixed policy by solving a linear system, enabling the next policy improvement to start from the true value."
          intuition="Evaluating a policy exactly is equivalent to summing the geometric series of discounted returns. Since (I-βP_σ) is invertible when β < 1, the solution is direct. This eliminates all inner-loop error and gives Howard PI its speed advantage."
          notation="I — identity matrix; β — discount factor; P_n — transition matrix under policy n; v_{P_n} — value vector; c_{P_n} — period-return vector"
        />
        <EquationCard
          latex="v_{P_{n+1}} = v_{P_n} + (I - \beta P_{n+1})^{-1} B v_{P_n}"
          label="Newton Step Interpretation"
          tag="4.4.6"
          description="The policy improvement step is a Newton step on the Bellman fixed-point equation G(v)=Tv-v=0. Explains super-linear convergence."
          color="var(--yellow)"
          purpose="Shows that each Howard PI improvement step is a Newton iteration on the Bellman fixed-point equation, explaining its super-linear convergence rate."
          intuition="Near the true solution a Newton step roughly squares the error (quadratic convergence), while VFI only shrinks it by the factor β. With finitely many states and actions, policy iteration also stops after finitely many steps. This is why Howard PI typically needs a handful of iterations, while VFI can require hundreds when β ≈ 1."
          notation="v_{P_n} — current value vector; P_{n+1} — improved policy's transition matrix; B — Bellman residual operator, Bv = max_P{c_P + βPv} − v; I — identity; β — discount factor"
        />
      </div>
    </section>

    <!-- SECTION 4: HOWARD PI ON A SAVINGS PROBLEM -->
    <section class="section">
      <h2 class="section-title">Policy Iteration on a Savings Problem with Unemployment Risk <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        The household of §4.6.1 earns w = 1 when employed and b when unemployed, saves in a single asset with return r and cannot borrow.
        Employment follows a Markov chain (stay employed 0.95, find a job 0.5). The state space is 60 asset levels × 2 employment states.
        Howard's algorithm starts from the policy a′ = 0, evaluates each policy by solving (I − βP<sub>n</sub>)v = c<sub>n</sub> (4.4.5, here iterated to a
        tolerance of 10<sup>−10</sup>), and switches to the greedy policy until the policy stops changing. The right chart shows the stationary distribution
        of assets implied by the optimal policy.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'c_t + a_{t+1} = (r+1)a_t + w s_t, \\qquad a_{t+1} \\ge 0'" label="Budget and borrowing constraint (§4.6.1)"
          purpose="Defines the household's choice set each period: split cash on hand between consumption and saving, with no borrowing."
          intuition="Because β(1 + r) < 1 here, the household is impatient relative to the interest rate and does not accumulate assets without bound; it saves only as a buffer against unemployment."
          notation="a_t — assets; r — interest rate; w — wage; s_t ∈ {1, b} — employment state (b = unemployment benefit)" />
        <EquationCard :latex="'v_{P_n} = (I - \\beta P_n)^{-1} c_{P_n}'" label="Policy evaluation" tag="4.4.5" color="cyan"
          purpose="Gives the value of following policy n forever, as the solution of a linear system."
          intuition="P_n is the transition matrix over (a, s) induced by the policy: from (a_i, s) the household moves to (g_n(a_i, s), s′) with probability P(s, s′). Each row has only two nonzero entries."
          notation="P_n — transition matrix under policy n; c_{P_n} — vector of period utilities under policy n; β — discount factor" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="sfBeta" :min="0.9" :max="0.97" :step="0.005" label="\beta" />
          <SliderControl v-model="sfR" :min="0" :max="0.02" :step="0.001" label="r" />
          <SliderControl v-model="sfSigma" :min="1" :max="4" :step="0.1" label="\sigma \;(\text{CRRA})" :decimals="1" />
          <SliderControl v-model="sfB" :min="0.05" :max="0.8" :step="0.01" label="b \;(\text{benefit})" :decimals="2" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">Howard iterations to convergence</div><div class="stat-val mono" :style="{ color: colors.accent }">{{ sfSolution.iters }}</div></div>
          <div class="stat-card"><div class="stat-label">mean assets (stationary)</div><div class="stat-val mono" :style="{ color: colors.yellow }">{{ fmt(sfSolution.meanA, 3) }}</div></div>
          <div class="stat-card"><div class="stat-label">share at the borrowing limit a = 0</div><div class="stat-val mono" :style="{ color: colors.cyan }">{{ fmt(100 * sfSolution.atZero, 1) }}%</div></div>
        </div>
      </div>
      <p v-if="sfSolution.topHit" class="section-desc" :style="{ color: colors.red }">The policy reaches the top of the asset grid; results near a = {{ SF_AMAX }} are affected by the grid bound.</p>
      <div class="two-charts">
        <PlotXY :series="sfPolicySeries" diagonal :x-domain="[0, SF_AMAX]" :y-domain="[0, SF_AMAX]"
          x-label="assets a" y-label="a′" title="Optimal saving policy" legend="top-left" />
        <PlotXY :series="sfCdfSeries" :x-domain="[0, Math.min(SF_AMAX, Math.max(1, 1.4 * sfSolution.aTop))]" :y-domain="[0, 1.02]"
          x-label="assets a" y-label="cumulative probability" title="Stationary distribution of assets (CDF)" legend="bottom-right" />
      </div>
      <div class="single-chart">
        <PlotXY :series="sfResidualSeries" :x-decimals="0" :height="260"
          x-label="Howard iteration n" y-label="log₁₀ max(Tv − v)" title="Bellman residual after each policy evaluation" legend="none" />
      </div>
    </section>

    <!-- SECTION 5: CHEBYSHEV APPROXIMATION -->
    <section class="section">
      <h2 class="section-title">Chebyshev Polynomial Approximation <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Section 4.7 replaces a grid with a polynomial: the value function is represented by a few coefficients c<sub>j</sub> on Chebyshev polynomials
        T<sub>j</sub>. Here we interpolate f(k) = ln k, which has the shape of the Brock–Mirman value function E + F ln k, at the n + 1 zeros of
        T<sub>n+1</sub> on [k<sub>lo</sub>, 4]. Smooth functions are approximated with errors that fall geometrically in n. The closer k<sub>lo</sub> is
        to 0, where ln k bends sharply, the more terms are needed.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'T_0(z) = 1,\\; T_1(z) = z,\\; T_{j+1}(z) = 2zT_j(z) - T_{j-1}(z)'" label="Chebyshev polynomials (§4.7.2)"
          purpose="Builds the basis functions. On [−1, 1], T_j(z) = cos(j arccos z)."
          intuition="The T_j are orthogonal on the Chebyshev nodes, so the coefficients of the interpolant are simple weighted sums of function values; no linear system has to be solved."
          notation="z ∈ [−1, 1] — rescaled state, z = 2(k − k_lo)/(4 − k_lo) − 1; T_j — Chebyshev polynomial of degree j" />
        <EquationCard :latex="'\\hat f(k) = \\sum_{j=0}^{n} c_j T_j(z(k)), \\quad c_j = \\frac{2 - \\mathbb{1}_{j=0}}{n+1}\\sum_{i=1}^{n+1} f(k_i)\\,T_j(z_i)'" label="Chebyshev interpolation" color="cyan"
          purpose="Gives the coefficients of the polynomial that matches f exactly at the n + 1 nodes z_i = −cos((2i − 1)π/(2n + 2))."
          intuition="The nodes cluster near the ends of the interval, which avoids the large oscillations (Runge’s phenomenon) of interpolation on an evenly spaced grid."
          notation="c_j — Chebyshev coefficients; k_i — interpolation nodes; n — polynomial degree" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="chDeg" :min="1" :max="20" :step="1" label="n \;(\text{degree})" :decimals="0" />
          <SliderControl v-model="chLo" :min="0.02" :max="1" :step="0.01" label="k_{lo}" :decimals="2" />
        </div>
        <div class="stats-col">
          <div class="stat-card"><div class="stat-label">max error at degree n</div><div class="stat-val mono" :style="{ color: colors.cyan }">{{ chErrNow.toExponential(2) }}</div></div>
          <div class="stat-card"><div class="stat-label">coefficients c₀ … c₃</div><div class="stat-val mono" style="font-size: 13px">{{ chCurrent.c.slice(0, 4).map((x) => fmt(x, 3)).join(', ') }}</div></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="chFitSeries" :x-domain="[chLo, 4]" x-label="k" y-label="ln k" title="Interpolant and nodes" legend="bottom-right" />
        <PlotXY :series="chErrSeries" :x-domain="[0.5, 20.5]" :x-decimals="0"
          :markers="[{ x: chDeg, y: Math.log10(chErrNow), label: `n = ${chDeg}`, color: colors.yellow, r: 5 }]"
          x-label="degree n" y-label="log₁₀ max error" title="Approximation error vs degree" legend="none" />
      </div>
    </section>

    <!-- WORKED EXAMPLES -->
    <section class="section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Howard's algorithm by hand: when to replace a machine" reference="§4.4"
        problem="A new machine (state 1) earns 10 per period and wears out with probability 0.3. A worn machine (state 2) earns 4. In state 2 the owner can keep running it or pay $R$ to replace it, in which case it is new next period. Run policy iteration starting from the policy 'never replace'."
        :steps="machineSteps"
        conclusion="Each improvement step compares actions using the value of the current policy, and each evaluation step solves a 2 × 2 linear system. With two states and two actions the algorithm stops after at most two improvements.">
        <SliderControl v-model="mrBeta" :min="0.5" :max="0.98" :step="0.01" label="\beta" :decimals="2" />
        <SliderControl v-model="mrR" :min="0" :max="30" :step="0.5" label="R" :decimals="1" />
      </WorkedExample>
      <WorkedExample title="Expected utility of a consumption Markov chain" reference="§4.6.1, §4.6.3"
        problem="Consumption follows a symmetric two-state Markov chain. Compute expected discounted log utility in each state by solving a linear system, and then the percentage increase in consumption that would compensate the household for the fluctuations, as in the costs-of-business-cycles example."
        :steps="euSteps"
        conclusion="Under log utility the cost of fluctuations, averaged over the stationary distribution, is the ratio of the arithmetic to the geometric mean of consumption minus one. For fluctuations of a few percent it is tiny, which is Lucas’s point about the welfare cost of business cycles.">
        <SliderControl v-model="euCh" :min="1" :max="1.5" :step="0.01" label="c_h" :decimals="2" />
        <SliderControl v-model="euCl" :min="0.5" :max="1" :step="0.01" label="c_l" :decimals="2" />
        <SliderControl v-model="euStay" :min="0.5" :max="0.99" :step="0.01" label="p" :decimals="2" />
        <SliderControl v-model="euBeta" :min="0.8" :max="0.99" :step="0.01" label="\beta" :decimals="2" />
      </WorkedExample>
    </section>

    <!-- EXERCISES -->
    <section class="section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="4.A" title="Chebyshev nodes" difficulty="easy" reference="§4.7.2"
        prompt="The three zeros of $T_3$ on $[-1, 1]$ are $z_i = -\cos((2i-1)\pi/6)$, $i = 1, 2, 3$. Map them to the capital interval $[0, 4]$ with $k = 2 + 2z$. What is the smallest node?"
        :answer="2 - Math.sqrt(3)" answer-label="$k_1 =$"
        :hints="['$z_1 = -\\cos(\\pi/6) = -\\sqrt3/2$.']"
        :solution="['The zeros are $z = -\\sqrt3/2,\\ 0,\\ \\sqrt3/2 \\approx -0.8660, 0, 0.8660$.', 'Mapped to $[0, 4]$: $k = 2 + 2z = 0.2679,\\ 2,\\ 3.7321$. The smallest node is $2 - \\sqrt 3 \\approx 0.2679$. The nodes are closer to the ends of the interval than an evenly spaced grid would be.']" />
      <ExerciseCard number="4.B" title="Evaluating a fixed policy" difficulty="medium" reference="eq. 4.4.5"
        prompt="A fixed policy induces the transition matrix $P = \begin{bmatrix} 0.9 & 0.1 \\ 0.2 & 0.8 \end{bmatrix}$ and period returns $c = (1, 0)'$. With $\beta = 0.95$, compute $v_1$ from $v = (I - \beta P)^{-1}c$."
        :answer="0.24 / (0.145 * 0.24 - 0.095 * 0.19)" answer-label="$v_1 =$" :answer-decimals="3"
        :hints="['$I - \\beta P = \\begin{bmatrix} 0.145 & -0.095 \\\\ -0.19 & 0.24 \\end{bmatrix}$.', 'Its determinant is $0.145 \\times 0.24 - 0.095 \\times 0.19 = 0.01675$. Use the 2 × 2 inverse formula.']"
        :solution="['$\\det(I - \\beta P) = 0.0348 - 0.01805 = 0.01675$.', '$v_1 = (0.24 \\times 1 + 0.095 \\times 0)/0.01675 = 14.328$ and $v_2 = (0.19 \\times 1 + 0.145 \\times 0)/0.01675 = 11.343$.', 'Check: the stationary distribution is $(2/3, 1/3)$, so the average value is $(2/3)/(1 - 0.95) = 13.33$, between $v_2$ and $v_1$.']" />
      <ExerciseCard number="4.C" title="Replacement threshold" difficulty="hard" reference="§4.4"
        prompt="In the machine-replacement example (returns 10 and 4, wear-out probability 0.3) with $\beta = 0.9$, find the replacement cost $R^*$ above which 'never replace' is the optimal policy."
        :answer="0.9 * 6 / 0.37" answer-label="$R^* =$" :answer-decimals="3"
        :hints="['Evaluate the policy never replace: $v_2 = 4/(1-\\beta)$ and $v_1 = (10 + 0.3\\beta v_2)/(1 - 0.7\\beta)$.', 'The policy is optimal if no improvement exists in state 2: $4 + \\beta v_2 \\ge 4 - R + \\beta v_1$, i.e. $R \\ge \\beta(v_1 - v_2)$.']"
        :solution="['Under never replace, $v_2 = 40$ and $v_1 = (10 + 0.27 \\times 40)/0.37 = 56.216$.', 'Policy iteration finds no improvement exactly when $R \\ge \\beta(v_1 - v_2)$. Since $v_1 - v_2 = (10 - 4)/(1 - \\beta + 0.3\\beta) = 6/0.37 = 16.216$, the threshold is $R^* = 0.9 \\times 16.216 \\approx 14.595$.', 'For $R < R^*$ the first improvement step switches to replacing; for $R \\ge R^*$ the algorithm stops at once.']" />
      <ExerciseCard number="4.D" title="Welfare cost of consumption fluctuations" difficulty="medium" reference="§4.6.3"
        prompt="Consumption is $1.1$ or $0.9$, each with stationary probability one half, and $u = \ln c$. By what fraction $\lambda$ would the fluctuating stream have to be scaled up to give the same expected utility as a constant stream of $1$? (Average over the stationary distribution.)"
        :answer="1 / Math.sqrt(0.99) - 1" answer-label="$\lambda =$" :answer-decimals="5" :abs-tol="0.00002"
        :hints="['Solve $\\ln(1 + \\lambda) + \\tfrac12(\\ln 1.1 + \\ln 0.9) = \\ln 1$.']"
        :solution="['$\\tfrac12(\\ln 1.1 + \\ln 0.9) = \\tfrac12 \\ln 0.99 = -0.005025$.', 'So $\\ln(1+\\lambda) = 0.005025$ and $\\lambda = 1/\\sqrt{0.99} - 1 \\approx 0.00504$, about half a percent of consumption. The factor $1/(1-\\beta)$ cancels from both sides.']" />
      <ExerciseCard number="4.E" title="Why policy iteration converges fast" difficulty="medium" reference="eq. 4.4.6"
        prompt="Equation (4.4.6) writes Howard’s update as $v_{P_{n+1}} = v_{P_n} + (I - \beta P_{n+1})^{-1} B v_{P_n}$. Which statement is correct?"
        :choices="['It is a fixed-point iteration with modulus $\\beta$, exactly like value iteration.', 'It is Newton’s method applied to $Bv = 0$, where $(\\beta P_{n+1} - I)$ plays the role of the derivative of $B$; convergence is quadratic near the solution.', 'It converges only if $\\beta P_{n+1}$ is symmetric.', 'It requires the value function to be concave.']"
        :correct-choice="1"
        :hints="['Compare with Newton’s method $v_{n+1} = v_n - G\'(v_n)^{-1}G(v_n)$.']"
        :solution="['$Bv = \\max_P\\{c_P + \\beta P v\\} - v$ has derivative $\\beta P_{n+1} - I$ at $v_{P_n}$, where $P_{n+1}$ is the maximising policy.', 'So $v_{P_n} - (\\beta P_{n+1} - I)^{-1} B v_{P_n} = v_{P_n} + (I - \\beta P_{n+1})^{-1} B v_{P_n}$: a Newton step. Newton steps converge quadratically near the solution, and with finitely many policies the algorithm terminates in finitely many steps.']" />
    </section>

  <EquationDrawer :chapter="4" />
  </div>
</template>

<style scoped>

.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }

.section { display: flex; flex-direction: column; gap: 16px; }
.section-title {
  font-size: 17px; font-weight: 600; color: var(--text);
  display: flex; align-items: center; gap: 10px; flex-wrap: wrap;
}
.section-badge {
  font-size: 9px; font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase;
  color: var(--accent);
  background: color-mix(in srgb, var(--accent) 12%, transparent);
  border: 1px solid color-mix(in srgb, var(--accent) 30%, transparent);
  border-radius: 3px; padding: 2px 6px;
}
.section-desc { font-size: 13px; color: var(--muted); line-height: 1.6; }

.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: 12px;
}

.params-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(160px, 1fr));
  gap: 16px;
  background: var(--card);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 16px;
}

/* ── Speed cards ── */
.speed-cards {
  display: flex; gap: 12px; flex-wrap: wrap;
}
.speed-card {
  flex: 1; min-width: 160px;
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 12px 16px;
  display: flex; flex-direction: column; gap: 2px;
}
.speed-num {
  font-size: 28px; font-weight: 700; line-height: 1;
  font-family: var(--font-mono);
}
.speed-num.accent { color: var(--accent); }
.speed-num.cyan   { color: var(--cyan); }
.speed-num.yellow { color: var(--yellow); }
.speed-label { font-size: 11px; color: var(--muted); }
.speed-ratio { font-size: 11px; color: var(--green); font-weight: 600; margin-top: 4px; }

/* ── Charts ── */
.charts-row { display: flex; gap: 16px; flex-wrap: wrap; align-items: flex-start; }
.chart-panel {
  background: var(--card); border: 1px solid var(--border);
  border-radius: var(--radius); overflow: hidden; flex: 1; min-width: 300px;
}
.chart-label {
  padding: 8px 14px; font-size: 11px; font-weight: 600; color: var(--muted);
  border-bottom: 1px solid var(--border);
  text-transform: uppercase; letter-spacing: 0.06em;
}

/* ── Iteration sidebar ── */
.iter-sidebar {
  display: flex; flex-direction: column; gap: 10px;
  min-width: 160px;
}
.iter-block {
  background: var(--panel); border: 1px solid var(--border);
  border-left: 3px solid var(--alg-color, var(--border));
  border-radius: var(--radius); padding: 10px 12px;
}
.iter-label { font-size: 10px; color: var(--muted); text-transform: uppercase; letter-spacing: 0.06em; }
.iter-num { font-size: 24px; font-weight: 700; color: var(--alg-color, var(--text)); line-height: 1.2; }
.iter-err { font-size: 11px; color: var(--dim); }
.iter-done { font-size: 10px; color: var(--green); font-weight: 600; margin-top: 2px; }

/* ── Insight ── */
.insight-box {
  background: var(--panel); border: 1px solid var(--border); border-radius: var(--radius);
  padding: 14px 16px; font-size: 12.5px; color: var(--muted); line-height: 1.7;
  display: flex; flex-direction: column; gap: 4px;
}
.insight-label {
  font-size: 10px; font-weight: 700; text-transform: uppercase;
  letter-spacing: 0.07em; color: var(--dim); margin-bottom: 4px;
}
.mt-8 { margin-top: 8px; }
.text-accent { color: var(--accent); }
/* New sections (visualizations, examples, exercises) */
.controls-row { display: flex; gap: 32px; align-items: flex-start; flex-wrap: wrap; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px 20px; min-width: 300px; flex: 1 1 380px; }
.stats-col { display: flex; flex-direction: column; gap: 10px; min-width: 220px; }
.stat-card { background: var(--card); border: 1px solid var(--border); border-radius: var(--radius); padding: 10px 14px; }
.stat-label { font-size: 11px; color: var(--muted); margin-bottom: 4px; }
.stat-val { font-size: 17px; font-weight: 600; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; }
.single-chart { max-width: 560px; }
</style>