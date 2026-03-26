# RomanCredibility.jl Interactive Dashboard
# Launches a 6-panel GLMakie dashboard with Anthropic theme

function _launch_dashboard()
    set_theme!(anthropic_theme())

    fig = Figure(size = (1600, 1000),
                 backgroundcolor = BG_DARK)

    # Title bar
    Label(fig[0, 1:2], "RomanCredibility.jl — Credible Monetary Policy Dashboard",
          fontsize=22, color=ACCENT_ORANGE, halign=:left,
          padding=(20, 0, 10, 0))

    # Create slider bank (right column)
    obs = create_slider_bank(fig)

    # Create regime indicator
    create_regime_indicator(fig, 0, 3, obs[:g], obs[:τ_max], obs[:M])

    # ── Panel Layout (2×3 grid in columns 1-2) ──
    # Row 1: Overview | Laffer
    create_overview_panel(fig, 1, 1, obs)
    create_laffer_panel(fig, 1, 2, obs)

    # Row 2: Ω Set | Debasement
    create_omega_panel(fig, 2, 1, obs)
    create_debasement_panel(fig, 2, 2, obs)

    # Row 3: Experiments | Calibration
    create_experiments_panel(fig, 3, 1, obs)
    create_calibration_panel(fig, 3, 2, obs)

    display(fig)
    return fig
end
