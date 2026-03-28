#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# Roman Monetary Credibility — Dev Launcher
#
# Starts Julia OHA backend (port 8080) + Vue dev server (port 5173) together.
# Usage: ./start.sh   OR   bash start.sh   OR   sh start.sh
# ─────────────────────────────────────────────────────────────────────────────

# $0 works in both bash and sh; BASH_SOURCE is bash-only
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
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

# ── Resolve julia (juliaup does not add itself to PATH in non-interactive shells)
if ! command -v julia >/dev/null 2>&1; then
  for _candidate in \
      "$HOME/.juliaup/bin/julia" \
      "$HOME/.local/bin/julia" \
      "/usr/local/bin/julia" \
      "/usr/bin/julia"; do
    if [ -x "$_candidate" ]; then
      export PATH="$(dirname "$_candidate"):$PATH"
      break
    fi
  done
fi

# ── Sanity checks ─────────────────────────────────────────────────────────────
if ! command -v julia >/dev/null 2>&1; then
  echo "ERROR: julia not found. Tried:"
  echo "  ~/.juliaup/bin/julia   ~/.local/bin/julia   /usr/local/bin/julia"
  echo "  Add julia to PATH and re-run."
  exit 1
fi
if ! command -v npm >/dev/null 2>&1; then
  echo "ERROR: npm not found in PATH"
  exit 1
fi
if [ ! -f "$JULIA_DIR/Project.toml" ]; then
  echo "ERROR: Project.toml not found at: $JULIA_DIR"
  exit 1
fi
if [ ! -f "$VUE_DIR/package.json" ]; then
  echo "ERROR: package.json not found at: $VUE_DIR"
  exit 1
fi

echo "  julia : $(command -v julia)"
echo "  npm   : $(command -v npm)"
echo ""

# ── Install Vue deps if missing ───────────────────────────────────────────────
if [ ! -d "$VUE_DIR/node_modules" ]; then
  echo "Installing Vue dependencies..."
  (cd "$VUE_DIR" && npm install)
  echo ""
fi

JULIA_PID=""
VUE_PID=""

# ── Cleanup on Ctrl+C / SIGTERM ───────────────────────────────────────────────
cleanup() {
  echo ""
  echo "Shutting down..."
  [ -n "$JULIA_PID" ] && kill "$JULIA_PID" 2>/dev/null && echo "  Julia stopped (PID $JULIA_PID)"
  [ -n "$VUE_PID"   ] && kill "$VUE_PID"   2>/dev/null && echo "  Vue stopped   (PID $VUE_PID)"
  echo "Done."
  exit 0
}
trap cleanup INT TERM

# ── Start Julia backend ───────────────────────────────────────────────────────
echo "▶  Starting Julia OHA server..."
echo "   (First-run JIT warmup ~15–30s — wait for 'Listening on 0.0.0.0:8080')"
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

# Wait — if either exits unexpectedly, keep waiting for the other
wait
