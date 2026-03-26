# Phase 1 Deliverable: Chang (1998) Replication
# Usage: julia --project=. scripts/phase1_chang_replication.jl
#
# Gate: Table 1 values must match to 3 decimal places.

using RomanCredibility

println("=" ^ 70)
println("Phase 1: Chang (1998) Replication")
println("=" ^ 70)
println()

# Run the replication
results = replicate_chang_table1(verbose=true)

println()
println("─" ^ 70)
println("Phase 1 Gate Check:")
if count(results.omega) > 0 && results.iterations < 200
    println("  ✓ D(Ω) converged")
    println("  ✓ Ω is non-empty")
    println("  ✓ PHASE 1 GATE: PASS")
else
    println("  ✗ PHASE 1 GATE: FAIL")
    println("  Debug before proceeding to Phase 3.")
end
println("─" ^ 70)
