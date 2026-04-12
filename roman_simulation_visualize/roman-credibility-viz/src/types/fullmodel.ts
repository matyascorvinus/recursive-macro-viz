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
  regime: 'stable' | 'erosion' | 'collapse' | 'recommit'
  dynasty: string
}

export interface ModelPathPoint {
  year: number
  fineness: number
  h: number
  g: number
  beta: number
  regime: string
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
  model_path: ModelPathPoint[]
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
