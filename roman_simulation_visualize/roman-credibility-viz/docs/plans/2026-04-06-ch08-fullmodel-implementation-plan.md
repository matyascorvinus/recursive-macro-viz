# Ch08 Full Model Simulation — Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Transform Ch08FullModel.vue from a static equation catalog into a live simulation dashboard driven by a new `POST /fullmodel` Julia endpoint that computes OHA, Laffer curve, historical calibration, and commodity-money extension in one call.

**Architecture:** Julia server (`server.jl`) gets a new `/fullmodel` route that calls existing core functions in sequence and returns a single JSON blob. Vue fetches on button press, updates all five D3 panels simultaneously. Tasks 4–7 (D3 panels) are independent and can be executed in parallel.

**Tech Stack:** Julia (HTTP.jl, JSON3.jl, RomanCredibility module), Vue 3 + TypeScript (strict), D3 v7, KaTeX, existing SliderControl/ChapterIntro/EquationCard components.

---

## Task 1: Add `POST /fullmodel` to Julia server

**Files:**
- Modify: `roman_simulation_visualize/RomanCredibility.jl/src/server.jl`

### Step 1: Read the file first

```bash
cat roman_simulation_visualize/RomanCredibility.jl/src/server.jl
```

Expected: 97-line file with `handle_oha`, `handle_request`, `HTTP.serve` pattern. You will insert after line 60 (end of `handle_oha`) and update `handle_request`.

### Step 2: Add `handle_fullmodel` function

Insert after the closing `end` of `handle_oha` (after line 60), before `handle_request`:

```julia
function handle_fullmodel(req::HTTP.Request)
    try
        body    = JSON3.read(req.body)
        β       = clamp(Float64(body.beta),        0.10, 0.99)
        g       = clamp(Float64(body.g),           0.01, 0.30)
        h_floor = clamp(Float64(body.h_floor),     0.00, 0.20)
        δ_trade = clamp(Float64(body.delta_trade), 0.00, 0.15)

        # ── 1. OHA: CE and S sets in (w, θ) space ────────────────────────────
        ls_model    = ChangLSModel(; β = β)
        oha_result  = solve_chang_oha(ls_model; maxiter = 80, verbose = false)

        oha_block = Dict(
            "ce_vertices"        => extract_vertices(oha_result.z_ce),
            "s_vertices"         => extract_vertices(oha_result.z_s),
            "ramsey_w"           => oha_result.ramsey_w,
            "ramsey_theta"       => oha_result.ramsey_θ,
            "ramsey_sustainable" => oha_result.ramsey_sustainable,
            "converged"          => oha_result.converged,
            "iterations"         => oha_result.iterations,
        )

        # ── 2. Laffer curve: h(1-h)M form, M=1 normalised ────────────────────
        τ_max  = 0.25
        M      = 1.0
        pts    = laffer_curve_points(M; n = 200)
        h_grid = [p[1] for p in pts]
        s_vals = [p[2] for p in pts]
        g_star = fiscal_threshold(τ_max, M)   # = 0.25 + 0.25 = 0.50 (if τ_max=0.25, M=1)
        bounds = h_bounds(g, τ_max, M)

        laffer_block = Dict(
            "h_grid"        => h_grid,
            "seigniorage"   => s_vals,
            "h_star"        => 0.5,          # peak always at h=0.5
            "s_max"         => M / 4.0,      # = 0.25
            "g_star"        => g_star,
            "g_line"        => g,
            "feasible"      => !isnothing(bounds),
            "h_lo"          => isnothing(bounds) ? NaN : bounds[1],
            "h_hi"          => isnothing(bounds) ? NaN : bounds[2],
        )

        # ── 3. Calibration: historical arc + dynasty comparison ───────────────
        raw_data  = roman_debasement_data()
        dyn_betas = dynasty_discount_factors()

        arc = [Dict(
            "year"     => d.year,
            "fineness" => d.fineness,
            "h_t"      => d.fineness / 100.0,
            "regime"   => String(d.regime),
            "dynasty"  => d.label,
        ) for d in raw_data]

        # Sustainability threshold: β > 0.55 at Augustan g; scales with g
        β_thresh(dg) = min(0.99, 0.55 * (dg / 0.056)^0.25)

        dynasties = [Dict(
            "name"        => d.name,
            "beta"        => d.β,
            "g"           => d.start == -27 ? 0.056 :
                             d.start == 235 ? 0.208 :
                             d.start == 284 ? 0.167 :
                             d.start == 193 ? 0.130 :
                             d.start == 69  ? 0.065 : 0.072,
            "sustainable" => d.β ≥ 0.55,
            "years"       => [d.start, d.stop],
        ) for d in dyn_betas]

        periods = regime_periods()
        bands = [Dict(
            "name"   => p.name,
            "start"  => p.start,
            "stop"   => p.stop,
            "regime" => String(p.regime),
            "color"  => p.color,
        ) for p in periods]

        calibration_block = Dict(
            "debasement_arc" => arc,
            "dynasties"      => dynasties,
            "regime_bands"   => bands,
        )

        # ── 4. Commodity money: D(Ω) in θ-space with melt + Gresham ──────────
        fiat_base  = ChangFiatModel(; β = β, g = g)
        cm_model   = CommodityMoneyModel(fiat_base; h_floor = h_floor,
                                          δ_trade = δ_trade, gresham_rate = 0.5)
        Ω_cm       = compute_omega(cm_model; maxiter = 200, verbose = false)
        θ_lo, θ_hi = omega_bounds(Ω_cm)
        n_sust     = count(Ω_cm)
        sust_thetas = Ω_cm.θ_grid[Ω_cm.membership]

        commodity_block = Dict(
            "melt_binding"          => h_floor > 0.0,
            "gresham_active"        => true,
            "effective_h_floor"     => h_floor,
            "sustainable_with_melt" => n_sust > 0,
            "theta_min_cm"          => isnan(θ_lo) ? nothing : θ_lo,
            "theta_max_cm"          => isnan(θ_hi) ? nothing : θ_hi,
            "n_sustainable"         => n_sust,
            "theta_grid_cm"         => length(sust_thetas) > 50
                                       ? sust_thetas[1:5:end]  # downsample for transfer
                                       : sust_thetas,
        )

        # ── Assemble response ─────────────────────────────────────────────────
        data = Dict(
            "params"      => Dict("beta"=>β, "g"=>g, "h_floor"=>h_floor, "delta_trade"=>δ_trade),
            "oha"         => oha_block,
            "laffer"      => laffer_block,
            "calibration" => calibration_block,
            "commodity"   => commodity_block,
        )
        return HTTP.Response(200, CORS_HEADERS, JSON3.write(data))

    catch e
        err = Dict("error" => sprint(showerror, e))
        return HTTP.Response(500, CORS_HEADERS, JSON3.write(err))
    end
end
```

