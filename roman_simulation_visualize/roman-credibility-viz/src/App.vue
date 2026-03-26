<script setup lang="ts">
import { ref, computed } from 'vue'
import { useRoute } from 'vue-router'
import { chapters } from '@/theme/anthropic'

const route = useRoute()
const sidebarOpen = ref(true)

function isActive(chRoute: string) {
  return route.path === chRoute
}

const accentFor = computed(() => (route: string) => {
  return chapters.find(c => c.route === route)?.accentColor ?? 'var(--accent)'
})
</script>

<template>
  <div class="app-shell">
    <!-- ── Sidebar ── -->
    <aside class="sidebar" :class="{ collapsed: !sidebarOpen }">
      <div class="sidebar-header">
        <div class="logo">
          <span class="logo-icon">Ω</span>
          <div v-if="sidebarOpen" class="logo-text">
            <span class="logo-title">Roman Credibility</span>
            <span class="logo-sub">Chang 1998 · L&amp;S Ch.25</span>
          </div>
        </div>
        <button class="collapse-btn" @click="sidebarOpen = !sidebarOpen">
          {{ sidebarOpen ? '◀' : '▶' }}
        </button>
      </div>

      <nav class="nav-tree" v-if="sidebarOpen">
        <router-link
          v-for="ch in chapters"
          :key="ch.id"
          :to="ch.route"
          class="nav-item"
          :class="{ active: isActive(ch.route) }"
          :style="isActive(ch.route) ? { borderLeftColor: ch.accentColor, color: ch.accentColor } : {}"
        >
          <span class="ch-num">Ch.{{ ch.id }}</span>
          <div class="ch-text">
            <span class="ch-title">{{ ch.title }}</span>
            <span class="ch-sub">{{ ch.subtitle }}</span>
          </div>
        </router-link>
      </nav>

      <nav class="nav-icons" v-else>
        <router-link
          v-for="ch in chapters"
          :key="ch.id"
          :to="ch.route"
          class="nav-icon-item"
          :class="{ active: isActive(ch.route) }"
          :title="ch.title"
          :style="{ color: isActive(ch.route) ? ch.accentColor : 'var(--dim)' }"
        >
          {{ ch.id }}
        </router-link>
      </nav>
    </aside>

    <!-- ── Main ── -->
    <main class="main-content">
      <router-view v-slot="{ Component }">
        <transition name="fade" mode="out-in">
          <component :is="Component" />
        </transition>
      </router-view>
    </main>
  </div>
</template>

<style scoped>
.app-shell {
  display: flex;
  height: 100vh;
  overflow: hidden;
  background: var(--bg);
}

.sidebar {
  width: var(--sidebar-w);
  min-width: var(--sidebar-w);
  background: var(--panel);
  border-right: 1px solid var(--border);
  display: flex;
  flex-direction: column;
  transition: width 0.2s ease, min-width 0.2s ease;
  overflow: hidden;
}
.sidebar.collapsed {
  width: 48px;
  min-width: 48px;
}

.sidebar-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 16px 12px 12px;
  border-bottom: 1px solid var(--border);
  gap: 8px;
  flex-shrink: 0;
}

.logo {
  display: flex;
  align-items: center;
  gap: 10px;
  overflow: hidden;
}
.logo-icon {
  font-size: 22px;
  color: var(--accent);
  flex-shrink: 0;
  line-height: 1;
}
.logo-text {
  display: flex;
  flex-direction: column;
  min-width: 0;
}
.logo-title {
  font-size: 13px;
  font-weight: 600;
  color: var(--text);
  white-space: nowrap;
}
.logo-sub {
  font-size: 10px;
  color: var(--muted);
  font-family: var(--font-mono);
  white-space: nowrap;
}

.collapse-btn {
  background: none;
  border: 1px solid var(--border);
  color: var(--muted);
  cursor: pointer;
  border-radius: 4px;
  padding: 3px 7px;
  font-size: 10px;
  flex-shrink: 0;
  transition: color 0.15s, border-color 0.15s;
}
.collapse-btn:hover { color: var(--text); border-color: var(--dim); }

.nav-tree {
  flex: 1;
  overflow-y: auto;
  padding: 8px 0 16px;
}

.nav-item {
  display: flex;
  align-items: flex-start;
  gap: 8px;
  padding: 7px 14px;
  text-decoration: none;
  color: var(--muted);
  border-left: 2px solid transparent;
  transition: color 0.15s, background 0.15s, border-color 0.15s;
}
.nav-item:hover {
  color: var(--text);
  background: var(--highlight);
}
.nav-item.active {
  background: var(--highlight);
}

.ch-num {
  font-family: var(--font-mono);
  font-size: 10px;
  color: var(--dim);
  flex-shrink: 0;
  min-width: 36px;
  padding-top: 2px;
}
.ch-text {
  display: flex;
  flex-direction: column;
  gap: 2px;
}
.ch-title {
  font-size: 12.5px;
  font-weight: 500;
  line-height: 1.3;
}
.ch-sub {
  font-size: 10.5px;
  color: var(--dim);
  line-height: 1.3;
}

.nav-icons {
  flex: 1;
  overflow-y: auto;
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 8px 0;
  gap: 2px;
}
.nav-icon-item {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 32px;
  height: 26px;
  border-radius: 4px;
  font-family: var(--font-mono);
  font-size: 10px;
  font-weight: 600;
  text-decoration: none;
  transition: background 0.15s;
}
.nav-icon-item:hover { background: var(--highlight); }
.nav-icon-item.active { background: var(--highlight); }

.main-content {
  flex: 1;
  overflow-y: auto;
  background: var(--bg);
}

.fade-enter-active, .fade-leave-active { transition: opacity 0.15s ease; }
.fade-enter-from, .fade-leave-to { opacity: 0; }
</style>
