# ── Utility Functions ─────────────────────────────────────────────────────────

"""
    linspace_grid(lo, hi, n) → Vector{Float64}

Uniform grid from lo to hi with n points.
"""
linspace_grid(lo::Real, hi::Real, n::Int) = range(Float64(lo), Float64(hi), length=n) |> collect

"""
    convergence_check(Ω_old, Ω_new) → Bool

Check if two OmegaSets have identical membership (set-valued convergence).
"""
convergence_check(Ω_old::OmegaSet, Ω_new::OmegaSet) = Ω_old.membership == Ω_new.membership

"""
    omega_size(Ω) → Float64

Measure of the Ω set: fraction of grid points that are members.
"""
omega_size(Ω::OmegaSet) = count(Ω.membership) / length(Ω.membership)

"""
    omega_hausdorff(Ω_old, Ω_new) → Float64

Number of grid points that changed membership (a discrete Hausdorff-like metric).
"""
function omega_hausdorff(Ω_old::OmegaSet, Ω_new::OmegaSet)
    return count(Ω_old.membership .⊻ Ω_new.membership)
end

"""
    save_results(filepath, data)

Serialize computation results to JSON.
"""
function save_results(filepath::String, data)
    open(filepath, "w") do io
        JSON3.pretty(io, data)
    end
end

"""
    load_results(filepath) → Any

Deserialize computation results from JSON.
"""
function load_results(filepath::String)
    open(filepath, "r") do io
        JSON3.read(io)
    end
end

"""
    save_omega(filepath, Ω::OmegaSet)

Checkpoint an OmegaSet to JSON for restart capability.
"""
function save_omega(filepath::String, Ω::OmegaSet)
    data = Dict(
        "θ_grid" => Ω.θ_grid,
        "membership" => Int.(Ω.membership),
        "iteration" => Ω.iteration
    )
    save_results(filepath, data)
end

"""
    load_omega(filepath) → OmegaSet

Restore an OmegaSet from a JSON checkpoint.
"""
function load_omega(filepath::String)
    data = load_results(filepath)
    θ_grid = Float64.(data["θ_grid"])
    membership = BitVector(Bool.(data["membership"]))
    OmegaSet(θ_grid, membership, data["iteration"])
end
