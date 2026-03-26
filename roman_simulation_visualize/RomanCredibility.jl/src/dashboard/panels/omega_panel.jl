# Ω set panel — D(Ω) iteration animation + OHA CE/S sets in (w,θ) space
using GLMakie, LaTeXStrings, JSON3

# ── Convex hull (Jarvis march) for OHA polygon rendering ─────────────────────

function _hull_2d(xs::AbstractVector{<:Real}, ys::AbstractVector{<:Real})
    xv = Float64.(xs); yv = Float64.(ys)
    valid = isfinite.(xv) .& isfinite.(yv)
    xv = xv[valid]; yv = yv[valid]
    nv = length(xv)
    nv < 3 && return (xv, yv)

    start = argmin(xv)
    hull = Int[]
    current = start
    while true
        push!(hull, current)
        next = (current == 1) ? 2 : 1
        for j in 1:nv
            j == current && continue
            cross = (xv[next]-xv[current])*(yv[j]-yv[current]) -
                    (yv[next]-yv[current])*(xv[j]-xv[current])
            if cross > 0 || (cross == 0 &&
               (xv[j]-xv[current])^2+(yv[j]-yv[current])^2 >
               (xv[next]-xv[current])^2+(yv[next]-yv[current])^2)
                next = j
            end
        end
        current = next
        current == start && break
        length(hull) > nv && break
    end
    hx = [xv[i] for i in hull]; push!(hx, hx[1])
    hy = [yv[i] for i in hull]; push!(hy, hy[1])
    return (hx, hy)
end

# ── Load pre-computed OHA JSON result ────────────────────────────────────────

function _load_oha_json(path::String)
    isfile(path) || return nothing
    try
        d = JSON3.read(read(path, String))
        return d
    catch
        return nothing
    end
end

# ── Main panel ────────────────────────────────────────────────────────────────

