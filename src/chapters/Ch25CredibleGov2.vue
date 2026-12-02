<script setup lang="ts">
// Chapter 25: Credible Government Policies II
// Chang's monetary model: stationary equilibria, the sets Ω and S, operators D(Z) and D̃(Z),
// the Ramsey plan and sustainable plans — all computed client-side from §25.2–25.7.
import { ref, computed, watch, onBeforeUnmount } from 'vue'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import { colors } from '@/theme/anthropic'
import EquationDrawer from '@/components/EquationDrawer.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import PlotXY, { type PlotSeries, type PlotMarker, type PlotRefLine } from '@/components/PlotXY.vue'
import WorkedExample, { type ExampleStep } from '@/components/WorkedExample.vue'
import ExerciseCard from '@/components/ExerciseCard.vue'
import { fmt } from '@/composables/useMath'

// ═══════════════════════════════════════════════════════════════
// CHANG'S ECONOMY (§25.2) — shared primitives
// Illustrative forms: u(c) = ln c, f(x) = 180 − (κx)², v(m) = (1/500)(m̄ m − m²/2)^{1/2}.
// Constant h: x = m(h − 1) (25.6.8); Euler (25.2.6) at equality ⇒ (1 − βh) u'(f(x)) = v'(m).
// ═══════════════════════════════════════════════════════════════
const CH_A = 1 / 500

function chModel(beta: number, mbar: number, kap: number) {
  const f = (x: number) => 180 - (kap * x) ** 2
  const v = (m: number) => CH_A * Math.sqrt(Math.max(mbar * m - 0.5 * m * m, 0))
  const vp = (m: number) => CH_A * 0.5 * (mbar - m) / Math.sqrt(mbar * m - 0.5 * m * m)
  const hF = 1 / beta   // Friedman rule
  function stat(h: number) {
    let m: number
    if (h >= hF - 1e-12) m = mbar   // satiation: the Euler inequality holds strictly
    else {
      const F = (mm: number) => vp(mm) - (1 - beta * h) / f(mm * (h - 1))
      // keep output positive: f(m(h − 1)) > 0 ⇔ m < √180 / (κ|h − 1|)
      let lo = 1e-9
      let hi = h === 1 ? mbar : Math.min(mbar, 0.999999 * Math.sqrt(180) / (kap * Math.abs(h - 1)))
      for (let k = 0; k < 70; k++) { const mid = 0.5 * (lo + hi); if (F(mid) > 0) lo = mid; else hi = mid }
      m = 0.5 * (lo + hi)
    }
    const x = m * (h - 1), y = f(x)
    return { h, m, x, y, theta: (m + x) / y, flow: Math.log(y) + v(m), w: (Math.log(y) + v(m)) / (1 - beta) }
  }
  return { f, v, vp, hF, stat }
}
type StatEq = ReturnType<ReturnType<typeof chModel>['stat']>

// ═══════════════════════════════════════════════════════════════
// SECTION 1: SEIGNIORAGE ACROSS STATIONARY COMPETITIVE EQUILIBRIA
// Revenue R(h) ≡ −x(h) = m(h)(1 − h) (25.2.4), with m(h) from the Euler equation (25.2.6)
// at a constant h. No new functional forms: the same stationary solver as Section 3.
// ═══════════════════════════════════════════════════════════════
const lafBeta = ref(0.8)
const lafMbar = ref(30)
const lafKappa = ref(0.4)
const lafR = ref(1.1)
const LAF_HMIN = 0.1

const lafM = computed(() => chModel(lafBeta.value, lafMbar.value, lafKappa.value))
const lafGrid = computed(() => {
  const M = lafM.value, out: StatEq[] = []
  for (let i = 0; i <= 240; i++) out.push(M.stat(LAF_HMIN + (M.hF - LAF_HMIN) * i / 240))
  return out
})
const lafPeak = computed(() => {
  const M = lafM.value, g = lafGrid.value
  let ip = 0
  for (let i = 1; i < g.length; i++) if (-g[i].x > -g[ip].x) ip = i
  let a = g[Math.max(0, ip - 1)].h, c = g[Math.min(g.length - 1, ip + 1)].h
  for (let k = 0; k < 50; k++) {
    const p = a + (c - a) * 0.382, q = a + (c - a) * 0.618
    if (-M.stat(p).x > -M.stat(q).x) c = q; else a = p
  }
  return M.stat(0.5 * (a + c))
})
// The two stationary equilibria that raise revenue R: bisection on each side of the peak
const lafRoots = computed(() => {
  const M = lafM.value, pk = lafPeak.value, R = lafR.value, Rpk = -pk.x, r0 = -lafGrid.value[0].x
  const root = (lo: number, hi: number, rising: boolean) => {
    for (let k = 0; k < 60; k++) { const md = 0.5 * (lo + hi); if ((-M.stat(md).x < R) === rising) lo = md; else hi = md }
    return M.stat(0.5 * (lo + hi))
  }
  return {
    low: R <= Rpk && R >= r0 ? root(LAF_HMIN, pk.h, true) : null,   // high-inflation equilibrium
    high: R <= Rpk && R > 0 ? root(pk.h, 1, false) : null,          // low-inflation equilibrium
  }
})
const lafBest = computed(() => lafGrid.value.reduce((a, b) => (b.w > a.w ? b : a)))
const lafRevSeries = computed((): PlotSeries[] => [
  { name: 'revenue R(h) = m(h)(1 − h)', points: lafGrid.value.map((s) => [s.h, -s.x]), color: colors.cyan, width: 2.4 },
])
const lafRevMarkers = computed((): PlotMarker[] => {
  const pk = lafPeak.value, r = lafRoots.value, out: PlotMarker[] = [{ x: pk.h, y: -pk.x, label: 'R*', color: colors.accent, r: 5 }]
  if (r.low) out.push({ x: r.low.h, y: -r.low.x, label: 'high infl.', color: colors.magenta, r: 5 })
  if (r.high) out.push({ x: r.high.h, y: -r.high.x, label: 'low infl.', color: colors.green, r: 5 })
  return out
})
const lafWSeries = computed((): PlotSeries[] => [
  { name: 'stationary value w(h)', points: lafGrid.value.map((s) => [s.h, s.w]), color: colors.green, width: 2.4 },
])
const lafWMarkers = computed((): PlotMarker[] => {
  const r = lafRoots.value, b = lafBest.value, out: PlotMarker[] = [{ x: b.h, y: b.w, label: 'best h', color: colors.yellow, r: 5 }]
  if (r.low) out.push({ x: r.low.h, y: r.low.w, label: 'high infl.', color: colors.magenta, r: 5 })
  if (r.high) out.push({ x: r.high.h, y: r.high.w, label: 'low infl.', color: colors.green, r: 5 })
  return out
})
const lafRevX = computed((): [number, number] => [LAF_HMIN, Math.min(lafM.value.hF, 1.1)])
const lafRevY = computed((): [number, number] => { const p = -lafPeak.value.x; return [-0.3 * p, 1.35 * p] })
const lafWDomain = computed((): [number, number] => {
  const g = lafGrid.value, ws = g.map((s) => s.w), hi = Math.max(...ws)
  const lo = Math.min(...g.filter((s) => s.h >= 0.4).map((s) => s.w))
  return [lo - 0.05 * (hi - lo), hi + 0.08 * (hi - lo)]
})

// ═══════════════════════════════════════════════════════════════
// SECTION 2: COMPUTING Ω, S AND THE SUSTAINABLE SET (§25.6–25.7)
// D(Z) (25.6.6)–(25.6.9) and D̃(Z) (25.7.1)–(25.7.5) iterated on a log-spaced θ grid.
// A set Z ⊂ W × Ω is stored by its θ-sections, each approximated by an interval [w̲(θ), w̄(θ)].
// For a θ node, promise keeping (25.6.7) with x = m(h − 1) pins m for each h:
//   θ f(m(h − 1)) = m h  (u = ln) — a quadratic in m;
// the Euler condition (25.6.9) then pins θ' = m[u'(f) − v'(m)]/β (or θ' ≥ m̄ u'(f)/β at m = m̄).
// Π = [0.9, min(1/β, 2)]: the cap at 2 keeps f(x) > 0 on X when β < 1/2.
// ═══════════════════════════════════════════════════════════════
const APS_MBAR = 30
const APS_KAPPA = 0.4
const APS_HLO = 0.9
const APS_NT = 100
const APS_NH = 50
const APS_NM = 50

interface SetZ { lo: number[]; hi: number[]; ok: boolean[]; P: number }
interface Act { flow: number; tp: number; sat: boolean }
interface PathPt { t: number; theta: number; h: number; m: number; x: number; J: number }
interface ApsResult {
  beta: number; TH: number[]; S: SetZ; SS: SetZ; omega: [number, number]; hhi: number
  H: number; theta0: number; path: PathPt[]; best: { theta: number; w: number } | null; worst: number; P: number
}

