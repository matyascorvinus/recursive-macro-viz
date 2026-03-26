// Denarius silver fineness (%) — 27 BCE to 305 CE
// Source: RomanCredibility.jl calibration data (FD / ARC arrays)
// Regime classification: stable | erosion | collapse | recommit

export interface DebasementPoint {
  year: number   // CE year (negative = BCE)
  fineness: number  // silver content %
  regime: 'stable' | 'erosion' | 'collapse' | 'recommit'
  emperor?: string
  dynasty?: string
}

// Key benchmark points (from FD array in roman_debasement_dashboard.html)
export const FINENESS_DATA: DebasementPoint[] = [
  // Julio-Claudians — stable high-fineness era
  { year: -27, fineness: 97.5, regime: 'stable', emperor: 'Augustus', dynasty: 'Julio-Claudian' },
  { year:  14, fineness: 95.0, regime: 'stable', emperor: 'Tiberius',  dynasty: 'Julio-Claudian' },
  { year:  37, fineness: 93.0, regime: 'stable', emperor: 'Caligula',  dynasty: 'Julio-Claudian' },
  { year:  41, fineness: 97.0, regime: 'stable', emperor: 'Claudius',  dynasty: 'Julio-Claudian' },
  { year:  54, fineness: 93.5, regime: 'stable', emperor: 'Nero',      dynasty: 'Julio-Claudian' },
  { year:  64, fineness: 90.0, regime: 'erosion', emperor: 'Nero',     dynasty: 'Julio-Claudian' },
  { year:  68, fineness: 73.5, regime: 'erosion', emperor: 'Nero',     dynasty: 'Julio-Claudian' },
  // Year of Four Emperors / early Flavians
  { year:  69, fineness: 74.0, regime: 'erosion', dynasty: 'Flavian' },
  { year:  79, fineness: 90.0, regime: 'recommit', emperor: 'Titus',   dynasty: 'Flavian' },
  { year:  81, fineness: 92.0, regime: 'stable',  emperor: 'Domitian', dynasty: 'Flavian' },
  // Nerva-Antonines — long stable era
  { year:  96, fineness: 91.5, regime: 'stable', emperor: 'Nerva',     dynasty: 'Nerva-Antonine' },
  { year:  98, fineness: 93.0, regime: 'stable', emperor: 'Trajan',    dynasty: 'Nerva-Antonine' },
  { year: 117, fineness: 88.0, regime: 'stable', emperor: 'Hadrian',   dynasty: 'Nerva-Antonine' },
  { year: 138, fineness: 87.5, regime: 'stable', emperor: 'A. Pius',   dynasty: 'Nerva-Antonine' },
  { year: 161, fineness: 75.0, regime: 'erosion', emperor: 'M. Aurelius', dynasty: 'Nerva-Antonine' },
  { year: 180, fineness: 73.0, regime: 'erosion', emperor: 'Commodus', dynasty: 'Nerva-Antonine' },
  // Severan dynasty
  { year: 193, fineness: 68.5, regime: 'erosion', emperor: 'Sept. Severus', dynasty: 'Severan' },
  { year: 211, fineness: 65.0, regime: 'erosion', emperor: 'Caracalla',     dynasty: 'Severan' },
  { year: 215, fineness: 56.5, regime: 'collapse', emperor: 'Caracalla',    dynasty: 'Severan' },
  { year: 222, fineness: 46.5, regime: 'collapse', emperor: 'Elagabalus',   dynasty: 'Severan' },
  { year: 235, fineness: 52.0, regime: 'collapse', emperor: 'Maximinus I',  dynasty: 'Severan' },
  // Crisis of the Third Century
  { year: 249, fineness: 42.0, regime: 'collapse', dynasty: 'Crisis' },
  { year: 253, fineness: 35.0, regime: 'collapse', dynasty: 'Crisis' },
  { year: 260, fineness: 20.0, regime: 'collapse', dynasty: 'Crisis' },
  { year: 268, fineness:  2.5, regime: 'collapse', dynasty: 'Crisis' },
  // Illyrian emperors / Diocletian
  { year: 270, fineness:  4.0, regime: 'collapse', emperor: 'Aurelian',  dynasty: 'Illyrian' },
  { year: 274, fineness:  5.0, regime: 'recommit', emperor: 'Aurelian',  dynasty: 'Illyrian' },
  { year: 284, fineness:  4.5, regime: 'collapse', emperor: 'Diocletian', dynasty: 'Illyrian' },
  { year: 295, fineness:  5.0, regime: 'recommit', emperor: 'Diocletian', dynasty: 'Illyrian' },
  { year: 305, fineness:  5.0, regime: 'recommit', emperor: 'Diocletian', dynasty: 'Illyrian' },
]

