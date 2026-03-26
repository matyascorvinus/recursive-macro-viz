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
println("  GET  /health")
println()

HTTP.serve(handle_request, "0.0.0.0", PORT)
