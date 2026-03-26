# Phase 3: Commodity Money Extension
# Usage: julia --project=. scripts/phase3_commodity_money.jl
#
# Monthly gates: Month 2 requires Ω^cm ≠ Ω^fiat

using RomanCredibility
using Printf

println("=" ^ 70)
println("Phase 3: Commodity Money Extension")
println("=" ^ 70)
println()

# Baseline fiat model
base = ChangFiatModel(β=0.92, g=0.35, θ_min=0.1, θ_max=3.0, n_θ=200)

println("── Fiat Money Baseline ──")
Ω_fiat = compute_omega(base; verbose=true)
println()

# Commodity money: varying h_floor
for h_floor in [0.01, 0.02, 0.05, 0.10]
    println("── Commodity Money (h̲ = $h_floor) ──")
    cm = CommodityMoneyModel(base, h_floor=h_floor, δ_trade=0.0, gresham_rate=0.5)
    Ω_cm = compute_omega(cm; verbose=true)

    diff = count(Ω_fiat) - count(Ω_cm)
    @printf("  Δ|Ω| = %d (fiat=%d, cm=%d)\n\n", diff, count(Ω_fiat), count(Ω_cm))
end

println("─" ^ 70)
println("Phase 3 Month 2 Gate:")
cm_test = CommodityMoneyModel(base, h_floor=0.05, δ_trade=0.0, gresham_rate=0.5)
Ω_test = compute_omega(cm_test; verbose=false)
if count(Ω_test) != count(Ω_fiat)
    println("  ✓ Ω^cm ≠ Ω^fiat — melt constraint is binding")
    println("  ✓ MONTH 2 GATE: PASS — proceed with Phase 3")
else
    println("  ✗ Ω^cm = Ω^fiat — melt constraint not binding")
    println("  ✗ MONTH 2 GATE: FAIL — activate fallback (pivot to EEH)")
end
println("─" ^ 70)