// Regime band boundaries (year ranges) for background shading
export interface RegimeBand {
  start: number
  end: number
  regime: 'stable' | 'erosion' | 'collapse' | 'recommit'
  label: string
}

export const REGIME_BANDS: RegimeBand[] = [
  { start: -27, end:  64, regime: 'stable',   label: 'Stable credibility' },
  { start:  64, end:  79, regime: 'erosion',   label: 'Neronian debasement' },
  { start:  79, end: 161, regime: 'stable',    label: 'Flavian–Antonine stability' },
  { start: 161, end: 193, regime: 'erosion',   label: 'Military spending pressure' },
  { start: 193, end: 215, regime: 'erosion',   label: 'Severan acceleration' },
  { start: 215, end: 274, regime: 'collapse',  label: 'Third-century collapse' },
  { start: 274, end: 305, regime: 'recommit',  label: 'Diocletianic reform' },
]

// Dynasty β estimates (calibrated from OHA)
export interface DynastyBeta {
  dynasty: string
  years: string
  betaLow: number
  betaHigh: number
  betaMid: number
  ramseySustainable: boolean
}

export const DYNASTY_BETAS: DynastyBeta[] = [
  { dynasty: 'Julio-Claudian', years: '27 BCE–68 CE', betaLow: 0.78, betaHigh: 0.85, betaMid: 0.82, ramseySustainable: true  },
  { dynasty: 'Flavian',        years: '69–96 CE',     betaLow: 0.75, betaHigh: 0.83, betaMid: 0.79, ramseySustainable: true  },
  { dynasty: 'Nerva-Antonine', years: '96–192 CE',    betaLow: 0.65, betaHigh: 0.78, betaMid: 0.72, ramseySustainable: true  },
  { dynasty: 'Severan',        years: '193–235 CE',   betaLow: 0.42, betaHigh: 0.58, betaMid: 0.50, ramseySustainable: false },
  { dynasty: 'Crisis',         years: '235–284 CE',   betaLow: 0.15, betaHigh: 0.32, betaMid: 0.22, ramseySustainable: false },
  { dynasty: 'Illyrian',       years: '268–305 CE',   betaLow: 0.28, betaHigh: 0.45, betaMid: 0.36, ramseySustainable: false },
]

// ── ARC_DATA: Full debasement arc (Walker XRF + Estiot) ───────────────────────
// Source: roman_debasement_dashboard.html ARC array
// agNorm: silver grams per denarius-equivalent (antoninianus ÷ 2 since it was a 2-denarius coin)
export type CoinType = 'den' | 'ant' | 'aur' | 'arg' | 'rad' | 'num'

export interface ArcPoint {
  label: string
  year: number          // CE (negative = BCE)
  fineness: number      // silver % by mass
  weight: number        // blank weight (grams)
  type: CoinType
  ag: number            // silver grams per coin = fineness × weight / 100
  agNorm: number        // per denarius-equivalent (ant ÷ 2, others ÷ 1)
}

// Denomination multiplier: antoninianus = 2 denarii face value but ~1.6× silver → real debasement
const DENOM_MULT: Record<CoinType, number> = { den: 1, ant: 2, aur: 2, arg: 1, rad: 1, num: 1 }

