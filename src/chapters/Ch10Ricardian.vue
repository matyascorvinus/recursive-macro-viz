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
</style>