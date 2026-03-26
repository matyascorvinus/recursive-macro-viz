#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Roman Monetary Credibility — Dev Launcher
#
# Starts Julia OHA backend (port 8080) + Vue dev server (port 5173) together.
# Usage: ./start.sh            (from roman_simulation_visualize/)
#        bash start.sh         (from anywhere)
# ─────────────────────────────────────────────────────────────────────────────
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JULIA_DIR="$SCRIPT_DIR/RomanCredibility.jl"
VUE_DIR="$SCRIPT_DIR/roman-credibility-viz"

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║   Roman Monetary Credibility — Dev Environment       ║"
echo "╠══════════════════════════════════════════════════════╣"
echo "║  Backend  : Julia OHA server  → http://localhost:8080 ║"
echo "║  Frontend : Vue dev server    → http://localhost:5173 ║"
echo "╚══════════════════════════════════════════════════════╝"
echo ""

# ── Sanity checks ─────────────────────────────────────────────────────────────
if ! command -v julia &>/dev/null; then
  echo "ERROR: julia not found in PATH"
  exit 1
fi
if ! command -v npm &>/dev/null; then
  echo "ERROR: npm not found in PATH"
  exit 1
fi
if [ ! -f "$JULIA_DIR/Project.toml" ]; then
  echo "ERROR: RomanCredibility.jl/Project.toml not found at: $JULIA_DIR"
  exit 1
fi
if [ ! -f "$VUE_DIR/package.json" ]; then
  echo "ERROR: roman-credibility-viz/package.json not found at: $VUE_DIR"
  exit 1
fi

# Check node_modules
if [ ! -d "$VUE_DIR/node_modules" ]; then
  echo "Installing Vue dependencies..."
  (cd "$VUE_DIR" && npm install)
  echo ""
fi

JULIA_PID=""
VUE_PID=""

# ── Cleanup on exit (Ctrl+C or SIGTERM) ──────────────────────────────────────
cleanup() {
  echo ""
  echo "Shutting down..."
  [ -n "$JULIA_PID" ] && kill "$JULIA_PID" 2>/dev/null && echo "  Julia server stopped (PID $JULIA_PID)"
  [ -n "$VUE_PID"   ] && kill "$VUE_PID"   2>/dev/null && echo "  Vue server stopped   (PID $VUE_PID)"
  echo "Done."
  exit 0
}
trap cleanup INT TERM

# ── Start Julia backend ───────────────────────────────────────────────────────
echo "▶  Starting Julia OHA server..."
echo "   (First-run JIT warmup ~15–30s — watch for 'Listening on 0.0.0.0:8080')"
echo ""
cd "$JULIA_DIR"
julia --project=. src/server.jl &
JULIA_PID=$!

# ── Start Vue dev server ──────────────────────────────────────────────────────
echo "▶  Starting Vue dev server..."
echo ""
cd "$VUE_DIR"
npm run dev &
VUE_PID=$!

echo ""
echo "Both services running. Press Ctrl+C to stop."
echo "  Julia PID : $JULIA_PID"
echo "  Vue PID   : $VUE_PID"
echo ""

# Wait for either process to exit (e.g., crash)
wait -n 2>/dev/null || wait