const ARC_RAW: Array<{ label: string; year: number; f: number; w: number; type: CoinType }> = [
  { label: 'Augustus',          year: -15, f: 98.0, w: 3.80, type: 'den' },
  { label: 'Tiberius',          year:  20, f: 98.0, w: 3.75, type: 'den' },
  { label: 'Claudius',          year:  45, f: 98.0, w: 3.75, type: 'den' },
  { label: 'Nero (pre-64)',      year:  59, f: 97.5, w: 3.63, type: 'den' },
  { label: 'Nero (64–68)',       year:  66, f: 93.5, w: 3.36, type: 'den' },
  { label: 'Vespasian',         year:  74, f: 91.25, w: 3.36, type: 'den' },
  { label: 'Titus',             year:  80, f: 92.5, w: 3.47, type: 'den' },
  { label: 'Domitian',          year:  90, f: 93.5, w: 3.51, type: 'den' },
  { label: 'Nerva',             year:  97, f: 93.25, w: 3.47, type: 'den' },
  { label: 'Trajan',            year: 107, f: 91.5, w: 3.36, type: 'den' },
  { label: 'Hadrian',           year: 127, f: 90.0, w: 3.36, type: 'den' },
  { label: 'A. Pius',           year: 149, f: 88.0, w: 3.36, type: 'den' },
  { label: 'M. Aurelius',       year: 168, f: 78.5, w: 3.36, type: 'den' },
  { label: 'Commodus',          year: 186, f: 74.0, w: 3.00, type: 'den' },
  { label: 'Septimius Sev.',    year: 200, f: 57.0, w: 3.26, type: 'den' },
  { label: 'Caracalla',         year: 213, f: 51.0, w: 3.23, type: 'den' },
  { label: 'Elagabalus',        year: 220, f: 40.8, w: 5.60, type: 'ant' }, // antoninianus = 2 denarii
  { label: 'S. Alexander',      year: 228, f: 45.0, w: 5.00, type: 'ant' },
  { label: 'Maximinus',         year: 236, f: 40.0, w: 5.00, type: 'ant' },
  { label: 'Gordian III',       year: 241, f: 40.0, w: 4.50, type: 'ant' },
  { label: 'Philip I',          year: 247, f: 40.0, w: 4.20, type: 'ant' },
  { label: 'Trajan Decius',     year: 250, f: 41.0, w: 4.00, type: 'ant' },
  { label: 'Treb. Gallus',      year: 252, f: 35.0, w: 3.80, type: 'ant' },
  { label: 'Valerian (early)',  year: 255, f: 20.0, w: 3.50, type: 'ant' },
  { label: 'Valerian/Gall.',    year: 259, f: 15.0, w: 3.20, type: 'ant' },
  { label: 'Gallienus (sole)',  year: 264, f:  5.0, w: 2.90, type: 'ant' },
  { label: 'Gallienus (late)',  year: 267, f:  2.5, w: 2.80, type: 'ant' },
  { label: 'Claudius II',       year: 269, f:  3.0, w: 2.80, type: 'ant' },
  { label: 'Aurelian (pre)',    year: 272, f:  2.5, w: 3.00, type: 'ant' },
  { label: 'Aurelian (reform)', year: 274, f:  5.0, w: 4.00, type: 'aur' }, // aurelianianus
  { label: 'Tacitus',           year: 276, f:  4.5, w: 3.90, type: 'aur' },
  { label: 'Probus',            year: 279, f:  4.0, w: 3.80, type: 'aur' },
  { label: 'Carus',             year: 283, f:  3.0, w: 3.50, type: 'aur' },
  { label: 'Diocletian (rad.)', year: 289, f:  0.5, w: 3.00, type: 'rad' },
  { label: 'Diocletian (arg.)', year: 296, f: 95.0, w: 3.40, type: 'arg' }, // new argenteus — distinct denomination
  { label: 'Diocletian (num.)', year: 298, f:  4.0, w:10.30, type: 'num' }, // nummus — new bronze
]

