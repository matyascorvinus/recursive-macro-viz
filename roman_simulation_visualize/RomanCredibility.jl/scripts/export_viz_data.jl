# ── Export OHA Results to JSON for Vue Ch06 Visualization ─────────────────────
#
# Runs OHA for two β values matching L&S Figures 25.6.1 and 25.6.2:
#   β=0.3 — Ramsey plan is NOT in S (low patience)
#   β=0.8 — Ramsey plan IS in S (high patience)
#
# Output: ../../roman-credibility-viz/src/data/oha_results.json
#
# JSON format expected by Ch06:
#   { "beta_03": { beta, ce_vertices, s_vertices, ramsey_w, ramsey_theta,
#                  ramsey_sustainable, worst_spe, computed },
#     "beta_08": { ... } }
#
# Usage (from repo root):
#   julia --project=. scripts/export_viz_data.jl

using Pkg
Pkg.activate(dirname(@__DIR__))

using RomanCredibility
using JSON3

# ── Helper: extract vertex list from a z matrix (2 × N_g) ────────────────────

"""
    extract_vertices(z::Matrix{Float64}) → Vector{Vector{Float64}}

Convert a 2 × N_g extremal-point matrix to an array of [w, θ] pairs,
keeping only finite entries (skip padding -Inf values from unfeasible directions).
"""
function extract_vertices(z::Matrix{Float64})
    verts = Vector{Float64}[]
    for col in eachcol(z)
        w, θ = col[1], col[2]
        if isfinite(w) && isfinite(θ)
            push!(verts, [w, θ])
        end
    end
    return verts
end

"""
    worst_spe_point(result::OHAResult) → Vector{Float64}

Return [w, θ] for the worst sustainable plan equilibrium.
`worst_spe_w` is stored directly on OHAResult (= br_z from the iteration).
The corresponding θ is the θ-coordinate of the z_s column whose w is closest
to `worst_spe_w` among finite entries.
"""
function worst_spe_point(result::OHAResult)
    w_target = result.worst_spe_w
    # z_s columns: [w; θ] for each hyperplane direction
    best_θ = NaN
    best_dist = Inf
    for col in eachcol(result.z_s)
        w, θ = col[1], col[2]
        isfinite(w) && isfinite(θ) || continue
        dist = abs(w - w_target)
        if dist < best_dist
            best_dist = dist
            best_θ = θ
        end
    end
    return [w_target, best_θ]
end

# ── Run OHA for both examples ─────────────────────────────────────────────────

println("=" ^ 60)
println("Computing OHA for β=0.3 (L&S Fig 25.6.1 — Ramsey NOT in S)")
println("=" ^ 60)
model_03 = ls_example1()
result_03 = solve_chang_oha(model_03; maxiter=100, verbose=true)

println()
println("=" ^ 60)
println("Computing OHA for β=0.8 (L&S Fig 25.6.2 — Ramsey IN S)")
println("=" ^ 60)
model_08 = ls_example2()
result_08 = solve_chang_oha(model_08; maxiter=100, verbose=true)

# ── Build JSON payload ────────────────────────────────────────────────────────

data = Dict(
    "beta_03" => Dict(
        "beta"               => 0.3,
        "ce_vertices"        => extract_vertices(result_03.z_ce),
        "s_vertices"         => extract_vertices(result_03.z_s),
        "ramsey_w"           => result_03.ramsey_w,
        "ramsey_theta"       => result_03.ramsey_θ,
        "ramsey_sustainable" => result_03.ramsey_sustainable,
        "worst_spe"          => worst_spe_point(result_03),
        "computed"           => result_03.converged,
    ),
    "beta_08" => Dict(
        "beta"               => 0.8,
        "ce_vertices"        => extract_vertices(result_08.z_ce),
        "s_vertices"         => extract_vertices(result_08.z_s),
        "ramsey_w"           => result_08.ramsey_w,
        "ramsey_theta"       => result_08.ramsey_θ,
        "ramsey_sustainable" => result_08.ramsey_sustainable,
        "worst_spe"          => worst_spe_point(result_08),
        "computed"           => result_08.converged,
    ),
)

# ── Write output ──────────────────────────────────────────────────────────────

# Output: roman_simulation_visualize/roman-credibility-viz/src/data/oha_results.json
# Path:   scripts/ → RomanCredibility.jl/ → roman_simulation_visualize/ → roman-credibility-viz/src/data/
output_path = joinpath(
    dirname(@__DIR__),           # RomanCredibility.jl/
    "..",                        # roman_simulation_visualize/
    "roman-credibility-viz",
    "src", "data",
    "oha_results.json"
) |> normpath

# Ensure output directory exists
mkpath(dirname(output_path))

open(output_path, "w") do io
    JSON3.pretty(io, data)
end

println()
println("Wrote OHA results to: $output_path")
println()
println("Summary:")
println("  β=0.3 — converged=$(result_03.converged), iterations=$(result_03.iterations)")
println("          CE vertices: $(length(extract_vertices(result_03.z_ce)))")
println("          S  vertices: $(length(extract_vertices(result_03.z_s)))")
println("          Ramsey (w, θ) = ($(round(result_03.ramsey_w, digits=4)), $(round(result_03.ramsey_θ, digits=4)))")
println("          Ramsey in S: $(result_03.ramsey_sustainable)")
println()
println("  β=0.8 — converged=$(result_08.converged), iterations=$(result_08.iterations)")
println("          CE vertices: $(length(extract_vertices(result_08.z_ce)))")
println("          S  vertices: $(length(extract_vertices(result_08.z_s)))")
println("          Ramsey (w, θ) = ($(round(result_08.ramsey_w, digits=4)), $(round(result_08.ramsey_θ, digits=4)))")
println("          Ramsey in S: $(result_08.ramsey_sustainable)")