function create_omega_panel(fig, row, col, obs::Dict)
    layout = fig[row, col] = GridLayout()

    # ════════════════════════════════════════════════════════════════
    # Section A: 1D D(Ω) iteration animation (simplified model)
    # ════════════════════════════════════════════════════════════════

    Label(layout[1, 1:3], "D(Ω) Set Contraction",
          fontsize=13, color=TEXT_PRIMARY, halign=:left)

    ax_omega = Axis(layout[2, 1:2],
                     title = "Sustainable Set Ω (θ-space)",
                     xlabel = "θ (trust index)",
                     ylabel = "Iteration",
                     backgroundcolor = BG_SURFACE)

    omega_history = Observable(Vector{BitVector}())
    n_grid = Observable(300)

    on(omega_history) do hist
        empty!(ax_omega)
        isempty(hist) && return
        ng = length(first(hist))
        θs = range(0.01, 5.0, length=ng)
        for (k, membership) in enumerate(hist)
            for (i, m) in enumerate(membership)
                m || continue
                poly!(ax_omega, Rect(θs[i], k-0.4, θs[min(i+1,ng)] - θs[i], 0.8),
                      color = (ACCENT_ORANGE, max(0.3, 1.0 - 0.02*k)))
            end
        end
        ylims!(ax_omega, 0, length(hist) + 1)
    end

    ax_conv = Axis(layout[2, 3], width=180,
                    title = "|Ω| vs k",
                    xlabel = "k", ylabel = "|Ω|",
                    backgroundcolor = BG_SURFACE)
    conv_iters = Observable(Int[])
    conv_sizes = Observable(Float64[])
    lines!(ax_conv, conv_iters, conv_sizes, color=ACCENT_ORANGE, linewidth=2)
    scatter!(ax_conv, conv_iters, conv_sizes, color=ACCENT_ORANGE, markersize=5)

    status_a = Observable("Click 'Compute Ω' to start D(Ω) iteration")
    Label(layout[3, 1:2], status_a, fontsize=11, color=REGIME_RECOMMIT)

    compute_btn = Button(layout[4, 1], label="Compute Ω", fontsize=11)
    Label(layout[4, 2],
          L"D(\Omega) = \{\theta : \exists\, a \in \Gamma(\Omega)\}",
          fontsize=11, color=TEXT_PRIMARY)

    on(compute_btn.clicks) do _
        status_a[] = "Computing D(Ω)..."
        Threads.@spawn begin
            try
                model = ChangFiatModel(β=obs[:β][], g=obs[:g][],
                                       θ_min=0.01, θ_max=5.0, n_θ=300)
                Ω = initialize_omega(model)
                history = BitVector[copy(Ω.membership)]
                iters = Int[0]
                sizes = Float64[Float64(count(Ω))]

                for k in 1:100
                    Ω_new = domega_step(Ω, model)
                    push!(history, copy(Ω_new.membership))
                    push!(iters, k)
                    push!(sizes, Float64(count(Ω_new)))
                    omega_history[] = copy(history)
                    conv_iters[] = copy(iters)
                    conv_sizes[] = copy(sizes)
                    if convergence_check(Ω, Ω_new)
                        θ_lo, θ_hi = omega_bounds(Ω_new)
                        status_a[] = "✓ Converged at k=$k: Ω = [$(round(θ_lo,digits=3)), $(round(θ_hi,digits=3))]"
                        break
                    end
                    Ω = Ω_new
                end
            catch e
                status_a[] = "Error: $(sprint(showerror, e))"
            end
        end
    end

    # ════════════════════════════════════════════════════════════════
    # Section B: OHA — CE and S sets in (w, θ) space (L&S Fig 25.6)
    # ════════════════════════════════════════════════════════════════

    Label(layout[5, 1:3], "OHA: CE & Sustainable Sets (w,θ)-space  [L&S Ch.25]",
          fontsize=13, color=TEXT_PRIMARY, halign=:left)

    ax_oha = Axis(layout[6, 1:2],
                   title = "CE (blue) and S (orange) — select example below",
                   xlabel = L"w \text{ (lifetime welfare)}",
                   ylabel = L"\theta \text{ (current trust)}",
                   backgroundcolor = BG_SURFACE)

    status_b = Observable("Loading pre-computed results...")
    Label(layout[7, 1:2], status_b, fontsize=11, color=TEXT_SECONDARY)

    # Example selector buttons
    btn_ex1 = Button(layout[8, 1], label="β=0.3 (Ramsey ∉ S)", fontsize=11)
    btn_ex2 = Button(layout[8, 2], label="β=0.8 (Ramsey ∈ S)", fontsize=11)
    btn_oha  = Button(layout[8, 3], label="Compute fresh", fontsize=11)

    results_dir = joinpath(@__DIR__, "..", "..", "..", "results")

    function render_oha!(data)
        empty!(ax_oha)
        data === nothing && return

        w_ce = Float64.(data["z_ce_w"])
        θ_ce = Float64.(data["z_ce_theta"])
        w_s  = Float64.(data["z_s_w"])
        θ_s  = Float64.(data["z_s_theta"])

        # CE polygon
        if count(isfinite.(w_ce) .& isfinite.(θ_ce)) ≥ 3
            hx, hy = _hull_2d(w_ce, θ_ce)
            poly!(ax_oha, Point2f.(zip(hx, hy)),
                  color=(REGIME_STABLE, 0.25), strokecolor=REGIME_STABLE,
                  strokewidth=2)
            cx = sum(hx[1:end-1]) / (length(hx)-1)
            cy = sum(hy[1:end-1]) / (length(hy)-1)
            text!(ax_oha, cx, cy, text="CE", fontsize=12, color=REGIME_STABLE,
                  align=(:center, :center))
        end

        # S polygon
        if count(isfinite.(w_s) .& isfinite.(θ_s)) ≥ 3
            hx, hy = _hull_2d(w_s, θ_s)
            poly!(ax_oha, Point2f.(zip(hx, hy)),
                  color=(ACCENT_ORANGE, 0.3), strokecolor=ACCENT_ORANGE,
                  strokewidth=2)
            cx = sum(hx[1:end-1]) / (length(hx)-1)
            cy = sum(hy[1:end-1]) / (length(hy)-1)
            text!(ax_oha, cx, cy, text="S", fontsize=12, color=ACCENT_ORANGE,
                  align=(:center, :center))
        end

        # Ramsey point
        rw = Float64(data["ramsey_w"])
        rθ = Float64(data["ramsey_theta"])
        isfinite(rw) && scatter!(ax_oha, [rw], [rθ],
                                  color=REGIME_RECOMMIT, markersize=16, marker=:star5)

        # Worst SPE
        bw = Float64(data["worst_spe_w"])
        if isfinite(bw)
            θ_s_lo = Float64(data["theta_bounds_s"][1])
            scatter!(ax_oha, [bw], [θ_s_lo],
                     color=REGIME_COLLAPSE, markersize=12, marker=:diamond)
        end

        β = Float64(data["beta"])
        r_sus = Bool(data["ramsey_sustainable"])
        iters = Int(data["iterations"])
        sus_str = r_sus ? "YES ✓" : "NO ✗"
        status_b[] = @sprintf("β=%.1f | Ramsey ∈ S: %s | %d iterations | Ramsey w=%.2f θ=%.4f",
                               β, sus_str, iters, rw, rθ)
    end

    # Try to load example 1 on panel creation
    _oha_current = Ref{Any}(nothing)
    ex1_path = joinpath(results_dir, "oha_example1.json")
    ex2_path = joinpath(results_dir, "oha_example2.json")

    d1 = _load_oha_json(ex1_path)
    if d1 !== nothing
        _oha_current[] = d1
        render_oha!(d1)
        status_b[] = "Loaded oha_example1.json (β=0.3). Click buttons to switch."
    else
        status_b[] = "No pre-computed results. Run: julia --project=. scripts/precompute_oha.jl"
    end

    on(btn_ex1.clicks) do _
        d = _load_oha_json(ex1_path)
        if d !== nothing
            _oha_current[] = d
            render_oha!(d)
        else
            status_b[] = "oha_example1.json not found — run precompute_oha.jl first"
        end
    end

    on(btn_ex2.clicks) do _
        d = _load_oha_json(ex2_path)
        if d !== nothing
            _oha_current[] = d
            render_oha!(d)
        else
            status_b[] = "oha_example2.json not found — run precompute_oha.jl first"
        end
    end

    on(btn_oha.clicks) do _
        status_b[] = "Computing OHA (β from slider)... this takes ~2 min"
        Threads.@spawn begin
            try
                β_val = Float64(obs[:β][])
                model = ChangLSModel(β=β_val, n_h=8, n_m=35, N_g=50)
                result = solve_chang_oha(model; maxiter=80, verbose=false)
                # Build a dict compatible with render_oha!
                d = Dict(
                    "beta" => model.β,
                    "z_ce_w" => result.z_ce[1, :],
                    "z_ce_theta" => result.z_ce[2, :],
                    "z_s_w" => result.z_s[1, :],
                    "z_s_theta" => result.z_s[2, :],
                    "ramsey_w" => result.ramsey_w,
                    "ramsey_theta" => result.ramsey_θ,
                    "worst_spe_w" => result.worst_spe_w,
                    "theta_bounds_s" => [result.θ_bounds_s[1], result.θ_bounds_s[2]],
                    "ramsey_sustainable" => result.ramsey_sustainable,
                    "iterations" => result.iterations,
                )
                _oha_current[] = d
                render_oha!(d)
            catch e
                status_b[] = "OHA error: $(sprint(showerror, e))"
            end
        end
    end

    return layout
end
