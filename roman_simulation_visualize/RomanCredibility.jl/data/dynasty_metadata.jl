# ── Dynasty Metadata ──────────────────────────────────────────────────────────
#
# Emperor/dynasty data for political economy analysis (§4.13) and
# cross-dynasty comparison experiments.

"""
    dynasty_metadata() → Dict{Symbol, DynastyInfo}

Major dynasties with stability indicators.
β_proxy: higher = more stable succession = longer planning horizon.
"""
function dynasty_metadata()
    return Dict{Symbol, DynastyInfo}(
        :julio_claudian => DynastyInfo("Julio-Claudian",  -27,  68, 0.95, :hereditary),
        :flavian        => DynastyInfo("Flavian",          69,  96, 0.92, :military),
        :nerva_antonine => DynastyInfo("Nerva-Antonine",   96, 192, 0.96, :adopted),
        :severan        => DynastyInfo("Severan",         193, 235, 0.85, :military),
        :crisis         => DynastyInfo("Crisis Emperors", 235, 284, 0.70, :civil_war),
        :tetrarchy      => DynastyInfo("Tetrarchy",       284, 305, 0.88, :adopted),
    )
end

"""
    emperor_list() → Vector{NamedTuple}

Key emperors with reign dates, debasement actions, and β indicators.
"""
function emperor_list()
    return [
        (name="Augustus",         reign_start=-27, reign_end=14,  β=0.95, debasement_action=:establish),
        (name="Nero",             reign_start=54,  reign_end=68,  β=0.88, debasement_action=:first_debase),
        (name="Domitian",         reign_start=81,  reign_end=96,  β=0.90, debasement_action=:restore),
        (name="Trajan",           reign_start=98,  reign_end=117, β=0.95, debasement_action=:gradual_debase),
        (name="Marcus Aurelius",  reign_start=161, reign_end=180, β=0.93, debasement_action=:plague_debase),
        (name="Septimius Severus",reign_start=193, reign_end=211, β=0.82, debasement_action=:major_debase),
        (name="Caracalla",        reign_start=211, reign_end=217, β=0.78, debasement_action=:antoninianus),
        (name="Gallienus",        reign_start=253, reign_end=268, β=0.60, debasement_action=:collapse),
        (name="Aurelian",         reign_start=270, reign_end=275, β=0.75, debasement_action=:partial_reform),
        (name="Diocletian",       reign_start=284, reign_end=305, β=0.88, debasement_action=:major_reform),
    ]
end

"""
    regime_periods() → Vector{NamedTuple}

Named historical periods for visualization regime bands.
"""
function regime_periods()
    return [
        (name="Pax Romana",       start=-27, stop=165, regime=:stable,   color="#6EC4E8"),
        (name="Erosion",          start=165, stop=235, regime=:erosion,  color="#F2D06B"),
        (name="Crisis",           start=235, stop=284, regime=:collapse, color="#E88CC1"),
        (name="Reform",           start=284, stop=305, regime=:recommit, color="#A8E6CF"),
    ]
end