export const ARC_DATA: ArcPoint[] = ARC_RAW.map(d => {
  const ag = +(d.f * d.w / 100).toFixed(2)
  return {
    label: d.label,
    year: d.year,
    fineness: d.f,
    weight: d.w,
    type: d.type,
    ag,
    agNorm: +(ag / DENOM_MULT[d.type]).toFixed(3),
  }
})

// ── H_T_DATA: Inverse money growth proxy ─────────────────────────────────────
// h_t = agNorm[t] / agNorm[t-1]  (current / previous silver per denarius-equivalent)
// In commodity money: h_t < 1 → debasement; h_t > 1 → recommitment
// isDenomSwitch: true when coin type changed (Diocletian argenteus = new denomination,
//   not a continuity of the old system — interpret with caution)
export interface HtPoint {
  year: number
  label: string
  yearPrev: number
  labelPrev: string
  agNorm: number
  agNormPrev: number
  h: number
  coinType: CoinType
  isDenomSwitch: boolean
}

export const H_T_DATA: HtPoint[] = ARC_DATA.slice(1).map((d, i) => ({
  year: d.year,
  label: d.label,
  yearPrev: ARC_DATA[i].year,
  labelPrev: ARC_DATA[i].label,
  agNorm: d.agNorm,
  agNormPrev: ARC_DATA[i].agNorm,
  h: +(d.agNorm / ARC_DATA[i].agNorm).toFixed(4),
  coinType: d.type,
  isDenomSwitch: d.type !== ARC_DATA[i].type,
}))

// ── SURPLUS_EVENTS: Known treasury surpluses ──────────────────────────────────
// Source: SURP_L / SURP_V arrays in roman_debasement_dashboard.html
// Annualised estimates used to calibrate g_net in DYNASTY_FISCAL below
export interface SurplusEvent {
  label: string
  amount_mHS: number    // total amount (million HS)
  annual_mHS: number    // annualised rate (0 = one-off event, not annualised)
  dynasty: string
  year: number
}

export const SURPLUS_EVENTS: SurplusEvent[] = [
  { label: 'Payments to aerarium (Augustus)', amount_mHS: 150, annual_mHS: 0, dynasty: 'Julio-Claudian', year: -23 },
  { label: 'Tiberius treasury left to Gaius', amount_mHS: 2700, annual_mHS: 100, dynasty: 'Julio-Claudian', year: 37 },
  // Tiberius reigned 14–37 CE = 23 yr; user approximates ÷27 ≈ 100 M HS/yr
  { label: 'Proscriptions under Gaius', amount_mHS: 600, annual_mHS: 0, dynasty: 'Julio-Claudian', year: 40 },
  { label: 'Emperor payment to aerarium (Nero)', amount_mHS: 40, annual_mHS: 0, dynasty: 'Julio-Claudian', year: 57 },
  { label: 'Annual surplus (Nero)', amount_mHS: 60, annual_mHS: 60, dynasty: 'Julio-Claudian', year: 60 },
  { label: 'Hadrian tax remission', amount_mHS: 900, annual_mHS: 0, dynasty: 'Nerva-Antonine', year: 118 },
  { label: 'Treasury at Marcus Aurelius accession', amount_mHS: 2700, annual_mHS: 50, dynasty: 'Nerva-Antonine', year: 161 },
  // ~2700M / 54yr (Nerva 96 → Marcus 161 acc.) ≈ 50 M HS/yr long-run surplus
  { label: 'Surplus left by Septimius Severus', amount_mHS: 70, annual_mHS: 4, dynasty: 'Severan', year: 211 },
  // Severus reigned 193–211 = 18 yr; 70/18 ≈ 4 M HS/yr
]

