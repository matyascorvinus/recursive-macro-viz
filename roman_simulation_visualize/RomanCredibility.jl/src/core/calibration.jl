# ── Roman Calibration ─────────────────────────────────────────────────────────
#
# Parameter sets for specific historical scenarios.
# Source data: research_plan.md §5, roman_debasement_dashboard.html
#
# Philosophy: disciplined thought experiment, not precise calibration.
# Show qualitative results (tipping point, dynamics direction) are robust
# across wide parameter ranges.

"""
    augustan_baseline() → CalibrationParams

Baseline parameters for the Augustan era (27 BCE – 165 CE).
Stable coinage, low fiscal pressure, strong credibility.
"""
function augustan_baseline()
    CalibrationParams(
        "Augustan Baseline (27 BCE – 165 CE)",
        0.82,    # β: OHA-calibrated (Julio-Claudian, from Vue DYNASTY_BETAS)
        0.056,   # g: OHA-calibrated g_net = (600−80)/10000 (JC fiscal data)
        0.25,    # τ_max: maximum feasible tax revenue
        1.0,     # M: normalised real money stock
        0.02,    # h_floor: low melt constraint (silver abundant)
        0.0,     # δ_trade: negligible silver drain (trade surplus)
        0.0,     # plague_shock: no plague
        0.0,     # crisis_shock: no crisis
    )
end

"""
    crisis_parameters() → CalibrationParams

Parameters for the 3rd-century crisis (235–284 CE).
High military spending, contested succession, silver drain.
"""
function crisis_parameters()
    CalibrationParams(
        "Third Century Crisis (235–284 CE)",
        0.22,    # β: OHA-calibrated (Crisis Emperors, from Vue DYNASTY_BETAS)
        0.208,   # g: OHA-calibrated g_net = (2000+500)/12000 (crisis fiscal data)
        0.25,    # τ_max: same max tax capacity
        1.0,     # M: normalised
        0.02,    # h_floor: melt constraint
        0.05,    # δ_trade: significant silver drain to East
        0.10,    # plague_shock: residual from Antonine/Cyprian plagues
        0.20,    # crisis_shock: military anarchy fiscal pressure
    )
end

"""
    diocletian_reform() → CalibrationParams

Parameters for Diocletian's reform attempt (284–305 CE).
Fiscal restructuring, new argenteus at 95% silver, price controls.
"""
function diocletian_reform()
    CalibrationParams(
        "Diocletian Reform (284–305 CE)",
        0.36,    # β: OHA-calibrated (Tetrarchy/Illyrian, from Vue DYNASTY_BETAS)
        0.167,   # g: OHA-calibrated g_net = (1800+200)/12000 (Illyrian fiscal data)
        0.30,    # τ_max: higher due to tax reform (capitatio-iugatio)
        1.0,     # M: normalised
        0.02,    # h_floor: melt constraint
        0.03,    # δ_trade: reduced via trade controls
        0.05,    # plague_shock: Cyprian plague residual
        0.10,    # crisis_shock: reduced from peak
    )
end

"""
    fiscal_pressure_path(year_start, year_end; params...) → Vector{NamedTuple}

Compute the g_t fiscal pressure trajectory from year_start to year_end.
Incorporates: baseline trend, Antonine Plague (165 CE), 3rd-century crisis
(235 CE), Diocletian reform (285 CE).
"""
function fiscal_pressure_path(year_start::Int=-27, year_end::Int=305;
                               g0::Float64=0.056,
                               plague_shock::Float64=0.10,
                               crisis_shock::Float64=0.20,
                               reform_relief::Float64=0.14)
    years = year_start:year_end
    path = NamedTuple{(:year, :g, :regime), Tuple{Int, Float64, Symbol}}[]

    for yr in years
        g = g0

        # Gradual baseline drift (growing empire, rising costs)
        if yr > 0
            g += 0.0003 * yr  # slow secular increase
        end

        # Antonine Plague (165 CE): fiscal shock over ~70 years
        if yr ≥ 165
            plague_frac = min((yr - 165) / 70.0, 1.0)
            g += plague_shock * plague_frac
        end

        # Third-century crisis (235 CE): rapid escalation
        if yr ≥ 235
            crisis_frac = min((yr - 235) / 40.0, 1.0)
            g += crisis_shock * crisis_frac
        end

        # Diocletian reform (285 CE): partial relief
        if yr ≥ 285
            reform_frac = min((yr - 285) / 20.0, 1.0)
            g -= reform_relief * reform_frac
        end

        g = max(g, 0.0)

        # Classify regime
        g_star = fiscal_threshold(0.25, 1.0)
        regime = if yr < 165
            :stable
        elseif yr < 235
            :erosion
        elseif yr < 285
            g > g_star ? :collapse : :erosion
        else
            :recommit
        end

        push!(path, (year=yr, g=g, regime=regime))
    end

    return path
end

"""
    dynasty_discount_factors() → Vector{NamedTuple}

β values for each major dynasty/period, used for cross-dynasty comparison.
Higher β = more stable succession = longer planning horizon.
"""
function dynasty_discount_factors()
    # β values calibrated from Vue OHA analysis (DYNASTY_BETAS in debasement.ts)
    # These are lower than naive stability-proxy estimates — OHA accounts for
    # actual debasement behavior, not just succession stability.
    return [
        (name="Julio-Claudian",  start=-27, stop=68,  β=0.82, succession=:hereditary),
        (name="Flavian",         start=69,  stop=96,  β=0.79, succession=:military),
        (name="Nerva-Antonine",  start=96,  stop=192, β=0.72, succession=:adopted),
        (name="Severan",         start=193, stop=235, β=0.50, succession=:military),
        (name="Crisis Emperors", start=235, stop=284, β=0.22, succession=:civil_war),
        (name="Tetrarchy",       start=284, stop=305, β=0.36, succession=:adopted),
    ]
end
