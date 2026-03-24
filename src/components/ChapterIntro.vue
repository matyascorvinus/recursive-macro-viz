<script setup lang="ts">
import { ref } from 'vue'

defineProps<{
  overview: string
  keyIdeas: string[]
}>()

const open = ref(false)
</script>

<template>
  <div class="ch-intro">
    <p class="ch-overview">{{ overview }}</p>
    <div class="intuition-panel" :class="{ open }">
      <button class="intuition-toggle" @click="open = !open" :aria-expanded="open">
        <span class="toggle-icon">{{ open ? '▾' : '▸' }}</span>
        <span class="toggle-label">Key Intuitions</span>
      </button>
      <transition name="slide">
        <ul v-if="open" class="intuition-list">
          <li v-for="(idea, i) in keyIdeas" :key="i" class="intuition-item">
            <span class="idea-bullet">◆</span>
            <span>{{ idea }}</span>
          </li>
        </ul>
      </transition>
    </div>
  </div>
</template>

<style scoped>
.ch-intro {
  margin-bottom: 24px;
}

.ch-overview {
  font-size: 14px;
  color: var(--text);
  line-height: 1.75;
  margin-bottom: 10px;
  max-width: 820px;
}

.intuition-panel {
  border: 1px solid var(--border);
  border-radius: var(--radius);
  background: var(--panel);
  max-width: 820px;
  overflow: hidden;
}

.intuition-panel.open {
  border-color: var(--accent);
}

.intuition-toggle {
  display: flex;
  align-items: center;
  gap: 8px;
  width: 100%;
  padding: 9px 14px;
  background: transparent;
  border: none;
  cursor: pointer;
  color: var(--muted);
  font-size: 13px;
  font-family: var(--font-sans);
  text-align: left;
  transition: color 0.15s;
}

.intuition-toggle:hover {
  color: var(--text);
}

.intuition-panel.open .intuition-toggle {
  color: var(--accent);
}

.toggle-icon {
  font-size: 11px;
  width: 12px;
  display: inline-block;
}

.toggle-label {
  font-weight: 600;
  letter-spacing: 0.04em;
  text-transform: uppercase;
  font-size: 11px;
}

.intuition-list {
  list-style: none;
  padding: 0 14px 14px 14px;
  display: flex;
  flex-direction: column;
  gap: 10px;
}

.intuition-item {
  display: flex;
  gap: 10px;
  align-items: flex-start;
  font-size: 13.5px;
  color: var(--text);
  line-height: 1.65;
}

.idea-bullet {
  color: var(--accent);
  font-size: 8px;
  margin-top: 5px;
  flex-shrink: 0;
}

/* slide transition */
.slide-enter-active,
.slide-leave-active {
  transition: max-height 0.25s ease, opacity 0.2s ease;
  max-height: 600px;
  overflow: hidden;
  opacity: 1;
}
.slide-enter-from,
.slide-leave-to {
  max-height: 0;
  opacity: 0;
}
</style>
