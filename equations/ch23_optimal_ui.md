# Chapter 23: Optimal Unemployment Insurance

**Lines**: 23067–23576 | **Pages**: 1008–1030 | **Equations**: 40 tagged, 24 untagged plausible, 2 untagged suspect | **Viz keys**: 0


## Section 23.2: Aone-spell model

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | 23.2.1 | `$$E \sum_{t=0}^{\infty} \beta^t \left[ u(c_t) - a_t \right]$$` | This section describes a model of optimal unemployment compensation along the lines of Shavell and Weiss (1979) and Hope | tagged |  | 1008 |

## Section 23.2.1: The autarky problem

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 2 | 23.2.2 | `$$V^e = \frac{u(w)}{(1-\beta)}$$` | As a benchmark, we first study the fate of the unemployed worker who has no access to unemployment insurance. Because em | tagged |  | 1009 |
| 3 | 23.2.3 | `$$V^u = \max_{a \geq 0} \left\{ u(0) - a + \beta [p(a) V^e + (1-p(a)) V^u] \right\}$$` | Now let V u be the expected present value of utility for an unemployed worker who chooses the current period pair ( c, a | tagged |  | 1009 |
| 4 | 23.2.4 | `$$\beta p'(a) [V^e - V^u] \leq 1$$` | The first-order condition for this problem is | tagged |  | 1009 |

## Section 23.2.2: Unemployment insurance with full information

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 5 | 23.2.5 | `$$C(V) = \min_{c,a} \left\{ c + \beta [1 - p(a)] C(V^u) \right\}$$` | As another benchmark, we study the provision of insurance with full information. An insurance agency can observe and con | tagged |  | 1010 |
| 6 | 23.2.6 | `$$V \leq u(c) - a + \beta \left[ p(a) V^e + [1-p(a)] V^u \right]$$` | where the minimization is subject to the promise-keeping constraint | tagged |  | 1010 |
| 7 | 23.2.7a | `$$\theta = \frac{1}{u'(c)}$$` | Here V e is given by equation (23 . 2 . 2), which reflects the assumption that once the worker is employed, he is beyond | tagged |  | 1010 |
| 8 | 23.2.7b | `$$C(V^u) = \theta \left[ \frac{1}{\beta p'(a)} - (V^e - V^u) \right]$$` | Here V e is given by equation (23 . 2 . 2), which reflects the assumption that once the worker is employed, he is beyond | tagged |  | 1010 |
| 9 | 23.2.7c | `$$C'(V^u) = \theta$$` | [NEEDS DESCRIPTION] | tagged |  | 1010 |

## Section 23.2.4: Unemployment insurance with asymmetric information

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 10 | 23.2.8a | `$$\theta = \frac{1}{u'(c)}$$` | Let η be the multiplier on constraint (23 . 2 . 4), while θ continues to denote the multiplier on constraint (23 . 2 . 6 | tagged |  | 1012 |
| 11 | — | `$$C(V^u) = \theta \left[ \frac{1}{\beta p'(a)} - (V^e - V^u) \right] - \eta \frac{p'(a)}{\beta p'(a)} (V^e - V^u)$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 1013 |
| 12 | 23.2.8b | `$$= -\eta \frac{p''(a)}{p'(a)} (V^e - V^u)$$` | [NEEDS DESCRIPTION] | tagged |  | 1013 |

## Section 23.2.5: Computed example

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 13 | 23.2.8c | `$$C'(V^u) = \theta - \frac{1}{1-p(a)} \eta$$` | For parameters chosen by Hopenhayn and Nicolini, Figure 23.2.1 displays the replacement ratio c/w as a function of the d | tagged |  | 1013 |
| 14 | — | `$$V_{j+1}^u = f(V_j^u)$$` | For parameters chosen by Hopenhayn and Nicolini, Figure 23.2.1 displays the replacement ratio c/w as a function of the d | untagged_plausible |  | 1013 |
| 15 | — | `$$c_j = g(V_j^u)$$` | For parameters chosen by Hopenhayn and Nicolini, Figure 23.2.1 displays the replacement ratio c/w as a function of the d | untagged_plausible |  | 1013 |
| 16 | 23.2.11 | `$$C(V) = \min_{c} \left[ c + \beta (1 - p(a)) C(V^u) \right]$$` | [NEEDS DESCRIPTION] | tagged |  | 1013 |

## Section 23.2.6: Computational details

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 17 | — | `$$V^u \geq V^e - [\beta p'(a)]^{-1}$$` | Exercise 23.1 asks the reader to solve the Bellman equation numerically.In doing so, it is useful to note that there are | untagged_plausible |  | 1015 |
| 18 | — | `$$V^u < V^e - [\beta p'(0)]^{-1}$$` | with equality if a &gt; 0. If there is zero search effort, then V u ≥ V e -[ βp ′ (0)] -1 . Therefore, to rule out zero  | untagged_plausible |  | 1015 |
| 19 | 23.2.9 | `$$c = u^{-1} \left( V + a - \beta [p(a) V^e + (1-p(a)) V^u] \right)$$` | To formulate the Bellman equation numerically, we suggest using the constraints to eliminate c and a as choice variables | tagged |  | 1015 |
| 20 | 23.2.10 | `$$a = \max \left\{ 0, \frac{\log[\beta(V^e - V^u)]}{\lambda} \right\}$$` | Similarly, solving the inequality (23 . 2 . 4) for a and using the assumed functional form for p ( a ) leads to | tagged |  | 1015 |
| 21 | 23.2.11 | `$$C(V) = \min_{V^u} \left[ c + \beta (1-p(a)) C(V^u) \right]$$` | Formulas (23 . 2 . 9) and (23 . 2 . 10) express ( c, a ) as functions of V and the continuation value V u . Using these  | tagged |  | 1015 |

## Section 23.3.1: The setup

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 22 | — | `$$\text{Prob}(y_t = \overline{y}_j) = p(\overline{y}_j, a)$$` | In a special case of Zhao's model, there are two effort levels. Where a ∈ { a L , a H } is a worker's effort and y i &gt | untagged_plausible |  | 1018 |
| 23 | 23.3.1 | `$$E \sum_{t=0}^{\infty} \beta^t U(c_t, a_t), \quad \beta \in (0,1)$$` | The worker's one-period utility function is U ( c, a ) = u ( c ) -φ ( a ) where u ( · ) is continuously differentiable,  | tagged |  | 1018 |
| 24 | — | `$$z_t = \begin{cases} 0 & \text{if } s_t = u, \\ y_t & \text{if } s_t = e, \end{cases}$$` | Let the worker's employment state be s t ∈ S = { e, u } where e denotes employed, u unemployed. The worker's output at t | untagged_plausible |  | 1018 |
| 25 | — | `$$x_t = (z_{t-1}, s_t)$$` | For t ≥ 1, the time t component of the publicly observed information is | untagged_suspect |  | 1018 |
| 26 | 23.3.2 | `$$\pi(x_{t+1}\|s_t, a_t) = \pi_z(z_t; s_t, a_t) \pi_s(s_{t+1}; z_t, s_t, a_t)$$` | The transition probability for x t +1 ≡ ( z t , s t +1 ) can be factored as follows: | tagged |  | 1019 |
| 27 | — | `$$\pi_z(u; 0, u, a) = 1 - \pi_{eu}(a)$$` | where π z is the distribution of output conditioned on the state and the action, and π s encodes the transition probabil | untagged_plausible |  | 1019 |
| 28 | — | `$$\pi_z(e; 0, u, a) = \pi_{eu}(a)$$` | where π z is the distribution of output conditioned on the state and the action, and π s encodes the transition probabil | untagged_plausible |  | 1019 |
| 29 | — | `$$\pi_s(u; y, e, a) = \pi_{eu}(y, a)$$` | where π z is the distribution of output conditioned on the state and the action, and π s encodes the transition probabil | untagged_plausible |  | 1019 |
| 30 | 23.3.3 | `$$\pi_s(e; y, e, a) = 1 - \pi_{eu}(y, a)$$` | where π z is the distribution of output conditioned on the state and the action, and π s encodes the transition probabil | tagged |  | 1019 |

## Section 23.3.2: A recursive lifetime contract

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 31 | 23.3.4 | `$$\sum_{z'} \pi_z(z; s, a) \left\{ u(c(z)) + \beta \sum_{s'} \pi_s(s'; z, s, a) w(z, s') \right\} - \phi(a) = v$$` | For each ( v, s ), the contract ( a, c ( z ) , w ( z, s ′ )) must satisfy: | tagged |  | 1019 |
| 32 | — | `$$\sum_{z'} \pi_z(z; s, a) \left\{ u(c(z)) + \beta \sum_{s'} \pi_s(s'; z, s, a) w(z, s') \right\} - \phi(a) \geq$$` | For each ( v, s ), the contract ( a, c ( z ) , w ( z, s ′ )) must satisfy: | untagged_plausible |  | 1019 |
| 33 | 23.3.5 | `$$\sum_{z'} \pi_z(z; s, \hat{a}) \left\{ u(c(z)) + \beta \sum_{s'} \pi_s(s'; z, s, \hat{a}) w(z, s') - \phi(\hat{a}) \r...$$` | For each ( v, s ), the contract ( a, c ( z ) , w ( z, s ′ )) must satisfy: | tagged |  | 1019 |
| 34 | — | `$$\Psi(v, s, a) = \min_{c(z), w(z,s')} \left\{ \sum_{z'} \pi_z(z; s, a) \left[ -z + c(z) \right. \right$$` | Let C ( v, s ) be the minimum cost to the planner of delivering promised value v to a worker in employment state s . We  | untagged_plausible |  | 1020 |
| 35 | 23.3.6a | `$$\left. \left. + \beta \sum_{s'} \pi_s(s'; z, s, a) C(w(z, s'), s') \right] \right\}$$` | Let C ( v, s ) be the minimum cost to the planner of delivering promised value v to a worker in employment state s . We  | tagged |  | 1020 |
| 36 | 23.3.6b | `$$C(v, s) = \min_{a \in [a_l, a_H]} \Psi(v, s, a)$$` | subject to constraints (23 . 3 . 4) and (23 . 3 . 5), and | tagged |  | 1020 |
| 37 | — | `$$L = \sum_{z'} \pi_z(z; s, a) \left\{ -z + c(z) + \beta \sum_{s'} \pi_s(s'; z, s, a) C(w(z, s'), s') \right\}$$` | Lagrangian: | untagged_plausible |  | 1021 |
| 38 | — | `$$- \lambda(v, s, a) \left\{ u(c(z)) + \beta \sum_{s'} \pi_s(s'; z, s, a) w(z, s') \right\} - \phi(a) - v \bigg]$$` | Lagrangian: | untagged_plausible |  | 1021 |
| 39 | — | `$$- \nu(v, s, a) \left\{ u(c(z)) + \beta \sum_{s'} \pi_s(s'; z, s, a) w(z, s') - \phi(a) \right$$` | Lagrangian: | untagged_plausible |  | 1021 |
| 40 | — | `$$- \frac{\pi_z(z; s, \hat{a})}{\pi_z(z; s, a)} \left[ u(c(z)) + \beta \sum_{s'} \pi_s(s'; z, s, \hat{a}) w(z, s') - \p...$$` | Lagrangian: | untagged_plausible |  | 1021 |
| 41 | 23.3.7a | `$$\frac{1}{u'(c(z))} = \lambda(v, s, a) + \nu(v, s, a) \left( 1 - \frac{\pi_z(z; s, \hat{a})}{\pi_z(z; s, a)} \right)$$` | /negationslash where ˜ a ∈ { a L , a H } and ˜ a = a . First-order conditions for c ( z ) and w ( z, s ′ ), respectively | tagged |  | 1021 |
| 42 | — | `$$C_v(w(z, s'), s') = \lambda(v, s, a)$$` | /negationslash where ˜ a ∈ { a L , a H } and ˜ a = a . First-order conditions for c ( z ) and w ( z, s ′ ), respectively | untagged_plausible |  | 1021 |
| 43 | 23.3.7b | `$$+ \nu(v, s, a) \left[ 1 - \frac{\pi_z(z; s, \hat{a})}{\pi_z(z; s, a)} \frac{\pi_s(s'; z, s, \hat{a})}{\pi_s(s'; z, s,...$$` | /negationslash where ˜ a ∈ { a L , a H } and ˜ a = a . First-order conditions for c ( z ) and w ( z, s ′ ), respectively | tagged |  | 1021 |
| 44 | 23.3.8a | `$$\Psi_v(v, s, a) = \lambda(v, s, a)$$` | The envelope conditions are | tagged |  | 1021 |
| 45 | 23.3.8b | `$$C_v(v, s) = \Psi_v(v, s, a^*)$$` | The envelope conditions are | tagged |  | 1021 |

## Section 23.3.3: Compensation dynamics when unemployed

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 46 | 23.3.9a | `$$\frac{1}{u'(c)} = \lambda(v, u, a)$$` | In the unemployed state ( s = u ), the first-order conditions become | tagged |  | 1022 |
| 47 | 23.3.9b | `$$C_v(w(0, u), u) = \lambda(v, u, a) + \nu(v, u, a) \left[ 1 - \frac{1 - \pi_{eu}(\hat{a})}{1 - \pi_{eu}(a)} \right]$$` | In the unemployed state ( s = u ), the first-order conditions become | tagged |  | 1022 |
| 48 | 23.3.9c | `$$C_v(w(0, e), e) = \lambda(v, u, a) + \nu(v, u, a) \left[ 1 - \frac{\pi_{eu}(\hat{a})}{\pi_{eu}(a)} \right]$$` | [NEEDS DESCRIPTION] | tagged |  | 1022 |
| 49 | — | `$$\beta (\pi_{eu}(a) - \pi_{eu}(\hat{a})) (w(0, e) - w(0, u)) \geq \phi(a) - \phi(\hat{a})$$` | The effort-inducing constraint (23 . 3 . 5) can be rearranged to become | untagged_plausible |  | 1022 |
| 50 | 23.3.10 | `$$C_v(w(0, e), e) > \Psi_v(v, u, a_H)$$` | Proof: When search effort is high, the effort-inducing constraint binds. By assumption 3, | tagged |  | 1022 |
| 51 | 23.3.14a | `$$C_v(w(y, u), u) - C_v(w(y, u), u) \times \nu(v, e, a) d > 0$$` | These inequalities and the first-order condition (23 . 3 . 9) then imply | tagged |  | 1022 |
| 52 | 23.3.14c | `$$C_v(w(y, e), e) - C_v(w(\hat{y}, e), e) \times \nu(v, e, a) d > 0$$` | Let c u ( t ) , v u ( t ), respectively, be consumption and the continuation value for an unemployed worker. Equations ( | tagged |  | 1022 |
| 53 | 23.3.15 | `$$\frac{1}{u'(c(y))} = C_v(w(y, u), u) = C_v(w(y, e), e)$$` | Concavity of u then implies that c u ( t ) &gt; c u ( t +1). In addition, notice that | tagged |  | 1022 |

## Section 23.3.4: Compensation dynamics while employed

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 54 | — | `$$\frac{1}{u'(c_e(t))} = C_v(v_{e,t+1}, u) = \frac{1}{v_u(t+1)}$$` | When the worker is employed, for each promised value v , the contract specifies output-contingent consumption and contin | untagged_plausible |  | 1023 |
| 55 | 23.3.16 | `$$\frac{1}{u'(c(y))} = C_v(w(y, u), u) = \nu(v, e, a) \left( \frac{p(y, a)}{p(y, a)} \frac{\pi_{eu}(y, \hat{a})}{\pi_{e...$$` | When the worker is employed, for each promised value v , the contract specifies output-contingent consumption and contin | tagged |  | 1023 |
| 56 | — | `$$\frac{1}{u'(c(y))} > C_v(v_u(t+1), u) = \frac{1}{u'(c_u(t+1))}$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 1023 |
| 57 | — | `$$\frac{1}{u'(c_e(t))} = \Psi_v(v_e(t), e, a)$$` | Proof: For any y &gt; ˜ y , let d = p (˜ y ; a L ) p (˜ y ; a H ) -p ( y ; a L ) p ( y ; a H ) . Assumption 1 about p (  | untagged_plausible |  | 1023 |
| 58 | 23.3.11 | `$$\frac{1}{u'(c_e(t))} = C_v(v_e(t), e, a) > C_v(v_u(t+1), u) = \frac{1}{u'(c_u(t+1))}$$` | Proof: For any y &gt; ˜ y , let d = p (˜ y ; a L ) p (˜ y ; a H ) -p ( y ; a L ) p ( y ; a H ) . Assumption 1 about p (  | tagged |  | 1023 |
| 59 | — | `$$u'(c_e(t)) = \Psi_v(v_e(t), e, a_H) > C_v(v_u(t+1), u) = \frac{1}{u'(c_u(t+1))}$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 1023 |
| 60 | 23.3.12 | `$$C_v(w(0, u), u) - C_v(w(0, e), e) = \nu(v, u, a) \left[ \frac{1 - \pi_{eu}(\hat{a})}{1 - \pi_{eu}(a)} - \frac{\pi_{eu...$$` | Proof: If the job separation rate depends on output , the first-order conditions (23 . 3 . 13) imply | tagged |  | 1023 |
| 61 | — | `$$\frac{1}{u'(c_e(t))} = C_v(v_{e,t+1}, u) = \frac{1}{v_u(t+1)}$$` | This is because π eu ( y, ˜ a ) = π eu ( y, a ) when the job separation rate depends on output. Let c e ( t ) , c u ( t  | untagged_plausible |  | 1024 |
| 62 | 23.3.16 | `$$\frac{1}{u'(c(y))} = C_v(w(y, u), u) = \nu(v, e, a) \left( \frac{p(y, a)}{p(y, a_H)} \cdot \frac{\pi_{eu}(y, a_H)}{\p...$$` | where the first equality follows from (23 . 3 . 15) and the second from the envelope condition. If the job separation ra | tagged |  | 1024 |

## Section 23.4: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 63 | — | `$$E \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | Consider an unemployed person with preferences given by | untagged_plausible |  | 1026 |
| 64 | — | `$$E \sum_{t=0}^{\infty} \beta^t \left[ u(c_t) - a_t \right]$$` | An unemployed worker orders stochastic processes of consumption, search effort { c t , a t } ∞ t =0 according to where β | untagged_suspect |  | 1026 |
| 65 | 1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t \left\{ u(c_t) - a_t \right\}, \quad \beta \in (0,1)$$` | An unemployment insurance agency wants to insure unemployed workers in the most efficient way. An unemployed worker rece | tagged |  | 1027 |
| 66 | 2 | `$$\pi(a_t) = \begin{cases} \pi(a), & \text{if } a_t = a; \\ \pi(0) < \pi(a), & \text{if } a_t = 0, \end{cases}$$` | where u ( c ) is an increasing, strictly concave, and twice continuously differentiable function of consumption of a sin | tagged |  | 1027 |

## Flagged for Review (2 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 1018, 1026

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 1018,1026
```
