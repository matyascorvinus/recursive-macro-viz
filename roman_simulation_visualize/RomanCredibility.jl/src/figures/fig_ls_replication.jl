# Fig 8: L&S Figures 25.6.1 and 25.6.2 — CE and Sustainable Sets in (w, θ) space
# These are the core Phase 1 replication figures.
println("Fig 8: L&S Replication — CE vs Sustainable sets")

"""
    convex_hull_2d(xs, ys) → (hull_x, hull_y)

Compute 2D convex hull of points using gift-wrapping.
Returns ordered (x, y) arrays forming a closed polygon.
"""
function convex_hull_2d(xs::Vector{Float64}, ys::Vector{Float64})
    n = length(xs)
    n < 3 && return (xs, ys)

    # Filter out non-finite
    valid = isfinite.(xs) .& isfinite.(ys)
    xv = xs[valid]
    yv = ys[valid]
    nv = length(xv)
    nv < 3 && return (xv, yv)

    # Gift-wrapping (Jarvis march)
    start = argmin(xv)  # leftmost point
    hull_idx = Int[]
    current = start
    while true
        push!(hull_idx, current)
        next = 1
        for j in 1:nv
            j == current && continue
            # Cross product: (next - current) × (j - current)
            cross = (xv[next] - xv[current]) * (yv[j] - yv[current]) -
                    (yv[next] - yv[current]) * (xv[j] - xv[current])
            if next == current || cross > 0 ||
               (cross == 0 && ((xv[j] - xv[current])^2 + (yv[j] - yv[current])^2) >
                               ((xv[next] - xv[current])^2 + (yv[next] - yv[current])^2))
                next = j
            end
        end
        current = next
        current == start && break
        length(hull_idx) > nv && break
    end

    hx = [xv[i] for i in hull_idx]
    hy = [yv[i] for i in hull_idx]
    # Close the polygon
    push!(hx, hx[1])
    push!(hy, hy[1])
    return (hx, hy)
end

"""
    plot_oha_sets(r::OHAResult, model::ChangLSModel; title, outname)

Plot CE and S sets in (w, θ) space from OHA results.
"""
function plot_oha_sets(r::OHAResult, model::ChangLSModel;
                        title::String="", outname::String="fig_ls")
    fig = Figure(size=(650, 500))
    ax = Axis(fig[1, 1],
              xlabel = L"w \text{ (welfare)}",
              ylabel = L"\theta \text{ (trust)}",
              title = title)

    # CE set: convex hull of extremal points
    ce_w = r.z_ce[1, :]
    ce_θ = r.z_ce[2, :]
    valid_ce = isfinite.(ce_w) .& isfinite.(ce_θ)
    if count(valid_ce) ≥ 3
        hx_ce, hy_ce = convex_hull_2d(ce_w[valid_ce], ce_θ[valid_ce])
        poly!(ax, Point2f.(zip(hx_ce, hy_ce)),
              color=(REGIME_STABLE, 0.25), strokecolor=REGIME_STABLE,
              strokewidth=2, label="CE (competitive equilibria)")
    end

    # Sustainable set: convex hull
    s_w = r.z_s[1, :]
    s_θ = r.z_s[2, :]
    valid_s = isfinite.(s_w) .& isfinite.(s_θ)
    if count(valid_s) ≥ 3
        hx_s, hy_s = convex_hull_2d(s_w[valid_s], s_θ[valid_s])
        poly!(ax, Point2f.(zip(hx_s, hy_s)),
              color=(ACCENT_ORANGE, 0.3), strokecolor=ACCENT_ORANGE,
              strokewidth=2, label="S (sustainable plans)")
    end

    # Ramsey point
    scatter!(ax, [r.ramsey_w], [r.ramsey_θ],
             color=REGIME_RECOMMIT, markersize=14, marker=:star5,
             label="Ramsey (w=$(round(r.ramsey_w, digits=1)), θ=$(round(r.ramsey_θ, digits=4)))")

    # Worst SPE point (if finite)
    if isfinite(r.worst_spe_w)
        # Find corresponding θ for worst SPE
        scatter!(ax, [r.worst_spe_w], [r.θ_bounds_s[1]],
                 color=REGIME_COLLAPSE, markersize=12, marker=:diamond,
                 label="Worst SPE (BR)")
    end

    # Annotations
    if r.ramsey_sustainable
        text!(ax, r.ramsey_w, r.ramsey_θ,
              text=" ← Ramsey ∈ S", fontsize=11, color=REGIME_RECOMMIT,
              offset=(8, 0))
    else
        text!(ax, r.ramsey_w, r.ramsey_θ,
              text=" ← Ramsey ∉ S", fontsize=11, color=REGIME_COLLAPSE,
              offset=(8, 0))
    end

    axislegend(ax, position=:rt)

    # Info box
    info = @sprintf("β = %.1f, h ∈ [%.1f, %.1f]\nConverged in %d iterations\nRamsey sustainable: %s",
                     model.β, model.h_min, model.h_max, r.iterations,
                     r.ramsey_sustainable ? "Yes" : "No")
    text!(ax, 0.02, 0.98, text=info, fontsize=10, color=TEXT_SECONDARY,
          space=:relative, align=(:left, :top))

    save_fig(fig, outname)
    return fig
end

# Generate both examples if results are available, or compute fresh
let
    # Example 1: β = 0.3
    println("  Computing Example 1 (β=0.3)...")
    m1 = ls_example1(n_h=8, n_m=35, N_g=50)
    r1 = solve_chang_oha(m1; maxiter=80, verbose=false)
    plot_oha_sets(r1, m1;
                  title="L&S Fig 25.6.1: CE and S (β=0.3) — Ramsey NOT Sustainable",
                  outname="fig8a_ls_beta03")

    # Example 2: β = 0.8
    println("  Computing Example 2 (β=0.8)...")
    m2 = ls_example2(n_h=8, n_m=35, N_g=50)
    r2 = solve_chang_oha(m2; maxiter=80, verbose=false)
    plot_oha_sets(r2, m2;
                  title="L&S Fig 25.6.2: CE and S (β=0.8) — Ramsey IS Sustainable",
                  outname="fig8b_ls_beta08")
end