### Step 3: Add the route to `handle_request`

In `handle_request`, add after the `/oha` block (before the 404 fallback):

```julia
    # Full model computation
    if req.method == "POST" && req.target == "/fullmodel"
        return handle_fullmodel(req)
    end
```

Updated `handle_request` body:
```julia
function handle_request(req::HTTP.Request)
    req.method == "OPTIONS" && return HTTP.Response(204, CORS_HEADERS)

    if req.method == "GET" && req.target == "/health"
        return HTTP.Response(200, CORS_HEADERS, JSON3.write(Dict("status" => "ok")))
    end

    if req.method == "POST" && req.target == "/oha"
        return handle_oha(req)
    end

    if req.method == "POST" && req.target == "/fullmodel"
        return handle_fullmodel(req)
    end

    HTTP.Response(404, CORS_HEADERS, JSON3.write(Dict("error" => "not found")))
end
```

### Step 4: Update the startup log

In the `println` block near line 91–94, add:

```julia
println("  POST /fullmodel {\"beta\":0.8, \"g\":0.056, \"h_floor\":0.02, \"delta_trade\":0.0}")
```

### Step 5: Test the endpoint manually

Restart the Julia server (Ctrl-C, then `julia --project=. src/server.jl`), then:

```bash
curl -s -X POST http://localhost:8080/fullmodel \
  -H "Content-Type: application/json" \
  -d '{"beta":0.82,"g":0.056,"h_floor":0.02,"delta_trade":0.0}' | python3 -m json.tool | head -60
```

Expected: JSON with keys `params`, `oha`, `laffer`, `calibration`, `commodity`. Each sub-object must be present. `oha.converged` should be `true`.

### Step 6: Test all 3 presets

```bash
# Crisis
curl -s -X POST http://localhost:8080/fullmodel \
  -H "Content-Type: application/json" \
  -d '{"beta":0.22,"g":0.208,"h_floor":0.02,"delta_trade":0.05}' | python3 -m json.tool | grep sustainable

# Diocletian
curl -s -X POST http://localhost:8080/fullmodel \
  -H "Content-Type: application/json" \
  -d '{"beta":0.36,"g":0.167,"h_floor":0.02,"delta_trade":0.03}' | python3 -m json.tool | grep sustainable
```

Expected: Crisis → `"sustainable_with_melt": false`; Diocletian → partial/borderline.

### Step 7: Commit

```bash
cd roman_simulation_visualize/RomanCredibility.jl
git add src/server.jl
git commit -m "feat(server): add POST /fullmodel endpoint with OHA+Laffer+calibration+commodity"
```

---

## Task 2: TypeScript types for `/fullmodel` response

**Files:**
- Create: `roman-credibility-viz/src/types/fullmodel.ts`

### Step 1: Create the types file

```typescript
// src/types/fullmodel.ts

export interface FullModelParams {
  beta: number
  g: number
  h_floor: number
  delta_trade: number
}

export interface OHABlock {
  ce_vertices: [number, number][]   // [w, θ] pairs
  s_vertices:  [number, number][]   // [w, θ] pairs
  ramsey_w: number
  ramsey_theta: number
  ramsey_sustainable: boolean
  converged: boolean
  iterations: number
}

export interface LafferBlock {
  h_grid: number[]        // debasement rate h ∈ [0,1]
  seigniorage: number[]   // s(h) = h(1-h)·M
  h_star: number          // 0.5 (peak)
  s_max: number           // M/4 = 0.25
  g_star: number          // fiscal threshold
  g_line: number          // current g (horizontal line)
  feasible: boolean
  h_lo: number | null     // low-inflation equilibrium
  h_hi: number | null     // high-inflation equilibrium
}

export interface DebAsementPoint {
  year: number
  fineness: number
  h_t: number
  regime: 'stable' | 'erosion' | 'collapse' | 'recommit'
  dynasty: string
}

export interface DynastyPoint {
  name: string
  beta: number
  g: number
  sustainable: boolean
  years: [number, number]
}

export interface RegimeBand {
  name: string
  start: number
  stop: number
  regime: string
  color: string
}

export interface CalibrationBlock {
  debasement_arc: DebAsementPoint[]
  dynasties: DynastyPoint[]
  regime_bands: RegimeBand[]
}

export interface CommodityBlock {
  melt_binding: boolean
  gresham_active: boolean
  effective_h_floor: number
  sustainable_with_melt: boolean
  theta_min_cm: number | null
  theta_max_cm: number | null
  n_sustainable: number
  theta_grid_cm: number[]
}

export interface FullModelResponse {
  params: FullModelParams
  oha: OHABlock
  laffer: LafferBlock
  calibration: CalibrationBlock
  commodity: CommodityBlock
}
```

### Step 2: Verify it compiles

```bash
cd roman-credibility-viz
npx tsc --noEmit
```

Expected: no errors.

### Step 3: Commit

```bash
git add src/types/fullmodel.ts
git commit -m "feat(types): add FullModelResponse TypeScript types"
```

---

## Task 3: Parameter panel, status bar, and simulation state

**Files:**
- Modify: `roman-credibility-viz/src/chapters/Ch08FullModel.vue`

This task strips the old template and script of the chapter and replaces them with the simulation scaffold. The equation catalog code (the `ALL_EQUATIONS` array and the filter/search logic) is **preserved** and moved to the bottom of the new template.

### Step 1: Replace `<script setup>` section

Replace the entire `<script setup lang="ts">` block with:

