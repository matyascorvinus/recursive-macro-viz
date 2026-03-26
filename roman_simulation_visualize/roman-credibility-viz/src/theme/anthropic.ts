/** Anthropic warm dark palette — Roman Credibility app */
export const colors = {
  bg:          '#1a1815',
  panel:       '#201d18',
  card:        '#2a251d',
  highlight:   '#252118',
  border:      '#3a352b',
  text:        '#e8e6e3',
  muted:       '#9a9389',
  dim:         '#6a6158',
  accent:      '#C15F3C',   // Anthropic orange
  accentDark:  '#A14A2F',
  accentLight: '#D4795A',
  red:         '#ff6b6b',
  green:       '#4caf50',
  yellow:      '#f3df31',
  blue:        '#42a5f5',
  magenta:     '#ab47bc',
  cyan:        '#26c6da',
} as const

export type Color = keyof typeof colors

/** Roman regime colors */
export const regimeColors = {
  stable:   '#6EC4E8',   // cyan    — Pax Romana   (27 BCE – 165 CE)
  erosion:  '#F2D06B',   // yellow  — Antonine era (165–235 CE)
  collapse: '#E88CC1',   // magenta — Crisis        (235–285 CE)
  recommit: '#A8E6CF',   // green   — Diocletian    (285–305 CE)
} as const

export type Regime = keyof typeof regimeColors

/** Chapter metadata */
export interface ChapterMeta {
  id: number
  slug: string
  title: string
  subtitle: string
  route: string
  accentColor: string
  prereqs: number[]
}

export const chapters: ChapterMeta[] = [
  {
    id: 1,
    slug: 'ch01',
    title: 'Overview',
    subtitle: 'The Lifecycle of Monetary Credibility',
    route: '/ch01',
    accentColor: colors.accent,
    prereqs: [],
  },
  {
    id: 2,
    slug: 'ch02',
    title: 'Seigniorage & Fiscal Limits',
    subtitle: 'The Laffer curve and the fiscal threshold g*',
    route: '/ch02',
    accentColor: colors.accent,
    prereqs: [1],
  },
  {
    id: 3,
    slug: 'ch03',
    title: 'The Credible Set Ω',
    subtitle: 'Chang\'s D(Ω) operator and sustainable monetary plans',
    route: '/ch03',
    accentColor: colors.cyan,
    prereqs: [2],
  },
  {
    id: 4,
    slug: 'ch04',
    title: 'Historical Evidence',
    subtitle: 'Denarius fineness 27 BCE – 305 CE',
    route: '/ch04',
    accentColor: regimeColors.stable,
    prereqs: [2],
  },
  {
    id: 5,
    slug: 'ch05',
    title: 'Counterfactuals',
    subtitle: 'Antonine Plague and Diocletian\'s recommitment',
    route: '/ch05',
    accentColor: regimeColors.erosion,
    prereqs: [3, 4],
  },
  {
    id: 6,
    slug: 'ch06',
    title: 'OHA Replication',
    subtitle: 'CE and Sustainable sets in (w, θ) space — L&S Fig. 25.6',
    route: '/ch06',
    accentColor: colors.magenta,
    prereqs: [3],
  },
  {
    id: 7,
    slug: 'ch07',
    title: 'Dynasty Comparison',
    subtitle: 'How succession stability determines monetary credibility',
    route: '/ch07',
    accentColor: regimeColors.recommit,
    prereqs: [3, 4],
  },
  {
    id: 8,
    slug: 'ch08',
    title: 'Full Model Compendium',
    subtitle: 'All equations — Cagan, L&S exact, OHA, Roman calibration',
    route: '/ch08',
    accentColor: colors.magenta,
    prereqs: [],
  },
]
