import { createRouter, createWebHashHistory } from 'vue-router'

export const router = createRouter({
  history: createWebHashHistory(),
  routes: [
    { path: '/', redirect: '/ch01' },
    { path: '/ch01', component: () => import('@/chapters/Ch01Overview.vue') },
    { path: '/ch02', component: () => import('@/chapters/Ch02Seigniorage.vue') },
    { path: '/ch03', component: () => import('@/chapters/Ch03CredibleSet.vue') },
    { path: '/ch04', component: () => import('@/chapters/Ch04HistoricalData.vue') },
    { path: '/ch05', component: () => import('@/chapters/Ch05Counterfactuals.vue') },
    { path: '/ch06', component: () => import('@/chapters/Ch06OHAReplication.vue') },
    { path: '/ch07', component: () => import('@/chapters/Ch07DynastyBeta.vue') },
    { path: '/ch08', component: () => import('@/chapters/Ch08FullModel.vue') },
  ],
  scrollBehavior: () => ({ top: 0 }),
})
