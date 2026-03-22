# Chapter 16: Optimal Taxation with Commitment

**Lines**: 16171–18279 | **Pages**: 690–785 | **Equations**: 209 tagged, 61 untagged plausible, 4 untagged suspect | **Viz keys**: 0


## Section 16.2: Anonstochastic economy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 16.2.1 | `$$\sum_{t=0}^{\infty} \beta^t u(c_t, l_t), \quad \beta \in (0,1)$$` | An infinitely lived representative household likes consumption, leisure streams { c t , /lscript t } ∞ t =0 that give hi | tagged |  | 692 |
| 2 | 16.2.2 | `$$l_t + n_t = 1$$` | where u is increasing, strictly concave, and three times continuously differentiable in consumption c and leisure /lscri | tagged |  | 692 |
| 3 | 16.2.3 | `$$c_t + g_t + k_{t+1} = F(k_t, n_t) + (1 - \delta) k_t$$` | The single good is produced with labor n t and capital k t . Output can be consumed by the household, used by the govern | tagged |  | 692 |
| 4 | 16.2.4 | `$$F(k, n) = F_k k + F_n n$$` | where δ ∈ (0 , 1) is the rate at which capital depreciates and { g t } ∞ t =0 is an exogenous sequence of government pur | tagged |  | 692 |

## Section 16.2.1: Government

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 5 | 16.2.5 | `$$g_t = \tau_t^k r_t k_t + \tau_t^n w_t n_t + \frac{b_{t+1}}{R_t} - b_t$$` | The government finances its stream of purchases { g t } ∞ t =0 by levying flat-rate, time-varying taxes on earnings from | tagged |  | 693 |

## Section 16.2.2: Household

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 6 | 16.2.6 | `$$c_t + k_{t+1} + \frac{b_{t+1}}{R_t} = (1 - \tau_t^k) r_t k_t + (1 - \tau_t^n) w_t n_t + (1 - \delta) k_t + b_t$$` | A representative household chooses { c t , n t , k t +1 , b t +1 } ∞ t =0 to maximize expression (16 . 2 . 1) subject to | tagged |  | 693 |
| 7 | 16.2.7 | `$$c_t\!: \quad u_c(t) = \lambda_t$$` | for t ≥ 0. With β t λ t as the Lagrange multiplier on the time t budget constraint, the first-order conditions are | tagged |  | 693 |
| 8 | 16.2.8 | `$$n_t\!: \quad u_l(t) = \lambda_t (1 - \tau_t^n) w_t$$` | for t ≥ 0. With β t λ t as the Lagrange multiplier on the time t budget constraint, the first-order conditions are | tagged |  | 693 |
| 9 | 16.2.9 | `$$k_{t+1}\!: \quad \lambda_t = \beta \lambda_{t+1} \left[ (1 - \tau_{t+1}^k) r_{t+1} + 1 - \delta \right]$$` | [NEEDS DESCRIPTION] | tagged |  | 693 |
| 10 | 16.2.10 | `$$b_{t+1}\!: \quad \lambda_t \frac{1}{R_t} = \beta \lambda_{t+1}$$` | Substituting equation (16 . 2 . 7) into equations (16 . 2 . 8) and (16 . 2 . 9), we obtain | tagged |  | 693 |
| 11 | 16.2.11a | `$$u_c(t) = u_c(t)(1 - \tau_t^n) w_t$$` | Substituting equation (16 . 2 . 7) into equations (16 . 2 . 8) and (16 . 2 . 9), we obtain | tagged |  | 693 |
| 12 | 16.2.12 | `$$R_t = (1 - \tau_{t+1}^k) r_{t+1} + 1 - \delta$$` | Moreover, equations (16 . 2 . 9) and (16 . 2 . 10) imply | tagged |  | 694 |
| 13 | 16.2.13 | `$$c_t + \frac{c_{t+1}}{R_t} + \frac{k_{t+2}}{R_t R_{t+1}} + \frac{b_{t+2}}{R_t R_{t+1}} = (1 - \tau_t^n) w_t n_t + \lef...$$` | which is a condition not involving any quantities that the household is free to adjust. Because only one financial asset | tagged |  | 694 |
| 14 | 16.2.14 | `$$\sum_{t=0}^{\infty} \left( \prod_{s=0}^{t-1} R_s^{-1} \right) c_t = \sum_{t=0}^{\infty} \left( \prod_{s=0}^{t-1} R_s^...$$` | If we continue the process of recursively using successive budget constraints to eliminate successive b t + j terms, beg | tagged |  | 694 |
| 15 | 16.2.15 | `$$\lim_{T \to \infty} \left( \prod_{s=0}^{T} R_s^{-1} \right) k_{T+1} = 0$$` | where we have imposed the transversality conditions | tagged |  | 695 |
| 16 | 16.2.16 | `$$\lim_{T \to \infty} \left( \prod_{s=0}^{T} R_s^{-1} \right) \frac{b_{T+1}}{R_T} = 0$$` | where we have imposed the transversality conditions | tagged |  | 695 |

## Section 16.2.3: Firms

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 17 | 16.2.17 | `$$\Pi = F(k_t, n_t) - r_t k_t - w_t n_t$$` | In each period, the representative firm takes ( r t , w t ) as given, rents capital and labor from households, and maxim | tagged |  | 695 |
| 18 | 16.2.18a | `$$r_t = F_k(t)$$` | The first-order conditions for this problem are | tagged |  | 695 |
| 19 | 16.2.18b | `$$w_t = F_n(t)$$` | The first-order conditions for this problem are | tagged |  | 695 |
| 20 | — | `$$\Pi = [F_k(t) - r_t] k_t + [F_n(t) - w_t] n_t$$` | An alternative way of establishing the equilibrium conditions for the rental price of capital and the wage rate for labo | untagged_plausible |  | 695 |

## Section 16.4: Zero capital tax

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 21 | — | `$$\tilde{r}_t \equiv (1 - \tau_t^k) r_t, \quad \tilde{w}_t \equiv (1 - \tau_t^n) w_t$$` | Following Chamley (1986), we formulate the Ramsey problem as if the government chooses the after-tax rental rate of capi | untagged_plausible |  | 697 |
| 22 | — | `$$\tau_t^k r_t k_t + \tau_t^n w_t n_t = (r_t - \tilde{r}_t) k_t + (w_t - \tilde{w}_t) n_t = F_k(t) k_t + F_n(t) n_t - \...$$` | Using equations (16 . 2 . 18) and (16 . 2 . 4), Chamley expresses government tax revenues as | untagged_plausible |  | 697 |
| 23 | 16.4.1 | `$$L = \sum_{t=0}^{\infty} \beta^t \left\{ u(c_t, 1 - n_t) + \Psi_t \left[ F(k_t, n_t) - \tilde{r}_t k_t - \tilde{w}_t n...$$` | Equivalently (Lucas-Stokey form): | tagged |  | 697 |
| 24 | 16.4.2 | `$$\theta_t = \beta \left\{ \Psi_{t+1} \left[ F_k(t+1) - \tilde{r}_{t+1} \right] + \theta_{t+1} \left[ F_k(t+1) + 1 - \d...$$` | The first-order condition for maximizing the Lagrangian (16 . 4 . 1) with respect to k t +1 is | tagged |  | 697 |
| 25 | 16.4.3 | `$$\theta = \beta \left[ \Psi (r - \tilde{r}) + \theta (r + 1 - \delta) \right]$$` | Suppose that government expenditures stay constant after some period T , and assume that the solution to the Ramsey prob | tagged |  | 698 |
| 26 | 16.4.4 | `$$1 = \beta (\tilde{r} + 1 - \delta)$$` | Now with a constant consumption stream, the steady-state version of the household's optimality condition for the choice  | tagged |  | 698 |
| 27 | 16.4.5 | `$$(\theta + \Psi)(r - \tilde{r}) = 0$$` | A substitution of equation (16 . 4 . 4) into equation (16 . 4 . 3) yields | tagged |  | 698 |

## Section 16.5: Primal approach to the Ramsey problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 28 | 16.5.1 | `$$\sum_{t=0}^{\infty} q_t^0 c_t = \sum_{t=0}^{\infty} q_t^0 (1 - \tau_t^n) w_t n_t + \left[ (1 - \tau_0^k) r_0 + 1 - \d...$$` | It is useful to compare our primal approach to the Ramsey problem with the formulation in (16 . 4 . 1). Following the de | tagged |  | 699 |
| 29 | 16.5.2 | `$$q_t^0 = \prod_{s=0}^{t-1} R_s^{-1}, \quad \forall t \geq 1;$$` | In equation (16 . 5 . 1), q 0 t is the Arrow-Debreu price | tagged |  | 699 |