function changSets(beta: number): ApsResult {
  const mbar = APS_MBAR, kap = APS_KAPPA, hlo = APS_HLO, hhi = Math.min(1 / beta, 2)
  const NT = APS_NT, NH = APS_NH, NM = APS_NM
  const f = (x: number) => 180 - (kap * x) ** 2
  const v = (m: number) => CH_A * Math.sqrt(Math.max(mbar * m - 0.5 * m * m, 0))
  const vp = (m: number) => CH_A * 0.5 * (mbar - m) / Math.sqrt(mbar * m - 0.5 * m * m)
  const thSat = (h: number) => mbar * h / f(mbar * (h - 1))
  // promise keeping θ = m h / f(m(h − 1)) solved for m (positive root of the quadratic)
  const mOf = (th: number, h: number) => {
    const a = th * kap * kap * (h - 1) ** 2
    return a < 1e-14 ? 180 * th / h : (-h + Math.sqrt(h * h + 720 * a * th)) / (2 * a)
  }
  const hSat = (th: number) => {
    let lo = hlo, hi = hhi
    for (let k = 0; k < 60; k++) { const md = 0.5 * (lo + hi); if (thSat(md) < th) lo = md; else hi = md }
    return 0.5 * (lo + hi)
  }
  // 1. Bounds of Ω: iterate the θ-only operator on intervals over a fine (h, m) grid
  const fine: [number, number, boolean][] = []
  for (let j = 0; j <= 150; j++) {
    const h = hlo + (hhi - hlo) * j / 150
    for (let k = 1; k <= 150; k++) {
      const m = mbar * k / 150, y = f(m * (h - 1))
      if (y <= 0) continue
      if (k < 150) { const tp = m * (1 / y - vp(m)) / beta; if (tp >= 0) fine.push([m * h / y, tp, false]) }
      else fine.push([m * h / y, m / (y * beta), true])
    }
  }
  let olo = 0, ohi = thSat(hhi)
  for (let it = 0; it < 500; it++) {
    let nlo = Infinity, nhi = -Infinity
    for (const [th, tp, sat] of fine) if (sat ? tp <= ohi : tp >= olo && tp <= ohi) { if (th < nlo) nlo = th; if (th > nhi) nhi = th }
    const d = Math.abs(nlo - olo) + Math.abs(nhi - ohi)
    olo = nlo; ohi = nhi
    if (d < 1e-12) break
  }
  const L0 = Math.log(olo), dl = (Math.log(ohi) - L0) / (NT - 1)
  const TH = Array.from({ length: NT }, (_, i) => Math.exp(L0 + dl * i))
  const hs = Array.from({ length: NH }, (_, j) => hlo + (hhi - hlo) * j / (NH - 1))
  // 2. Actions that deliver each θ node, and every deviation (h, m(h))
  const act: Act[][] = TH.map((th) => {
    const L: Act[] = []
    for (const h of hs) {
      const m = mOf(th, h)
      if (!(m > 0 && m < mbar)) continue
      const y = f(m * (h - 1))
      if (y <= 0) continue
      const tp = m * (1 / y - vp(m)) / beta
      if (tp >= 0) L.push({ flow: Math.log(y) + v(m), tp, sat: false })
    }
    if (th >= thSat(hlo) && th <= thSat(hhi)) {
      const y = f(mbar * (hSat(th) - 1))
      L.push({ flow: Math.log(y) + v(mbar), tp: mbar / (y * beta), sat: true })
    }
    return L
  })
  const dev: Act[][] = hs.map((h) => {
    const L: Act[] = []
    for (let k = 1; k <= NM; k++) {
      const m = mbar * k / NM, y = f(m * (h - 1))
      if (y <= 0) continue
      if (k < NM) { const tp = m * (1 / y - vp(m)) / beta; if (tp >= 0) L.push({ flow: Math.log(y) + v(m), tp, sat: false }) }
      else L.push({ flow: Math.log(y) + v(m), tp: m / (y * beta), sat: true })
    }
    return L
  })
  const interp = (a: number[], ok: boolean[], tp: number): number => {
    if (!(tp > 0)) return NaN
    let u = (Math.log(tp) - L0) / dl
    if (u < 0 && u > -1e-7) u = 0
    if (u > NT - 1 && u < NT - 1 + 1e-7) u = NT - 1
    const i = Math.floor(u)
    if (i < 0 || i > NT - 1) return NaN
    if (i === NT - 1) return ok[i] ? a[i] : NaN
    if (!ok[i] || !ok[i + 1]) return (u - i < 1e-9 && ok[i]) ? a[i] : NaN
    const t = (tp - TH[i]) / (TH[i + 1] - TH[i])
    return a[i] * (1 - t) + a[i + 1] * t
  }
  // at m = m̄ the Euler condition is an inequality: any θ' ≥ tpMin will do
  const ext = (a: number[], ok: boolean[], tpMin: number, sgn: number): number => {
    let b = NaN
    for (let i = Math.max(0, Math.ceil((Math.log(Math.max(tpMin, 1e-300)) - L0) / dl - 1e-9)); i < NT; i++)
      if (ok[i] && (isNaN(b) || sgn * (a[i] - b) > 0)) b = a[i]
    return b
  }
  const step = (Z: SetZ, ic: boolean): SetZ => {
    const lo = new Array<number>(NT).fill(NaN), hi = new Array<number>(NT).fill(NaN), ok = new Array<boolean>(NT).fill(false)
    // D̃: the best one-shot deviation h, answered by the worst household response and continuation in Z
    let P = -Infinity
    if (ic) for (const L of dev) {
      let p = Infinity
      for (const a of L) { const wl = a.sat ? ext(Z.lo, Z.ok, a.tp, -1) : interp(Z.lo, Z.ok, a.tp); if (!isNaN(wl)) p = Math.min(p, a.flow + beta * wl) }
      if (p < Infinity) P = Math.max(P, p)
    }
    for (let i = 0; i < NT; i++) {
      let mx = -Infinity, mn = Infinity
      for (const a of act[i]) {
        const wh = a.sat ? ext(Z.hi, Z.ok, a.tp, 1) : interp(Z.hi, Z.ok, a.tp)
        if (isNaN(wh)) continue
        const wl = a.sat ? ext(Z.lo, Z.ok, a.tp, -1) : interp(Z.lo, Z.ok, a.tp)
        mx = Math.max(mx, a.flow + beta * wh); mn = Math.min(mn, a.flow + beta * wl)
      }
      if (ic) mn = Math.max(mn, P)   // incentive constraint (25.7.3)
      if (mx > -Infinity && mx >= mn - 1e-12) { ok[i] = true; lo[i] = Math.min(mn, mx); hi[i] = mx }
    }
    return { lo, hi, ok, P }
  }
  const fix = (Z: SetZ, ic: boolean): SetZ => {
    for (let it = 0; it < 800; it++) {
      const N = step(Z, ic)
      let d = 0
      for (let i = 0; i < NT; i++) {
        if (N.ok[i] !== Z.ok[i]) { d = Infinity; break }
        if (N.ok[i]) d = Math.max(d, Math.abs(N.lo[i] - Z.lo[i]), Math.abs(N.hi[i] - Z.hi[i]))
      }
      Z = N
      if (d < 1e-8) break
    }
    return Z
  }
  let fmin = Infinity, fmax = -Infinity
  for (const L of [...act, ...dev]) for (const a of L) { fmin = Math.min(fmin, a.flow); fmax = Math.max(fmax, a.flow) }
  const Z0: SetZ = { lo: TH.map(() => fmin / (1 - beta)), hi: TH.map(() => fmax / (1 - beta)), ok: TH.map(() => true), P: -Infinity }
  const S = fix(Z0, false)   // largest fixed point of D: competitive-equilibrium pairs
  const SS = fix(S, true)    // largest fixed point of D̃, starting from S: sustainable pairs
  // 3. Ramsey plan. The top of S is the continuation Ramsey value J(θ) = w(θ) (25.3.3, 25.6.1);
  //    the time-0 planner picks θ to maximise it (25.3.8). Policies from the Bellman equation at any θ.
  const bell = (th: number) => {
    let best: { val: number; h: number; m: number; x: number; tp: number } | null = null
    for (let j = 0; j <= 300; j++) {
      const h = hlo + (hhi - hlo) * j / 300, m = mOf(th, h)
      if (!(m > 0 && m < mbar)) continue
      const x = m * (h - 1), y = f(x)
      if (y <= 0) continue
      const tp = m * (1 / y - vp(m)) / beta, w = interp(S.hi, S.ok, tp)
      if (isNaN(w)) continue
      const val = Math.log(y) + v(m) + beta * w
      if (!best || val > best.val) best = { val, h, m, x, tp }
    }
    if (th >= thSat(hlo) && th <= thSat(hhi)) {
      const h = hSat(th), x = mbar * (h - 1), y = f(x), tpMin = mbar / (y * beta)
      for (let i = 0; i < NT; i++) if (S.ok[i] && TH[i] >= tpMin) {
        const val = Math.log(y) + v(mbar) + beta * S.hi[i]
        if (!best || val > best.val) best = { val, h, m: mbar, x, tp: TH[i] }
      }
    }
    return best
  }
  let i0 = -1
  for (let i = 0; i < NT; i++) if (S.ok[i] && (i0 < 0 || S.hi[i] > S.hi[i0])) i0 = i
  let ga = TH[Math.max(0, i0 - 1)], gc = TH[Math.min(NT - 1, i0 + 1)]
  const bv = (t: number) => bell(t)?.val ?? -Infinity
  for (let k = 0; k < 40; k++) {
    const p = ga + (gc - ga) * 0.382, q = ga + (gc - ga) * 0.618
    if (bv(p) > bv(q)) gc = q; else ga = p
  }
  let th = 0.5 * (ga + gc)
  const theta0 = th, H = bv(th)
  const path: PathPt[] = []
  for (let t = 0; t < 30; t++) {
    const s = bell(Math.min(Math.max(th, TH[0]), TH[NT - 1]))
    if (!s) break
    path.push({ t, theta: th, h: s.h, m: s.m, x: s.x, J: s.val })
    th = s.tp
  }
  let bs = -1, worst = Infinity
  for (let i = 0; i < NT; i++) if (SS.ok[i]) { if (bs < 0 || SS.hi[i] > SS.hi[bs]) bs = i; worst = Math.min(worst, SS.lo[i]) }
  return {
    beta, TH, S, SS, omega: [olo, ohi], hhi, H, theta0, path,
    best: bs >= 0 ? { theta: TH[bs], w: SS.hi[bs] } : null, worst, P: SS.P,
  }
}