```typescript
<script setup lang="ts">
import { ref, reactive, computed } from 'vue'
import * as d3 from 'd3'
import SliderControl from '@/components/SliderControl.vue'
import EquationCard from '@/components/EquationCard.vue'
import ChapterIntro from '@/components/ChapterIntro.vue'
import type { FullModelResponse } from '@/types/fullmodel'

// ── Simulation state ──────────────────────────────────────────────────────────
const params = reactive({ beta: 0.82, g: 0.056, h_floor: 0.02, delta_trade: 0.0 })
const lastRunParams = ref<typeof params | null>(null)
const result = ref<FullModelResponse | null>(null)
const status = ref<'idle' | 'loading' | 'done' | 'error'>('idle')
const errorMsg = ref('')

const isStale = computed(() =>
  lastRunParams.value !== null &&
  JSON.stringify({ ...params }) !== JSON.stringify(lastRunParams.value)
)

const statusLabel = computed(() => {
  if (status.value === 'loading') return 'Computing…'
  if (status.value === 'error')   return `Error: ${errorMsg.value}`
  if (status.value === 'done' && result.value)
    return `Converged in ${result.value.oha.iterations} iterations`
  return 'Ready'
})

// ── Dynasty presets ───────────────────────────────────────────────────────────
function applyPreset(name: 'augustan' | 'crisis' | 'diocletian') {
  const presets = {
    augustan:   { beta: 0.82, g: 0.056, h_floor: 0.02, delta_trade: 0.00 },
    crisis:     { beta: 0.22, g: 0.208, h_floor: 0.02, delta_trade: 0.05 },
    diocletian: { beta: 0.36, g: 0.167, h_floor: 0.02, delta_trade: 0.03 },
  }
  Object.assign(params, presets[name])
}

// ── Run simulation ────────────────────────────────────────────────────────────
async function runSimulation() {
  status.value = 'loading'
  errorMsg.value = ''
  try {
    const res = await fetch('http://localhost:8080/fullmodel', {
      method:  'POST',
      headers: { 'Content-Type': 'application/json' },
      body:    JSON.stringify({ ...params }),
    })
    if (!res.ok) {
      const err = await res.json()
      throw new Error(err.error ?? `HTTP ${res.status}`)
    }
    result.value = await res.json() as FullModelResponse
    lastRunParams.value = { ...params }
    status.value = 'done'
  } catch (e) {
    status.value = 'error'
    errorMsg.value = String(e)
  }
}

// ── Equation catalog (unchanged from original) ────────────────────────────────
// [KEEP ALL_EQUATIONS array, SECTIONS, activeSection, searchQuery,
//  filtered, grouped, totalCount, filteredCount exactly as they were]
// Paste the original equation catalog code here verbatim.
</script>
```

> **Note:** After the simulation state, paste the entire original `ALL_EQUATIONS`, filter state, and computed properties from the old script block. Do not modify them.

### Step 2: Replace `<template>` section

```html
<template>
  <div class="chapter">
    <h1 class="ch-title">Full Model — Live Simulation</h1>

    <ChapterIntro
      overview="Run the complete Roman commodity-money model. Adjust parameters and click Run Simulation — the Julia OHA server computes CE/S sets, the Laffer curve, historical calibration paths, and the commodity-money sustainable set, then all panels update simultaneously."
      :keyIdeas="[
        'OHA (Phase Plane): CE and S sets in (w, θ) space — shows which welfare-promise pairs are self-enforcing.',
        'Laffer (Seigniorage): h(1-h)·M curve with fiscal threshold g* — infeasible when g > g*.',
        'Debasement Arc: 330-year fineness data with model h*(t) overlay and regime bands.',
        'Dynasty Phase Plane: 6 dynasties in (β, g) space — sustainable vs. autarky.',
        'Commodity Extension: D(Ω) sustainable set with melt constraint + Gresham\'s Law.',
      ]"
    />

    <!-- ① Parameter panel -->
    <div class="param-panel">
      <div class="sliders-grid">
        <SliderControl v-model="params.beta"        :min="0.10" :max="0.99" :step="0.01"   label="\beta"            :decimals="2" />
        <SliderControl v-model="params.g"           :min="0.02" :max="0.25" :step="0.005"  label="g"                :decimals="3" />
        <SliderControl v-model="params.h_floor"     :min="0.00" :max="0.15" :step="0.005"  label="h_{\rm floor}"   :decimals="3" />
        <SliderControl v-model="params.delta_trade" :min="0.00" :max="0.10" :step="0.005"  label="\delta_{\rm trade}" :decimals="3" />
      </div>
      <div class="preset-row">
        <span class="preset-label">Presets:</span>
        <button class="preset-btn stable"   @click="applyPreset('augustan')">Augustan</button>
        <button class="preset-btn collapse" @click="applyPreset('crisis')">Crisis</button>
        <button class="preset-btn recommit" @click="applyPreset('diocletian')">Diocletian</button>
        <span v-if="isStale" class="stale-badge">⟳ Parameters changed</span>
        <button class="run-btn" :disabled="status === 'loading'" @click="runSimulation">
          {{ status === 'loading' ? 'Computing…' : 'Run Simulation' }}
        </button>
      </div>
    </div>

    <!-- ② Status bar -->
    <div class="status-bar" :class="status">
      <span v-if="status === 'loading'" class="spinner" />
      <span class="status-text">{{ statusLabel }}</span>
      <span v-if="status === 'done' && result" class="convergence-badge"
            :class="result.oha.converged ? 'ok' : 'warn'">
        {{ result.oha.converged ? '✓ Converged' : '⚠ Did not converge' }}
      </span>
    </div>

    <!-- Panels: shown only after first successful run -->
    <template v-if="result">

      <!-- ③ CE/S Phase Plane -->
      <PanelOHA :result="result" />

      <!-- ④ Seigniorage Laffer -->
      <PanelLaffer :result="result" />

      <!-- ⑤ 330-year Debasement Arc -->
      <PanelDebAsementArc :result="result" />

      <!-- ⑥ Dynasty Phase Diagram -->
      <PanelDynastyPhase :result="result" :params="params" />

    </template>

    <div v-else class="run-prompt">
      Click <strong>Run Simulation</strong> to compute the full model.
    </div>

    <!-- ⑦ Equation catalog (unchanged) -->
    <div class="eq-catalog-section">
      <h2 class="section-heading">Equation Compendium</h2>
      <!-- Controls bar and equation grid — paste original template content here verbatim -->
    </div>

  </div>
</template>
```

> **Note:** The four panel components (`PanelOHA`, `PanelLaffer`, `PanelDebAsementArc`, `PanelDynastyPhase`) are created in Tasks 4–7. Add their imports to `<script setup>` once each is built.

### Step 3: Add CSS for the new layout elements

Append to the `<style scoped>` block (keep all existing CSS):

