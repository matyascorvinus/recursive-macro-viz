# Overview panel — paper summary and key result cards
using GLMakie, LaTeXStrings

function create_overview_panel(fig, row, col, obs::Dict)
    layout = fig[row, col] = GridLayout()

    # Title
    Label(layout[1, 1:2],
          "The Lifecycle of Monetary Credibility",
          fontsize=20, color=ACCENT_ORANGE, halign=:left)

    Label(layout[2, 1:2],
          "Sustainable Government Policy in the Roman Empire, 27 BCE – 305 CE",
          fontsize=13, color=TEXT_SECONDARY, halign=:left)

    # Key equations
    Label(layout[3, 1], L"g_t = x_t + m_t(1 - h_t)",
          fontsize=14, color=TEXT_PRIMARY)
    Label(layout[3, 2], L"g^* = \tau_{\max} + \frac{M}{4}",
          fontsize=14, color=TEXT_PRIMARY)

    # g* result card
    g_star_text = @lift "g* = $(round(fiscal_threshold($obs[:τ_max], $obs[:M]), digits=3))"
    Label(layout[4, 1], g_star_text, fontsize=16, color=ACCENT_PEACH)

    # Ω status card
    Label(layout[4, 2], "Ω: computed interactively →",
          fontsize=12, color=TEXT_SECONDARY)

    # Debasement sparkline
    ax = Axis(layout[5, 1:2], height=80, backgroundcolor=BG_SURFACE,
              ylabel="Fineness %", xlabel="Year",
              xlabelsize=10, ylabelsize=10,
              xticklabelsize=9, yticklabelsize=9)
    data = roman_debasement_data()
    years, fineness = fineness_timeseries(data)
    scatter!(ax, years, fineness, color=[regime_color(d.regime) for d in data],
             markersize=6)
    lines!(ax, years, fineness, color=(TEXT_SECONDARY, 0.4))

    return layout
end