// Slider is debounced (one solve takes ~50–150 ms); results are cached per β.
const apsBeta = ref(0.8)
const apsBetaSolved = ref(0.8)
let apsTimer: ReturnType<typeof setTimeout> | null = null
watch(apsBeta, (b) => {
  if (apsTimer) clearTimeout(apsTimer)
  apsTimer = setTimeout(() => { apsBetaSolved.value = b }, 150)
})
onBeforeUnmount(() => { if (apsTimer) clearTimeout(apsTimer) })
const apsCache = new Map<string, ApsResult>()
const aps = computed((): ApsResult => {
  const key = apsBetaSolved.value.toFixed(2)
  let r = apsCache.get(key)
  if (!r) { r = changSets(Number(key)); apsCache.set(key, r) }
  return r
})
const apsMinJ = computed(() => Math.min(...aps.value.path.map((p) => p.J)))
const apsRamseySust = computed(() => apsMinJ.value >= aps.value.P - 1e-6)
const apsFirstBreak = computed(() => aps.value.path.findIndex((p) => p.J < aps.value.P - 1e-6))
const apsPending = computed(() => Math.abs(apsBeta.value - apsBetaSolved.value) > 1e-9)

function setSeries(Z: SetZ, TH: number[]) {
  const idx = TH.map((_, i) => i).filter((i) => Z.ok[i])
  return { points: idx.map((i) => [TH[i], Z.hi[i]] as [number, number]), base: idx.map((i) => Z.lo[i]) }
}
const apsSetSeries = computed((): PlotSeries[] => {
  const r = aps.value, s = setSeries(r.S, r.TH), ss = setSeries(r.SS, r.TH)
  return [
    { name: 'S: competitive equilibria', kind: 'area', points: s.points, base: s.base, color: colors.cyan, opacity: 0.22 },
    { name: 'sustainable set', kind: 'area', points: ss.points, base: ss.base, color: colors.green, opacity: 0.5 },
    { name: 'J(θ): top of S', points: s.points, color: colors.accent, width: 1.6 },
  ]
})
const apsMarkers = computed((): PlotMarker[] => {
  const r = aps.value, out: PlotMarker[] = [{ x: r.theta0, y: r.H, label: 'Ramsey', color: colors.yellow, r: 5 }]
  if (r.best && r.H - r.best.w > 1e-5) out.push({ x: r.best.theta, y: r.best.w, color: colors.green, r: 4.5 })
  return out
})
const apsZoomH = computed(() => {
  const r = aps.value, out: PlotRefLine[] = [{ value: r.P, label: 'w̲', color: colors.magenta, dashed: true }]
  if (r.best && r.H - r.best.w > 1e-5) out.push({ value: r.best.w, label: 'best sust.', color: colors.green, dashed: true })
  return out
})
const apsZoomX = computed((): [number, number] => {
  const r = aps.value, th = r.TH.filter((_, i) => r.SS.ok[i])
  const hiTh = Math.max(r.theta0, ...(th.length ? th : [r.theta0]))
  return [r.omega[0], Math.min(r.omega[1], hiTh * 1.25)]
})
const apsZoomY = computed((): [number, number] => {
  const r = aps.value, gap = Math.max(r.H - r.P, 1e-4)
  return [r.P - 0.9 * gap, r.H + 0.3 * gap]
})
const apsHSeries = computed((): PlotSeries[] => [
  { name: 'Ramsey h_t', points: aps.value.path.map((p) => [p.t, p.h]), color: colors.cyan, width: 2.2 },
])
const apsJSeries = computed((): PlotSeries[] => [
  { name: 'J(θ_t) on the Ramsey path', points: aps.value.path.map((p) => [p.t, p.J]), color: colors.accent, width: 2.2 },
])
const apsJDomain = computed((): [number, number] => {
  const r = aps.value, lo = Math.min(apsMinJ.value, r.P), gap = r.H - lo
  return [lo - 0.15 * gap, r.H + 0.15 * gap]
})

// ── Worked example 3: is the Ramsey plan sustainable?
const apsWE = computed((): ExampleStep[] => {
  const r = aps.value, p = r.path, p1 = p[1], pl = p[p.length - 1]
  return [
    { title: 'Ramsey value (25.3.8)', text: `Iterating $D$ from a large set gives $S$; its top boundary is the continuation Ramsey value $J(\\theta)$. The time-0 planner is free to choose $\\theta$:`, latex: `H = \\max_{\\theta\\in\\Omega} J(\\theta) = ${fmt(r.H, 5)} \\ \\text{at}\\ \\theta_0 = ${fmt(r.theta0, 4)}, \\quad h_0 = ${fmt(p[0].h, 3)}` },
    { title: 'Continuation values along the plan', text: `Following the policy functions (25.3.5), the promise rises and with it the deflation the successors must deliver:`, latex: `\\theta_1 = ${fmt(p1.theta, 4)},\\ h_1 = ${fmt(p1.h, 3)},\\ J(\\theta_1) = ${fmt(p1.J, 5)}; \\qquad \\theta_{${pl.t}} = ${fmt(pl.theta, 4)},\\ h_{${pl.t}} = ${fmt(pl.h, 3)},\\ J(\\theta_{${pl.t}}) = ${fmt(pl.J, 5)}` },
    { title: 'Value of the best deviation (25.7.3)', text: 'At the fixed point of $\\tilde D$, any $h$ can be answered by the household response and continuation in the sustainable set that hurt the government most. The best such deviation is worth', latex: `\\max_h \\min_{m(h),\\,(w',\\theta')} \\left[u(f(x(h))) + v(m(h)) + \\beta w'\\right] = ${fmt(r.P, 5)}`, result: `\\underline w = ${fmt(r.P, 5)}` },
    { title: 'Verdict', text: apsRamseySust.value
        ? `Every continuation value on the Ramsey path is at least $${fmt(r.P, 4)}$ (the lowest is $${fmt(apsMinJ.value, 4)}$), so the incentive constraint never binds: with $\\beta = ${fmt(r.beta, 2)}$ the Ramsey plan is sustainable.`
        : `At $t = ${apsFirstBreak.value}$ the continuation value falls to $${fmt(p[apsFirstBreak.value].J, 4)} < ${fmt(r.P, 4)}$: that government would rather deviate and accept the punishment. With $\\beta = ${fmt(r.beta, 2)}$ the Ramsey plan is not sustainable; the best sustainable value is $${r.best ? fmt(r.best.w, 5) : '—'}$.` },
  ]
})

// Equations
const eqRev     = '\\begin{aligned} R(h) &\\equiv -x(h) = m(h)(1-h) \\\\ (1-\\beta h)\\,u^\\prime\\bigl(f(x(h))\\bigr) &= v^\\prime\\bigl(m(h)\\bigr) \\end{aligned}'
const eqH       = 'H = \\max_{\\theta \\in \\Omega} J(\\theta)'
const eqOmega  = '\\Omega = \\bigl\\{\\theta \\in \\mathbb{R} : \\theta = u^\\prime(f(x_0))(m_0 + x_0)\\ \\text{for some } (\\vec m, \\vec x, \\vec h) \\in CE\\bigr\\}'
const eqDOmega = '\\begin{aligned} D(Z) &= \\bigl\\{(w,\\theta) : \\exists\\, h \\in CE_\\pi^0,\\ (m,x,w^\\prime,\\theta^\\prime)(h) \\in [0,\\bar m]\\times X \\times Z \\text{ with (25.6.6)--(25.6.9)}\\bigr\\} \\\\ \\tilde D(Z) &= \\bigl\\{(w,\\theta) : \\exists\\, \\hat h \\in CE_\\pi^0 \\text{ with (25.7.1)--(25.7.2) and, } \\forall\\, h \\in CE_\\pi^0,\\ \\text{(25.7.3)--(25.7.5)}\\bigr\\} \\end{aligned}'
// Additional Ch25 equations from catalog
const eqHHUtil    = '\\sum_{t=0}^{\\infty}\\beta^t\\bigl[u(c_t)+v(q_t M_t)\\bigr]'
const eqGovBC     = '-x_t = m_t(1-h_t), \\qquad h_t \\equiv \\frac{M_{t-1}}{M_t}'
const eqTheta     = '\\theta_{t+1} \\equiv u^\\prime(f(x_{t+1}))\\,m_{t+1}\\,h_{t+1}'
const eqJBell     = 'J(\\theta) = \\max_{m,x,h,\\theta^\\prime}\\left\\{u(f(x))+v(m)+\\beta J(\\theta^\\prime)\\right\\}'
const eqJConst1   = '\\theta \\leq u^\\prime(f(x))x + v^\\prime(m)m + \\beta\\theta^\\prime, \\quad =\\text{ if }m<\\bar{m}'
const eqJConst2   = '\\theta = u^\\prime(f(x))(m+x)'
const eqDw1       = 'w = u(f(x(h)))+v(m(h))+\\beta w^\\prime(h)'
const eqDtheta    = '\\theta = u^\\prime(f(x(h)))(m(h)+x(h))'
const eqSustIC    = 'w \\geq u(f(x(h)))+v(m(h))+\\beta w^\\prime(h) \\quad\\forall\\,h\\in CE_\\pi^0'
const eqSustPlan  = 'h_t=h(\\theta_t),\\; m_t=m(\\theta_t),\\; x_t=x(\\theta_t),\\; \\theta_{t+1}=\\Psi(\\theta_t)'

// ═══════════════════════════════════════════════════════════════
// SECTION 3: STATIONARY COMPETITIVE EQUILIBRIA OF CHANG'S MODEL (§25.2–25.3)
// Illustrative forms: u(c) = ln c, f(x) = 180 − (κx)², v(m) = (1/500)(m̄ m − m²/2)^{1/2}.
// Constant h: x = m(h − 1) (25.6.8); Euler (25.2.6) at equality ⇒ (1 − βh) u'(f(x)) = v'(m).
// ═══════════════════════════════════════════════════════════════

const chBeta = ref(0.8)
const chMbar = ref(30)
const chKappa = ref(0.4)
const chH = ref(1.0)

const chM = computed(() => chModel(chBeta.value, chMbar.value, chKappa.value))
const chHmin = 0.8
const chGrid = computed(() => {
  const M = chM.value, out = []
  for (let i = 0; i <= 160; i++) out.push(M.stat(chHmin + (M.hF - chHmin) * i / 160))
  return out
})
const chBest = computed(() => chGrid.value.reduce((a, b) => (b.w > a.w ? b : a)))
const chHcur = computed(() => Math.min(chH.value, chM.value.hF))
const chCur = computed(() => chM.value.stat(chHcur.value))