```css
/* Parameter panel */
.param-panel {
  background: var(--panel);
  border: 1px solid var(--border);
  border-radius: var(--radius);
  padding: 16px;
  margin-bottom: 16px;
}
.sliders-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
  gap: 12px;
  margin-bottom: 14px;
}
.preset-row {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}
.preset-label { font-size: 11px; color: var(--muted); }
.preset-btn {
  font-size: 11px; padding: 5px 12px; border-radius: 99px;
  border: 1px solid var(--border); background: transparent;
  color: var(--muted); cursor: pointer;
  transition: background 0.15s, color 0.15s;
  font-family: var(--font-sans);
}
.preset-btn.stable:hover   { background: var(--stable);   color: #000; }
.preset-btn.collapse:hover { background: var(--collapse);  color: #fff; }
.preset-btn.recommit:hover { background: var(--recommit);  color: #000; }
.stale-badge {
  font-size: 11px; color: var(--yellow); margin-left: 8px;
}
.run-btn {
  margin-left: auto; padding: 7px 20px;
  background: var(--accent); color: #fff; border: none;
  border-radius: var(--radius); font-size: 13px; font-weight: 600;
  cursor: pointer; font-family: var(--font-sans);
  transition: opacity 0.15s;
}
.run-btn:disabled { opacity: 0.5; cursor: not-allowed; }

/* Status bar */
.status-bar {
  display: flex; align-items: center; gap: 10px;
  padding: 8px 14px; border-radius: var(--radius);
  font-size: 12px; margin-bottom: 20px;
  background: var(--panel); border: 1px solid var(--border);
}
.status-bar.loading { border-color: var(--cyan); }
.status-bar.error   { border-color: #e57373; }
.status-bar.done    { border-color: var(--green, #4caf50); }
.status-text { color: var(--muted); }
.convergence-badge { padding: 2px 8px; border-radius: 99px; font-size: 10px; font-weight: 700; }
.convergence-badge.ok   { background: color-mix(in srgb, #4caf50 20%, transparent); color: #4caf50; }
.convergence-badge.warn { background: color-mix(in srgb, #ff9800 20%, transparent); color: #ff9800; }
.spinner {
  width: 12px; height: 12px; border-radius: 50%;
  border: 2px solid var(--border); border-top-color: var(--cyan);
  animation: spin 0.8s linear infinite;
}
@keyframes spin { to { transform: rotate(360deg); } }

.run-prompt {
  text-align: center; color: var(--dim); font-size: 13px;
  padding: 48px 0; border: 1px dashed var(--border);
  border-radius: var(--radius); margin-bottom: 32px;
}
.eq-catalog-section { margin-top: 48px; }
.section-heading {
  font-size: 14px; font-weight: 700; text-transform: uppercase;
  letter-spacing: 0.07em; color: var(--accent);
  margin-bottom: 20px; padding-bottom: 8px;
  border-bottom: 1px solid var(--border);
}
```

### Step 4: Verify the app compiles without errors

```bash
cd roman-credibility-viz
npm run dev
```

Expected: Vite starts, Ch08 page renders, shows "Run Simulation" button and empty panels. No TypeScript errors in console.

### Step 5: Commit

```bash
git add src/chapters/Ch08FullModel.vue src/types/fullmodel.ts
git commit -m "feat(ch08): add simulation scaffold — param panel, status bar, state management"
```

---

## Tasks 4–7: D3 Visualization Panels (PARALLEL — build simultaneously)

> These four tasks are fully independent. Each creates one standalone Vue component. They can be assigned to four separate agents at the same time.

---

## Task 4: CE/S Phase Plane panel (`PanelOHA.vue`)

**Files:**
- Create: `roman-credibility-viz/src/chapters/panels/PanelOHA.vue`

### Step 1: Write the component

```vue
<script setup lang="ts">
import { computed } from 'vue'
import * as d3 from 'd3'
import type { FullModelResponse } from '@/types/fullmodel'

const props = defineProps<{ result: FullModelResponse }>()

const W = 520, H = 320
const mg = { top: 20, right: 20, bottom: 44, left: 56 }
const iW = W - mg.left - mg.right
const iH = H - mg.top - mg.bottom

const ceVerts = computed(() => props.result.oha.ce_vertices)
const sVerts  = computed(() => props.result.oha.s_vertices)

const xDom = computed(() => {
  const all = [...ceVerts.value, ...sVerts.value].map(v => v[1])  // θ is index 1
  return all.length ? [Math.min(...all), Math.max(...all)] : [0, 5]
})
const yDom = computed(() => {
  const all = [...ceVerts.value, ...sVerts.value].map(v => v[0])  // w is index 0
  return all.length ? [Math.min(...all), Math.max(...all)] : [-20, 0]
})

const xS = computed(() => d3.scaleLinear().domain(xDom.value).range([0, iW]).nice())
const yS = computed(() => d3.scaleLinear().domain(yDom.value).range([iH, 0]).nice())

function toPath(verts: [number, number][]) {
  if (!verts.length) return ''
  const hull = d3.polygonHull(verts.map(v => [xS.value(v[1]), yS.value(v[0])]))
  if (!hull) return ''
  return 'M' + hull.map(p => p.join(',')).join('L') + 'Z'
}

const cePath = computed(() => toPath(ceVerts.value))
const sPath  = computed(() => toPath(sVerts.value))

const ramseyX = computed(() => xS.value(props.result.oha.ramsey_theta))
const ramseyY = computed(() => yS.value(props.result.oha.ramsey_w))

// Axis tick data
const xTicks = computed(() => xS.value.ticks(6).map(t => ({ v: t, x: xS.value(t) })))
const yTicks = computed(() => yS.value.ticks(5).map(t => ({ v: t, y: yS.value(t) })))
</script>

<template>
  <div class="panel">
    <h2 class="panel-title">CE / S Phase Plane</h2>
    <p class="panel-sub">Competitive equilibrium (CE) and sustainable (S) sets in (θ, w) space. Ramsey = lowest sustainable θ.</p>
    <svg :width="W" :height="H">
      <g :transform="`translate(${mg.left},${mg.top})`">
        <!-- Grid -->
        <line v-for="t in xTicks" :key="t.v" :x1="t.x" :x2="t.x" :y1="0" :y2="iH" stroke="var(--border)" stroke-width="0.5"/>
        <line v-for="t in yTicks" :key="t.v" :x1="0" :x2="iW" :y1="t.y" :y2="t.y" stroke="var(--border)" stroke-width="0.5"/>
        <!-- CE polygon -->
        <path :d="cePath" fill="var(--cyan)" fill-opacity="0.15" stroke="var(--cyan)" stroke-width="1.5"/>
        <!-- S polygon -->
        <path :d="sPath" fill="var(--green, #4caf50)" fill-opacity="0.20" stroke="var(--green, #4caf50)" stroke-width="1.5"/>
        <!-- Ramsey point -->
        <circle :cx="ramseyX" :cy="ramseyY" r="6" fill="var(--accent)" stroke="#fff" stroke-width="1.5"/>
        <text :x="ramseyX + 8" :y="ramseyY + 4" fill="var(--accent)" font-size="11">Ramsey</text>
        <!-- X axis -->
        <line :x1="0" :x2="iW" :y1="iH" :y2="iH" stroke="var(--border)"/>
        <g v-for="t in xTicks" :key="t.v" :transform="`translate(${t.x},${iH+12})`">
          <text text-anchor="middle" fill="var(--dim)" font-size="10">{{ t.v.toFixed(1) }}</text>
        </g>
        <text :x="iW/2" :y="iH+36" text-anchor="middle" fill="var(--muted)" font-size="11">θ (trust index)</text>
        <!-- Y axis -->
        <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)"/>
        <g v-for="t in yTicks" :key="t.v" :transform="`translate(-8,${t.y})`">
          <text text-anchor="end" dominant-baseline="middle" fill="var(--dim)" font-size="10">{{ t.v.toFixed(0) }}</text>
        </g>
        <text transform="rotate(-90)" :x="-iH/2" y="-40" text-anchor="middle" fill="var(--muted)" font-size="11">w (welfare)</text>
      </g>
    </svg>
    <!-- Legend -->
    <div class="legend">
      <span class="leg-item"><span class="swatch" style="background:var(--cyan);opacity:0.5"/>&nbsp;CE set</span>
      <span class="leg-item"><span class="swatch" style="background:var(--green,#4caf50);opacity:0.5"/>&nbsp;S set</span>
      <span class="leg-item"><span class="swatch" style="background:var(--accent);border-radius:50%"/>&nbsp;Ramsey</span>
      <span class="leg-ramsey">
        {{ result.oha.ramsey_sustainable ? '✓ Ramsey inside S' : '✗ Ramsey outside S' }}
      </span>
    </div>
  </div>
</template>

<style scoped>
.panel { margin-bottom: 32px; }
.panel-title { font-size: 15px; font-weight: 700; color: var(--text); margin-bottom: 4px; }
.panel-sub { font-size: 12px; color: var(--muted); margin-bottom: 12px; }
.legend { display: flex; gap: 20px; align-items: center; margin-top: 8px; flex-wrap: wrap; }
.leg-item { display: flex; align-items: center; font-size: 11px; color: var(--muted); gap: 4px; }
.swatch { display: inline-block; width: 12px; height: 12px; border-radius: 2px; }
.leg-ramsey { font-size: 11px; margin-left: auto;
  color: v-bind("result.oha.ramsey_sustainable ? 'var(--green, #4caf50)' : '#e57373'");
  font-weight: 600; }
</style>
```

