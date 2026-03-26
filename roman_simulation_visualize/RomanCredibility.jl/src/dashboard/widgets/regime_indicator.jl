# Regime indicator badge
using GLMakie

"""
    create_regime_indicator(fig, row, col, g_obs, τ_max_obs, M_obs)

Badge showing current regime: stable/erosion/collapse/infeasible.
"""
function create_regime_indicator(fig, row, col, g_obs, τ_max_obs, M_obs)
    regime_text = @lift begin
        g_star = fiscal_threshold($τ_max_obs, $M_obs)
        ratio = $g_obs / g_star
        if ratio < 0.6
            "STABLE (g/g* = $(round(ratio, digits=2)))"
        elseif ratio < 0.85
            "EROSION (g/g* = $(round(ratio, digits=2)))"
        elseif ratio ≤ 1.0
            "NEAR COLLAPSE (g/g* = $(round(ratio, digits=2)))"
        else
            "INFEASIBLE (g > g*)"
        end
    end

    regime_col = @lift begin
        g_star = fiscal_threshold($τ_max_obs, $M_obs)
        ratio = $g_obs / g_star
        ratio < 0.6 ? REGIME_STABLE :
        ratio < 0.85 ? REGIME_EROSION :
        ratio ≤ 1.0 ? REGIME_COLLAPSE : colorant"#ff4444"
    end

    Label(fig[row, col], regime_text, fontsize=14, color=regime_col)
end