const chMXSeries = computed((): PlotSeries[] => [
  { name: 'real balances m(h)', points: chGrid.value.map((s) => [s.h, s.m]), color: colors.cyan, width: 2.4 },
  { name: 'taxes x(h) = m(h − 1)', points: chGrid.value.map((s) => [s.h, s.x]), color: colors.accent, width: 2.2 },
])
const chWSeries = computed((): PlotSeries[] => [
  { name: 'stationary value w(h)', points: chGrid.value.map((s) => [s.h, s.w]), color: colors.green, width: 2.4 },
])
const chWMarkers = computed((): PlotMarker[] => {
  const B = chBest.value, F = chGrid.value[chGrid.value.length - 1], C = chCur.value
  return [
    { x: B.h, y: B.w, label: 'best stationary h', color: colors.yellow, r: 5.5 },
    { x: F.h, y: F.w, label: 'Friedman rule', color: colors.magenta, r: 5 },
    { x: C.h, y: C.w, label: 'chosen h', color: colors.cyan, r: 4.5 },
  ]
})

// ── Worked example 1: one stationary equilibrium
const chWE1 = computed((): ExampleStep[] => {
  const M = chM.value, s = chCur.value, b = chBeta.value, mbar = chMbar.value, k = chKappa.value
  const sat = s.h >= M.hF - 1e-12
  return [
    { title: 'Budget constraint (25.6.8)', text: `Hold inverse money growth constant at $h = ${fmt(s.h, 3)}$ (money grows at gross rate $1/h = ${fmt(1 / s.h, 4)}$). Taxes must cover the shrinkage of real balances:`, latex: `x = m(h - 1) = ${fmt(s.h - 1, 3)}\\,m` },
    sat
      ? { title: 'Money demand (25.2.6)', text: 'At the Friedman rule $1 - \\beta h = 0$, so the left side of the Euler inequality must be non-positive: households hold the satiation level.', latex: `m = \\bar m = ${fmt(mbar, 2)}` }
      : { title: 'Money demand (25.2.6)', text: 'With constant $h$, $\\theta_{t+1} = u\'(f(x))\\,m\\,h$ in every period, and the Euler equation (25.2.6) at equality becomes', latex: `(1-\\beta h)\\,u'(f(x)) = v'(m) \\;\\Longrightarrow\\; \\frac{${fmt(1 - b * s.h, 4)}}{180 - (${fmt(k, 2)}x)^2} = \\frac{\\bar m - m}{1000\\sqrt{\\bar m m - m^2/2}}`, result: `m = ${fmt(s.m, 4)}` },
    { title: 'Taxes and output', latex: `x = ${fmt(s.x, 4)}, \\qquad c = f(x) = 180 - (${fmt(k, 2)} \\times ${fmt(s.x, 3)})^2 = ${fmt(s.y, 4)}` },
    { title: 'Promised marginal utility (25.3.1)', latex: `\\theta = u'(f(x))(m + x) = \\frac{${fmt(s.m + s.x, 4)}}{${fmt(s.y, 3)}}`, result: `\\theta = ${fmt(s.theta, 5)}` },
    { title: 'Value', latex: `w = \\frac{\\ln f(x) + v(m)}{1-\\beta} = \\frac{${fmt(Math.log(s.y), 5)} + ${fmt(M.v(s.m), 5)}}{${fmt(1 - b, 2)}} = ${fmt(s.w, 5)}` },
  ]
})

// ── Worked example 2: Friedman rule vs best stationary policy
const chWE2 = computed((): ExampleStep[] => {
  const M = chM.value, b = chBeta.value, F = chGrid.value[chGrid.value.length - 1], B = chBest.value
  const s1 = M.stat(1)
  return [
    { title: 'Friedman rule', text: `Set $h = 1/\\beta = ${fmt(M.hF, 4)}$: money shrinks at the rate of time preference and real balances reach $\\bar m$. The contraction must be financed with taxes:`, latex: `x = \\bar m(1/\\beta - 1) = ${fmt(F.x, 4)}, \\quad f(x) = ${fmt(F.y, 4)}, \\quad w = ${fmt(F.w, 5)}` },
    { title: 'Constant money supply', text: 'At $h = 1$ no taxes are needed, output is at its maximum 180, but money is costly to hold:', latex: `m = ${fmt(s1.m, 4)}, \\quad x = 0, \\quad w = ${fmt(s1.w, 5)}` },
    { title: 'Best constant h', text: 'Searching over a grid of constant $h \\in [0.8, 1/\\beta]$:', latex: `h^* = ${fmt(B.h, 4)}, \\quad m = ${fmt(B.m, 4)}, \\quad x = ${fmt(B.x, 4)}, \\quad w = ${fmt(B.w, 5)}`, result: `h^* = ${fmt(B.h, 4)}` },
    { title: 'Interpretation', text: `Near $h^*$, a little more deflation raises the liquidity value $v(m)$ by as much as the extra tax distortion lowers $\\ln f(x)$. The Friedman rule loses $${fmt(B.w - F.w, 5)}$ relative to $h^*$ because taxes are distorting (unless $\\kappa$ is tiny). With $\\beta = ${fmt(b, 2)}$ the gap shrinks as $\\kappa$ falls.` },
  ]
})
</script>

