# ── Military Cost Data ────────────────────────────────────────────────────────
#
# Source: Duncan-Jones (1994), epigraphic/literary sources
# Provides g_t calibration anchors (budget snapshots at key dates)

"""
    military_costs() → Vector{BudgetSnapshot}

Budget composition snapshots at key historical dates.
Army share of total imperial expenditure.
"""
function military_costs()
    return BudgetSnapshot[
        BudgetSnapshot(  14, "Augustus (death)",  0.58, 0.42, 800.0),
        BudgetSnapshot( 150, "Antoninus Pius",    0.62, 0.38, 900.0),
        BudgetSnapshot( 215, "Caracalla",         0.75, 0.25, 1200.0),
        BudgetSnapshot( 260, "Gallienus",         0.85, 0.15, 1800.0),
    ]
end

"""
    legionary_pay_index() → Vector{NamedTuple}

Legionary base pay over time (denarii/year), showing fiscal pressure.
"""
function legionary_pay_index()
    return [
        (year=-27,  pay=225.0,  emperor="Augustus"),
        (year=83,   pay=300.0,  emperor="Domitian"),
        (year=197,  pay=450.0,  emperor="Septimius Severus"),
        (year=212,  pay=675.0,  emperor="Caracalla"),
        (year=235,  pay=900.0,  emperor="Maximinus Thrax"),
    ]
end

"""
    donativa_records() → Vector{NamedTuple}

Known donativa (military bonuses) — one-time fiscal shocks.
"""
function donativa_records()
    return [
        (year=-27, amount=1000.0, emperor="Augustus",     occasion="accession"),
        (year=41,  amount=3750.0, emperor="Claudius",     occasion="accession"),
        (year=54,  amount=3750.0, emperor="Nero",         occasion="accession"),
        (year=69,  amount=7500.0, emperor="Vitellius",    occasion="civil war"),
        (year=193, amount=6250.0, emperor="Didius Jul.",   occasion="auction"),
        (year=193, amount=2500.0, emperor="Septimius S.",  occasion="accession"),
    ]
end
