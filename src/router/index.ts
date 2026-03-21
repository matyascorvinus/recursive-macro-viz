import { createRouter, createWebHashHistory } from 'vue-router'
import type { RouteRecordRaw } from 'vue-router'

const routes: RouteRecordRaw[] = [
  { path: '/',       redirect: '/ch01' },

  // Part I
  { path: '/ch01',  component: () => import('@/chapters/Ch01Overview.vue') },

  // Part II — Tools
  { path: '/ch02',  component: () => import('@/chapters/Ch02TimeSeries.vue') },
  { path: '/ch03',  component: () => import('@/chapters/Ch03DynamicProgramming.vue') },
  { path: '/ch04',  component: () => import('@/chapters/Ch04PracticalDP.vue') },
  { path: '/ch05',  component: () => import('@/chapters/Ch05LQDP.vue') },
  { path: '/ch06',  component: () => import('@/chapters/Ch06Search.vue') },

  // Part III — Competitive Equilibria
  { path: '/ch07',  component: () => import('@/chapters/Ch07RCE1.vue') },
  { path: '/ch08',  component: () => import('@/chapters/Ch08CompleteMarkets.vue') },
  { path: '/ch09',  component: () => import('@/chapters/Ch09OLG.vue') },
  { path: '/ch10',  component: () => import('@/chapters/Ch10Ricardian.vue') },
  { path: '/ch11',  component: () => import('@/chapters/Ch11FiscalGrowth.vue') },
  { path: '/ch12',  component: () => import('@/chapters/Ch12RCE2.vue') },
  { path: '/ch13',  component: () => import('@/chapters/Ch13AssetPricing.vue') },
  { path: '/ch14',  component: () => import('@/chapters/Ch14AssetPricingEmpirics.vue') },
  { path: '/ch15',  component: () => import('@/chapters/Ch15EconomicGrowth.vue') },
  { path: '/ch16',  component: () => import('@/chapters/Ch16OptimalTaxation.vue') },

  // Part IV — Savings & Bewley
  { path: '/ch17',  component: () => import('@/chapters/Ch17SelfInsurance.vue') },
  { path: '/ch18',  component: () => import('@/chapters/Ch18IncompleteMarkets.vue') },

  // Part V — Recursive Contracts
  { path: '/ch19',  component: () => import('@/chapters/Ch19Stackelberg.vue') },
  { path: '/ch20',  component: () => import('@/chapters/Ch20RamseyRevisited.vue') },
  { path: '/ch21',  component: () => import('@/chapters/Ch21Incentives.vue') },
  { path: '/ch22',  component: () => import('@/chapters/Ch22RecursiveContracts.vue') },
  { path: '/ch23',  component: () => import('@/chapters/Ch23OptimalUI.vue') },
  { path: '/ch24',  component: () => import('@/chapters/Ch24CredibleGov1.vue') },
  { path: '/ch25',  component: () => import('@/chapters/Ch25CredibleGov2.vue') },
  { path: '/ch26',  component: () => import('@/chapters/Ch26InternationalTrade.vue') },

  // Part VI — Monetary & Labor
  { path: '/ch27',  component: () => import('@/chapters/Ch27FiscalMonetary.vue') },
  { path: '/ch28',  component: () => import('@/chapters/Ch28CreditCurrency.vue') },
  { path: '/ch29',  component: () => import('@/chapters/Ch29SearchMatching.vue') },
  { path: '/ch30',  component: () => import('@/chapters/Ch30MatchingMechanics.vue') },
  { path: '/ch31',  component: () => import('@/chapters/Ch31LaborSupply.vue') },

  // Appendices
  { path: '/app-a', component: () => import('@/chapters/AppA_FunctionalAnalysis.vue') },
  { path: '/app-b', component: () => import('@/chapters/AppB_LinearProjections.vue') },
]

export const router = createRouter({
  history: createWebHashHistory(),
  routes,
  scrollBehavior: () => ({ top: 0 }),
})