## Section 16.5.1: Constructing the Ramsey plan

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 30 | 16.5.3a | `$$q_t^0 = \beta^t \frac{u_c(t)}{u_c(0)}$$` | Equivalently (Lucas-Stokey form): | tagged |  | 700 |
| 31 | 16.5.3b | `$$(1 - \tau_t^n) w_t = \frac{u_l(t)}{u_c(t)}$$` | Step 1. Let λ be a Lagrange multiplier on the household's budget constraint (16 . 5 . 1). The first-order conditions for | tagged |  | 700 |
| 32 | 16.5.4 | `$$\frac{q_t^0}{q_{t+1}^0} = (1 - \tau_{t+1}^k) r_{t+1} + 1 - \delta$$` | [NEEDS DESCRIPTION] | tagged |  | 700 |
| 33 | 16.5.5 | `$$\sum_{t=0}^{\infty} \beta^t \left[ u_c(t) c_t - u_l(t) n_t \right] - A = 0$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 700 |
| 34 | 16.5.6 | `$$A = A(c_0, n_0, \tau_0^k, b_0) = u_c(0) \left\{ \left[ (1 - \tau_0^k) F_k(0) + 1 - \delta \right] k_0 + b_0 \right\}$$` | With the numeraire q 0 0 = 1, these conditions imply | tagged |  | 700 |
| 35 | 16.5.7 | `$$V(c_t, n_t, \Phi) = u(c_t, 1 - n_t) + \Phi \left[ u_c(t) c_t - u_l(t) n_t \right]$$` | As before, we can derive the arbitrage condition (16 . 2 . 12), which now reads | tagged |  | 700 |
| 36 | 16.5.8 | `$$J = \sum_{t=0}^{\infty} \beta^t \left\{ V(c_t, n_t, \Phi) + \theta_t \left[ F(k_t, n_t) + (1 - \delta) k_t - c_t - g_...$$` | Step 2. Substitute equations (16 . 5 . 3) and r 0 = F k (0) into equation (16 . 5 . 1), so that we can write the househo | tagged |  | 701 |
| 37 | — | `$$c_t\!: \quad V_c(t) = \theta_t, \quad t \geq 1$$` | where A is given by | untagged_plausible |  | 701 |
| 38 | — | `$$n_t\!: \quad V_n(t) = -\theta_t F_n(t), \quad t \geq 1$$` | Step 3 . The Ramsey problem is to choose an allocation to maximize expression (16 . 2 . 1) subject to equation (16 . 5 . | untagged_plausible |  | 701 |
| 39 | — | `$$k_{t+1}\!: \quad \theta_t = \beta \theta_{t+1} \left[ F_k(t+1) + 1 - \delta \right], \quad t \geq 0$$` | Then form the Lagrangian | untagged_plausible |  | 701 |
| 40 | — | `$$n_0\!: \quad V_n(0) = -\theta_0 F_n(0) + \Phi A_n$$` | where { θ t } ∞ t =0 is a sequence of Lagrange multipliers on the sequence of feasibility conditions (16 . 2 . 3). For g | untagged_plausible |  | 701 |
| 41 | 16.5.9a | `$$V_c(t) = \beta V_c(t+1) \left[ F_k(t+1) + 1 - \delta \right], \quad t \geq 1$$` | These conditions become | tagged |  | 702 |
| 42 | 16.5.9b | `$$V_n(t) = -V_c(t) F_n(t), \quad t \geq 1$$` | These conditions become | tagged |  | 702 |
| 43 | 16.5.9c | `$$V_c(0) - \Phi A_c = \beta V_c(1) \left[ F_k(1) + 1 - \delta \right]$$` | [NEEDS DESCRIPTION] | tagged |  | 702 |
| 44 | 16.5.9d | `$$V_n(0) = [\Phi A_n - V_c(0)] F_n(0) + \Phi A_n$$` | [NEEDS DESCRIPTION] | tagged |  | 702 |
| 45 | 16.5.10a | `$$c_t + g_t + k_{t+1} = F(k_t, n_t) + (1 - \delta) k_t, \quad t \geq 0$$` | To these we add equations (16 . 2 . 3) and (16 . 5 . 5), which we repeat here for convenience: | tagged |  | 702 |
| 46 | 16.5.10b | `$$\sum_{t=0}^{\infty} \beta^t \left[ u_c(t) c_t - u_l(t) n_t \right] - A = 0$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 702 |

## Section 16.5.2: Revisiting a zero capital tax

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 47 | 16.5.11 | `$$1 = \beta (\tilde{F}_k + 1 - \delta)$$` | Consider the special case in which there is a T ≥ 0 for which g t = g for all t ≥ T . Assume that there exists a solutio | tagged |  | 703 |
| 48 | 16.5.12 | `$$1 = \beta \left[ (1 - \tau^k) \tilde{F}_k + 1 - \delta \right]$$` | Now because c t is constant in the limit, equation (16 . 5 . 3 a ) implies that ( q 0 t /q 0 t +1 ) → β -1 as t →∞ . The | tagged |  | 703 |

## Section 16.6: Taxation of initial capital

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 49 | 16.6.1 | `$$\frac{\partial J}{\partial \tau_0^k} = \Phi u_c(0) F_k(0) k_0$$` | Thus far, we have set τ k 0 at zero (or some other small fixed number). Now suppose that the government is free to choos | tagged |  | 703 |

## Section 16.7: Nonzero capital tax due to incomplete taxation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 50 | — | `$$p_t^0 = F_z(t)$$` | The new production function F ( k t , n t , z t ) exhibits constant returns to scale in all of its inputs. Profit maximi | untagged_plausible |  | 704 |
| 51 | — | `$$\sum_{t=0}^{\infty} q_t^0 p_t^0 Z$$` | The only change to the household's present-value budget constraint (16 . 5 . 1) is that a stream of revenues is added to | untagged_plausible |  | 704 |
| 52 | 16.7.1 | `$$\sum_{t=0}^{\infty} \beta^t \left[ u_c(t) c_t - u_l(t) n_t - F_z(t) n_t \right] - A = 0$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 704 |
| 53 | 16.7.2 | `$$V(c_t, n_t, k_t, \Phi) = u(c_t, 1 - n_t) + \Phi \left[ u_c(t) c_t - u_l(t) n_t - F_z(t) Z - u_l(t) n_t \right]$$` | where A remains defined by equation (16 . 5 . 6). In step 3 we formulate | tagged |  | 704 |
| 54 | 16.7.3 | `$$\theta_t = \beta V_k(t+1) + \beta \theta_{t+1} \left[ F_k(t+1) + 1 - \delta \right]$$` | Except for these changes of the functions F and V , the Lagrangian of the Ramsey problem is the same as equation (16 . 5 | tagged |  | 705 |
| 55 | 16.7.4 | `$$1 = \beta (F_k + 1 - \delta) + \beta \frac{V_k}{\theta}$$` | Assuming the existence of a steady state, the stationary version of equation (16 . 7 . 3) becomes | tagged |  | 705 |
| 56 | 16.7.5 | `$$\tau^k = -\frac{V_k}{\theta \tilde{F}_k} = \frac{\Phi u_c}{\theta F_k} F_{kz}$$` | Condition (16 . 7 . 4) and the no-arbitrage condition for capital (16 . 5 . 12) imply an optimal value for τ k : | tagged |  | 705 |

## Section 16.8: Astochastic economy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 57 | 16.8.1 | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t(s^t) u \left[ c_t(s^t), l_t(s^t) \right]$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 706 |
| 58 | 16.8.2 | `$$c_t(s^t) + g_t(s_t) + k_{t+1}(s^t) = F \left[ k_t(s^{t-1}), n_t(s^t) \right] + (1 - \delta) k_t(s^{t-1})$$` | The production function has constant returns to scale in labor and capital. Feasibility requires that | tagged |  | 706 |

## Section 16.8.1: Government

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 59 | 16.8.3 | `$$g_t(s_t) = \tau_t^k(s^t) r_t(s^t) k_t(s^{t-1}) + \tau_t^n(s^t) w_t(s^t) n_t(s^t) + \sum_{s_{t+1}} p_t(s_{t+1} \| s^t) ...$$` | Given history s t at time t , the government finances its exogenous purchase g t ( s t ) and any debt obligation by levy | tagged |  | 706 |

## Section 16.8.2: Household

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 60 | 16.8.4 | `$$c_t(s^t) + k_{t+1}(s^t) + \sum_{s_{t+1}} p_t(s_{t+1} \| s^t) b_{t+1}(s_{t+1} \| s^t) = \left[ 1 - \tau_t^k(s^t) \right]...$$` | The representative household chooses { c t ( s t ) , n t ( s t ) , k t +1 ( s t ) , b t +1 ( s t +1 \| s t ) } ∞ t =0 to  | tagged |  | 707 |
| 61 | 16.8.5a | `$$\frac{u_l(t)}{u_c(t)} = \left[ 1 - \tau_t^n(s^t) \right] w_t(s^t)$$` | The first-order conditions for this problem imply | tagged |  | 707 |
| 62 | 16.8.5b | `$$p_t(s_{t+1} \| s^t) = \frac{\pi_{t+1}(s^{t+1})}{\pi_t(s^t)} \frac{u_c(s^{t+1})}{u_c(s^t)}$$` | The first-order conditions for this problem imply | tagged |  | 707 |
| 63 | 16.8.5c | `$$u_c(s^t) = \beta E_t \left\{ u_c(s^{t+1}) \cdot \left[ (1 - \tau_{t+1}^k(s^{t+1})) r_{t+1}(s^{t+1}) + 1 - \delta \rig...$$` | [NEEDS DESCRIPTION] | tagged |  | 707 |
| 64 | — | `$$E_t x_{t+1}(s^{t+1}) = \sum_{s^{t+1} \| s^t} \frac{\pi_{t+1}(s^{t+1})}{\pi_t(s^t)} x_{t+1}(s^{t+1})$$` | where E t is the mathematical expectation conditional on information available at time t , i.e., history s t : | untagged_plausible |  | 707 |
| 65 | 16.8.6 | `$$1 = \sum_{s_{t+1}} p_t(s_{t+1} \| s^t) \left\{ \left[ 1 - \tau_{t+1}^k(s^{t+1}) \right] r_{t+1}(s^{t+1}) + 1 - \delta ...$$` | Corresponding to the no-arbitrage condition (16 . 2 . 12) in the nonstochastic economy, conditions (16 . 8 . 5 b ) and ( | tagged |  | 707 |
| 66 | 16.8.7 | `$$\sum_{t=0}^{\infty} \sum_{s^t} q_t^0(s^t) c_t(s^t) = \sum_{t=0}^{\infty} \sum_{s^t} q_t^0(s^t) \left[ 1 - \tau_t^n(s^...$$` | As before, by repeated substitution of one-period budget constraints, we can obtain the household's present-value budget | tagged |  | 708 |
| 67 | 16.8.8 | `$$q_{t+1}^0(s^{t+1}) = p_t(s_{t+1} \| s^t) q_t^0(s^t) = \beta^{t+1} \pi_{t+1}(s^{t+1}) \frac{u_c(s^{t+1})}{u_c(s^0)}$$` | Equivalently (Lucas-Stokey form): | tagged |  | 708 |
| 68 | 16.8.9 | `$$q_t^0(s^t) = \sum_{s_{t+1}} q_{t+1}^0(s^{t+1}) \cdot \left\{ \left[ 1 - \tau_{t+1}^k(s^{t+1}) \right] r_{t+1}(s^{t+1}...$$` | Alternatively, equilibrium price (16 . 8 . 8) can be computed from the first-order conditions for maximizing expression  | tagged |  | 708 |
| 69 | 16.8.10a | `$$\lim_{t \to \infty} q_t^0(s^t) k_{t+1}(s^t) = 0$$` | In deriving the present-value budget constraint (16 . 8 . 7), we imposed two transversality conditions that specify that | tagged |  | 708 |
| 70 | 16.8.10b | `$$\lim_{t \to \infty} \sum_{s_{t+1}} q_{t+1}^0 \left( \{ s_{t+1}, s^t \} \right) b_{t+1}(s_{t+1} \| s^t) = 0$$` | In deriving the present-value budget constraint (16 . 8 . 7), we imposed two transversality conditions that specify that | tagged |  | 708 |

## Section 16.8.3: Firms

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 71 | 16.8.11a | `$$r_t(s^t) = F_k(s^t)$$` | The static maximization problem of the representative firm remains the same. Thus, in a competitive equilibrium, product | tagged |  | 709 |
| 72 | 16.8.11b | `$$w_t(s^t) = F_n(s^t)$$` | The static maximization problem of the representative firm remains the same. Thus, in a competitive equilibrium, product | tagged |  | 709 |

## Section 16.9: Indeterminacy of debt and capital taxes

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 73 | 16.9.1 | `$$E_s u_c(s^{t+1})\, r_{t+1}(s^{t+1})\, \tau_{t+1}(s^{t+1}) = 0$$` | We can then construct an alternative policy for capital taxes and state-contingent debt, { ˆ τ k t ( s t ) , ˆ b t +1 (  | tagged |  | 709 |
| 74 | 16.9.2a | `$$\hat{\tau}_t^k = \tau_t^k$$` | Chamley-Judd result — zero capital tax in the long run: At steady state, | tagged |  | 709 |
| 75 | 16.9.2b | `$$\hat{\tau}_{t+1}^k(s^{t+1}) = \tau_{t+1}^k(s^{t+1}) + \epsilon_{t+1}(s^{t+1})$$` | [NEEDS DESCRIPTION] | tagged |  | 710 |
| 76 | 16.9.2c | `$$\hat{b}_{t+1}(s_{t+1}\|s^t) = b_{t+1}(s_{t+1}\|s^t) + \epsilon_{t+1}(s^{t+1})\, \tau_{t+1}(s^{t+1})\, k_{t+1}(s^t)$$` | Since there are infinitely many ways of constructing sequences of random variables { /epsilon1 t ( s t ) } that satisfy  | tagged |  | 710 |
| 77 | — | `$$\sum_{s_{t+1}} p_t(s_{t+1}\|s^t)\, \hat{b}_{t+1}(s^t) = \sum_{s_{t+1}} p_t(s_{t+1}\|s^t)\, b_{t+1}(s_{t+1}\|s^t)$$` | After invoking the equilibrium expression for prices (16 . 8 . 5 b ), we can solve for the constant ¯ b t +1 ( s t ) | untagged_plausible |  | 710 |
| 78 | 16.9.3 | `$$\hat{b}_{t+1}(s^t) = \frac{E_s u_c(s^{t+1})\, b_{t+1}(s_{t+1}\|s^t)}{E_s u_c(s^{t+1})}$$` | The change in capital taxes needed to offset this shift to risk-free bonds is then implied by equation (16 . 9 . 2 c ): | tagged |  | 710 |
| 79 | 16.9.4 | `$$\epsilon_{t+1}(s^{t+1}) = \frac{b_{t+1}(s^t) - b_{t+1}(s_{t+1}\|s^t)}{\tau_{t+1}(s^{t+1})\, k_{t+1}(s^t)}$$` | Next, we examine a policy where the capital tax is not contingent on the realization of the current state but is already | tagged |  | 711 |
| 80 | — | `$$E_t \left\{ u_c(s^{t+1}) \left[ \left(1 - \hat{\tau}_{t+1}^k(s^t)\right) r_{t+1}(s^{t+1}) + 1 - \delta \right] \right\}$$` | Thus, the alternative policy in equations (16 . 9 . 2) with capital taxes known one period in advance is accomplished by | untagged_suspect |  | 711 |
| 81 | — | `$$= E_t \left\{ u_c(s^{t+1}) \left[ \left(1 - \tau_{t+1}^k(s^{t+1})\right) r_{t+1}(s^{t+1}) + 1 - \delta \right] \right\}$$` | Thus, the alternative policy in equations (16 . 9 . 2) with capital taxes known one period in advance is accomplished by | untagged_plausible |  | 711 |

## Section 16.10: ARamsey plan under uncertainty

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 82 | 16.9.5 | `$$\hat{\tau}_{t+1}^k(s^t) = \frac{E_t u_c(s^{t+1})\, \tau_{t+1}^k(s^{t+1})\, r_{t+1}(s^{t+1})}{E_t u_c(s^{t+1})\, r_{t+...$$` | Step 1, in which we use private first-order conditions to solve for prices and taxes in terms of the allocation, has alr | tagged |  | 711 |
| 83 | — | `$$\epsilon_{t+1}(s^{t+1}) = \tau_{t+1}^k(s^{t+1}) - \hat{\tau}_{t+1}^k(s^{t+1})$$` | where A is still given by equation (16 . 5 . 6). Proceeding to step 3, we define | untagged_plausible |  | 712 |
| 84 | 16.10.1 | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t(s^t) \left[ u_c(s^t)\, c_t(s^t) - u_n(s^t)\, n_t(s^t) \right] - A = 0$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 712 |
| 85 | 16.10.2 | `$$V\left[c_t(s^t),\, n_t(s^t),\, \Phi\right] \equiv u\left[c_t(s^t),\, 1 - n_t(s^t)\right] + \Phi\left[u_c(s^t)\, c_t(s...$$` | where Φ is a Lagrange multiplier on equation (16 . 10 . 1). Then form the Lagrangian | tagged |  | 712 |
| 86 | 16.10.3 | `$$J = \sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t(s^t) \left\{ V[c_t(s^t), n_t(s^t), \Phi] + \theta_t(s^t) \left[ F\bi...$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 712 |

## Section 16.11: Ex ante capital tax varies around zero

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 87 | 16.10.4a | `$$c_t(s^t):\quad V_c(s^t) = \theta_t(s^t), \qquad t \geq 1;$$` | Because of the indeterminacy of state-contingent government debt and capital taxes, it is not possible uniquely to chara | tagged |  | 713 |
| 88 | 16.10.4b | `$$n_t(s^t):\quad V_n(s^t) = -\theta_t(s^t)\, F_n(s^t), \qquad t \geq 1;$$` | 6 An upper bound on the capital stock can be constructed as follows: | tagged |  | 713 |
| 89 | — | `$$u(c, \ell) = \frac{c^{1-\sigma}}{1 - \sigma} + \nu(\ell)$$` | A sketch of the proof is provided in the next subsection. Let us just add here that the two possibilities with respect t | untagged_plausible |  | 714 |

## Section 16.11.1: Sketch of the proof of Proposition 2

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 90 | — | `$$\sum_{s_{t+1}} p_t(s_{t+1}\|s^t)\, \hat{\tau}_{t+1}^k(s^{t+1})\, r_{t+1}(s^{t+1}) \geq\,(\leq)\; 0$$` | Note from equation (16 . 11 . 1) that ¯ τ k t +1 ( s t ) ≥ ( ≤ ) 0 if and only if | untagged_plausible |  | 715 |
| 91 | — | `$$1 \leq\,(\geq)\; \sum_{s_{t+1}} p_t(s_{t+1}\|s^t) \left[ r_{t+1}(s^{t+1}) + 1 - \delta \right]$$` | which, together with equation (16 . 8 . 6), implies | untagged_plausible |  | 715 |
| 92 | 16.11.2 | `$$u_c(s^t) \leq\,(\geq)\; \beta E_s u_c(s^{t+1}) \left[ F_k(s^{t+1}) + 1 - \delta \right]$$` | Substituting equations (16 . 8 . 5 b ) and (16 . 8 . 11 a ) into this expression yields | tagged |  | 715 |
| 93 | 16.11.3 | `$$H(s^t) \equiv \frac{V_c(s^t)}{u_c(s^t)}$$` | Define if and only if ¯ τ k t +1 ( s t ) ≥ ( ≤ ) 0. | tagged |  | 715 |
| 94 | 16.11.4 | `$$u_c(s^t)\, H(s^t) = \beta E_s u_c(s^{t+1})\, H(s^{t+1}) \left[ F_k(s^{t+1}) + 1 - \delta \right]$$` | Using equation (16 . 10 . 4 a ), we have | tagged |  | 715 |
| 95 | 16.11.5 | `$$H(s^t) \geq\,(\leq)\; \frac{E_s u_c(s^{t+1})\, H(s^{t+1})}{E_s u_c(s^{t+1})}$$` | By formulas (16 . 11 . 2) and (16 . 11 . 4), ¯ τ k t +1 ( s t ) ≥ ( ≤ ) 0 if and only if | tagged |  | 715 |
| 96 | 16.11.6 | `$$H(s,k) \geq\,(\leq)\; \frac{\sum_{s'} \pi(s'\|s)\, \omega(s', k'(s,k))\, H(s', k'(s,k))}{\sum_{s'} \pi(s'\|s)\, \omega(...$$` | Since a stationary Ramsey equilibrium has time-invariant allocation rules c ( s, k ), n ( s, k ), and k ′ ( s, k ), it f | tagged |  | 715 |
| 97 | 16.11.7a | `$$P^{\infty}\left[ H(s,k) \geq H^{-} \right] = 1$$` | Under some regularity conditions, H ( s, k ) attains a minimum H -and a maximum H + in the stationary equilibrium. That  | tagged |  | 716 |
| 98 | 16.11.7b | `$$P^{\infty}\left[ H(s,k) \leq H^{+} \right] = 1$$` | where H -= H ( s -, k -) and H + = H ( s + , k + ). We will now show that if | tagged |  | 716 |
| 99 | 16.11.8a | `$$P^{\infty}\left[ H(s,k) \geq \Gamma H(s,k) \right] = 1$$` | where H -= H ( s -, k -) and H + = H ( s + , k + ). We will now show that if | tagged |  | 716 |
| 100 | 16.11.8b | `$$P^{\infty}\left[ H(s,k) \leq \Gamma H(s,k) \right] = 1$$` | then there must exist a constant H ∗ such that | tagged |  | 716 |

## Section 16.12: Astochastic economy without capital

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 101 | 16.12.1 | `$$c_t(s^t) + g_t(s_t) = n_t(s^t)$$` | To gain some insight into optimal tax policies, we consider several examples of stochastic processes of government expen | tagged |  | 717 |
| 102 | 16.12.2 | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t(s^t) \left[ u_c(s^t)\, c_t(s^t) - u_n(s^t)\, n_t(s^t) \right] - u_c(s^0)...$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 717 |
| 103 | 16.12.3a | `$$c_t(s^t):\quad (1+\Phi)\, u_c(s^t) + \Phi\left[ u_{cc}(s^t)\, c_t(s^t) - u_{nc}(s^t)\, n_t(s^t) \right] - \theta_t(s^...$$` | [NEEDS DESCRIPTION] | tagged |  | 718 |
| 104 | 16.12.3b | `$$n_t(s^t):\quad -(1+\Phi)\, u_n(s^t) - \Phi\left[ u_{cn}(s^t)\, c_t(s^t) - u_{nn}(s^t)\, n_t(s^t) \right] + \theta_t(s...$$` | [NEEDS DESCRIPTION] | tagged |  | 718 |
| 105 | 16.12.3c | `$$c_0(s^0):\quad (1+\Phi)\, u_c(s^0) + \Phi\left[ u_{cc}(s^0)\, c_0(s^0) - u_{nc}(s^0)\, n_0(s^0) \right] - \theta_0(s^...$$` | [NEEDS DESCRIPTION] | tagged |  | 718 |
| 106 | 16.12.3d | `$$n_0(s^0):\quad -(1+\Phi)\, u_n(s^0) - \Phi\left[ u_{cn}(s^0)\, c_0(s^0) - u_{nn}(s^0)\, n_0(s^0) \right] + \theta_0(s...$$` | [NEEDS DESCRIPTION] | tagged |  | 718 |
| 107 | — | `$$(1+\Phi)\, u_c(c,1-c-g) + \Phi\left[ c\, u_{cc}(c,1-c-g) - (c+g)\, u_{nc}(c,1-c-g) \right] - \Phi\, u_{cc}(c,1-c-g)\,...$$` | [NEEDS DESCRIPTION] | untagged_suspect |  | 718 |
| 108 | 16.12.4 | `$$= (1+\Phi)\, u_n(c,1-c-g) + \Phi\left[ c\, u_{cn}(c,1-c-g) - (c+g)\, u_{nn}(c,1-c-g) \right] - \Phi\, u_{cn}(c,1-c-g)...$$` | To uncover an important property of the optimal allocation for t ≥ 1, it is instructive to use first-order conditions (1 | tagged |  | 718 |
| 109 | 16.12.5 | `$$(1+\Phi)\, u_c(c_0,1-c_0-g_0) + \Phi\left[ c_0\, u_{cc}(c_0,1-c_0-g_0) - (c_0+g_0)\, u_{nc}(c_0,1-c_0-g_0) \right] - ...$$` | the elimination of multiplier θ 0 ( s 0 ) and invokation of resource constraint yields an expression analogous to (16 .  | tagged |  | 719 |
| 110 | 16.12.6 | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t(s^t) \left[ \tau_t^n(s^t)\, n_t(s^t) - g_t(s_t) \right] - u_c(s^0)\, b_0...$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 719 |
| 111 | 16.12.7a | `$$(1+\Phi) \left[ c_t(s^t)\, u_c(s^t) - n_t(s^t)\, u_n(s^t) \right] + \Phi \left\{ \left[ c_t(s^t) \right]^2 u_{cc}(s^t...$$` | Then multiplying equation (16 . 12 . 3 a ) by c t ( s t ) and equation (16 . 12 . 3 b ) by n t ( s t ) and summing, we f | tagged |  | 719 |
| 112 | 16.12.7b | `$$(1+\Phi) \left\{ \left[ c_0(s^0) - b_0 \right] u_c(s^0) - n_0(s^0)\, u_n(s^0) \right\} + \Phi \left\{ \left[ c_0(s^0)...$$` | Similarly, multiplying equation (16 . 12 . 3 c ) by [ c 0 ( s 0 ) -b 0 ] and equations (16 . 12 . 3 d ) by n 0 ( s 0 ) a | tagged |  | 719 |
| 113 | — | `$$(1+\Phi) \left( \sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t(s^t) \left[ c_t(s^t)\, u_c(s^t) - n_t(s^t)\, u_n(s^t) \r...$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | untagged_plausible |  | 720 |
| 114 | — | `$$+ \Phi Q - \sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t(s^t)\, \theta_t(s^t) \left[ c_t(s^t) - n_t(s^t) \right] + \th...$$` | where Q is the sum of negative (quadratic) terms. Using equations (16 . 12 . 2) and (16 . 12 . 1), we arrive at | untagged_plausible |  | 720 |
| 115 | 16.12.8 | `$$\Phi Q - \sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t(s^t)\, \theta_t(s^t)\, g_t(s_t) + \theta_0(s^0)\, b_0 = 0$$` | We can use equation (16 . 12 . 8) to increase our understanding of the Lagrange multiplier Φ on the household's present  | tagged |  | 720 |
| 116 | 16.12.9 | `$$u_c(s^t) = u_n(s^t) = \theta_t(s^t), \qquad t \geq 0;$$` | 8 To see that the quadratic term in equation (16 . 12 . 7 a ) is negative, complete the square by adding and subtracting | tagged |  | 720 |
| 117 | — | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t(s^t)\, u_c(s^t)\, g_t(s_t) + u_c(s^0)\, b_0 = 0$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | untagged_plausible |  | 721 |
| 118 | — | `$$\sum_{t=0}^{\infty} \sum_{s^t} q_t^0(s^t)\, g_t(s_t) = -b_0$$` | Dividing this expression by u c ( s 0 ) and using equation (16 . 8 . 8), we find that | untagged_plausible |  | 721 |

## Section 16.12.1: Computational strategy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 119 | 16.12.10a | `$$1 - \tau_t^n(s^t) = \frac{u_n(s^t)}{u_c(s^t)}$$` | After computing a Ramsey allocation, we can recover the flat tax rate on labor from and implied one-period Arrow securit | tagged |  | 722 |
| 120 | 16.12.10b | `$$p_t(s_{t+1}\|s^t) = \beta\, \pi_{t+1}(s_{t+1}\|s^t)\, \frac{u_c(s^{t+1})}{u_c(s^t)}$$` | Incomplete markets (AMSS) — additional implementability conditions for each $t, s^t$: | tagged |  | 722 |

## Section 16.12.2: More specialized computations

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 121 | 16.12.11 | `$$u_c(s^t) \left[ n_t(s^t) - g_t(s_t) \right] + \beta \sum_{s_{t+1}} \Pi(s_{t+1}\|s_t)\, u_c(s^{t+1})\, b_{t+1}(s_{t+1}\|...$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 722 |
| 122 | 16.12.12 | `$$u_c(s)\left(n(s) - g(s)\right) - u_n(s)\, n(s) + \beta \sum_{s'} \Pi(s'\|s)\, x'(s') = x(s)$$` | of a Markov state s t , that means that we can express the allocation as c ( s ) and n ( s ). Moreover, as we will learn | tagged |  | 723 |
| 123 | 16.12.13 | `$$\vec{u}_c (\tilde{n} - \tilde{g}) - \tilde{u}_n \tilde{n} + \beta \Pi \vec{x} = \vec{x}$$` | Equation (16 . 12 . 12) is easy to solve for x ( s ) for s = 1 , . . . , S . If we let /vector n,/vector g, /vector x de | tagged |  | 723 |
| 124 | 16.12.14 | `$$\vec{x} = (I - \beta \Pi)^{-1} \left[ \vec{u}_c (\tilde{n} - \tilde{g}) - \tilde{u}_n \tilde{n} \right]$$` | This is a system of S linear equations in the S × 1 vector x , whose solution is | tagged |  | 723 |
| 125 | 16.12.15 | `$$\vec{b} = \frac{\vec{x}}{\vec{u}_c}$$` | After solving (16 . 12 . 14) for /vector x , we can find b ( s t \| s t -1 ) in Markov state s t = s from b ( s ) = x ( s | tagged |  | 723 |
| 126 | 16.12.16 | `$$u_c(s_0)\, b_0 = u_c(s_0)\left(n_0 - g_0\right) - u_n(s_0)\, n_0 + \beta \sum_{a=1}^{S} \Pi(s\|s_0)\, x(s)$$` | 3. Find a Φ that satisfies | tagged |  | 724 |

## Section 16.13.2: Example 2: g t = 0 for t = T and nonstochastic g T &gt; 0

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 127 | — | `$$0 < \hat{c} - \frac{u_n}{u_c}\, \hat{n} = \hat{c} - (1-\tau^n)\, \hat{n} = \tau^n \hat{n}$$` | Setting g = 0 in expression (16 . 12 . 4), the optimal allocation ( c t , n t ) = (ˆ c, ˆ n ) is the same for all t = T  | untagged_plausible |  | 725 |

## Section 16.13.4: Time 0 is special with b 0 = 0

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 128 | 16.13.1a | `$$(1+\Phi)\frac{1}{c} - \Phi\frac{\kappa}{c^2} = (1+\Phi)\kappa \implies \frac{\hat{c}}{c} = (1+\Phi)\kappa$$` | Given b 0 = 0 and the assumed preference specification, expressions (16 . 12 . 4) and (16 . 12 . 5) become: | tagged |  | 727 |
| 129 | 16.13.1b | `$$\frac{1}{c} + \Phi\frac{\kappa}{c^2}\, b_c = (1+\Phi)\kappa$$` | Given b 0 = 0 and the assumed preference specification, expressions (16 . 12 . 4) and (16 . 12 . 5) become: | tagged |  | 727 |
| 130 | — | `$$p_0 = \beta\, \frac{u_c(\hat{c},\hat{n})}{u_c(c_0, n_0)} \geq \beta = p$$` | Consider first the case with initial government debt b 0 &gt; 0, why does the Ramsey plan depart from the policy of perf | untagged_plausible |  | 728 |

## Section 16.14: Lessons for optimal debt policy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 131 | 16.14.1 | `$$b_t(s_t\|s^{t-1}) = \tau_t^n(s^t)\, n_t(s^t) - g_t(s_t) + \sum_{j=t}^{\infty} \sum_{s^{t+1}} \beta^j \pi_{t+1}(s^{t+1}...$$` | Incomplete markets (AMSS) — additional implementability conditions for each $t, s^t$: | tagged |  | 730 |
| 132 | 16.14.2 | `$$b_t\left(s^{t-1}\right) + \sum_n p_{n,t-1}\left(s_n\|s^{t-1}\right) b_n\left(s_n\|s^{t-1}\right) = \sum_n p_{n,t-1}\lef...$$` | Finally, we take a look at the value of contingent government debt in our earlier model with physical capital. Here we c | tagged |  | 731 |
| 133 | 16.14.3 | `$$\sum_{j=0}^{\infty} \sum_{s^{t+j}\|s^t} \beta^j \frac{u_c\left(s^{t+j}\right)}{u_c\left(s^t\right)} \left[c_j\left(s^{...$$` | Incomplete markets (AMSS) — additional implementability conditions for each $t, s^t$: | tagged |  | 731 |

## Section 16.15: Taxation without state-contingent debt

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 134 | 16.15.1 | `$$b_t\left(s^{t-1}\right) = \tau_t^n\left(s^t\right) n_t\left(s^t\right) - g_t\left(s_t\right) - T_t\left(s^t\right) + ...$$` | Returning to Lucas and Stokey's (1983) model without physical capital, we follow Aiyagari, Marcet, Sargent, and Sepp¨ al | tagged |  | 733 |
| 135 | 16.15.2 | `$$\frac{u_\ell\left(s^t\right)}{u_c\left(s^t\right)} = 1 - \tau_t^n\left(s^t\right)$$` | We proceed to eliminate taxes and prices so that we can express government budget sets solely in terms of allocations an | tagged |  | 733 |
| 136 | 16.15.3 | `$$\frac{1}{R_t\left(s^t\right)} = \sum_{s_{t+1}} \beta \pi_{t+1}\left(s^{t+1}\|s^t\right) \frac{u_c\left(s^{t+1}\right)}...$$` | Incomplete markets (AMSS) — additional implementability conditions for each $t, s^t$: | tagged |  | 734 |
| 137 | 16.15.4 | `$$\left[1 - \frac{u_\ell\left(s^t\right)}{u_c\left(s^t\right)}\right] \left[c_t\left(s^t\right) + g_t\left(s_t\right)\r...$$` | We substitute resource constraint (16 . 12 . 1) into the the net-of-interest government surplus, τ n t ( s t ) n t ( s t | tagged |  | 734 |
| 138 | 16.15.5 | `$$b_t\left(s^{t-1}\right) = z\left(s^t\right) + b_{t+1}\left(s^t\right) \sum_{s_{t+1}} \beta \pi_{t+1}\left(s^{t+1}\|s^t...$$` | Incomplete markets (AMSS) — additional implementability conditions for each $t, s^t$: | tagged |  | 734 |
| 139 | — | `$$b_t\left(s^{t-1}\right) = z\left(s^t\right) + \sum_{s_{t+1}} \beta \pi_{t+1}\left(s^{t+1}\|s^t\right) \frac{u_c\left(s...$$` | Incomplete markets (AMSS) — additional implementability conditions for each $t, s^t$: | untagged_plausible |  | 734 |
| 140 | 16.15.6 | `$$b_t\left(s^{t-1}\right) = \sum_{j=0}^{\infty} \sum_{s^{t+j}\|s^t} \beta^j \pi_{t+j}\left(s^{t+j}\|s^t\right) \frac{u_c\...$$` | Incomplete markets (AMSS) — additional implementability conditions for each $t, s^t$: | tagged |  | 734 |
| 141 | 16.15.7 | `$$b_0\left(s^{-1}\right) = E_0 \sum_{j=0}^{\infty} \beta^j \frac{u_c\left(s^j\right)}{u_c\left(s^0\right)} z\left(s^j\r...$$` | Incomplete markets (AMSS) — additional implementability conditions for each $t, s^t$: | tagged |  | 735 |
| 142 | 16.15.8 | `$$b_t\left(s^{t-1}\right) = E_t \sum_{j=0}^{\infty} \beta^j \frac{u_c\left(s^{t+j}\right)}{u_c\left(s^t\right)} z\left(...$$` | Incomplete markets (AMSS) — additional implementability conditions for each $t, s^t$: | tagged |  | 735 |
| 143 | — | `$$\max_{\{c_t(s^t), n_t(s^t)\}} E_0 \sum_{t=0}^{\infty} \beta^t u\left(c_t\left(s^t\right), 1 - c_t\left(s^t\right) - g...$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | untagged_plausible |  | 735 |
| 144 | 16.15.9a | `$$E_0 \sum_{t=0}^{\infty} \beta^t \frac{u_c\left(s^t\right)}{u_c\left(s^0\right)} z\left(s^t\right) \geq b_0\left(s^{-1...$$` | Equivalently (Lucas-Stokey form): | tagged |  | 735 |
| 145 | — | `$$\gamma_0\left(s^t\right) \;\geq\; (\leq)\; 0 \quad \text{if the constraint is binding in the direction}$$` | To form a Lagrangian for the Ramsey problem, we let γ 0 ( s 0 ) be a nonnegative Lagrange multiplier on constraint (16 . | untagged_plausible |  | 736 |
| 146 | — | `$$E_t \sum_{j=0}^{\infty} \beta^j \frac{u_c\left(s^{t+j}\right)}{u_c\left(s^t\right)} z\left(s^{t+j}\right) \;\geq\; (\...$$` | Incomplete markets (AMSS) — additional implementability conditions for each $t, s^t$: | untagged_plausible |  | 736 |
| 147 | 16.15.10a | `$$J = E_0 \sum_{t=0}^{\infty} \beta^t \left\{ u\left(c_t\left(s^t\right), 1 - c_t\left(s^t\right) - g_t\left(s_t\right)...$$` | Incomplete markets (AMSS) — additional implementability conditions for each $t, s^t$: | tagged |  | 736 |
| 148 | 16.15.10b | `$$\Psi_t\left(s^t\right) = \Psi_{t-1}\left(s^{t-1}\right) + \gamma_t\left(s^t\right)$$` | where the second equality invokes the law of iterated expectations, Abel's summation formula | tagged |  | 737 |
| 149 | 16.15.11a | `$$u_c\left(s^t\right) - u_\ell\left(s^t\right) + \Psi_t\left(s^t\right) \left\{\left[u_{cc}\left(s^t\right) - u_{c\ell}...$$` | and Ψ -1 ( s -1 ) = 0. First-order conditions with respect to c t ( s t ) can be expressed as | tagged |  | 737 |
| 150 | 16.15.11b | `$$E_t\left[\gamma_{t+1}\left(s^{t+1}\right) u_c\left(s^{t+1}\right)\right] = 0$$` | and with respect to b t +1 ( s t ) as | tagged |  | 737 |

## Section 16.15.2: Stochastic { g t } but special preferences

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 151 | — | `$$E_t\left\{\left[\Psi_{t+1}\left(s^{t+1}\right) - \Psi_t\left(s^t\right)\right] u_c\left(s^{t+1}\right)\right\} = 0$$` | which can be rewritten as | untagged_plausible |  | 739 |
| 152 | 16.15.12 | `$$\Psi_t\left(s^t\right) = E_t\left\{\Psi_{t+1}\left(s^{t+1}\right) \frac{E_t u_c\left(s^{t+1}\right)}{E_t u_c\left(s^{...$$` | which can be rewritten as | tagged |  | 739 |
| 153 | — | `$$\Psi_t\left(s^t\right) = E_t \Psi_{t+1}\left(s^{t+1}\right)$$` | Aiyagari et al. (2002) present a convergence result for a special class of utility functions that make the covariance te | untagged_plausible |  | 739 |

## Section 16.15.3: Example 3 revisited: g t = 0 for t = T , and g T is stochastic

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 154 | — | `$$u\left(c_t\left(s^t\right), \ell_t\left(s^t\right)\right) = c_t\left(s^t\right) + H\left(\ell_t\left(s^t\right)\right)$$` | To illustrate differences in optimal tax policies between economies with and without state-contingent government debt, w | untagged_plausible |  | 741 |
| 155 | — | `$$u_c\left(s^t\right) - u_\ell\left(s^t\right) + \Psi_t\left(s^t\right) u_c\left(s^t\right) z_c\left(s^t\right) = 0$$` | where H /lscript &gt; 0, H /lscript/lscript &lt; 0 and H /lscript/lscript/lscript &gt; 0. We assume that H /lscript (0)  | untagged_plausible |  | 741 |
| 156 | 16.15.13 | `$$\left[1 + \Psi_t\left(s^t\right)\right] \left\{1 - H_\ell\left(1 - c_t\left(s^t\right) - g_t\left(s_t\right)\right)\r...$$` | which for our quasi-linear preference specification becomes | tagged |  | 741 |
| 157 | 16.15.9b | `$$E_0 \sum_{t=0}^{\infty} \beta^t \frac{u_c\left(s^t\right)}{u_c\left(s^0\right)} z\left(s^t\right) \geq b_0\left(s^{-1...$$` | Equivalently (Lucas-Stokey form): | tagged |  | 741 |
| 158 | 16.15.14 | `$$\left[1 + \Psi_0\right] \left\{1 - H_\ell\left(1 - c_0\right)\right\} = -\Psi_0 H_{\ell\ell}\left(1 - c_0\right) c_0$$` | As in our analysis of this example when there are complete state-contingent debt markets, we assume that g T = g &gt; 0  | tagged |  | 742 |
| 159 | 16.15.15 | `$$\left[1 + \Psi_0 + \gamma_T\right] \left\{1 - H_\ell\left(1 - c_t - \delta\right)\right\} = \left[-\Psi_0 + \gamma_T\...$$` | In period T , there are two possible values of g T , and hence the stochastic multiplier γ T ( s T ) can take two possib | tagged |  | 742 |

## Section 16.16.1: Setup and main ideas

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 160 | 16.16.1 | `$$c_{1t}\left(s^t\right) + c_{2t}\left(s^t\right) + g_t\left(s_t\right) = n_t\left(s^t\right)$$` | The production technology is as in (16 . 12 . 1) except that there are now two distinct goods being produced; a 'cash go | tagged |  | 746 |
| 161 | 16.16.2 | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t\left(s^t\right) = u\left[c_{1t}\left(s^t\right), c_{2t}\left(s^t\right),...$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 746 |
| 162 | — | `$$\lim_{s_t \to 0} u_j\left(s^t\right) = \lim_{s_t \to \infty} u_j\left(s^t\right) = +\infty$$` | where u is increasing, strictly concave, and twice continuously differentiable in all of its arguments. Moreover, the ut | untagged_plausible |  | 746 |
| 163 | 16.16.3 | `$$M_{t+1}\left(s^t\right) + B_{t+1}\left(s^t\right) / R_t\left(s^t\right) = B_t\left(s^{t-1}\right) + M_t\left(s^{t-1}\...$$` | The household's budget constraint in the securities market is | tagged |  | 746 |
| 164 | 16.16.4 | `$$P_t\left(s^t\right) c_{1t}\left(s^t\right) \leq M_{t+1}\left(s^t\right)$$` | where P is the nominal price of goods. The left side of (16 . 16 . 3) is the nominal value of assets held at the end of  | tagged |  | 747 |
| 165 | 16.16.5a | `$$c_{1t}\left(s^t\right):\; \beta^t \pi_t\left(s^t\right) u_1\left(s^t\right) = P_t\left(s^t\right) \left[\mu_t\left(s^...$$` | where P is the nominal price of goods. The left side of (16 . 16 . 3) is the nominal value of assets held at the end of  | tagged |  | 747 |
| 166 | 16.16.5b | `$$c_{2t}\left(s^t\right):\; \beta^t \pi_t\left(s^t\right) u_2\left(s^t\right) = P_t\left(s^t\right) \sum_{s_{t+1}} \lam...$$` | Let λ t ( s t ) and µ t ( s t ) be the Lagrange multipliers on constraints (16 . 16 . 3) and (16 . 16 . 4), respectively | tagged |  | 747 |
| 167 | 16.16.5c | `$$n_t\left(s^t\right):\; \beta^t \pi_t\left(s^t\right) u_3\left(s^t\right) = P_t\left(s^t\right) \left[1 - \tau_t^n\lef...$$` | Let λ t ( s t ) and µ t ( s t ) be the Lagrange multipliers on constraints (16 . 16 . 3) and (16 . 16 . 4), respectively | tagged |  | 747 |
| 168 | 16.16.5d | `$$M_{t+1}\left(s^t\right):\; \lambda_t\left(s^t\right) = \mu_t\left(s^t\right) + \sum_{s_{t+1}} \lambda_{t+1}\left(s^{t...$$` | [NEEDS DESCRIPTION] | tagged |  | 747 |
| 169 | 16.16.5e | `$$B_{t+1}\left(s^t\right):\; \lambda_t\left(s^t\right) / R_t\left(s^t\right) = \sum_{s_{t+1}} \lambda_{t+1}\left(s^{t+1...$$` | [NEEDS DESCRIPTION] | tagged |  | 747 |
| 170 | 16.16.6a | `$$\beta^t \pi_t\left(s^t\right) u_1\left(s^t\right) = P_t\left(s^t\right) \lambda_t\left(s^t\right)$$` | After substituting (16 . 16 . 5 d ) into (16 . 16 . 5 a ), (16 . 16 . 5 e ) into (16 . 16 . 5 b ), and (16 . 16 . 5 e )  | tagged |  | 747 |
| 171 | 16.16.6b | `$$\beta^t \pi_t\left(s^t\right) u_2\left(s^t\right) = P_t\left(s^t\right) \lambda_t\left(s^t\right) / R_t\left(s^t\right)$$` | By (16 . 16 . 6), marginal rates of substitution between goods and leisure satisfy | tagged |  | 747 |
| 172 | 16.16.6c | `$$\beta^t \pi_t\left(s^t\right) u_3\left(s^t\right) = P_t\left(s^t\right) \left[1 - \tau_t^n\left(s^t\right)\right] \la...$$` | Hence, the marginal rate of substitution between the cash and credit good equals the nominal interest rate, | tagged |  | 747 |
| 173 | — | `$$\frac{u_1\left(s^t\right)}{R_t\left(s^t\right) u_2\left(s^t\right)} = \frac{u_2\left(s^t\right)}{u_3\left(s^t\right)}...$$` | Another expression for the nominal interest rate is obtained by solving for λ t ( s t ) from (16 . 16 . 6 a ) and a corr | untagged_plausible |  | 748 |
| 174 | — | `$$\frac{u_1\left(s^t\right)}{u_2\left(s^t\right)} = R_t\left(s^t\right)$$` | In an equilibrium, the nominal interest rate must satisfy R t ( s t ) ≥ 1 because otherwise, households could make infin | untagged_plausible |  | 748 |
| 175 | 16.16.7 | `$$R_t\left(s^t\right) = \frac{u_2\left(s^t\right) / P_t\left(s^t\right)}{\beta \sum_{s_{t+1}} \pi_{t+1}\left(s^{t+1}\|s^...$$` | To ensure that the Ramsey problem is nontrivial in this environment, we follow Chari et al. (1996) and assume that house | tagged |  | 748 |
| 176 | 16.16.10 | `$$B_{t+1}\left(s^t\right) = \sum_{j=0}^{\infty} \left(\prod_{i=1}^{j} R_t\left(s^{t+i}\right)\right) p_t\left(s^t\right...$$` | way back to time 0 when (16 . 16 . 9) applies, we arrive at the following expression for how nominal, state-noncontingen | tagged |  | 749 |

## Section 16.16.2: Optimal taxation in a nonmonetary economy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 177 | 16.16.11 | `$$\sum_{s_{t+1}} q_{t+1}\left(s_{t+1}, s^t\right) b_{t+1}\left(s_{t+1}\|s^t\right) = b_t\left(s_t\|s^{t-1}\right) + g_t\l...$$` | To have a complete set of tax instruments in the nonmonetary economy, we introduce a value-added tax on good 1, τ c 1 t  | tagged |  | 750 |
| 178 | 16.16.12 | `$$\sum_{t=0}^{\infty} \sum_{s^t} q_t^0\left(s^t\right) \left\{\left[1 + \tau_t^1\left(s^t\right)\right] c_{1t}\left(s^t...$$` | The representative household maximizes expression (16 . 16 . 2) subject to its present-value budget constraint: | tagged |  | 750 |
| 179 | 16.16.13a | `$$q_t^0\left(s^t\right) = \beta^t \pi_t\left(s^t\right) \frac{u_2\left(s^t\right)}{u_2\left(s^0\right)}$$` | The first-order conditions for this problem imply | tagged |  | 750 |
| 180 | 16.16.13b | `$$1 + \tau_t^1\left(s^t\right) = \frac{u_1\left(s^t\right)}{u_2\left(s^t\right)}$$` | [NEEDS DESCRIPTION] | tagged |  | 751 |
| 181 | 16.16.13c | `$$1 - \tau_t^n\left(s^t\right) = \frac{u_3\left(s^t\right)}{u_2\left(s^t\right)}$$` | After using these expressions to eliminate prices and taxes from the household's present-value budget constraint (16 . 1 | tagged |  | 751 |
| 182 | 16.16.14 | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t\left(s^t\right) \left[u_1\left(s^t\right) c_{1t}\left(s^t\right) + u_2\l...$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 751 |
| 183 | 16.16.15 | `$$(1 + \Phi) u_i\left(s^t\right) + \Phi \left[\sum_{j=1}^{3} u_{ij}\left(s^t\right) c_{jt}\left(s^t\right) - u_{i3}\lef...$$` | The first-order conditions of the Ramsey problem with respect to consumption goods c it ( s t ), i = 1 , 2, are | tagged |  | 751 |
| 184 | 16.16.16 | `$$(1 + \Phi) + \Phi \left[\sum_{j=1}^{3} \frac{u_{ij}\left(s^t\right)}{u_i\left(s^t\right)} c_{jt}\left(s^t\right) - \f...$$` | The first-order conditions of the Ramsey problem with respect to consumption goods c it ( s t ), i = 1 , 2, are | tagged |  | 751 |
| 185 | — | `$$\sum_{j=1}^{3} \frac{u_{i1}\left(s^t\right)}{u_i\left(s^t\right)} \frac{c_{1t}\left(s^t\right)}{u_i\left(s^t\right)} ...$$` | u 1 [ κc 1 t ( s t ) , κc 2 t ( s t ) , n t ( s t )] u 2 [ κc 1 t ( s t ) , κc 2 t ( s t ) , n t ( s t )] = u 1 [ c 1 t  | untagged_plausible |  | 751 |
| 186 | 16.16.17 | `$$b_t\left(s_t\|s^{t-1}\right) = \tau_t^n\left(s^t\right) n_t\left(s^t\right) - g_t\left(s_t\right) + \sum_{s_{t+1}} q_{...$$` | Incomplete markets (AMSS) — additional implementability conditions for each $t, s^t$: | tagged |  | 752 |

## Section 16.16.3: Optimal policy in a corresponding monetary economy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 187 | 16.16.18 | `$$P_t\left(s^t\right) = \left\{P_{t-1}\left(s^{t-1}\right) \left[g_{t-1}\left(s_{t-1}\right) - \tau_{t-1}^n\left(s^{t-1...$$` | At the beginning of any period t &gt; 0 and history s t , given outstanding nominal assets { M t ( s t -1 ) , B t ( s t  | tagged |  | 752 |
| 188 | 16.16.19 | `$$M_{t+1}\left(s^t\right) = P_t\left(s^t\right) c_{1t}\left(s^t\right)$$` | which is evidently a function of the beginning-of-period indebtedness of the corresponding nonmonetary economy, b t ( s  | tagged |  | 753 |
| 189 | 16.16.20 | `$$\frac{M_{t+1}\left(s^t\right) + B_{t+1}\left(s^t\right)}{P_t\left(s^t\right)} = b_t\left(s_t\|s^{t-1}\right)$$` | which is evidently a function of the beginning-of-period indebtedness of the corresponding nonmonetary economy, b t ( s  | tagged |  | 753 |
| 190 | — | `$$R_t\left(s^t\right) = \frac{u_2\left(s^t\right) / P_t\left(s^t\right)}{\beta \sum_{s_{t+1}} \pi_{t+1}\left(s^{t+1}\|s^...$$` | We now proceed as if our conjecture is correct, and verify that the gross nominal interest rate given by expression (16  | untagged_plausible |  | 753 |
| 191 | — | `$$\sum_{s_{t+1}} \beta \pi_{t+1}\left(s^{t+1}\|s^t\right) \frac{u_1\left(s^t\right)}{u_1\left(s^t\right)} \cdot \frac{P_...$$` | (16 . 16 . 11) in the nonmonetary economy with τ c 1 t ( s t ) = 0, we use expression (16 . 16 . 13 a ) for the price of | untagged_plausible |  | 754 |
| 192 | — | `$$\left[R_t\left(s^t\right)\right]^{-1} \left\{g_t\left(s_t\right) - \tau_t^n\left(s^t\right) n_t\left(s^t\right)\right...$$` | Invoking equilibrium expression (16 . 16 . 7) for the nominal interest rate, this expression can be written | untagged_plausible |  | 754 |

## Section 16.17.1: Budget constraint versus asset pricing equation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 193 | 16.17.1 | `$$M_{t+1}\left(s^t\right) + B_{t+1}\left(s^t\right) / R_t\left(s^t\right) = \tau_t^n\left(s^t\right) n_t\left(s^t\right...$$` | To take a prominent example, Cochrane (2005) asserts that under a fiat money system there exists no government budget co | tagged |  | 756 |
| 194 | 16.17.2 | `$$\frac{M_{t+1}\left(s^t\right) - M_t\left(s^{t-1}\right)}{P_t\left(s^t\right)} = -P_t\left(s^t\right) \tau_t^0\left(s^...$$` | To take a prominent example, Cochrane (2005) asserts that under a fiat money system there exists no government budget co | tagged |  | 756 |

## Section 16.17.3: Price level indeterminacy under interest rate peg

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 195 | 16.17.2 | `$$M_{t+1}\left(s^t\right) - M_t\left(s^{t-1}\right) = -P_t\left(s^t\right) \tau_t^0\left(s^t\right)$$` | We simplify our analysis by setting all distortionary taxes, government consumption, and government bond issues equal to | tagged |  | 758 |
| 196 | 16.17.3 | `$$M_t\left(s^0\right) = -P_0\left(s^0\right) \tau_0^0\left(s^0\right)$$` | where now the government uses the revenues from lump sum taxation to alter the money supply in the securities market. Th | tagged |  | 758 |

## Section 16.17.4: Monetary or fiscal theory of the price level?

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 197 | 16.17.4 | `$$\tau_0^b\left(p^0\right) = \frac{M_0\left(p^0\right)}{p^0 P_0\left(p^0\right)} - c_0\left(s^*\right)$$` | While the analysis of Sargent and Wallace (1975) is typically viewed as describing a monetary theory of the price level, | tagged |  | 759 |
| 198 | 16.17.5 | `$$\tau_0^b\left(p^0\right) = -\tau_{l0}\left(p^0\right)$$` | that there are no outstanding money balances at the beginning of period 0, the fiscal policy according to expression (16 | tagged |  | 760 |

## Section 16.18: Zero tax on human capital

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 199 | 16.18.1 | `$$h_{t+1} = (1 - \delta_h)\, h_t + H\left(x_{ht}, h_t, n_{ht}\right)$$` | We postulate the following human capital technology, | tagged |  | 761 |
| 200 | 16.18.2 | `$$e_t = M\left(x_{mt}, h_t, n_{mt}\right)$$` | where δ h ∈ (0 , 1) is the rate at which human capital depreciates. The function H describes how new human capital is cr | tagged |  | 761 |
| 201 | 16.18.3 | `$$c_t + g_t + k_{t+1} + x_{mt} + x_{ht} = F\left[k_t,\, M\left(x_{mt}, h_t, n_{mt}\right)\right] + (1 - \delta)\, k_t$$` | The number of efficiency units of labor e t replaces our earlier argument for labor in the production function, F ( k t  | tagged |  | 761 |
| 202 | 16.18.4 | `$$\sum_{t=0}^{\infty} q_t^0 \left(1 + \tau_t^c\right) c_t = \sum_{t=0}^{\infty} q_t^0 \left[\left(1 - \tau_t^n\right) w...$$` | The household's present-value budget constraint is | tagged |  | 761 |
| 203 | 16.18.5a | `$$e_t\colon \quad \beta^t u_c\left(t\right) - \lambda q_t^0\left(1 + \tau_t^c\right) = 0$$` | into equation (16 . 18 . 4), and let λ be the Lagrange multiplier on this budget constraint, while α t denotes the Lagra | tagged |  | 762 |
| 204 | 16.18.5b | `$$n_{mt}\colon \quad -\beta^t u_l\left(t\right) + \lambda q_t^0\left(1 - \tau_t^n\right) w_t M_n\left(t\right) = 0$$` | into equation (16 . 18 . 4), and let λ be the Lagrange multiplier on this budget constraint, while α t denotes the Lagra | tagged |  | 762 |
| 205 | 16.18.5c | `$$n_{ht}\colon \quad -\beta^t u_l\left(t\right) + \alpha_t H_n\left(t\right) = 0$$` | [NEEDS DESCRIPTION] | tagged |  | 762 |
| 206 | 16.18.5d | `$$x_{mt}\colon \quad \lambda q_t^0 \left[\left(1 - \tau_t^n\right) w_t M_x\left(t\right) - \left(1 + \tau_t^{xm}\right)...$$` | [NEEDS DESCRIPTION] | tagged |  | 762 |
| 207 | 16.18.5e | `$$x_{ht}\colon \quad -\lambda q_t^0 + \alpha_t H_x\left(t\right) = 0$$` | [NEEDS DESCRIPTION] | tagged |  | 762 |
| 208 | 16.18.5f | `$$h_{t+1}\colon \quad -\alpha_t + \lambda q_{t+1}^0\left(1 - \tau_{t+1}^n\right) w_{t+1} M_h\left(t+1\right) + \alpha_{...$$` | [NEEDS DESCRIPTION] | tagged |  | 762 |
| 209 | 16.18.6 | `$$\frac{q_t^0}{H_x(t)} = q_{t+1}^0 \frac{1 - \delta_h + H_h(t+1)}{H_x(t+1)} + (1 + \tau_{t+1}^n) w_{t+1} M_h(t+1)$$` | Substituting equation (16 . 18 . 5 e ) into equation (16 . 18 . 5 f ) yields | tagged |  | 762 |
| 210 | — | `$$h_{t+1} = (1 - \delta_h)\, h_t + H_x\left(t\right) x_{ht} + H_n\left(t\right) h_t$$` | We now use the household's first-order conditions to simplify the sum on the right side of the present-value constraint  | untagged_plausible |  | 762 |
| 211 | — | `$$\sum_{t=0}^{\infty} q_t^0 \left(1 - \tau_t^n\right) w_t M_x\left(t\right) x_{mt} + (1 + \tau_t^n) w_t M_n\left(t\righ...$$` | Solve for x ht with this expression, use M from equation (16 . 18 . 2) for e t , and substitute into the sum on the righ | untagged_plausible |  | 762 |
| 212 | 16.18.7 | `$$\left[\frac{1 - \delta_h + H_h\left(0\right)}{H_x\left(0\right)} + (1 - \tau_0^n)\, w_0 M_h\left(0\right)\right] h_0 ...$$` | Solve for x ht with this expression, use M from equation (16 . 18 . 2) for e t , and substitute into the sum on the righ | tagged |  | 762 |
| 213 | 16.18.8a | `$$q_t^0 = \beta^t \frac{u_c\left(t\right)}{u_c\left(0\right)} \frac{1}{1 + \tau_t^c}$$` | Following our standard scheme of constructing the Ramsey plan, a few more manipulations of the household's first-order c | tagged |  | 763 |
| 214 | 16.18.8b | `$$\left(1 + \tau_t^c\right) \frac{u_l\left(t\right)}{u_c\left(t\right)} = \left(1 - \tau_t^n\right)\, F_e\left(t\right)...$$` | From equations (16 . 18 . 5 b ) and (16 . 18 . 8 a ) and w t = F e ( t ), we obtain | tagged |  | 763 |
| 215 | 16.18.8c | `$$\left(1 + \tau_t^c\right) \frac{u_l\left(t\right)}{u_c\left(t\right)} = \frac{H_n\left(t\right)}{H_x\left(t\right)}$$` | and, by equations (16 . 18 . 5 c ), (16 . 18 . 5 e ), and (16 . 18 . 8 a ), | tagged |  | 763 |
| 216 | 16.18.8d | `$$1 + \tau_t^{xm} = \left(1 - \tau_t^n\right)\, F_e\left(t\right)\, M_x\left(t\right)$$` | and equation (16 . 18 . 5 d ) with w t = F e ( t ) yields | tagged |  | 763 |
| 217 | 16.18.9 | `$$u_t\left(t-1\right) H_x\left(t\right) = \beta u_c\left(t\right)\, H_x\left(t-1\right) \frac{M_h\left(1\right)}{M_h\le...$$` | then set equal to each other. We eliminate the price q 0 t by using equations (16 . 18 . 8 a ) and (16 . 18 . 8 c ), and | tagged |  | 764 |
| 218 | 16.18.10 | `$$\sum_{t=0}^{\infty} \beta^t u_c\left(t\right) c_t - \tilde{A} = 0$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 764 |
| 219 | — | `$$\tilde{A} = \tilde{A}\left(c_0, n_{m0}, n_{h0}, x_{m0}, x_{h0}, k_0\right) = u_c\left(0\right) \left\{\left[\frac{1 -...$$` | where ˜ A is given by | untagged_plausible |  | 764 |
| 220 | 16.18.11 | `$$V\left(c_t, n_{mt}, n_{ht}, \Phi\right) = u\left(c_t, 1 - n_{mt} - n_{ht}\right) + \Phi\, u\left(t\right) c_t$$` | In step 3, we define | tagged |  | 764 |
| 221 | 16.18.12 | `$$J = \sum_{t=0}^{\infty} \beta^t \left\{ V\left(c_t, n_{mt}, n_{ht}, \Phi\right) + \theta_t \left[F\left[k_t,\, M\left...$$` | and formulate a Lagrangian, | tagged |  | 764 |
| 222 | 16.18.13a | `$$c\colon \quad V_c = \theta$$` | The first-order conditions for equation (16 . 18 . 12) evaluated at the steady state are | tagged |  | 765 |
| 223 | 16.18.13b | `$$n_m\colon \quad V_{n_m} = -\theta F_e M_n$$` | The first-order conditions for equation (16 . 18 . 12) evaluated at the steady state are | tagged |  | 765 |
| 224 | 16.18.13c | `$$n_h\colon \quad V_{n_h} = -\nu H_n$$` | [NEEDS DESCRIPTION] | tagged |  | 765 |
| 225 | 16.18.13d | `$$x_m\colon \quad 1 = F_e M_x$$` | [NEEDS DESCRIPTION] | tagged |  | 765 |
| 226 | 16.18.13e | `$$x_h\colon \quad \theta = \nu H_x$$` | [NEEDS DESCRIPTION] | tagged |  | 765 |
| 227 | 16.18.13f | `$$k\colon \quad 1 = \beta \left(1 - \delta_h + H_h + \frac{\theta}{\nu} F_e M_h\right)$$` | [NEEDS DESCRIPTION] | tagged |  | 765 |
| 228 | 16.18.13g | `$$k\colon \quad 1 = \beta\left(1 - \delta_h + F_k\right)$$` | [NEEDS DESCRIPTION] | tagged |  | 765 |
| 229 | 16.18.14 | `$$\frac{\theta}{\nu} = \frac{V_{n_m}}{F_e M_n}$$` | Note that V n m = V n h , so by conditions (16 . 18 . 13 b ) and (16 . 18 . 13 c ), | tagged |  | 765 |
| 230 | 16.18.15 | `$$1 = \theta \left(1 - \delta_h + H_h + H_x \frac{M_h}{M_x}\right)$$` | which we substitute into equation (16 . 18 . 13 g ), | tagged |  | 765 |
| 231 | 16.18.16 | `$$H_x = \frac{H_n}{F_e M_n}$$` | What is the optimal τ n ? The substitution of equation (16 . 18 . 13 e ) into equation (16 . 18 . 14) yields | tagged |  | 765 |
| 232 | 16.18.17 | `$$(1 - \tau^n)\, H_x = \frac{H_n}{F_e M_n}$$` | The household's first-order conditions (16 . 18 . 8 b ) and (16 . 18 . 8 c ) imply in a steady state that | tagged |  | 765 |

## Section 16.19: Should all taxes be zero?

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 233 | 16.19.1 | `$$1 + r = \frac{w}{M_n} F_e M_n$$` | /negationslash | tagged |  | 766 |
| 234 | 16.19.2 | `$$F_e M_n = \frac{V_{c_0}}{V_c} = \frac{u_0 + \Phi u_{c0} c'}{u_c + \Phi\left(u_c + u_{cc} c\right)}$$` | From equations (16 . 18 . 13 a ) and (16 . 18 . 13 b ) | tagged |  | 766 |
| 235 | 16.19.3 | `$$1 + \tau = \frac{u_c u_l + \Phi u_{cl} u_c c}{(u_c u_l)\left(u_l + u_{cl} c\right)}$$` | [NEEDS DESCRIPTION] | tagged |  | 766 |
| 236 | 16.19.4 | `$$u_c u_{lc} c = u_l u_{cc} + u_l u_c c'$$` | As discussed earlier, a first-best solution without distortionary taxation has Φ = 0, so τ c should trivially be set equ | tagged |  | 766 |
| 237 | — | `$$u\left(c, \ell\right) = \begin{cases} \frac{c^{1-\sigma}}{1-\sigma} v\left(\ell\right) & \text{if } \sigma > 0, \sigm...$$` | If a steady state exists, the optimal solution for these preferences is eventually to set all taxes equal to zero. It fo | untagged_plausible |  | 766 |
| 238 | — | `$$b = \frac{g}{\beta - 1} g < 0$$` | suffice to finance g , all taxes are set equal to zero. Since the steady-state interest rate is R = β -1 , we can use th | untagged_plausible |  | 767 |

## Section 16.20: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 239 | — | `$$\sum_{t=0}^{\infty} q_t^0\left(1 + \tau_t^c\right) c_t = \sum_{t=0}^{\infty} q_t^0\left(1 - \tau_t^l\right)\, w_t n_t...$$` | Consider the nonstochastic model with capital and labor in this chapter, but instead of labor and capital taxation assum | untagged_plausible |  | 770 |
| 240 | — | `$$u\left(c, x\right) = \frac{c^{1-\sigma}}{1 - \sigma} + v\left(\ell\right)$$` | Consider the nonstochastic model with capital and labor in this chapter, and assume that the period utility function in  | untagged_plausible |  | 770 |
| 241 | — | `$$\ell_t = 1 - n_{1t} - n_{2t}$$` | Consider the nonstochastic model with capital and labor in this chapter, but assume that there are two labor inputs, n 1 | untagged_plausible |  | 771 |
| 242 | — | `$$\ell_{11} = 1 - n_{1t}, \qquad \text{and} \qquad \ell_{2t} = 1 - n_{2t}$$` | We now assume that the period utility function is given by u ( c t , /lscript 1 t , /lscript 2 t ) where | untagged_plausible |  | 771 |
| 243 | 0 | `$$c_t + g_t = 1 - x_t$$` | Consider the following optimal taxation problem. There is no uncertainty. There is one good that is produced by labor x  | tagged |  | 771 |
| 244 | 1 | `$$\sum_{t=0}^{\infty} \beta^t\, u\left(c_t, x_t\right)$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 772 |
| 245 | 2 | `$$c_t + q_t b_{t+1} \leq (1 - \tau_t)(1 - x_t) + b_t$$` | subject to the sequence of budget constraints | tagged |  | 772 |
| 246 | — | `$$\sum_{t=0}^{\infty} \beta^t \left(c_t - (1 - x_t)(1 - \tau_t)\right) = 0$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | untagged_plausible |  | 772 |
| 247 | 3 | `$$\sum_{t=0}^{\infty} \beta^t \left(g_t - \tau_t\left(1 - x_t\right)\right) = 0$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 772 |
| 248 | 4 | `$$x_t = \tau_t$$` | and to the household's first-order condition | tagged |  | 772 |
| 249 | — | `$$g_t = \begin{cases} 0, & \text{if } t \text{ is even;} \\ .2, & \text{if } t \text{ is odd.} \end{cases}$$` | - c. Consider the following government expenditure process defined for t ≥ 0: | untagged_plausible |  | 772 |
| 250 | — | `$$\tau_t = \overline{\tau} \qquad \forall t \geq 0$$` | Solve the Ramsey plan. Show that the optimal tax rate is given by | untagged_plausible |  | 772 |
| 251 | — | `$$g_t = \begin{cases} .2, & \text{if } t \text{ is even;} \\ 0, & \text{if } t \text{ is odd.} \end{cases}$$` | - d. Consider the following government expenditure process defined for t ≥ 0: | untagged_plausible |  | 773 |
| 252 | 1 | `$$\sum_{t=0}^{\infty} \beta^t \left\{c_t - u_1 n_t - \beta u_2 n_t^2\right\}, \quad \beta \in (0,1)$$` | Consider an economy with a representative household with preferences over streams of consumption c t and labor supply n  | tagged |  | 773 |
| 253 | 2 | `$$y_t = n_t$$` | where u 1 , u 2 &gt; 0. The household operates a linear technology | tagged |  | 773 |
| 254 | 3 | `$$y_t = c_t + g_t$$` | where y t is output. There is no uncertainty. There is a government that finances an exogenous stream of government purc | tagged |  | 773 |
| 255 | 4 | `$$\sum_{t=0}^{\infty} q_t\left[(1 - \tau_t)\, n_t - c_t\right] = 0$$` | At time 0 there are complete markets in dated consumption goods. Let q t be the price of a unit of consumption at date t | tagged |  | 773 |
| 256 | 5 | `$$\sum_{t=0}^{\infty} q_t\left(\tau_t n_t - g_t\right) = 0$$` | At time 0 there are complete markets in dated consumption goods. Let q t be the price of a unit of consumption at date t | tagged |  | 773 |
| 257 | — | `$$\sum_{t=0}^{\infty} \beta^t u\left(c_t, \ell_t\right), \qquad \beta \in (0,1)$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | untagged_plausible |  | 774 |
| 258 | — | `$$c_t + g_t + k_{t+1} = F\left(k_t, n_t\right) + (1 - \delta)\, k_t$$` | A single good is produced with labor n t and capital k t as inputs. The output can be consumed by households, used by th | untagged_plausible |  | 774 |
| 259 | — | `$$\sum_{t=0}^{\infty} q_t^0\left(1 + \tau_t^c\right) c_t = \sum_{t=0}^{\infty} q_t^0\left(1 - \tau_t^l\right)\, w_t n_t...$$` | Consider the nonstochastic version of the model with capital and labor in this chapter, but now assume that the governme | untagged_plausible |  | 776 |
| 260 | — | `$$\sum_{t=0}^{\infty} q_t^0\left(1 + \tau_t^c\right) c_t = \sum_{t=0}^{\infty} q_t^0\left(1 - \tau_t^l\right)\, w_t n_t...$$` | Consider the nonstochastic version of the model with capital and labor in this chapter, but now assume that the governme | untagged_plausible |  | 776 |
| 261 | 1 | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t \pi_t\left(s^t\right) u\left[c_t\left(s^t\right),\, \ell_t\left(s^t\right)\right]$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | tagged |  | 777 |
| 262 | 2 | `$$u\left(c, \ell\right) = c + H\left(\ell\right)$$` | where /lscript t ∈ [0 , 1]. The household has quasi-linear utility function | tagged |  | 777 |
| 263 | — | `$$c_t\left(s^t\right) + g_t\left(s^t\right) = 1 - \ell_t$$` | where H ′ &gt; 0 , H ′′ &lt; 0, and H ′′′ is well defined. The production function is linear in the only input labor, so | untagged_plausible |  | 777 |
| 264 | 3 | `$$g_t\left(s_t\right) = \tau_t^n\left(s^t\right)\, w_t\left(s^t\right)\, n_t\left(s^t\right) + \sum_{s_{t+1}} p_t\left(...$$` | price p t ( s t +1 \| s t ), in terms of time t goods. The government's budget constraint is where w t ( s t ) is the com | tagged |  | 778 |
| 265 | — | `$$y_t\left(s^t\right) = n_t\left(s^t\right)$$` | Consider the following economy without capital . There is an exogenous state s t governed by an S -state Markov chain wi | untagged_plausible |  | 778 |
| 266 | — | `$$y_t\left(s^t\right) = c_t\left(s^t\right) + g_t\left(s^t\right)$$` | where n t = 1 -l t is the amount of labor supplied by a representative household and y t is total output. The consumer i | untagged_plausible |  | 778 |
| 267 | 2 | `$$\sum_{t=0}^{\infty} \sum_{s^t} q_t^0\left(s^t\right)\, g_t\left(s^t\right) + q_0^0\left(s^0\right)\, b_0 \leq \sum_{t...$$` | and c t ( s t ) ≥ 0. The representative household orders consumption-leisure plans { c t ( s t ) , l t ( s t ) } accordi | tagged |  | 778 |
| 268 | — | `$$\sum_{t=0}^{\infty} \sum_{s^t} q_t^0\left(s^t\right)\, n_t\left(s^t\right) + q_0^0\left(s^0\right)\, b_0 \leq \sum_{t...$$` | We ask you to analyze a competitive equilibrium with distorting taxes. In particular, the government finances its expend | untagged_plausible |  | 779 |
| 269 | — | `$$(1, 2, 3, 5, 3, 5, 5, \ldots)$$` | - h. Using the labeling of states described in part a , please describe the payouts on the government securities for the | untagged_suspect |  | 780 |
| 270 | — | `$$(1, 2, 4, 5, 5, 5, 5, \ldots)$$` | - h. Using the labeling of states described in part a , please describe the payouts on the government securities for the | untagged_suspect |  | 780 |
| 271 | — | `$$y_t\left(s^t\right) = n_t\left(s^t\right)$$` | and transition matrix P . Let s t = s t , s t -1 , . . . , s 0 . There is one good in the economy produced by the linear | untagged_plausible |  | 781 |
| 272 | — | `$$y_t\left(s^t\right) = c_t\left(s^t\right) + g_t\left(s^t\right)$$` | where n t = 1 -l t is the amount of labor supplied by a representative household and y t is total output. The consumer i | untagged_plausible |  | 781 |
| 273 | — | `$$\sum_{t=0}^{\infty} \sum_{s^t} \beta^t \Pi_t\left(s^t\right) \left[u\left(c_t\left(s^t\right)\right) + \ell_t\left(s^...$$` | Implementability condition (the single constraint on the Ramsey planner under complete markets): | untagged_plausible |  | 781 |
| 274 | 2 | `$$\sum_{t=0}^{\infty} \sum_{s^t} q_t^0\left(s^t\right)\, g_t\left(s^t\right) + q_0^0\left(s^0\right)\, b_0 = \sum_{t=0}...$$` | We ask you to analyze a competitive equilibrium with distorting taxes. In particular, the government finances its expend | tagged |  | 781 |

## Flagged for Review (4 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 711, 718, 780

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 711,718,780
```
