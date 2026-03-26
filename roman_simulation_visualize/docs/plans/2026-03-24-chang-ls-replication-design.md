# Chang (1998) Exact L&S Replication — Design Document

**Date:** 2026-03-24
**Status:** Approved
**Scope:** Faithful Julia port of QuantEcon's `changecon.py` OHA algorithm

---

## 1. Goal

Replicate L&S Chapter 25, Figures 25.6.1/25.6.2: the competitive equilibrium set CE and sustainable plan set S in (w, θ) space, using the Outer Hyperplane Approximation (OHA) algorithm. This is the Phase 1 hard gate.

## 2. L&S Parameterization

```
u(c)  = log(c)
v(m)  = (1/500) * sqrt(m * m̄ - 0.5 * m²)
v'(m) = (1/1000) * (m̄ - m) / sqrt(m * m̄ - 0.5 * m²)
f(x)  = 180 - (0.4x)²
m̄     = 30

Example 1: β = 0.3, h ∈ [0.9, 2.0]
Example 2: β = 0.8, h ∈ [0.1, 1.25]
```

## 3. Algorithm: OHA

### 3.1 Set Representation

Both CE and S are convex 2D sets in (w, θ) space, represented as intersection of N_g half-planes:

```
Z = { z ∈ ℝ² : H[i] · z ≤ C[i], i = 1..N_g }
```

H[i] = (cos(2πi/N_g), sin(2πi/N_g)) — uniform on unit circle.

### 3.2 Action Space

```
h_grid = linspace(h_min, h_max, n_h)    # inverse money growth
m_grid = linspace(ε, m̄, n_m)             # real balances
A = h_grid × m_grid                      # n_h × n_m actions
```

Pre-compute for each action j = (h_j, m_j):
- x_j = m_j(h_j - 1)
- Check f(x_j) > 0 (feasible)
- u_j = u(f(x_j)) + v(m_j)
- θ_j = u'(f(x_j)) · (m_j + x_j)
- euler_j = -m_j · [u'(f(x_j)) - v'(m_j)]

### 3.3 D(Z) Iteration (Competitive Equilibria)

For each direction i, for each action j:

Solve LP: `max H[i,1] · (u_j + β·w') + H[i,2] · θ_j`

Subject to:
- H · (w', θ') ≤ C  (continuation in Z)
- If m_j < m̄: β·θ' = -euler_j  (Euler equality)
- If m_j = m̄: β·θ' ≥ -euler_j  (Euler inequality)

Take the action j that maximizes the objective for direction i. Store extremal (w, θ).

### 3.4 D̃(Z) Iteration (Sustainable Plans)

Same as D(Z) but add incentive constraint:

`-β·w' ≤ u_j - BR(Z)`

i.e., `w = u_j + β·w' ≥ BR(Z)`.

### 3.5 BR(Z) — Best Response / Worst SPE

For each action j: solve `min w'` s.t. (w', θ') ∈ S_current and Euler holds.
Compute p_j = u_j + β·w'_min.
BR(Z) = max_h min_m p(h, m).

### 3.6 Joint Iteration

```
while diff > tol:
    solve_worst_spe()       # update BR(Z)
    solve_subgradient()     # update CE and S simultaneously
    diff = max|C_new - C_old|
```

## 4. Validation Targets

| Parameter | Ω bounds | Ramsey in S? |
|-----------|----------|-------------|
| β = 0.3  | [0.009, 0.050] | No |
| β = 0.8  | [0.040, 0.219] | Yes |

## 5. Files

- `src/core/chang_ls.jl` — ChangLSModel struct, exact primitives
- `src/core/oha.jl` — OHA algorithm, D(Z), D̃(Z), BR(Z)
- `test/test_chang_ls.jl` — Replication tests
