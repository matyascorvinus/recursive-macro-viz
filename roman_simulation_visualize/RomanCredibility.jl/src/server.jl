# ── Julia OHA HTTP Server ─────────────────────────────────────────────────────
#
# Serves live OHA computation results for Vue Ch06 live β exploration.
#
# Usage (from RomanCredibility.jl/ directory):
#   julia --project=. src/server.jl
#
# Endpoints:
#   POST /oha   body: { "beta": 0.8 }
#               returns: { ce_vertices, s_vertices, ramsey_w, ramsey_theta,
#                          ramsey_sustainable, worst_spe_w, best_spe_w,
#                          converged, iterations, beta }
#   OPTIONS /oha  → 204 (CORS preflight)
#   GET  /health  → { "status": "ok" }
#
# Notes:
# - First request triggers JIT compilation (~10-30s). Subsequent: ~2-5s each.
# - CORS allows all origins (localhost Vue dev server).

using HTTP
using JSON3
using RomanCredibility

const CORS_HEADERS = [
    "Access-Control-Allow-Origin"  => "*",
    "Access-Control-Allow-Methods" => "POST, GET, OPTIONS",
    "Access-Control-Allow-Headers" => "Content-Type",
    "Content-Type"                 => "application/json",
]

function extract_vertices(z::Matrix{Float64})
    [[col[1], col[2]] for col in eachcol(z) if isfinite(col[1]) && isfinite(col[2])]
end

function handle_oha(req::HTTP.Request)
    try
        body = JSON3.read(req.body)
        β = clamp(Float64(body.beta), 0.10, 0.99)

        model  = ChangLSModel(; β = β)
        result = solve_chang_oha(model; maxiter = 80, verbose = false)

        data = Dict(
            "beta"               => β,
            "ce_vertices"        => extract_vertices(result.z_ce),
            "s_vertices"         => extract_vertices(result.z_s),
            "ramsey_w"           => result.ramsey_w,
            "ramsey_theta"       => result.ramsey_θ,
            "ramsey_sustainable" => result.ramsey_sustainable,
            "worst_spe_w"        => result.worst_spe_w,
            "best_spe_w"         => result.best_spe_w,
            "converged"          => result.converged,
            "iterations"         => result.iterations,
        )
        return HTTP.Response(200, CORS_HEADERS, JSON3.write(data))
    catch e
        err = Dict("error" => sprint(showerror, e))
        return HTTP.Response(500, CORS_HEADERS, JSON3.write(err))
    end
end

