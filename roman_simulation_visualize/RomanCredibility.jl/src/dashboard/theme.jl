# Anthropic warm dark theme for Makie visualizations
using Colors

const BG_DARK      = colorant"#1a1815"
const BG_SURFACE   = colorant"#242220"
const BG_GRID      = colorant"#3a3835"
const TEXT_PRIMARY  = colorant"#e8e6e3"
const TEXT_SECONDARY = colorant"#a8a6a3"
const ACCENT_ORANGE = colorant"#C15F3C"
const ACCENT_PEACH  = colorant"#E8A87C"
const REGIME_STABLE = colorant"#6EC4E8"   # cyan
const REGIME_EROSION = colorant"#F2D06B"  # yellow
const REGIME_COLLAPSE = colorant"#E88CC1" # magenta
const REGIME_RECOMMIT = colorant"#A8E6CF" # green

const PALETTE_COLORS = [ACCENT_ORANGE, ACCENT_PEACH, REGIME_STABLE,
                        REGIME_RECOMMIT, REGIME_EROSION, REGIME_COLLAPSE]

function anthropic_theme()
    Theme(
        backgroundcolor = BG_DARK,
        textcolor = TEXT_PRIMARY,
        fontsize = 14,
        Axis = (
            backgroundcolor = BG_SURFACE,
            xgridcolor = BG_GRID,
            ygridcolor = BG_GRID,
            xlabelcolor = TEXT_PRIMARY,
            ylabelcolor = TEXT_PRIMARY,
            xticklabelcolor = TEXT_SECONDARY,
            yticklabelcolor = TEXT_SECONDARY,
            xtickcolor = TEXT_SECONDARY,
            ytickcolor = TEXT_SECONDARY,
            bottomspinecolor = TEXT_SECONDARY,
            leftspinecolor = TEXT_SECONDARY,
            topspinevisible = false,
            rightspinevisible = false,
            xlabelsize = 14,
            ylabelsize = 14,
        ),
        Legend = (
            backgroundcolor = BG_SURFACE,
            framecolor = BG_GRID,
            labelcolor = TEXT_PRIMARY,
        ),
        Colorbar = (
            labelcolor = TEXT_PRIMARY,
            ticklabelcolor = TEXT_SECONDARY,
        ),
        palette = (color = PALETTE_COLORS,),
    )
end

"""Map regime symbol to color."""
function regime_color(regime::Symbol)
    regime == :stable   && return REGIME_STABLE
    regime == :erosion  && return REGIME_EROSION
    regime == :collapse && return REGIME_COLLAPSE
    regime == :recommit && return REGIME_RECOMMIT
    return TEXT_SECONDARY
end
