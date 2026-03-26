# Phase 4: Roman Calibration and Falsification
# Usage: julia --project=. scripts/phase4_roman_calibration.jl

using RomanCredibility
using Printf

println("=" ^ 70)
println("Phase 4: Roman Calibration")
println("=" ^ 70)
println()

# Augustan baseline
params_aug = augustan_baseline()
model_aug = ChangFiatModel(β=params_aug.β, g=params_aug.g, n_θ=200)
println("── Augustan Baseline ($(params_aug.name)) ──")
Ω_aug = compute_omega(model_aug; verbose=true)
println()

# Crisis parameters
params_crisis = crisis_parameters()
model_crisis = ChangFiatModel(β=params_crisis.β, g=params_crisis.g, n_θ=200)
println("── Crisis Parameters ($(params_crisis.name)) ──")
Ω_crisis = compute_omega(model_crisis; verbose=true)
println()

# Diocletian reform
params_dio = diocletian_reform()
model_dio = ChangFiatModel(β=params_dio.β, g=params_dio.g, n_θ=200)
println("── Diocletian Reform ($(params_dio.name)) ──")
Ω_dio = compute_omega(model_dio; verbose=true)
println()

# Antonine Plague experiment
println("── Antonine Plague Counterfactual ──")
results = plague_counterfactual(model_aug; verbose=true)
println()

# Diocletian re-commitment experiment
println("── Diocletian Re-commitment ──")
recommit = diocletian_recommitment(model_aug; verbose=true)
println()

# Summary
println("=" ^ 70)
println("Phase 4 Summary")
println("─" ^ 70)
@printf("  Augustan |Ω| = %d\n", count(Ω_aug))
@printf("  Crisis   |Ω| = %d  (contraction: %d)\n",
        count(Ω_crisis), count(Ω_aug) - count(Ω_crisis))
@printf("  Dioclet. |Ω| = %d\n", count(Ω_dio))
println("=" ^ 70)