<template>
  <div class="ch25-wrap">

    <header class="ch-header">
      <div class="ch-num mono">Chapter 25</div>
      <h1 class="ch-title">Credible Government Policies II</h1>
      <p class="ch-subtitle">Chang’s monetary model: promised marginal utility θ, the sets Ω and S, operators D and D̃, Ramsey versus sustainable plans</p>
    </header>

    <ChapterIntro
      overview="Chapter 25 applies the recursive methods of Chapter 24 to Chang’s (1998) monetary economy. Households value consumption and real balances; the government chooses money growth and finances any change in real balances with distorting taxes. Competitive equilibria are characterised by one forward-looking number, the promised marginal utility of money θ. Iterating set-valued operators on (w, θ) pairs then gives, in turn, the competitive-equilibrium set S, the Ramsey plan, and the smaller set of sustainable plans."
      :keyIdeas="[
        'θ as a state: the household’s Euler inequality (25.2.8) depends on the whole future only through θ_{t+1} = u′(f(x_{t+1}))m_{t+1}h_{t+1}. A continuation planner who inherits θ must deliver it, so θ is the state of the continuation Ramsey problem J(θ) (25.3.3).',
        'Time inconsistency: the time-0 planner chooses θ freely, H = max J(θ) (25.3.8), while later planners are bound by inherited promises. In the computed Ramsey plans below, h starts at about 1 and then rises: the plan promises future deflation, paid for by successors with distorting taxes.',
        'Two operators: D(Z) (25.6.6)–(25.6.9) maps candidate continuation pairs (w′, θ′) into the (w, θ) pairs a competitive equilibrium can deliver today; its largest fixed point is S, and Ω is the projection of S on θ. D̃(Z) adds the incentive constraint (25.7.3) and yields the sustainable set.',
        'Patience and credibility: for Chang’s low-β economy the Ramsey outcome is not sustainable; for a high enough β it is. With the illustrative parameters below the switch happens between β = 0.70 and β = 0.75.'
      ]"
    />

    <!-- ══ Section 1: Seigniorage across stationary equilibria ═══════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Seigniorage in Chang’s Model: Revenue Across Stationary Equilibria</h2>
      <p class="section-desc">
        Chang’s government chooses inverse money growth h<sub>t</sub> = M<sub>t−1</sub>/M<sub>t</sub>, and its budget is
        −x = m(1 − h) (25.2.4): seigniorage pays for transfers (x &lt; 0) when h &lt; 1, and taxes pay for shrinking the money stock when h &gt; 1.
        Holding h constant, real balances m(h) solve the Euler equation (25.2.6) at equality, so the revenue curve R(h) = m(h)(1 − h)
        is an equilibrium object, not an assumed money demand. Faster money growth (lower h) raises the tax rate 1 − h but shrinks the base m(h),
        so revenue peaks at an interior h. Below the peak, the same transfer R can be raised at two stationary inflation rates.
        Chang’s government has no spending to finance; the R slider only asks which constant-h equilibria would deliver a transfer R.
        The functional forms are those of the stationary section below (illustrative parameters), and h runs from 0.1 up to 1.1 in the revenue chart and up to the Friedman rule 1/β in the value chart.
      </p>

      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="lafBeta" :min="0.75" :max="0.95" :step="0.01" label="\beta" :decimals="2" />
          <SliderControl v-model="lafMbar" :min="10" :max="40" :step="1" label="\bar m" :decimals="0" />
          <SliderControl v-model="lafKappa" :min="0.1" :max="0.6" :step="0.01" label="\kappa" :decimals="2" />
          <SliderControl v-model="lafR" :min="0.05" :max="2.6" :step="0.01" label="R \text{ (transfer to raise)}" :decimals="2" />
        </div>
        <div class="stat-grid stat-grid-wide">
          <div class="stat-card"><span class="stat-label">peak revenue R* (at h)</span><span class="stat-value" :style="{ color: colors.accent }">{{ fmt(-lafPeak.x, 3) }} ({{ fmt(lafPeak.h, 3) }})</span></div>
          <div class="stat-card"><span class="stat-label">money growth at the peak, 1/h − 1</span><span class="stat-value" :style="{ color: colors.accent }">{{ fmt((1 / lafPeak.h - 1) * 100, 1) }}%</span></div>
          <div class="stat-card"><span class="stat-label">h raising R: high / low inflation</span><span class="stat-value" :style="{ color: colors.cyan }">{{ lafRoots.low ? fmt(lafRoots.low.h, 3) : (lafRoots.high ? 'h < 0.1' : '—') }} / {{ lafRoots.high ? fmt(lafRoots.high.h, 3) : '—' }}</span></div>
          <div class="stat-card"><span class="stat-label">value w: high / low inflation</span><span class="stat-value" :style="{ color: colors.green }">{{ lafRoots.low ? fmt(lafRoots.low.w, 3) : '—' }} / {{ lafRoots.high ? fmt(lafRoots.high.w, 3) : '—' }}</span></div>
          <div class="stat-card"><span class="stat-label">best constant h (taxes x &gt; 0)</span><span class="stat-value" :style="{ color: colors.yellow }">{{ fmt(lafBest.h, 3) }}</span></div>
        </div>
      </div>
      <div v-if="!lafRoots.high" class="regime-card2 regime-fail">
        <div class="regime-title">R = {{ fmt(lafR, 2) }} exceeds the peak R* = {{ fmt(-lafPeak.x, 3) }}</div>
        <div class="regime-sub">No constant-h competitive equilibrium raises this much seigniorage.</div>
      </div>

      <div class="two-charts">
        <PlotXY :series="lafRevSeries" :markers="lafRevMarkers"
          :hlines="[{ value: lafR, label: 'R', color: colors.yellow, dashed: true }, { value: 0, color: colors.muted }]"
          :vlines="[{ value: 1, label: 'h = 1', color: colors.muted, dashed: true }]" :x-domain="lafRevX" :y-domain="lafRevY"
          x-label="inverse money growth h" y-label="seigniorage R(h) = −x(h)" title="Revenue across stationary equilibria" legend="bottom-left" :y-decimals="2" />
        <PlotXY :series="lafWSeries" :markers="lafWMarkers" :y-domain="lafWDomain"
          x-label="inverse money growth h" y-label="value w(h)" title="Household value of each constant-h equilibrium" legend="bottom-right" :y-decimals="2" />
      </div>
      <div class="insight-box">
        <strong>What the curve says:</strong> both equilibria on the R line are competitive equilibria, but the low-inflation one (larger h, more real balances)
        always gives households more value here. And the best constant policy lies to the right of h = 1: Chang’s benevolent government does not want seigniorage
        at all. It wants money to shrink, so that real balances are larger, and it is held back only because the taxes x = m(h − 1) that pay for the contraction distort output.
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Seigniorage across stationary equilibria"
          :latex="eqRev"
          description="Revenue from money creation in the stationary competitive equilibrium with constant h: the budget (25.2.4) evaluated at the real balances that solve the Euler equation (25.2.6)."
          color="cyan"
          purpose="Turns the government budget −x = m(1 − h) into a function of policy alone by substituting the household’s equilibrium money demand m(h) at a constant h."
          intuition="With constant h, θ_{t+1} = u′(f(x))mh every period, so (25.2.6) at equality reads m[u′(f(x)) − v′(m)] = βu′(f(x))mh, i.e. (1 − βh)u′(f(x)) = v′(m). Lower h raises the cost 1 − βh of holding money, so m(h) falls. Revenue is the tax rate 1 − h times this shrinking base, which produces the hump."
          notation="R(h) — real seigniorage (transfer per period); x(h) — net taxes; m(h) — stationary real balances; h — inverse gross money growth; u'(f(x)) — marginal utility of consumption c = f(x); v'(m) — marginal utility of real balances; \beta — discount factor"
        />
        <EquationCard
          label="Household objective (Chang)"
          :latex="eqHHUtil"
          tag="25.2.1"
          description="Utility over consumption and real money balances — money-in-utility setup"
          purpose="Household preferences in Chang's model: utility from consumption and from real money balances q_tM_t."
          intuition="Money in the utility function is a shortcut for the transaction services of money. The household's first-order condition q_t[u′(c_t) − v′(m_t)] ≤ βu′(c_{t+1})q_{t+1} says that the consumption given up to hold money must be repaid by its liquidity yield v′ today plus the consumption value of that money tomorrow; it holds with equality unless real balances hit the bound m̄. In the app’s forms v′(m̄) = 0, so m̄ is also the satiation level."
          notation="\beta — discount factor; u(c_t) — utility of consumption; v(q_t M_t) — utility of real balances m_t = q_t M_t; c_t — consumption; q_t — value of money (reciprocal of the price level); M_t — nominal balances carried out of t"
        />
        <EquationCard
          label="Government budget (seigniorage)"
          :latex="eqGovBC"
          tag="25.2.4"
          description="Seigniorage finances net transfers: −x_t = m_t(1 − h_t), where h_t = M_{t−1}/M_t is inverse money growth."
          color="yellow"
          purpose="The government budget constraint −x_t = q_t(M_t − M_{t−1}) rewritten with real balances m_t = q_tM_t and inverse money growth h_t."
          intuition="There is no separate spending: net tax collections x_t plus seigniorage sum to zero. When h_t < 1 the money supply grows, seigniorage m_t(1 − h_t) is positive and finances transfers (x_t < 0); when h_t > 1 the government retires money, which needs positive distorting taxes. Low h means fast money growth and inflation; high h means contraction and deflation. Chang's benevolent government wants gradual deflation to raise real balances but must pay for it with distorting taxes."
          notation="x_t — net tax collections (negative = transfers); h_t — inverse money growth M_{t−1}/M_t; m_t — real balances q_tM_t; M_t — nominal money supply; m_t(1 − h_t) — real seigniorage revenue"
        />
        <EquationCard
          label="Promised marginal utility of money θ"
          :latex="eqTheta"
          tag="25.2.7"
          description="θ_{t+1}: the consumption value of the real balances carried into t+1 — Chang's 'marginal utility of real balances'."
          color="magenta"
          purpose="Defines Chang's state variable θ, the single number through which the future affects today's demand for money."
          intuition="With θ, the Euler inequality becomes m_t[u′(f(x_t)) − v′(m_t)] ≤ βθ_{t+1} (25.2.8): the whole future path of (x, m, h) affects today's real balances only through the scalar θ_{t+1}. A high θ_{t+1} means money carried forward will be valuable — high real balances or slow money growth (high h) next period — so households hold more money today. The set of θ's attainable in some competitive equilibrium is Ω."
          notation="\theta_{t+1} — promised marginal utility of money for t+1; u^\prime(f(x)) — marginal utility of consumption, with c = f(x); f(x) — output as a function of net tax collections x (taxes distort: f″ < 0, f(x) = f(−x)); m_{t+1} — real balances; h_{t+1} — inverse money growth M_t/M_{t+1}"
        />
      </div>
    </section>

    <!-- ══ Section 2: Computing Ω, S and the sustainable set ═════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Computing Chang’s Sets: Ω, the Competitive-Equilibrium Set S and the Sustainable Set</h2>
      <p class="section-desc">
        This section iterates the chapter’s two operators on (w, θ) pairs. D(Z) asks, for each θ, which actions h, household responses m(h)
        and continuation pairs (w′, θ′) ∈ Z satisfy (25.6.6)–(25.6.9); iterated from a large set it shrinks to S, whose projection on θ is Ω.
        The top edge of S is the continuation Ramsey value J(θ) = w(θ) of (25.3.3) and (25.6.1), and the Ramsey plan picks the θ that maximises it (25.3.8).
        D̃(Z) adds the incentive constraint (25.7.3): the value of the prescribed plan must beat every one-shot deviation h, where a deviation is answered by
        the household response and continuation in Z that hurt the government most. Starting D̃ from S gives the sustainable set.
        Numerical approximation: 100 log-spaced θ nodes on Ω, 50 values of h, 50 household responses per deviation, and each θ-section of a set treated as an interval; the ragged lower edge of S is a grid effect. The green dot, when shown, marks the best sustainable pair.
        Illustrative parameters: the forms of Section 3 with m̄ = 30, κ = 0.4, and Π = [0.9, min(1/β, 2)] (the cap at 2 keeps f(x) &gt; 0 when β &lt; 0.5).
      </p>

      <div class="controls-row">
        <div class="slider-grid one-col">
          <SliderControl v-model="apsBeta" :min="0.3" :max="0.9" :step="0.05" label="\beta" :decimals="2" />
          <div class="pending-note">{{ apsPending ? 'solving…' : `solved for β = ${fmt(aps.beta, 2)}` }}</div>
        </div>
        <div class="stat-grid stat-grid-wide">
          <div class="stat-card"><span class="stat-label">Ω = [θ_min, θ_max]</span><span class="stat-value" :style="{ color: colors.cyan }">[{{ fmt(aps.omega[0], 4) }}, {{ fmt(aps.omega[1], 4) }}]</span></div>
          <div class="stat-card"><span class="stat-label">Ramsey value H (at θ₀)</span><span class="stat-value" :style="{ color: colors.yellow }">{{ fmt(aps.H, 4) }} ({{ fmt(aps.theta0, 4) }})</span></div>
          <div class="stat-card"><span class="stat-label">best sustainable value (H − best)</span><span class="stat-value" :style="{ color: colors.green }">{{ aps.best ? fmt(aps.best.w, 4) : '—' }} ({{ aps.best ? (aps.H - aps.best.w).toExponential(1) : '—' }})</span></div>
          <div class="stat-card"><span class="stat-label">worst sustainable value w̲</span><span class="stat-value" :style="{ color: colors.magenta }">{{ fmt(aps.worst, 4) }}</span></div>
          <div class="stat-card"><span class="stat-label">Ramsey plan sustainable?</span><span class="stat-value" :style="{ color: apsRamseySust ? colors.green : colors.magenta }">{{ apsRamseySust ? 'yes' : `no (breaks at t = ${apsFirstBreak})` }}</span></div>
        </div>
      </div>

      <div class="two-charts">
        <PlotXY :series="apsSetSeries" :markers="apsMarkers" :x-domain="aps.omega"
          x-label="promised marginal utility θ" y-label="value w" title="S (competitive equilibria) and the sustainable set" legend="bottom-left" :x-decimals="3" :y-decimals="2" />
        <PlotXY :series="apsSetSeries" :markers="apsMarkers" :x-domain="apsZoomX" :y-domain="apsZoomY"
          :hlines="apsZoomH"
          x-label="promised marginal utility θ" y-label="value w" title="Zoom on the top of S" legend="none" :x-decimals="3" :y-decimals="3" />
        <PlotXY :series="apsHSeries" :hlines="[{ value: 1, label: 'h = 1', color: colors.muted, dashed: true }, { value: aps.hhi, label: aps.hhi < 1 / aps.beta - 1e-9 ? 'cap 2' : '1/β', color: colors.magenta, dashed: true }]"
          x-label="period t" y-label="inverse money growth h_t" title="Ramsey plan: money growth" legend="none" :y-decimals="2" />
        <PlotXY :series="apsJSeries" :y-domain="apsJDomain"
          :hlines="[{ value: aps.H, label: 'H', color: colors.yellow, dashed: true }, { value: aps.P, label: 'w̲', color: colors.magenta, dashed: true }]"
          x-label="period t" y-label="continuation value J(θ_t)" title="Ramsey plan: continuation values J(θ_t) vs. the deviation value" legend="none" :y-decimals="3" />
      </div>
      <div class="insight-box">
        <strong>Reading the charts:</strong> along the Ramsey plan h<sub>0</sub> ≈ 1 (almost no taxes at t = 0), then h<sub>t</sub> rises: the time-0 planner buys
        larger real balances today by promising deflation, which later governments must finance with distorting taxes. Their continuation value J(θ<sub>t</sub>)
        therefore falls below H. The plan is sustainable only if it never falls below w̲, the value of the best deviation followed by the harshest sustainable continuation.
        With low β the promises cost successors too much: J(θ<sub>t</sub>) crosses w̲ and the best sustainable value lies below H. From β = 0.75 up (these parameters)
        the Ramsey plan stays above w̲ and is itself sustainable, as in Chang’s high-β example. When β &lt; 0.5 the cap h ≤ 2 binds and the Ramsey path runs toward it.
      </div>

      <div class="eq-grid">
        <EquationCard
          label="Ω: competitive-equilibrium θ set (§25.6)"
          :latex="eqOmega"
          description="Chang's set of initial promised marginal utilities of money θ that some competitive equilibrium delivers. No credibility requirement."
          purpose="Collects every θ = u′(f(x₀))(m₀ + x₀) attainable at the start of some competitive equilibrium. It is the state space of the recursive representation (25.5.1) and the set from which promises θ′ must be drawn in (25.6.2)."
          intuition="Ω imposes only competitive-equilibrium conditions — household optimality (25.2.6), the budget (25.2.4) and the bounds in E — and nothing about whether the government wants to carry the plan out. It is not known in advance; here it is the projection on θ of the fixed point S of D, shown in the Ω stat card. Credibility enters later, through D̃(Z) on (w, θ) pairs."
          notation="\Omega — set of initial marginal utilities of money attainable in some competitive equilibrium; \theta — promised marginal utility of money; u^\prime(f(x_0)) — marginal utility of time-0 consumption c_0 = f(x_0); m_0 — time-0 real balances; x_0 — time-0 net tax collections; (\vec m, \vec x, \vec h) — sequences of real balances, net taxes and inverse money growth; CE — set of competitive-equilibrium sequences"
        />
        <EquationCard
          label="D(Z) and Chang's D̃(Z)"
          :latex="eqDOmega"
          description="APS-style operators on (w, θ) pairs: D(Z) generates competitive-equilibrium pairs; Chang's D̃(Z) adds the government's incentive constraint."
          purpose="Monetary analogue of Ch. 24's B(W): given candidate continuation pairs (w′, θ′) in Z ⊂ W × Ω, return the pairs (w, θ) deliverable today. D (§25.6.2) imposes only competitive-equilibrium conditions; D̃ (§25.7) also requires that the prescribed action ĥ beat every one-shot deviation h."
          intuition="D(Z) asks for one action h with a household response m(h), taxes x(h) and a continuation (w′, θ′) ∈ Z satisfying (25.6.6)–(25.6.9); its largest fixed point is S, the set of all competitive-equilibrium pairs. D̃(Z) asks for a prescribed ĥ satisfying (25.7.1)–(25.7.2) and, for every alternative h, a response and continuation in Z satisfying the incentive constraint (25.7.3) plus (25.7.4)–(25.7.5); its largest fixed point is the smaller set of pairs supported by sustainable plans. Both operators are monotone, so iterating from a large enough initial set converges; the chart starts D from a box and D̃ from S, as the chapter suggests."
          notation="D(Z) — operator without incentive constraint (§25.6.2); \tilde D(Z) — Chang's operator with incentive constraint (§25.7); Z — candidate set of continuation pairs, a subset of W × Ω; w — promised household value; \theta — promised marginal utility of money; h — inverse money growth M_{t−1}/M_t; \hat h — action the plan prescribes; CE_\pi^0 — first-period h consistent with some competitive equilibrium; m(h) — real balances chosen after h; x(h) — net taxes after h; w^\prime, \theta^\prime — continuation pair drawn from Z; \bar m — upper bound on real balances; X — set of feasible tax collections"
        />
        <EquationCard
          label="Continuation Ramsey Bellman J(θ)"
          :latex="eqJBell"
          tag="25.3.3"
          description="J(θ): value of the continuation Ramsey plan for a planner who must deliver the promise θ."
          color="accent"
          purpose="The Bellman equation for the continuation Ramsey problem with the promised marginal utility θ as the state variable."
          intuition="J(θ) is the best household welfare a continuation Ramsey planner can deliver when it must honour the promised θ. It chooses real balances m, net taxes x, money growth h and the promise θ′ handed to its successor, subject to (25.3.4): delivering θ today and keeping households willing to hold m. In the charts J(θ) is the top edge of S. Promising a higher θ′ supports larger real balances today but commits successors to costly deflation paid for with distorting taxes."
          notation="J(\theta) — continuation Ramsey value given promised θ; \theta — inherited promise (marginal utility of money); \theta^\prime — promise handed to the next planner; m — real balances; x — net tax collections; h — inverse money growth; u(f(x)) — utility of consumption c = f(x); v(m) — utility of real balances; \beta — discount factor"
        />
        <EquationCard
          label="Ramsey value"
          :latex="eqH"
          tag="25.3.8"
          description="The time-0 Ramsey planner has no inherited promise: it chooses the θ that maximises J."
          color="yellow"
          purpose="Closes the recursive Ramsey problem: the continuation problem (25.3.3) takes θ as given; the time-0 problem chooses it."
          intuition="This asymmetry is the source of time inconsistency. At t = 0 the planner picks θ₀ (the yellow marker); along the plan the promise θ_t moves away from θ₀, and every later planner bound by θ_t would like to reset it to θ₀ and enjoy H instead of J(θ_t)."
          notation="H — Ramsey value; J(\theta) — continuation Ramsey value; \Omega — set of attainable promises"
        />
        <EquationCard
          label="Euler constraint"
          :latex="eqJConst1"
          tag="25.3.4a"
          description="Money demand: the cost of holding money today is bounded by the discounted promise θ′."
          color="cyan"
          purpose="Recursive form of the household Euler inequality for money (25.3.2): restricts which current choices (m, x) and next-period promise θ′ are consistent with the inherited θ."
          intuition="Substituting θ = u′(f(x))(m + x) turns it into m[u′(f(x)) − v′(m)] ≤ βθ′: the consumption cost of holding real balances must be covered by their liquidity yield v′(m) plus the discounted value of money tomorrow. It holds with equality unless households are at the bound m̄. Promising a higher θ′ lets the planner sustain larger real balances today — this is how promises enter as a state variable."
          notation="\theta — inherited promise (marginal utility of money); \theta^\prime — promise for next period; u^\prime(f(x)) — marginal utility of consumption c = f(x); f(x) — output net of tax distortions; x — net tax collections; v^\prime(m) — marginal utility of real balances; m — real money balances; \bar{m} — upper bound on real balances; \beta — discount factor"
        />
        <EquationCard
          label="Promise keeping"
          :latex="eqJConst2"
          tag="25.3.4b"
          description="θ = u'(f(x))·(m + x): today’s choices must deliver the inherited promise."
          color="green"
          purpose="Promise-keeping constraint: the continuation Ramsey planner must pick today’s (m, x) to deliver exactly the θ promised by its predecessor."
          intuition="Using −x = m(1 − h), m + x = mh, so θ = u′(c)·m·h — the consumption value of the money balances carried into the period, matching (25.2.7). With u = ln c and a given h this is a quadratic in m, which is how the solver finds the action that delivers each θ node. The time-0 planner chooses θ to maximise J(θ), while later planners must honour the inherited θ."
          notation="\theta — promised marginal utility of money; u^\prime(f(x)) — marginal utility of consumption; f(x) — output given tax collections x; m — real money balances; x — net taxes"
        />
        <EquationCard
          label="D(Z): promise keeping (25.6.6)"
          :latex="eqDw1"
          tag="25.6.6"
          description="Value today + discounted continuation value w′(h), with (w′, θ′) drawn from Z"
          color="accent"
          purpose="Value equation of the operator D(Z): the value w equals today’s utility under money growth h plus the discounted continuation value w′(h) drawn from the candidate set Z."
          intuition="Writing everything as functions of h records how the household responds within the period to the government’s choice: m(h), with taxes x(h) = m(h)(h − 1) from (25.6.8). Together with θ in (25.6.7) and the Euler inequality (25.6.9), each (w, θ) in D(Z) is a competitive-equilibrium value whose continuation (w′, θ′) lies in Z. In the solver, the upper and lower ends of each θ-section of D(Z) come from the best and worst continuation values w′ available at the θ′ that (25.6.9) requires."
          notation="w — value of the plan (discounted utility); h — inverse money growth M_{t−1}/M_t chosen today; m(h) — real balances chosen in response to h; x(h) — net taxes implied by h; u(f(x)) — utility of consumption c = f(x); v(m) — utility of real balances; w^\prime(h) — continuation value drawn from Z; \beta — discount factor"
        />
        <EquationCard
          label="D(Z): θ consistency (25.6.7)"
          :latex="eqDtheta"
          tag="25.6.7"
          description="θ = u'(f(x(h)))·(m(h)+x(h)): links each admissible h to the promise θ"
          color="cyan"
          purpose="Ties the θ coordinate of a generated pair (w, θ) to today’s action: θ must equal the marginal-utility value of money implied by h and the household’s response."
          intuition="Since x(h) = m(h)(h − 1), m(h) + x(h) = m(h)·h, so θ = u′(c)·m(h)·h: the consumption value of the real balances carried into the period. Faster money creation (lower h) or weaker money demand lowers θ. Paired with (25.6.6), each admissible h maps to a point (w, θ); the set of such points generated from Z is D(Z), whose fixed point S is the blue region in the first chart."
          notation="\theta — marginal utility of money carried into the period; h — inverse money growth; m(h) — real balances chosen in response to h; x(h) — net taxes implied by h; u^\prime(f(x)) — marginal utility of consumption"
        />
        <EquationCard
          label="D̃(Z) incentive constraint (25.7.3)"
          :latex="eqSustIC"
          tag="25.7.3"
          description="For all h ∈ CE_π⁰: the prescribed ĥ must be at least as good as any one-shot deviation h"
          color="yellow"
          purpose="Chang’s incentive constraint: the value w of the prescribed action ĥ must weakly exceed the value of any one-shot deviation h, given the household’s response m(h) and the continuation value w′(h) assigned after that deviation."
          intuition="A deviation is costly in two ways: households react within the period through m(h), and the continuation pair (w′(h), θ′(h)) is drawn from Z. Because the response and continuation after a deviation can be chosen freely in Z, the constraint reduces to one number: w must be at least w̲ = max over h of the worst value a deviation can be held to. That is why the sustainable set is the part of S above a horizontal line in the zoomed chart, and why w̲ is also the worst sustainable value."
          notation="w — value of the prescribed plan; h — any alternative inverse money growth rate; CE_\pi^0 — set of first-period h consistent with some competitive equilibrium; m(h) — real balances after h; x(h) — net taxes after h; u(f(x)) — utility of consumption; v(m) — utility of real balances; w^\prime(h) — continuation value assigned after h; \beta — discount factor"
        />
        <EquationCard
          label="Recursive competitive equilibrium (25.5.1)"
          :latex="eqSustPlan"
          tag="25.5.1"
          description="Policy functions map the single state θ_t into this period's (h, m, x) and next period's θ — a competitive equilibrium, not yet a sustainable plan."
          color="green"
          purpose="Recursive representation of a competitive equilibrium: the single state θ_t pins down this period’s money growth, real balances and taxes, and the next state."
          intuition="θ_t is a sufficient statistic for everything about the future that matters to the household today. Ψ maps Ω into Ω, so iterating it from θ_0 traces out a whole competitive equilibrium; the Ramsey path in the charts is generated this way from the policy functions of J. Nothing here asks whether a later government wants to follow the functions. A credible (sustainable) plan (25.5.2) needs a second state, the promised value w, plus the incentive constraint that ĥ_t beat every alternative h_t."
          notation="\theta_t — promised marginal utility of money at t; h(\cdot) — inverse-money-growth policy function; m(\cdot) — real-balances policy function; x(\cdot) — net-tax policy function; \Psi — law of motion for θ, mapping Ω into Ω"
        />
      </div>

      <div class="crosslink-card">
        <div class="crosslink-icon">→</div>
        <div>
          <strong>Ch. 24 APS:</strong> D̃(Z) is the monetary analogue of B(W). The state is two-dimensional here because a plan must track both a value w
          and the promise θ that keeps households’ money demand consistent with it; D(Z), without the incentive constraint, yields the competitive-equilibrium set S.
        </div>
        <div class="crosslink-sep"></div>
        <div>
          <strong>Ch. 9 and Ch. 27 Laffer curves:</strong> the revenue curve of the first section has the same structure as the inflation Laffer curves there —
          a given amount of seigniorage below the peak is raised at two stationary inflation rates, and none above the peak.
        </div>
      </div>
    </section>

    <!-- ══ Section 3: Stationary equilibria of Chang's model ═══════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Chang’s Model: Stationary Competitive Equilibria and the Promised Marginal Utility θ <span class="section-badge">NEW</span></h2>
      <p class="section-desc">
        Chang’s economy of §25.2: households value consumption c = f(x) and real balances m, the government chooses inverse money growth h
        and finances the change in real balances with distorting taxes x (25.2.4). This section computes every competitive equilibrium in which h
        is held constant forever. Each one solves the Euler equation (25.2.6) at a constant θ (25.2.7). The forms are illustrative:
        u(c) = ln c, f(x) = 180 − (κx)², v(m) = (1/500)(m̄m − m²/2)<sup>1/2</sup>, so money demand is satiated at m̄.
        The best constant-h equilibrium is not the Ramsey plan, which is time-varying; it shows the trade-off the Ramsey planner faces.
      </p>
      <div class="eq-grid">
        <EquationCard :latex="'m_t\\left[u\'(f(x_t)) - v\'(m_t)\\right] \\le \\beta u\'(f(x_{t+1}))m_{t+1}h_{t+1}, \\quad = \\text{ if } m_t < \\bar m'" label="Euler inequality for money" tag="25.2.6" color="cyan"
          purpose="Holding one more unit of real balances costs u′ of consumption today net of its liquidity value v′, and returns next period’s purchasing power, which depends on next period’s money growth."
          intuition="With h constant this collapses to (1 − βh)u′(f(x)) = v′(m). Higher h (slower money growth, or deflation) lowers the cost of holding money, so m rises toward m̄; at the Friedman rule h = 1/β the cost is zero and money demand is satiated."
          notation="m_t — real balances; x_t — taxes; f(x) — output net of tax distortions; h_{t+1} = M_t/M_{t+1} — inverse money growth; \bar m — satiation level; \beta — discount factor" />
        <EquationCard :latex="'\\theta_t = u\'(f(x_t))(m_t + x_t)'" label="Promised marginal utility of money" tag="25.3.1" color="yellow"
          purpose="θ_t = u′(f(x_t)) m_t h_t, rewritten with the budget constraint m_t h_t = m_t + x_t. It is the value, in utils, of the real balances households carry into period t."
          intuition="Today’s money demand depends on the future only through θ_{t+1}. That is why Chang can use θ as the state: a continuation planner who inherits θ must deliver it, and the stat card shows the θ each stationary policy delivers."
          notation="\theta_t — marginal utility of real balances; u'(f(x_t)) — marginal utility of consumption; m_t — real balances; x_t — taxes" />
        <EquationCard :latex="'x(h) = m(h)(h - 1)'" label="Budget constraint by action" tag="25.6.8" color="accent"
          purpose="Taxes needed to finance the change in real balances implied by the government action h."
          intuition="When h > 1 the money stock shrinks and the government must tax to buy it back; when h < 1 it prints money and hands out subsidies (x < 0). Either way f is reduced, since f is maximised at x = 0."
          notation="x(h) — taxes; m(h) — real balances induced by h; h — inverse gross money growth" />
      </div>
      <div class="controls-row">
        <div class="slider-grid">
          <SliderControl v-model="chBeta" :min="0.75" :max="0.95" :step="0.01" label="\beta" />
          <SliderControl v-model="chMbar" :min="10" :max="40" :step="1" label="\bar m" />
          <SliderControl v-model="chKappa" :min="0.1" :max="0.6" :step="0.01" label="\kappa" />
          <SliderControl v-model="chH" :min="0.8" :max="1.3" :step="0.005" label="h" />
        </div>
        <div class="stat-grid stat-grid-wide">
          <div class="stat-card"><span class="stat-label">at chosen h (capped at 1/β): m, x</span><span class="stat-value" :style="{ color: colors.cyan }">{{ fmt(chCur.m, 3) }}, {{ fmt(chCur.x, 3) }}</span></div>
          <div class="stat-card"><span class="stat-label">θ = u′(f(x))(m + x)</span><span class="stat-value" :style="{ color: colors.yellow }">{{ fmt(chCur.theta, 5) }}</span></div>
          <div class="stat-card"><span class="stat-label">best stationary h* (Friedman rule 1/β)</span><span class="stat-value" :style="{ color: colors.green }">{{ fmt(chBest.h, 4) }} ({{ fmt(chM.hF, 4) }})</span></div>
          <div class="stat-card"><span class="stat-label">money growth 1/h* − 1</span><span class="stat-value" :style="{ color: colors.accent }">{{ fmt((1 / chBest.h - 1) * 100, 2) }}%</span></div>
        </div>
      </div>
      <div class="two-charts">
        <PlotXY :series="chMXSeries" :vlines="[{ value: chHcur, label: 'h', color: colors.muted }, { value: chM.hF, label: '1/β', color: colors.magenta, dashed: true }]"
          :hlines="[{ value: chMbar, label: 'm̄', color: colors.cyan, dashed: true }]"
          :x-domain="[0.8, chM.hF + 0.04]" x-label="inverse money growth h" y-label="real balances / taxes" title="Money demand and taxes in stationary equilibria" legend="top-left" />
        <PlotXY :series="chWSeries" :markers="chWMarkers" x-label="inverse money growth h" y-label="value w(h)"
          title="Household value of each constant-h equilibrium" legend="bottom-left" :y-decimals="2" />
      </div>
      <div class="insight-box">
        <strong>The trade-off:</strong> raising h raises real balances (more liquidity services) but requires taxes x = m(h − 1), which lower output.
        The Friedman rule maximises liquidity and the best constant h balances the two. Chang’s Ramsey planner faces the same trade-off but can
        also exploit the timing of promises, which is why the Ramsey plan is not constant and why the continuation planner needs θ as a state.
      </div>
    </section>

    <!-- ══ Worked examples ═══════════════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Worked Examples</h2>
      <WorkedExample title="Computing a stationary competitive equilibrium" reference="§25.2–25.3"
        problem="With the functional forms above and the parameters of the section ($\beta$, $\bar m$, $\kappa$), hold inverse money growth fixed at $h$ (slider). Find real balances, taxes, output, the promised marginal utility $\theta$ and the household value."
        :steps="chWE1"
        conclusion="Every constant $h$ in $[0.8, 1/\beta]$ delivers one stationary competitive equilibrium and one value of $\theta$. In Chang’s notation $\theta$ lies in $\Omega$, and $\Psi(\theta) = \theta$ along such an equilibrium.">
        <SliderControl v-model="chH" :min="0.8" :max="1.3" :step="0.005" label="h" />
      </WorkedExample>
      <WorkedExample title="Friedman rule versus the best constant policy" reference="§25.2"
        problem="Compare three constant policies in the same economy: the Friedman rule $h = 1/\beta$, a constant money supply $h = 1$, and the constant $h$ that maximises the household value."
        :steps="chWE2"
        conclusion="With lump-sum taxes the Friedman rule would be optimal. Here the government must finance deflation with distorting taxes, so the best constant policy stops short of it.">
        <SliderControl v-model="chKappa" :min="0.1" :max="0.6" :step="0.01" label="\kappa" />
      </WorkedExample>
      <WorkedExample title="Is the Ramsey plan sustainable?" reference="§25.3, §25.7"
        problem="Use the sets computed in the section on Chang’s sets ($m̄ = 30$, $\kappa = 0.4$, $\Pi = [0.9, \min(1/\beta, 2)]$). Find the Ramsey value, follow the Ramsey plan, and check the incentive constraint (25.7.3) along it."
        :steps="apsWE"
        conclusion="A plan is sustainable when, at every date, following it is worth at least the best deviation followed by the harshest sustainable continuation. A higher β puts more weight on continuation values, so the threat of losing them deters more: here the Ramsey plan passes the test from β = 0.75 up.">
        <SliderControl v-model="apsBeta" :min="0.3" :max="0.9" :step="0.05" label="\beta" :decimals="2" />
      </WorkedExample>
    </section>

    <!-- ══ Exercises ═════════════════════════════════════════════════════════ -->
    <section class="viz-section">
      <h2 class="section-title">Exercises</h2>
      <ExerciseCard number="25.A" title="Taxes from the budget constraint" difficulty="easy" reference="eq. 25.2.4"
        prompt="Real balances are $m = 20$ and the government sets $h = M_{t-1}/M_t = 1.1$. How much tax revenue $x$ does it need, using $-x = m(1-h)$?"
        :answer="2" answer-label="$x =$"
        :hints="['$x = m(h - 1)$.']"
        :solution="['$x = 20 \\times (1.1 - 1) = 2$. The money stock shrinks by about 9% (1/1.1 = 0.909), and taxes pay for the real balances withdrawn.']" />
      <ExerciseCard number="25.B" title="Promised marginal utility" difficulty="easy" reference="eq. 25.3.1"
        prompt="Continue 25.A with $u(c) = \ln c$ and $f(x) = 180 - (0.4x)^2$. Compute $\theta = u'(f(x))(m + x)$."
        :answer="22 / (180 - 0.64)" answer-label="$\theta =$"
        :hints="['$f(2) = 180 - 0.8^2 = 179.36$ and $u\'(c) = 1/c$.']"
        :solution="['$\\theta = (20 + 2)/179.36 \\approx 0.12266$.', 'Equivalently $\\theta = u\'(f(x))\\,m\\,h = 20 \\times 1.1/179.36$.']" />
      <ExerciseCard number="25.C" title="Cost of the Friedman rule" difficulty="medium" reference="§25.2"
        prompt="With $\beta = 0.8$, $\bar m = 30$, $f(x) = 180 - (0.4x)^2$, the Friedman rule sets $h = 1/\beta$ and households hold $m = \bar m$. Compute output $f(x)$."
        :answer="180 - Math.pow(0.4 * 30 * 0.25, 2)" answer-label="$f(x) =$"
        :hints="['$x = \\bar m(h - 1)$ with $h = 1.25$.']"
        :solution="['$x = 30 \\times 0.25 = 7.5$.', '$f(7.5) = 180 - (0.4 \\times 7.5)^2 = 180 - 9 = 171$. Consumption is 5% below its maximum.']" />
      <ExerciseCard number="25.D" title="Money demand with a constant money supply" difficulty="hard" reference="eq. 25.2.6"
        prompt="Same economy ($\beta = 0.8$, $\bar m = 30$, $v(m) = \tfrac{1}{500}(\bar m m - m^2/2)^{1/2}$). With $h = 1$ taxes are zero and $c = 180$. Solve $(1 - \beta h)u'(f(x)) = v'(m)$ for $m < \bar m$."
        :answer="(60 + 30 * 100 / 81 - Math.sqrt((60 + 30 * 100 / 81) ** 2 - 3600 * (1 + 50 / 81))) / (2 * (1 + 50 / 81))" answer-label="$m =$"
        :hints="['$v\'(m) = (\\bar m - m)/(1000\\sqrt{\\bar m m - m^2/2})$ and the left side is $0.2/180$.', 'Square both sides: $(30 - m)^2 = (10/9)^2(30m - m^2/2)$, a quadratic in $m$.']"
        :solution="['The condition is $(30 - m)/\\sqrt{30m - m^2/2} = 1000 \\times 0.2/180 = 10/9$.', 'Squaring: $900 - 60m + m^2 = 1.2346(30m - 0.5m^2)$, i.e. $1.6173m^2 - 97.037m + 900 = 0$.', 'The roots are $11.466$ and $48.53$; only $m = 11.466 < \\bar m$ (with $30 - m > 0$) is valid.']" />
      <ExerciseCard number="25.E" title="Why θ is a state variable" difficulty="medium" reference="§25.3"
        prompt="Why does Chang’s continuation planner need the promised marginal utility $\theta$ as a state variable?"
        :choices="['Because $\\theta$ measures the government debt outstanding.', 'Because the household’s money demand at $t-1$ depended on the policy expected at $t$ only through $\\theta_t$; to be consistent with that demand, the planner at $t$ must deliver the inherited $\\theta_t$.', 'Because $\\theta$ is the household’s total wealth, which follows a random walk.', 'Because the government cannot observe real balances.']"
        :correct-choice="1"
        :solution="['By (25.2.8), $m_{t-1}[u\'(f(x_{t-1})) - v\'(m_{t-1})] \\le \\beta\\theta_t$: the whole future enters money demand only through $\\theta_t$.', 'A plan chosen at $t$ must honour the promise built into earlier money holdings, which is the promise-keeping constraint $\\theta = u\'(f(x))(m + x)$ in (25.3.4b). There is no government debt in this model.']" />
    </section>

  <EquationDrawer :chapter="25" />

  </div>