### Step 2: Register in Ch08FullModel.vue `<script setup>`

```typescript
import PanelOHA from '@/chapters/panels/PanelOHA.vue'
```

### Step 3: Verify panel renders

Open http://localhost:5179, navigate to Ch08, run simulation with Augustan preset. Expected: two colored polygons and an orange dot appear in the phase plane.

### Step 4: Commit

```bash
git add src/chapters/panels/PanelOHA.vue src/chapters/Ch08FullModel.vue
git commit -m "feat(ch08): add CE/S phase plane panel (PanelOHA)"
```

---

## Task 5: Seigniorage Laffer panel (`PanelLaffer.vue`)

**Files:**
- Create: `roman-credibility-viz/src/chapters/panels/PanelLaffer.vue`

### Step 1: Write the component

```vue
<script setup lang="ts">
import { computed } from 'vue'
import * as d3 from 'd3'
import type { FullModelResponse } from '@/types/fullmodel'

const props = defineProps<{ result: FullModelResponse }>()

const W = 520, H = 300
const mg = { top: 20, right: 24, bottom: 44, left: 56 }
const iW = W - mg.left - mg.right
const iH = H - mg.top - mg.bottom

const lf = computed(() => props.result.laffer)

const xS = computed(() => d3.scaleLinear().domain([0, 1]).range([0, iW]))
const yS = computed(() => d3.scaleLinear().domain([0, lf.value.s_max * 1.15]).range([iH, 0]))

const linePath = computed(() => {
  const line = d3.line<number>()
    .x((_, i) => xS.value(lf.value.h_grid[i]))
    .y(v => yS.value(v))
  return line(lf.value.seigniorage) ?? ''
})

// Infeasible shading: horizontal band above s_max
const infeasibleY = computed(() => yS.value(lf.value.s_max))

// g horizontal line y
const gY = computed(() => yS.value(Math.min(lf.value.g_line, lf.value.s_max * 1.1)))

// h* vertical line x
const hStarX = computed(() => xS.value(lf.value.h_star))

const xTicks = computed(() => xS.value.ticks(6).map(t => ({ v: t, x: xS.value(t) })))
const yTicks = computed(() => yS.value.ticks(5).map(t => ({ v: t, y: yS.value(t) })))
</script>

<template>
  <div class="panel">
    <h2 class="panel-title">Seigniorage Laffer Curve</h2>
    <p class="panel-sub">
      Revenue s(h) = h(1−h)·M, peaks at h* = 0.5. Horizontal line = current g.
      <span :class="lf.feasible ? 'feasible' : 'infeasible'">
        {{ lf.feasible ? '✓ g is feasible' : '✗ g > g* — no equilibrium' }}
      </span>
    </p>
    <svg :width="W" :height="H">
      <g :transform="`translate(${mg.left},${mg.top})`">
        <!-- Infeasible zone: above s_max -->
        <rect :x="0" :y="0" :width="iW" :height="infeasibleY" fill="#e57373" fill-opacity="0.10"/>
        <!-- Grid -->
        <line v-for="t in xTicks" :key="t.v" :x1="t.x" :x2="t.x" :y1="0" :y2="iH" stroke="var(--border)" stroke-width="0.5"/>
        <line v-for="t in yTicks" :key="t.v" :x1="0" :x2="iW" :y1="t.y" :y2="t.y" stroke="var(--border)" stroke-width="0.5"/>
        <!-- Laffer curve -->
        <path :d="linePath" fill="none" stroke="var(--accent)" stroke-width="2"/>
        <!-- h* dashed vertical -->
        <line :x1="hStarX" :x2="hStarX" :y1="0" :y2="iH" stroke="var(--cyan)" stroke-width="1" stroke-dasharray="4,3"/>
        <text :x="hStarX + 4" y="14" fill="var(--cyan)" font-size="10">h*=0.5</text>
        <!-- s_max dashed horizontal -->
        <line :x1="0" :x2="iW" :y1="infeasibleY" :y2="infeasibleY" stroke="#e57373" stroke-width="1" stroke-dasharray="4,3"/>
        <text :x="iW - 4" :y="infeasibleY - 4" text-anchor="end" fill="#e57373" font-size="10">s_max</text>
        <!-- g horizontal line -->
        <line :x1="0" :x2="iW" :y1="gY" :y2="gY" stroke="var(--yellow)" stroke-width="1.5" stroke-dasharray="6,3"/>
        <text x="4" :y="gY - 4" fill="var(--yellow)" font-size="10">g={{ lf.g_line.toFixed(3) }}</text>
        <!-- Axes -->
        <line :x1="0" :x2="iW" :y1="iH" :y2="iH" stroke="var(--border)"/>
        <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)"/>
        <g v-for="t in xTicks" :key="t.v" :transform="`translate(${t.x},${iH+12})`">
          <text text-anchor="middle" fill="var(--dim)" font-size="10">{{ t.v.toFixed(1) }}</text>
        </g>
        <text :x="iW/2" :y="iH+36" text-anchor="middle" fill="var(--muted)" font-size="11">h (debasement rate)</text>
        <g v-for="t in yTicks" :key="t.v" :transform="`translate(-8,${t.y})`">
          <text text-anchor="end" dominant-baseline="middle" fill="var(--dim)" font-size="10">{{ t.v.toFixed(2) }}</text>
        </g>
        <text transform="rotate(-90)" :x="-iH/2" y="-42" text-anchor="middle" fill="var(--muted)" font-size="11">s(h)</text>
      </g>
    </svg>
  </div>
</template>

<style scoped>
.panel { margin-bottom: 32px; }
.panel-title { font-size: 15px; font-weight: 700; color: var(--text); margin-bottom: 4px; }
.panel-sub { font-size: 12px; color: var(--muted); margin-bottom: 12px; }
.feasible   { color: var(--green, #4caf50); font-weight: 600; }
.infeasible { color: #e57373; font-weight: 600; }
</style>
```

