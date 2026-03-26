# Parameter sliders for the dashboard
using GLMakie

"""
    create_slider_bank(fig) → Dict{Symbol, Observable}

Create parameter sliders in a side panel. Returns observables for each parameter.
"""
function create_slider_bank(fig::Figure)
    panel = fig[1:3, 3] = GridLayout()

    Label(panel[1, 1], "Parameters", fontsize=16, color=TEXT_PRIMARY,
          halign=:left)

    obs = Dict{Symbol, Observable}()

    sliders = [
        (:β,       "β (discount)",     0.50, 0.99, 0.92),
        (:g,       "g (fiscal pressure)", 0.10, 0.60, 0.35),
        (:τ_max,   "τ_max (max tax)",  0.10, 0.40, 0.25),
        (:M,       "M (money stock)",  0.50, 2.00, 1.00),
        (:plague,  "Plague shock",     0.00, 0.30, 0.10),
        (:crisis,  "Crisis shock",     0.00, 0.40, 0.20),
        (:h_floor, "h̲ (melt floor)",   0.00, 0.10, 0.02),
        (:δ_trade, "δ (silver drain)", 0.00, 0.10, 0.00),
    ]

    for (i, (sym, label, lo, hi, default)) in enumerate(sliders)
        row = i + 1
        Label(panel[row, 1], label, fontsize=11, color=TEXT_SECONDARY,
              halign=:left)
        sl = Slider(panel[row, 2], range=lo:((hi-lo)/100):hi,
                     startvalue=default, width=160)
        val_label = Label(panel[row, 3],
                          @lift(string(round($sl.value, digits=3))),
                          fontsize=11, color=ACCENT_PEACH, halign=:right)
        obs[sym] = sl.value
    end

    return obs
end