</template>

<style scoped>
.ch25-wrap { padding: 1rem 1.5rem; }
.ch-header { border-bottom: 1px solid var(--border); padding-bottom: 20px; }
.ch-num { font-size: 11px; color: var(--accent); font-weight: 700; letter-spacing: 0.08em; text-transform: uppercase; margin-bottom: 4px; }
.ch-title { font-size: 26px; font-weight: 700; color: var(--text); margin-bottom: 6px; }
.ch-subtitle { font-size: 14px; color: var(--muted); }
.viz-section {
  background: #111; border: 1px solid #2a2a2a; border-radius: 10px;
  padding: 1.5rem; margin-bottom: 2rem;
}
.section-title { font-size: 1.15rem; font-weight: 600; color: #e8e8e8; margin: 0 0 0.4rem; }
.section-desc { font-size: 0.88rem; color: #999; margin: 0 0 1.2rem; line-height: 1.55; }


.stat-card {
  background: #181818; border: 1px solid #2a2a2a; border-radius: 6px;
  padding: 0.4rem 0.6rem; display: flex; flex-direction: column; gap: 0.1rem;
}
.stat-label { font-size: 0.72rem; color: #666; }
.stat-value { font-size: 0.95rem; font-weight: 700; font-variant-numeric: tabular-nums; }

.regime-card2 {
  border-radius: 8px; padding: 0.6rem 0.8rem; border: 1px solid;
  font-size: 0.83rem; margin-top: 0.2rem;
}
.regime-fail { background: #1f0d14; border-color: #5c1e30; margin-bottom: 0.6rem; }
.regime-title { font-weight: 600; color: #ddd; margin-bottom: 2px; }
.regime-sub { color: #888; font-size: 0.78rem; }

.section-badge { font-size: 11px; font-weight: 600; background: #1a3a2a; color: #4ade80; padding: 2px 8px; border-radius: 4px; letter-spacing: .04em; margin-left: 8px; vertical-align: middle; }
.controls-row { display: flex; gap: 24px; align-items: flex-start; flex-wrap: wrap; margin-bottom: 0.6rem; }
.slider-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; min-width: 280px; flex: 1 1 360px; }
.stat-grid-wide { flex: 1 1 300px; }
.stat-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(170px, 1fr)); gap: 0.4rem; }
.slider-grid.one-col { grid-template-columns: 1fr; flex: 0 1 300px; min-width: 240px; }
.pending-note { font-size: 0.75rem; color: #777; font-variant-numeric: tabular-nums; }
.two-charts { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px, 1fr)); gap: 20px; margin: 12px 0; }
.insight-box { background: #0f1a14; border-left: 3px solid #4caf50; padding: 0.75rem 1rem; font-size: 0.87rem; color: #bbb; border-radius: 0 6px 6px 0; line-height: 1.55; margin-bottom: 1rem; }
.eq-row { display: flex; flex-wrap: wrap; gap: 0.6rem; margin: 0.8rem 0; }

.eq-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
  gap: 0.6rem;
  margin: 0.8rem 0;
}


.crosslink-card {
  display: flex; gap: 1rem; background: #161620; border: 1px solid #2a2a40;
  border-radius: 8px; padding: 0.9rem 1rem; font-size: 0.85rem; color: #bbb;
  line-height: 1.5; align-items: flex-start; margin-top: 0.5rem;
}
.crosslink-icon { font-size: 1.4rem; color: v-bind('colors.accent'); flex-shrink: 0; }
.crosslink-sep  { width: 1px; background: #333; align-self: stretch; flex-shrink: 0; }
</style>