### Step 2: Register in Ch08FullModel.vue

```typescript
import PanelLaffer from '@/chapters/panels/PanelLaffer.vue'
```

### Step 3: Verify

Crisis preset (g=0.208): g line should be above s_max (infeasible). Augustan (g=0.056): g line comfortably below peak.

### Step 4: Commit

```bash
git add src/chapters/panels/PanelLaffer.vue src/chapters/Ch08FullModel.vue
git commit -m "feat(ch08): add seigniorage Laffer panel (PanelLaffer)"
```

---

## Task 6: 330-year Debasement Arc panel (`PanelDebAsementArc.vue`)

**Files:**
- Create: `roman-credibility-viz/src/chapters/panels/PanelDebAsementArc.vue`

### Step 1: Write the component

```vue
<script setup lang="ts">
import { computed, ref } from 'vue'
import * as d3 from 'd3'
import type { FullModelResponse, DebAsementPoint } from '@/types/fullmodel'

const props = defineProps<{ result: FullModelResponse }>()

const W = 660, H = 320
const mg = { top: 20, right: 24, bottom: 44, left: 52 }
const iW = W - mg.left - mg.right
const iH = H - mg.top - mg.bottom

const arc  = computed(() => props.result.calibration.debasement_arc)
const bands = computed(() => props.result.calibration.regime_bands)

const xS = computed(() => d3.scaleLinear().domain([-27, 305]).range([0, iW]))
const yS = computed(() => d3.scaleLinear().domain([0, 105]).range([iH, 0]))

// Historical scatter dots
const dots = computed(() => arc.value.map(d => ({
  ...d,
  cx: xS.value(d.year),
  cy: yS.value(d.fineness),
})))

// Model h*(t) line — h_t * 100 as fineness proxy
const modelLinePath = computed(() => {
  const line = d3.line<DebAsementPoint>()
    .x(d => xS.value(d.year))
    .y(d => yS.value(d.h_t * 100))
    .curve(d3.curveMonotoneX)
  return line(arc.value) ?? ''
})

const REGIME_COLORS: Record<string, string> = {
  stable:   'var(--cyan)',
  erosion:  'var(--yellow)',
  collapse: 'var(--collapse, #e88cc1)',
  recommit: 'var(--recommit, #a8e6cf)',
}

const xTicks = computed(() =>
  [-27, 0, 50, 100, 150, 200, 250, 305].map(v => ({ v, x: xS.value(v) }))
)
const yTicks = computed(() => yS.value.ticks(5).map(t => ({ v: t, y: yS.value(t) })))

// Tooltip
const tooltip = ref<{ visible: boolean; text: string; x: number; y: number }>({ visible: false, text: '', x: 0, y: 0 })
function showTip(d: typeof dots.value[0]) {
  tooltip.value = { visible: true, text: `${d.dynasty} (${d.year < 0 ? Math.abs(d.year)+'BCE' : d.year+'CE'}): ${d.fineness}%`, x: d.cx + mg.left, y: d.cy + mg.top - 10 }
}
function hideTip() { tooltip.value.visible = false }
</script>

<template>
  <div class="panel">
    <h2 class="panel-title">330-year Debasement Arc</h2>
    <p class="panel-sub">Historical XRF fineness (dots) vs. model h*(t) (dashed). Phase bands: Stable → Erosion → Collapse → Recommitment.</p>
    <div style="position:relative">
      <svg :width="W" :height="H">
        <g :transform="`translate(${mg.left},${mg.top})`">
          <!-- Regime bands -->
          <rect v-for="b in bands" :key="b.name"
            :x="xS(b.start)" :y="0"
            :width="xS(b.stop) - xS(b.start)"
            :height="iH"
            :fill="REGIME_COLORS[b.regime] ?? '#888'"
            fill-opacity="0.10"
          />
          <!-- Grid -->
          <line v-for="t in yTicks" :key="t.v" :x1="0" :x2="iW" :y1="t.y" :y2="t.y" stroke="var(--border)" stroke-width="0.5"/>
          <!-- Model h*(t) dashed line -->
          <path :d="modelLinePath" fill="none" stroke="var(--text)" stroke-width="1.5" stroke-dasharray="6,3" opacity="0.5"/>
          <!-- Historical dots -->
          <circle v-for="d in dots" :key="d.year"
            :cx="d.cx" :cy="d.cy" r="5"
            :fill="REGIME_COLORS[d.regime] ?? '#888'"
            stroke="#1a1815" stroke-width="1.5"
            style="cursor:pointer"
            @mouseenter="showTip(d)" @mouseleave="hideTip"
          />
          <!-- 100% line -->
          <line :x1="0" :x2="iW" :y1="yS(100)" :y2="yS(100)" stroke="var(--border)" stroke-dasharray="2,4"/>
          <!-- Axes -->
          <line :x1="0" :x2="iW" :y1="iH" :y2="iH" stroke="var(--border)"/>
          <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)"/>
          <g v-for="t in xTicks" :key="t.v" :transform="`translate(${t.x},${iH+12})`">
            <text text-anchor="middle" fill="var(--dim)" font-size="10">{{ t.v < 0 ? Math.abs(t.v)+'B' : t.v }}</text>
          </g>
          <text :x="iW/2" :y="iH+36" text-anchor="middle" fill="var(--muted)" font-size="11">Year (BCE / CE)</text>
          <g v-for="t in yTicks" :key="t.v" :transform="`translate(-8,${t.y})`">
            <text text-anchor="end" dominant-baseline="middle" fill="var(--dim)" font-size="10">{{ t.v }}%</text>
          </g>
          <text transform="rotate(-90)" :x="-iH/2" y="-40" text-anchor="middle" fill="var(--muted)" font-size="11">Silver fineness</text>
          <!-- Regime labels -->
          <g v-for="b in bands" :key="b.name+'label'"
             :transform="`translate(${xS((b.start+b.stop)/2)}, 12)`">
            <text text-anchor="middle" :fill="REGIME_COLORS[b.regime]" font-size="9" font-weight="700" opacity="0.8">
              {{ b.name }}
            </text>
          </g>
        </g>
      </svg>
      <!-- Tooltip -->
      <div v-if="tooltip.visible" class="tooltip"
           :style="{ left: tooltip.x + 'px', top: tooltip.y + 'px' }">
        {{ tooltip.text }}
      </div>
    </div>
    <!-- Legend -->
    <div class="legend">
      <span v-for="(color, regime) in REGIME_COLORS" :key="regime" class="leg-item">
        <span class="swatch" :style="{ background: color }" />
        {{ regime }}
      </span>
      <span class="leg-item">
        <span class="swatch dashed" /> model h*(t)
      </span>
    </div>
  </div>
</template>

<style scoped>
.panel { margin-bottom: 32px; }
.panel-title { font-size: 15px; font-weight: 700; color: var(--text); margin-bottom: 4px; }
.panel-sub { font-size: 12px; color: var(--muted); margin-bottom: 12px; }
.tooltip {
  position: absolute; transform: translate(-50%, -100%);
  background: var(--card); border: 1px solid var(--border);
  padding: 4px 8px; border-radius: 4px; font-size: 11px;
  color: var(--text); pointer-events: none; white-space: nowrap;
}
.legend { display: flex; gap: 16px; margin-top: 8px; flex-wrap: wrap; }
.leg-item { display: flex; align-items: center; gap: 4px; font-size: 11px; color: var(--muted); }
.swatch { display: inline-block; width: 12px; height: 12px; border-radius: 2px; }
.swatch.dashed { background: none; border-bottom: 2px dashed var(--text); opacity: 0.5; border-radius: 0; }
</style>
```