// ── DYNASTY_FISCAL: Calibrated fiscal parameters for Chang model ──────────────
// g_net = (G_annual − surplus_annual) / GDP  — seigniorage financing requirement
// mBar  = (CIRC_V_total / GDP_Antonine) × (fineness_dynasty / fineness_Antonine)
//          CIRC_V base: 20,513 M HS at AD 150; GDP_Antonine ≈ 15,000 M HS → base ratio 1.367
//          fineness_Antonine (A. Pius benchmark): 88%
// B150L sum = 832 M HS (AD 150 budget); B215L sum = 1,462 M HS (AD 215 budget)
// ARM_TOT: [493, 643, 847, 1127] M HS for epochs 31BCE–84, 84–202, 202–212, 212+
export interface DynastyFiscal {
  dynasty: string
  years: string
  G_annual_mHS: number      // annual spending (M HS)
  surplus_annual_mHS: number // annual surplus (M HS) from SURPLUS_EVENTS
  GDP_mHS: number           // GDP estimate (M HS)
  g_net: number             // = (G − surplus) / GDP (model g parameter)
  mBar: number              // real money demand ceiling (model units)
  betaMid: number           // from DYNASTY_BETAS
  surplusNote: string
}

export const DYNASTY_FISCAL: DynastyFiscal[] = [
  {
    dynasty: 'Julio-Claudian', years: '27 BCE–68 CE',
    G_annual_mHS: 600,         // ARM_SAL[0]=450 + admin/buildings ~150
    surplus_annual_mHS: 80,    // avg of Tiberius +100/yr and Nero +60/yr
    GDP_mHS: 10_000,
    g_net: 0.052,              // (600−80)/10000
    mBar: 1.52,                // 1.367 × (98/88)
    betaMid: 0.82,
    surplusNote: 'Tiberius: 2700M ÷ 27yr ≈ 100M/yr; Nero: 60M/yr (SURP_V)',
  },
  {
    dynasty: 'Nerva-Antonine', years: '96–192 CE',
    G_annual_mHS: 832,         // B150L sum = 832
    surplus_annual_mHS: 50,    // 2700M (Marcus acc.) ÷ 54yr = 50M/yr
    GDP_mHS: 14_000,
    g_net: 0.056,              // (832−50)/14000
    mBar: 1.37,                // 1.367 × (88/88) — baseline at 150 CE
    betaMid: 0.72,
    surplusNote: 'Marcus treasury at acc.: 2700M ÷ 54yr ≈ 50M/yr; Hadrian tax remission 900M',
  },
  {
    dynasty: 'Severan', years: '193–235 CE',
    G_annual_mHS: 1_462,       // B215L sum = 1462
    surplus_annual_mHS: 4,     // Severus: 70M ÷ 18yr ≈ 4M/yr (SURP_V)
    GDP_mHS: 15_000,
    g_net: 0.097,              // (1462−4)/15000
    mBar: 0.88,                // 1.367 × (57/88) — Septimius Severus fineness
    betaMid: 0.50,
    surplusNote: 'Severus surplus: 70M ÷ 18yr ≈ 4M/yr (SURP_V)',
  },
  {
    dynasty: 'Crisis', years: '235–284 CE',
    G_annual_mHS: 2_000,       // army doubled; extrapolated from ARM_TOT trajectory
    surplus_annual_mHS: -500,  // deeply negative: seigniorage became primary revenue
    GDP_mHS: 12_000,
    g_net: 0.208,              // (2000−(−500))/12000
    mBar: 0.17,                // 1.367 × (11/88) — mid-crisis ~11% fineness (Gallienus early)
    betaMid: 0.22,
    surplusNote: 'No surplus data; deeply negative — g extrapolated from ARM trend + fineness collapse',
  },
  {
    dynasty: 'Illyrian', years: '268–305 CE',
    G_annual_mHS: 1_800,       // Diocletian tetrarchy army expansion
    surplus_annual_mHS: -200,  // still deficit; reforms improved but didn't eliminate it
    GDP_mHS: 12_000,
    g_net: 0.167,              // (1800−(−200))/12000
    mBar: 0.08,                // 1.367 × (5/88) — post-Aurelian ~5% fineness
    betaMid: 0.36,
    surplusNote: 'No surplus data; Diocletian reforms partially improved fiscal balance (Edict 301 CE)',
  },
]