function handle_fullmodel(req::HTTP.Request)
    try
        body    = JSON3.read(req.body)
        β       = clamp(Float64(body.beta),        0.10, 0.99)
        g       = clamp(Float64(body.g),           0.01, 0.30)
        h_floor = clamp(Float64(body.h_floor),     0.00, 0.20)
        δ_trade = clamp(Float64(body.delta_trade), 0.00, 0.15)

        # ── 1. OHA: CE and S sets in (w, θ) space ────────────────────────────
        ls_model    = ChangLSModel(; β = β)
        oha_result  = solve_chang_oha(ls_model; maxiter = 80, verbose = false)

        oha_block = Dict(
            "ce_vertices"        => extract_vertices(oha_result.z_ce),
            "s_vertices"         => extract_vertices(oha_result.z_s),
            "ramsey_w"           => oha_result.ramsey_w,
            "ramsey_theta"       => oha_result.ramsey_θ,
            "ramsey_sustainable" => oha_result.ramsey_sustainable,
            "converged"          => oha_result.converged,
            "iterations"         => oha_result.iterations,
        )

        # ── 2. Laffer curve: h(1-h)M form, M=1 normalised ────────────────────
        τ_max  = 0.25
        M      = 1.0
        pts    = laffer_curve_points(M; n = 200)
        h_grid = [p[1] for p in pts]
        s_vals = [p[2] for p in pts]
        g_star = fiscal_threshold(τ_max, M)
        bounds = h_bounds(g, τ_max, M)

        laffer_block = Dict(
            "h_grid"      => h_grid,
            "seigniorage" => s_vals,
            "h_star"      => 0.5,
            "s_max"       => M / 4.0,
            "g_star"      => g_star,
            "g_line"      => g,
            "feasible"    => !isnothing(bounds),
            "h_lo"        => isnothing(bounds) ? NaN : bounds[1],
            "h_hi"        => isnothing(bounds) ? NaN : bounds[2],
        )

        # ── 3. Calibration: historical arc + dynasty comparison ───────────────
        raw_data  = roman_debasement_data()
        dyn_betas = dynasty_discount_factors()

        arc = [Dict(
            "year"     => d.year,
            "fineness" => d.fineness,
            "regime"   => String(d.regime),
            "dynasty"  => d.label,
        ) for d in raw_data]

        β_thresh(dg) = min(0.99, 0.55 * (dg / 0.056)^0.25)

        # Dynasty g-values lookup
        dyn_g = Dict(
            -27 => 0.056, 69 => 0.065, 96 => 0.072,
            193 => 0.130, 235 => 0.208, 284 => 0.167,
        )

        dynasties = [Dict(
            "name"        => d.name,
            "beta"        => d.β,
            "g"           => get(dyn_g, d.start, 0.072),
            "sustainable" => d.β ≥ 0.55,
            "years"       => [d.start, d.stop],
        ) for d in dyn_betas]

        # ── Model-predicted h*(t): Laffer equilibrium selection per dynasty ──
        τ_max = 0.25
        M     = 1.0
        g_path = fiscal_pressure_path(-27, 305;
                     g0 = g, plague_shock = 0.10,
                     crisis_shock = 0.20, reform_relief = 0.14)

        model_path = Vector{Dict{String,Any}}()
        for pt in g_path
            yr = pt.year
            # Find dynasty β for this year
            β_yr = 0.50  # default
            for d in dyn_betas
                if d.start ≤ yr ≤ d.stop
                    β_yr = d.β
                    break
                end
            end
            # Compute equilibrium h from Laffer curve
            bounds = h_bounds(pt.g, τ_max, M)
            if isnothing(bounds)
                # Infeasible: g > g*, collapse — use near-total debasement
                h_model = 0.95
            elseif β_yr ≥ β_thresh(pt.g)
                # Sustainable: select low-debasement equilibrium
                h_model = bounds[1]
            else
                # Not sustainable: select high-debasement equilibrium
                h_model = bounds[2]
            end
            # Fineness = (1 - h) × 100
            fineness_model = (1.0 - h_model) * 100.0
            push!(model_path, Dict(
                "year"     => yr,
                "fineness" => fineness_model,
                "h"        => h_model,
                "g"        => pt.g,
                "beta"     => β_yr,
                "regime"   => String(pt.regime),
            ))
        end

        periods = regime_periods()
        bands = [Dict(
            "name"   => p.name,
            "start"  => p.start,
            "stop"   => p.stop,
            "regime" => String(p.regime),
            "color"  => p.color,
        ) for p in periods]

        calibration_block = Dict(
            "debasement_arc" => arc,
            "model_path"     => model_path,
            "dynasties"      => dynasties,
            "regime_bands"   => bands,
        )

        # ── 4. Commodity money: D(Ω) in θ-space with melt + Gresham ──────────
        fiat_base  = ChangFiatModel(; β = β, g = g)
        cm_model   = CommodityMoneyModel(fiat_base; h_floor = h_floor,
                                          δ_trade = δ_trade, gresham_rate = 0.5)
        Ω_cm       = compute_omega(cm_model; maxiter = 200, verbose = false)
        θ_lo, θ_hi = omega_bounds(Ω_cm)
        n_sust     = count(Ω_cm)
        sust_thetas = Ω_cm.θ_grid[Ω_cm.membership]

        commodity_block = Dict(
            "melt_binding"          => h_floor > 0.0,
            "gresham_active"        => true,
            "effective_h_floor"     => h_floor,
            "sustainable_with_melt" => n_sust > 0,
            "theta_min_cm"          => isnan(θ_lo) ? nothing : θ_lo,
            "theta_max_cm"          => isnan(θ_hi) ? nothing : θ_hi,
            "n_sustainable"         => n_sust,
            "theta_grid_cm"         => length(sust_thetas) > 50
                                       ? sust_thetas[1:5:end]
                                       : sust_thetas,
        )

        # ── Assemble response ─────────────────────────────────────────────────
        data = Dict(
            "params"      => Dict("beta"=>β, "g"=>g, "h_floor"=>h_floor, "delta_trade"=>δ_trade),
            "oha"         => oha_block,
            "laffer"      => laffer_block,
            "calibration" => calibration_block,
            "commodity"   => commodity_block,
        )
        return HTTP.Response(200, CORS_HEADERS, JSON3.write(data))

    catch e
        err = Dict("error" => sprint(showerror, e))
        return HTTP.Response(500, CORS_HEADERS, JSON3.write(err))
    end
end

function handle_request(req::HTTP.Request)
    # CORS preflight
    req.method == "OPTIONS" && return HTTP.Response(204, CORS_HEADERS)

    # Health check
    if req.method == "GET" && req.target == "/health"
        return HTTP.Response(200, CORS_HEADERS, JSON3.write(Dict("status" => "ok")))
    end

    # OHA computation
    if req.method == "POST" && req.target == "/oha"
        return handle_oha(req)
    end

    # Full model computation
    if req.method == "POST" && req.target == "/fullmodel"
        return handle_fullmodel(req)
    end

    HTTP.Response(404, CORS_HEADERS, JSON3.write(Dict("error" => "not found")))
end

const PORT = 8080

# Warm up the JIT with β=0.5 so first real request is fast
println("Warming up JIT (β=0.5)...")
try
    m = ChangLSModel(; β = 0.5)
    solve_chang_oha(m; maxiter = 5, verbose = false)
    println("  done.")
catch e
    println("  warmup failed (non-fatal): ", e)
end

println()
println("Julia OHA server running → http://localhost:$PORT")
println("  POST /oha   {\"beta\": 0.8}")
println("  POST /fullmodel {\"beta\":0.8, \"g\":0.056, \"h_floor\":0.02, \"delta_trade\":0.0}")
println("  GET  /health")
println()

HTTP.serve(handle_request, "0.0.0.0", PORT)