### Step 2: Register in Ch08FullModel.vue

```typescript
import PanelDebAsementArc from '@/chapters/panels/PanelDebAsementArc.vue'
```

### Step 3: Verify

After running simulation, 21 colored dots should appear on the timeline, with a dashed model line through them and colored regime background bands.

### Step 4: Commit

```bash
git add src/chapters/panels/PanelDebAsementArc.vue src/chapters/Ch08FullModel.vue
git commit -m "feat(ch08): add 330-year debasement arc panel (PanelDebAsementArc)"
```

---

## Task 7: Dynasty Phase Diagram panel (`PanelDynastyPhase.vue`)

**Files:**
- Create: `roman-credibility-viz/src/chapters/panels/PanelDynastyPhase.vue`

### Step 1: Write the component

```vue
<script setup lang="ts">
import { computed } from 'vue'
import * as d3 from 'd3'
import type { FullModelResponse, FullModelParams } from '@/types/fullmodel'

const props = defineProps<{
  result: FullModelResponse
  params: FullModelParams
}>()

const W = 480, H = 340
const mg = { top: 20, right: 24, bottom: 48, left: 56 }
const iW = W - mg.left - mg.right
const iH = H - mg.top - mg.bottom

const dynasties = computed(() => props.result.calibration.dynasties)

const xS = computed(() => d3.scaleLinear().domain([0, 1]).range([0, iW]))
const yS = computed(() => d3.scaleLinear().domain([0, 0.25]).range([iH, 0]))

// Feasibility boundary: g* = 0.50 (= τ_max + M/4 = 0.25 + 0.25, fixed)
// Sustainability boundary approximation: β_thresh ≈ 0.55 (horizontal line in β-axis = vertical here)
// Plot as: sustainable region = right of β=0.55
const sustainThreshold = 0.55
const threshX = computed(() => xS.value(sustainThreshold))

// Current crosshair — live from params (no fetch needed)
const curX = computed(() => xS.value(props.params.beta))
const curY = computed(() => yS.value(Math.min(props.params.g, 0.25)))

const dots = computed(() => dynasties.value.map(d => ({
  ...d,
  cx: xS.value(Math.min(d.beta, 0.99)),
  cy: yS.value(Math.min(d.g, 0.24)),
})))

const xTicks = computed(() => xS.value.ticks(6).map(t => ({ v: t, x: xS.value(t) })))
const yTicks = computed(() => yS.value.ticks(5).map(t => ({ v: t, y: yS.value(t) })))
</script>

<template>
  <div class="panel">
    <h2 class="panel-title">Dynasty Phase Diagram</h2>
    <p class="panel-sub">6 Roman dynasties in (β, g) parameter space. Cyan = Ramsey-sustainable; red = autarky only. Crosshair = current sliders.</p>
    <svg :width="W" :height="H">
      <g :transform="`translate(${mg.left},${mg.top})`">
        <!-- Sustainable region shading -->
        <rect :x="threshX" :y="0" :width="iW - threshX" :height="iH"
              fill="var(--cyan)" fill-opacity="0.06"/>
        <!-- Threshold line -->
        <line :x1="threshX" :x2="threshX" :y1="0" :y2="iH"
              stroke="var(--cyan)" stroke-width="1" stroke-dasharray="5,3"/>
        <text :x="threshX + 4" y="14" fill="var(--cyan)" font-size="10">β_thresh≈0.55</text>
        <!-- Grid -->
        <line v-for="t in xTicks" :key="t.v" :x1="t.x" :x2="t.x" :y1="0" :y2="iH" stroke="var(--border)" stroke-width="0.5"/>
        <line v-for="t in yTicks" :key="t.v" :x1="0" :x2="iW" :y1="t.y" :y2="t.y" stroke="var(--border)" stroke-width="0.5"/>
        <!-- Dynasty dots -->
        <g v-for="d in dots" :key="d.name">
          <circle :cx="d.cx" :cy="d.cy" r="7"
                  :fill="d.sustainable ? 'var(--cyan)' : '#e57373'"
                  :fill-opacity="0.85"
                  stroke="#1a1815" stroke-width="1.5"/>
          <text :x="d.cx + 9" :y="d.cy + 4"
                fill="var(--text)" font-size="10">{{ d.name.split(' ')[0] }}</text>
        </g>
        <!-- Current param crosshair -->
        <line :x1="curX" :x2="curX" :y1="0" :y2="iH"
              stroke="var(--accent)" stroke-width="1.5" stroke-dasharray="3,3"/>
        <line :x1="0" :x2="iW" :y1="curY" :y2="curY"
              stroke="var(--accent)" stroke-width="1.5" stroke-dasharray="3,3"/>
        <circle :cx="curX" :cy="curY" r="4" fill="var(--accent)"/>
        <!-- Axes -->
        <line :x1="0" :x2="iW" :y1="iH" :y2="iH" stroke="var(--border)"/>
        <line :x1="0" :x2="0" :y1="0" :y2="iH" stroke="var(--border)"/>
        <g v-for="t in xTicks" :key="t.v" :transform="`translate(${t.x},${iH+12})`">
          <text text-anchor="middle" fill="var(--dim)" font-size="10">{{ t.v.toFixed(1) }}</text>
        </g>
        <text :x="iW/2" :y="iH+36" text-anchor="middle" fill="var(--muted)" font-size="11">β (discount factor)</text>
        <g v-for="t in yTicks" :key="t.v" :transform="`translate(-8,${t.y})`">
          <text text-anchor="end" dominant-baseline="middle" fill="var(--dim)" font-size="10">{{ t.v.toFixed(2) }}</text>
        </g>
        <text transform="rotate(-90)" :x="-iH/2" y="-42" text-anchor="middle" fill="var(--muted)" font-size="11">g (fiscal pressure)</text>
      </g>
    </svg>
    <div class="legend">
      <span class="leg-item"><span class="swatch" style="background:var(--cyan)"/>&nbsp;Sustainable</span>
      <span class="leg-item"><span class="swatch" style="background:#e57373"/>&nbsp;Autarky only</span>
      <span class="leg-item"><span class="swatch accent"/>&nbsp;Current (β={{ params.beta.toFixed(2) }}, g={{ params.g.toFixed(3) }})</span>
    </div>
  </div>
</template>

<style scoped>
.panel { margin-bottom: 32px; }
.panel-title { font-size: 15px; font-weight: 700; color: var(--text); margin-bottom: 4px; }
.panel-sub { font-size: 12px; color: var(--muted); margin-bottom: 12px; }
.legend { display: flex; gap: 20px; margin-top: 8px; flex-wrap: wrap; }
.leg-item { display: flex; align-items: center; gap: 4px; font-size: 11px; color: var(--muted); }
.swatch { display: inline-block; width: 12px; height: 12px; border-radius: 2px; }
.swatch.accent { background: var(--accent); border-radius: 50%; }
</style>
```

