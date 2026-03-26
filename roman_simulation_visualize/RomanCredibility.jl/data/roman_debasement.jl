# ── Roman Debasement Data ─────────────────────────────────────────────────────
#
# Sources: Walker (1976) XRF, Butcher & Ponting (2014), NGC Ancients I & II,
#          Ferretti et al. (2022), MER-RIC
# Matches the ARC array in roman_debasement_dashboard.html

"""
    roman_debasement_data() → Vector{RomanDataPoint}

Complete denarius/antoninianus/argenteus fineness dataset (27 BCE – 305 CE).
21 data points covering the full lifecycle of Roman silver coinage.
"""
function roman_debasement_data()
    return RomanDataPoint[
        # ── Pre-235 CE: Walker XRF / Duncan-Jones (1994) ──
        RomanDataPoint("Augustus",       -27,  97.0, 3.9, :den, :stable,   "Walker (1976)"),
        RomanDataPoint("Tiberius",        14,  98.0, 3.8, :den, :stable,   "Walker (1976)"),
        RomanDataPoint("Claudius",        43,  98.0, 3.8, :den, :stable,   "Walker (1976)"),
        RomanDataPoint("Nero",            64,  90.0, 3.4, :den, :stable,   "Walker (1976)"),
        RomanDataPoint("Domitian",        85,  98.0, 3.5, :den, :stable,   "Walker (1976)"),
        RomanDataPoint("Trajan",         105,  93.0, 3.4, :den, :stable,   "Walker (1976)"),
        RomanDataPoint("Hadrian",        125,  87.0, 3.3, :den, :stable,   "Walker (1976)"),
        RomanDataPoint("Antoninus Pius", 150,  79.0, 3.3, :den, :erosion,  "Walker (1976)"),
        RomanDataPoint("Marcus Aurelius",175,  75.0, 3.2, :den, :erosion,  "Walker (1976)"),
        RomanDataPoint("Commodus",       190,  74.0, 3.2, :den, :erosion,  "Walker (1976)"),
        RomanDataPoint("Septimius S.",   205,  56.0, 3.2, :den, :erosion,  "Walker (1976)"),
        RomanDataPoint("Caracalla",      215,  52.0, 5.1, :ant, :erosion,  "Walker (1976)"),

        # ── Post-235 CE: NGC Ancients I & II, Ferretti et al. (2022) ──
        RomanDataPoint("Gordian III",    241,  40.0, 4.5, :ant, :collapse, "NGC Ancients I"),
        RomanDataPoint("Trajan Decius",  250,  41.0, 4.0, :ant, :collapse, "NGC Ancients I"),
        RomanDataPoint("Treb. Gallus",   252,  35.0, 3.8, :ant, :collapse, "NGC Ancients I"),
        RomanDataPoint("Valerian",       255,  20.0, 3.5, :ant, :collapse, "NGC Ancients I"),
        RomanDataPoint("Gallienus",      264,   5.0, 2.9, :ant, :collapse, "NGC Ancients II"),
        RomanDataPoint("Gallienus late", 267,   2.5, 2.8, :ant, :collapse, "NGC Ancients II"),
        RomanDataPoint("Aurelian",       274,   5.0, 4.0, :aur, :collapse, "NGC Ancients II"),
        RomanDataPoint("Diocl. (rad.)",  289,   0.0, 3.0, :rad, :collapse, "NGC Ancients II"),
        RomanDataPoint("Diocl. (arg.)",  296,  95.0, 3.4, :arg, :recommit, "NGC Ancients II"),
    ]
end

"""
    debasement_by_regime(data) → Dict{Symbol, Vector{RomanDataPoint}}

Group debasement data by regime classification.
"""
function debasement_by_regime(data::Vector{RomanDataPoint})
    result = Dict{Symbol, Vector{RomanDataPoint}}()
    for d in data
        push!(get!(result, d.regime, RomanDataPoint[]), d)
    end
    return result
end

"""
    fineness_timeseries(data) → (years, fineness)

Extract parallel arrays for plotting.
"""
function fineness_timeseries(data::Vector{RomanDataPoint})
    years = [d.year for d in data]
    fineness = [d.fineness for d in data]
    return (years, fineness)
end
