/** Anthropic warm dark palette — single source of truth for JS/TS */
export const colors = {
  bg:          '#1a1815',
  panel:       '#201d18',
  card:        '#2a251d',
  highlight:   '#252118',
  border:      '#3a352b',
  text:        '#e8e6e3',
  muted:       '#9a9389',
  dim:         '#6a6158',
  accent:      '#C15F3C',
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

/** Part color coding (for Book Map nodes) */
export const partColors: Record<string, string> = {
  'Part I':   colors.accent,
  'Part II':  colors.cyan,
  'Part III': colors.yellow,
  'Part IV':  colors.green,
  'Part V':   colors.magenta,
  'Part VI':  colors.blue,
  'Part VII': colors.muted,
}

/** Chapter metadata — title, part, prerequisites */
export interface ChapterMeta {
  id: number
  slug: string
  title: string
  part: string
  route: string
  prereqs: number[]
}

export const chapters: ChapterMeta[] = [
  { id: 1,  slug: 'ch01', title: 'Overview',                           part: 'Part I',   route: '/ch01', prereqs: [] },
  { id: 2,  slug: 'ch02', title: 'Time Series',                        part: 'Part II',  route: '/ch02', prereqs: [1] },
  { id: 3,  slug: 'ch03', title: 'Dynamic Programming',                part: 'Part II',  route: '/ch03', prereqs: [1, 2] },
  { id: 4,  slug: 'ch04', title: 'Practical Dynamic Programming',      part: 'Part II',  route: '/ch04', prereqs: [3] },
  { id: 5,  slug: 'ch05', title: 'LQ Dynamic Programming',             part: 'Part II',  route: '/ch05', prereqs: [3] },
  { id: 6,  slug: 'ch06', title: 'Search and Unemployment',            part: 'Part II',  route: '/ch06', prereqs: [3] },
  { id: 7,  slug: 'ch07', title: 'Recursive Competitive Equilibrium I',part: 'Part III', route: '/ch07', prereqs: [5] },
  { id: 8,  slug: 'ch08', title: 'Complete Markets',                   part: 'Part III', route: '/ch08', prereqs: [2, 7] },
  { id: 9,  slug: 'ch09', title: 'Overlapping Generations',            part: 'Part III', route: '/ch09', prereqs: [8] },
  { id: 10, slug: 'ch10', title: 'Ricardian Equivalence',              part: 'Part III', route: '/ch10', prereqs: [8] },
  { id: 11, slug: 'ch11', title: 'Fiscal Policies in a Growth Model',  part: 'Part III', route: '/ch11', prereqs: [8] },
  { id: 12, slug: 'ch12', title: 'Recursive Competitive Equilibrium II',part:'Part III', route: '/ch12', prereqs: [7, 8] },
  { id: 13, slug: 'ch13', title: 'Asset Pricing Theory',               part: 'Part III', route: '/ch13', prereqs: [8, 12] },
  { id: 14, slug: 'ch14', title: 'Asset Pricing Empirics',             part: 'Part III', route: '/ch14', prereqs: [13] },
  { id: 15, slug: 'ch15', title: 'Economic Growth',                    part: 'Part III', route: '/ch15', prereqs: [8] },
  { id: 16, slug: 'ch16', title: 'Optimal Taxation (Commitment)',      part: 'Part III', route: '/ch16', prereqs: [8, 11] },
  { id: 17, slug: 'ch17', title: 'Self-Insurance',                     part: 'Part IV',  route: '/ch17', prereqs: [6] },
  { id: 18, slug: 'ch18', title: 'Incomplete Markets (Bewley)',        part: 'Part IV',  route: '/ch18', prereqs: [17] },
  { id: 19, slug: 'ch19', title: 'Dynamic Stackelberg Problems',       part: 'Part V',   route: '/ch19', prereqs: [5, 16] },
  { id: 20, slug: 'ch20', title: 'Optimal Taxation (Recursive)',       part: 'Part V',   route: '/ch20', prereqs: [16, 19] },
  { id: 21, slug: 'ch21', title: 'Incentives and Insurance',           part: 'Part V',   route: '/ch21', prereqs: [19] },
  { id: 22, slug: 'ch22', title: 'Equilibrium with Recursive Contracts',part:'Part V',   route: '/ch22', prereqs: [21] },
  { id: 23, slug: 'ch23', title: 'Optimal Unemployment Insurance',     part: 'Part V',   route: '/ch23', prereqs: [6, 21] },
  { id: 24, slug: 'ch24', title: 'Credible Government Policies I',     part: 'Part V',   route: '/ch24', prereqs: [19, 20] },
  { id: 25, slug: 'ch25', title: 'Credible Government Policies II',    part: 'Part V',   route: '/ch25', prereqs: [24] },
  { id: 26, slug: 'ch26', title: 'International Trade',                part: 'Part V',   route: '/ch26', prereqs: [21] },
  { id: 27, slug: 'ch27', title: 'Fiscal-Monetary Inflation',          part: 'Part VI',  route: '/ch27', prereqs: [9, 16] },
  { id: 28, slug: 'ch28', title: 'Credit and Currency',                part: 'Part VI',  route: '/ch28', prereqs: [9] },
  { id: 29, slug: 'ch29', title: 'Search, Matching, Lotteries',        part: 'Part VI',  route: '/ch29', prereqs: [6] },
  { id: 30, slug: 'ch30', title: 'Matching Model Mechanics',           part: 'Part VI',  route: '/ch30', prereqs: [29] },
  { id: 31, slug: 'ch31', title: 'Aggregate Labor Supply',             part: 'Part VI',  route: '/ch31', prereqs: [29] },
  { id: 32, slug: 'app-a', title: 'Appendix A: Functional Analysis',   part: 'Part VII', route: '/app-a', prereqs: [] },
  { id: 33, slug: 'app-b', title: 'Appendix B: Linear Projections',    part: 'Part VII', route: '/app-b', prereqs: [2] },
]