### Step 2: Register in Ch08FullModel.vue

```typescript
import PanelDynastyPhase from '@/chapters/panels/PanelDynastyPhase.vue'
```

### Step 3: Verify

Move the β slider — the crosshair in the dynasty diagram should move in real time **without** triggering a simulation call. Run simulation — dynasty dots update.

### Step 4: Commit

```bash
git add src/chapters/panels/PanelDynastyPhase.vue src/chapters/Ch08FullModel.vue
git commit -m "feat(ch08): add dynasty phase diagram panel (PanelDynastyPhase)"
```

---

## Task 8: Move equation catalog to bottom

**Files:**
- Modify: `roman-credibility-viz/src/chapters/Ch08FullModel.vue`

### Step 1: Verify the template

Confirm the equation catalog section (controls bar + `.eq-grid`) is inside the `<div class="eq-catalog-section">` wrapper added in Task 3. The original `ALL_EQUATIONS`, filter state, and computed properties must be in `<script setup>`. The original `<style scoped>` CSS for `.sec-tab`, `.eq-grid`, `.search-input`, etc. must be preserved.

If anything is missing, paste the original code from the file backup at:
```
git show HEAD~4:src/chapters/Ch08FullModel.vue
```

### Step 2: Run full build

```bash
cd roman-credibility-viz
npm run build
```

Expected: build succeeds with zero TypeScript errors (only possible unused-variable warnings from vue-tsc, which are non-fatal).

### Step 3: Commit

```bash
git add src/chapters/Ch08FullModel.vue
git commit -m "fix(ch08): move equation catalog to bottom, verify clean build"
```

---

## Task 9: Integration test — full round-trip

### Step 1: Verify Julia server is running

```bash
curl -s http://localhost:8080/health
```
Expected: `{"status":"ok"}`

### Step 2: Test all 3 presets end-to-end

Open http://localhost:5179 and navigate to Ch08.

**Augustan preset test:**
1. Click "Augustan" → sliders set to β=0.82, g=0.056, h_floor=0.02, δ=0.0
2. Click "Run Simulation"
3. Status bar shows "Computing…" then "Converged in N iterations"
4. Panel ③ (Phase Plane): CE polygon (cyan) wraps S polygon (green); orange Ramsey dot is inside S
5. Panel ④ (Laffer): g line (yellow) is well below s_max; "✓ g is feasible" label
6. Panel ⑤ (Arc): 21 dots appear; regime bands visible
7. Panel ⑥ (Dynasty): Julio-Claudian dot (cyan) appears top-right; crosshair at β=0.82

**Crisis preset test:**
1. Click "Crisis" → β=0.22, g=0.208
2. Click "Run Simulation"
3. Panel ③: S polygon should be small or absent; Ramsey dot outside S
4. Panel ④: g line is above s_max; "✗ g > g* — no equilibrium" label
5. Panel ⑥: Crosshair moves to β=0.22 (left, bottom-left region)

**Diocletian preset test:**
1. Click "Diocletian" → β=0.36, g=0.167
2. Click "Run Simulation"  
3. Panel ③: Small S polygon (partial recommitment); Ramsey borderline
4. Panel ④: g line near but below s_max; feasible

### Step 3: Test stale badge

1. Run Augustan simulation (badge hidden)
2. Move β slider → "⟳ Parameters changed" badge appears
3. Click Run Simulation → badge disappears after result

### Step 4: Test error state

Stop the Julia server (`Ctrl-C`), then click Run Simulation. Expected: status bar shows red "Error: Failed to fetch".

Restart Julia server, click Run Simulation again. Expected: recovers normally.

### Step 5: Final commit

```bash
cd roman-credibility-viz
git add -A
git commit -m "feat(ch08): full model simulation dashboard complete — OHA+Laffer+arc+dynasty panels"
```

---

## Execution Notes

### Parallel execution (Tasks 4–7)

Tasks 4, 5, 6, 7 can be executed simultaneously by 4 separate agents. Each agent needs only:
- The `FullModelResponse` types from `src/types/fullmodel.ts` (created in Task 2)
- The component file path and the code above
- The import line to add to `Ch08FullModel.vue`

After all 4 complete, merge the four import lines and four `<PanelXxx>` template uses into Ch08FullModel.vue in one pass.

### If Julia `compute_omega` is too slow

If the commodity D(Ω) computation exceeds 30s:
- Reduce `maxiter` from 200 to 50 in `handle_fullmodel`
- Or skip `compute_omega` and return a placeholder `commodity` block with `"n_sustainable": -1`

### If `ChangFiatModel` constructor signature differs

Check `src/core/chang_baseline.jl` for the exact keyword arguments. The constructor in `types.jl` shows `ChangFiatModel(; β=0.82, g=0.056, θ_min=0.0, θ_max=5.0, n_θ=200)`.

### CSS variable names

If `var(--green)`, `var(--collapse)`, `var(--recommit)` are not defined in `style.css`, add fallbacks:
```css
--green:   #4caf50;
--collapse: #e88cc1;
--recommit: #a8e6cf;
--stable:   #6ec4e8;
```
Check `src/style.css` first — they may already exist as `--stable`, `--erosion`, `--collapse`, `--recommit`.
