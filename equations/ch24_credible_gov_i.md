# Chapter 24: Credible Government Policies I

**Lines**: 23577–24654 | **Pages**: 1031–1078 | **Equations**: 36 tagged, 34 untagged plausible, 4 untagged suspect | **Viz keys**: 0


## Section 24.2.3: Nash equilibrium

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | — | `$$u(\xi, x, y) \equiv \max_{\tilde{x} \in C} u(x, \xi, y)$$` | - (1) ( x N , y N ) ∈ C ; | untagged_plausible |  | 1034 |
| 2 | — | `$$v^N = \max_{(x,y) \in C: \, y = H(x)} u(x, x, y) \leq \max_{x \in X} u(x, x, y) = v^R$$` | We let the values attained by the government under the Nash and Ramsey outcomes, respectively, be denoted v N = u ( x N  | untagged_plausible |  | 1035 |

## Section 24.3.1: Taxation example

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 3 | — | `$$U(\ell, c, g) = \ell + \log(\alpha + c) + \log(\alpha + g), \qquad \alpha \in (0, \tfrac{1}{2})$$` | Each of a continuum of households has preferences over leisure /lscript , private consumption c , and per capita governm | untagged_plausible |  | 1035 |
| 4 | — | `$$\bar{c} + g = 1 - \bar{\ell}$$` | Each household is endowed with one unit of time that can be devoted to leisure or labor. The production technology is li | untagged_plausible |  | 1035 |
| 5 | — | `$$f(\tau) = \begin{cases} \frac{\alpha \tau}{1 - \alpha} & \text{if } \tau \in [0, \, 1 - \alpha); \\ 1 & \text{if } \t...$$` | Competitive equilibrium in general imposes more restrictions on the allocations attainable by a benevolent government. H | untagged_plausible |  | 1036 |
| 6 | — | `$$W^*(\tau) = f(\tau) + \log[\alpha + (1 - \tau)(1 - f(\tau))] + \log[\alpha + \tau(1 - f(\tau))]$$` | Due to the linear technology and the fact that government expenditures enter additively in the utility function, the hou | untagged_plausible |  | 1036 |

## Section 24.3.2: Black-box example with discrete choice sets

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 7 | — | `$$u(\xi, x_i, y_j) = 0 \quad \text{when } \xi \neq x_i \text{ and } i = j$$` | /negationslash | untagged_plausible |  | 1038 |

## Section 24.4.1: Dynamic programming squared

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 8 | 24.4.1a | `$$v = (1 - \delta) r(x, x, y) + \delta v_1$$` | To characterize SPEs, or at least a very interesting subset of them, the method of APS is to formulate a Bellman equatio | tagged |  | 1041 |
| 9 | 24.4.1b | `$$v \geq (1 - \delta) r(x, x, q) + \delta v_2, \quad \forall q \in Y$$` | will choose action y in the current period, and ( y, v 1 ) are constrained to satisfy the incentive constraint | tagged |  | 1042 |
| 10 | — | `$$v \geq (1 - \delta) u[x, x, H(x)] + \delta v_2$$` | subject to the sustainability constraint: | untagged_plausible |  | 1042 |

## Section 24.4.2: Etymology of 'dynamic programming squared'

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 11 | — | `$$x_t = z^x(v_t)$$` | 2. A continuation value plays a double role, one as a promised value that summarizes expectations of the rewards associa | untagged_suspect |  | 1044 |
| 12 | — | `$$y_t = z^y(v_t) \quad v_{t+1} = \Gamma(v_t, x_t, y_t), \forall t \in Y$$` | 2. A continuation value plays a double role, one as a promised value that summarizes expectations of the rewards associa | untagged_plausible |  | 1044 |

## Section 24.5: The infinitely repeated economy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 13 | 24.5.1 | `$$V_g(\vec{x}, \vec{y}) = \frac{(1 - \delta)}{\delta} \sum_{t=1}^{\infty} \delta^t r(x_t, y_t)$$` | For the repeated economy, the government evaluates paths ( /vector x, /vector y ) according to where r ( x t , y t ) ≡ u | tagged |  | 1045 |
| 14 | — | `$$\sigma_t^h \in X$$` | For the repeated economy, the government evaluates paths ( /vector x, /vector y ) according to where r ( x t , y t ) ≡ u | untagged_suspect |  | 1045 |
| 15 | — | `$$\sigma_t^g \in Y$$` | Similarly, for the government, a strategy σ g = { σ g t } ∞ t =1 is a sequence such that | untagged_suspect |  | 1045 |

## Section 24.5.1: A strategy profile implies a history and a value

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 16 | — | `$$[x(\sigma)_1, y(\sigma)_1] = (\sigma_1^h, \sigma_1^g)$$` | Therefore, a strategy profile also generates a pair of values for the government and the representative private agent. I | untagged_plausible |  | 1046 |
| 17 | — | `$$[x(\sigma)_t, y(\sigma)_t] = \sigma_t[x(\sigma)^{t-1}, y(\sigma)^{t-1}];$$` | Therefore, a strategy profile also generates a pair of values for the government and the representative private agent. I | untagged_plausible |  | 1046 |

## Section 24.5.2: Recursive formulation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 18 | — | `$$V_g(\sigma) = V_g[\vec{x}(\sigma), \, \vec{y}(\sigma)]$$` | A key step toward APS's recursive formulation comes from defining continuation stategies and their associated continuati | untagged_plausible |  | 1046 |
| 19 | 24.5.2 | `$$V_g(\vec{x}, \vec{y}) = (1 - \delta) r(x_1, y_1) + \delta V_g(\{x_t\}_{t=2}^{\infty}, \{y_t\}_{t=2}^{\infty})$$` | and the value for a household can also be represented recursively. Notice how a strategy profile σ induces a strategy pr | tagged |  | 1046 |
| 20 | — | `$$(\sigma\|_{(x_1, y_1)})\|_1 = \sigma_2(x_1, y_1) = (\nu_2, \eta_2)$$` | It might be helpful to write out a few terms for s = 0 , 1 , . . . : | untagged_plausible |  | 1047 |
| 21 | — | `$$(\sigma\|_{(x_1, y_1)})\|_2(\nu_1, \eta_1) = \sigma_3(x_1, \nu_1, y_1, \eta_1) = (\nu_3, \eta_3)$$` | More generally, define the continuation strategy | untagged_plausible |  | 1047 |
| 22 | 24.5.3 | `$$V_g(\sigma) = (1 - \delta) r(x_1, y_1) + \delta V_g(\sigma\|_{(x_1, y_1)})$$` | In terms of the continuation strategy σ \| ( x 1 ,y 1 ) , from equation (24 . 5 . 2) we know that V g ( σ ) can be repres | tagged |  | 1047 |

## Section 24.6: Subgame perfect equilibrium (SPE)

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 23 | — | `$$(1 - \delta) r(x_1, y_1) + \delta V_g(\sigma\|_{(x_1, y_1)}) \geq (1 - \delta) r(x_1, q) + \delta V_g(\sigma\|_{(x_1, q...$$` | - (b) For each possible government action η ∈ Y | untagged_plausible |  | 1048 |
| 24 | 24.6.1 | `$$(x_t, y_t) \in C$$` | for all s ≥ 1 and for all ( x s -1 , y s -1 ) ∈ X s -1 × Y s -1 , we require | tagged |  | 1049 |
| 25 | 24.6.2 | `$$(1 - \delta) r(x_t, y_t) + \delta V_g(\sigma\|_{(x_t, y_t, x_{t+1}, y_{t+1}, \ldots)}) \geq (1 - \delta) r(x_t, q) + \...$$` | where x s = σ h \| ( ν,η ) ( x s -1 , y s -1 ) , y s = σ g \| ( ν,η ) ( x s -1 , y s -1 ). We also require that for all ˜  | tagged |  | 1049 |

## Section 24.7.1: Infinite repetition of one-period Nash equilibrium

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 26 | — | `$$v = (1 - \delta) r(x, y) + \delta v_1$$` | It is easy to verify that the following strategy profile σ N = ( σ h , σ g ) forms an SPE: σ h 1 = x N , σ g 1 = y N and | untagged_plausible |  | 1050 |
| 27 | — | `$$v = (1-\delta)r(x,y) + \delta v_1$$` | It is easy to verify that the following strategy profile σ N = ( σ h , σ g ) forms an SPE: σ h 1 = x N , σ g 1 = y N and | untagged_plausible |  | 1050 |

## Section 24.7.2: Supporting better outcomes with trigger strategies

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 28 | — | `$$\sigma_1 = (\hat{x}, \hat{y})$$` | /negationslash | untagged_plausible |  | 1051 |
| 29 | 24.7.1 | `$$\sigma\|_{(x,y)} = \begin{cases} \hat{\sigma} & \text{if } (x,y) = (\hat{x}, \hat{y}) \\ \sigma^N & \text{if } (x,y) \...$$` | /negationslash where (˜ x, ˜ y ) ∈ C is a competitive equilibrium that satisfies the following particular case of part b | tagged |  | 1051 |
| 30 | 24.7.2 | `$$\hat{v} = (1 - \delta) r(\hat{x}, \hat{y}) + \delta \hat{v} \geq (1 - \delta) r(\hat{x}, q) + \delta v^N$$` | for all η ∈ Y . Inequality (24 . 7 . 2) is equivalent with | tagged |  | 1051 |

## Section 24.8: Values of all SPEs

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 31 | — | `$$V = \{ V_g(\sigma) \mid \sigma \text{ is an SPE} \}$$` | The role played by the lemma in analyzing our two examples hints at the central role that it plays in methods that APS d | untagged_plausible |  | 1053 |
| 32 | 24.8.1 | `$$(1 - \delta) r(x, y) + \delta v_1 \geq (1 - \delta) r(x, q) + \delta v_2 \quad \forall \, q \in Y$$` | Evidently, V ⊂ I R . From the lemma, for a given competitive equilibrium ( x, y ) ∈ C , there exists an SPE σ for which  | tagged |  | 1053 |
| 33 | — | `$$v = (1 - \delta) r(x, y) + \delta v_1$$` | This construction uses two continuation values ( v 1 , v 2 ) ∈ V × V to create an SPE σ with value v ∈ V given by | untagged_plausible |  | 1053 |
| 34 | 24.8.2 | `$$(1 - \delta) r(x, y) + \delta w_1 \geq (1 - \delta) r(x, q) + \delta w_2, \quad \forall \, \eta \in Y$$` | Definition 7: Let W ⊂ I R . A 4-tuple ( x, y, w 1 , w 2 ) is said to be admissible with respect to W if ( x, y ) ∈ C, (  | tagged |  | 1053 |
| 35 | — | `$$Q = \int \max \left\{ \frac{w}{1 - \beta}, c + \beta Q \right\} dF(w)$$` | Notice that when W ⊂ V , the admissible 4-tuple ( x, y, w 1 , w 2 ) determines an SPE with strategy profile | untagged_plausible |  | 1054 |

## Section 24.8.1: Basic idea of dynamic programming squared

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 36 | 24.8.3 | `$$Q = T(Q)$$` | To pursue this analogy, recall the Bellman equation associated with the McCall model of chapter 6: | tagged |  | 1054 |
| 37 | 24.7.3 | `$$\max_{y \in Y: (x,y) \in C} (1 - \delta) \, r(x, y) + \delta \hat{v} \geq (1 - \delta) r(\hat{x}, q) + \delta v^N$$` | Here Q ∈ I R is the expected discounted value of an unemployed worker's income before he has drawn a wage offer. The rig | tagged |  | 1054 |

## Section 24.9: APS machinery

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 38 | — | `$$w = (1 - \delta) r(x_t, y_t) + \delta w_1 \geq (1 - \delta) r(x_t, q) + \delta w_2, \quad \forall \, q \in Y$$` | Step 1. Because w ∈ B ( W ), we know that there exist outcomes ( x, y ) and values w 1 and w 2 that satisfy | untagged_plausible |  | 1056 |
| 39 | — | `$$w_1 = (1 - \delta) r(\hat{x}, \hat{y}) + \delta \hat{v}_1 \geq (1 - \delta) r(\hat{x}, q) + \delta \hat{v}_2, \quad \...$$` | Step 2. Since w 1 ∈ W ⊆ B ( W ), there exist outcomes (˜ x, ˜ y ) and values ( ˜ w 1 , ˜ w 2 ) ∈ W that satisfy | untagged_plausible |  | 1056 |
| 40 | — | `$$\overline{v}_1 = \max_{(x,y) \in C} (1 - \delta) \, r(x, y) + \delta \overline{v}_0$$` | 2. Compute the boundaries of the set B ( W 0 ) = [ w 1 , w 1 ] . The value w 1 solves the problem | untagged_plausible |  | 1057 |
| 41 | — | `$$(1 - \delta) r(x, y) + \delta \overline{v}_0 \geq (1 - \delta) r(x, q) + \delta \underline{v}_0, \quad \text{for all ...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 1057 |
| 42 | — | `$$\underline{v}_1 = \min_{(x,y) \in C: (w_1, w_2) \in [\underline{v}_0, \overline{v}_0]^2} (1 - \delta) \, r(x, y) + \d...$$` | The value w 1 solves the problem | untagged_plausible |  | 1057 |
| 43 | — | `$$(1 - \delta) r(x, y) + \delta v_1 \geq (1 - \delta) r(x, q) + \delta v_2 \quad \forall \, q \in Y$$` | [NEEDS DESCRIPTION] | untagged_suspect |  | 1057 |

## Section 24.10: Self-enforcing SPE

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 44 | 24.10.1 | `$$\sigma^*_{\|(x,y)} = \sigma \quad \text{if } (x,y) \neq (\hat{x}, \hat{y})$$` | Definition 10: A subgame perfect equilibrium σ with first-period outcome (˜ x, ˜ y ) ∈ C is said to be self-enforcing if | tagged |  | 1058 |
| 45 | 24.10.2 | `$$\underline{v} = \min \left\{ (1-\delta) \, r(h(g), g) + \delta v \right\} = (1-\delta) r(\hat{h}(\hat{g}), \hat{g}) +...$$` | Recall our earlier characterization of a competitive equilibrium as a pair ( h ( y ) , y ), where x = h ( y ) is the map | tagged |  | 1058 |
| 46 | 24.10.3 | `$$(1-\delta) \, r(h(g), g) + \delta v \geq (1-\delta) \, r(h(g), y) + \delta \underline{v} \quad \text{for all } y \in Y$$` | where the minimization is subject to y ∈ Y , v ∈ V , and the incentive constraint | tagged |  | 1058 |
| 47 | 24.10.4 | `$$\sigma_1 = (\hat{x}, \hat{y}) \qquad \sigma^*_{\|(x,y)} = \begin{cases} \sigma, & \text{if } (x,y) = (\hat{x}, \hat{y}...$$` | Let ˜ v be a continuation value that attains the right side of equation (24 . 10 . 2), and let σ ˜ v be a subgame perfec | tagged |  | 1058 |

## Section 24.11: Recursive strategies

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 48 | 24.11.1 | `$$v_1 \in R \text{ is given} \\ x_t = z^h(v_t) \\ y_t = z^g(v_t) \\ v_{t+1} = V(v_t, x_t, y_t)$$` | Definition 11: Households and the government follow recursive strategies if there is a 3-tuple of functions φ = ( z h ,  | tagged |  | 1059 |
| 49 | 24.11.2 | `$$V^\sigma \{(\hat{x}, \hat{y})\|(o, v)\} = (1-\delta) r\left[z^h(v), z^g(v)\right] + \delta V^\sigma \left\{(\hat{x}, \...$$` | Astrategy ( φ, v ) recursively generates an outcome path expressed as ( /vector x, /vector y ) = ( /vector x, /vector y  | tagged |  | 1060 |
| 50 | 24.11.3 | `$$v = V^\sigma\{(\hat{x}, \hat{y})\|(o, v)\}$$` | Astrategy ( φ, v ) recursively generates an outcome path expressed as ( /vector x, /vector y ) = ( /vector x, /vector y  | tagged |  | 1060 |
| 51 | 24.11.4 | `$$v = (1-\delta) r\left[z^h(v), z^g(v)\right] + \delta V\left[v, z^h(v), z^g(v)\right] \geq (1-\delta) r\left[z^h(v), y...$$` | - (2) For each η ∈ Y , V ( v, z h ( v ) , η ) ∈ V . | tagged |  | 1061 |
| 52 | 24.11.5 | `$$x_t = h(y_t) = h\left[z^g(v_t)\right] \equiv z^h(v_t)$$` | Condition (1) asserts that the first-period outcome pair ( x, y ) is a competitive equilibrium. Each member of the priva | tagged |  | 1061 |
| 53 | — | `$$v = (1-\delta) r(x, y) + \delta v' \geq (1-\delta) r(x, y) + \delta \hat{v}(y), \quad \forall y \in Y$$` | Besides the first-period outcome ( x, y ), conditions (2) and (3) associate with a subgame perfect equilibrium three add | untagged_plausible |  | 1061 |
| 54 | — | `$$v = (1-\delta) r(x,y) + \delta v' \geq (1-\delta) r(x,y) + \delta \hat{v}(y), \quad \forall y \in Y$$` | Besides the first-period outcome ( x, y ), conditions (2) and (3) associate with a subgame perfect equilibrium three add | untagged_plausible |  | 1061 |

## Section 24.12.1: Infinite repetition of Nash outcome

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 55 | — | `$$v_1 = v^b, \\ z^h(v) = x^N \ \forall \, v, \\ z^g(v) = y^N \ \forall \, v, \text{ and} \\ V(v, x, y) = v^N, \ \forall...$$` | It is easy to construct an equilibrium whose outcome path forever repeats the one-period Nash outcome. Let v N = r ( x N | untagged_plausible |  | 1063 |
| 56 | — | `$$r(x^N, y^N) \geq r\left[x^N, H(x^N)\right]$$` | Here v N plays the roles of all three values in condition (3) of Definition 12. Conditions (1) and (2) are satisfied by  | untagged_plausible |  | 1063 |

## Section 24.12.2: Infinite repetition of a better-than-Nash outcome

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 57 | 24.12.1 | `$$r\left[x^b, H(y^b)\right] - r(x^b, y^b) \leq \frac{\delta}{1-\delta}(v^b - v^N)$$` | The left side is the one-period return to the government from deviating from y b ; it is the gain from deviating. The ri | tagged |  | 1063 |
| 58 | — | `$$v_1 = v^b, \\ z^h(v) = \begin{cases} x^b & \text{if } v = v^b; \\ x^N & \text{otherwise;} \end{cases} \\ z^g(v) = \be...$$` | The left side is the one-period return to the government from deviating from y b ; it is the gain from deviating. The ri | untagged_plausible |  | 1063 |
| 59 | 24.12.2 | `$$v^b = r(x^b, y^b) = (1-\delta) r\left[x^b, H(x^b)\right] + \delta v^N > v^N$$` | Barro and Gordon (1983a) considered a version of this equilibrium in which inequality (24 . 12 . 1) is satisfied with (  | tagged |  | 1064 |

## Section 24.12.3: Something worse: a stick-and-carrot strategy

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 60 | 24.12.3 | `$$\hat{v} = (1-\delta) r(x^R, y^R) + \delta \, v^R \geq (1-\delta) r\left[x^R, H(x^R)\right] + \delta \, v^*$$` | We want a continuation value v ∗ for deviating to support the first-period outcome ( x # , y # ) ∈ C and attain the valu | tagged |  | 1065 |
| 61 | 24.12.4 | `$$v_1 = \hat{v} \\ z^h(v) = \begin{cases} x^R & \text{if } v = v^R; \\ x^R & \text{otherwise;} \end{cases} \\ z^g(v) = ...$$` | An SPE featuring stick-and-carrot punishments that attains ˜ v is | tagged |  | 1065 |

## Section 24.13: Best and worst SPE values

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 62 | 24.13.1 | `$$\underline{v} = \min_{y \in Y, v \in V} \left\{ (1-\delta) \, r\left[h(g), g\right] + \delta v_1 \right\}$$` | Recall from Proposition 2 that the worst equilibrium is self-enforcing, and here we repeat versions of equations (24 . 1 | tagged |  | 1066 |
| 63 | 24.13.2 | `$$(1-\delta) r\left[h(g), g\right] + \delta v_1 \geq (1-\delta) r\left\{h(g), H[h(g)]\right\} + \delta \underline{v}$$` | where the minimization is subject to the incentive constraint | tagged |  | 1066 |
| 64 | — | `$$\underline{v} = \min_{y \in Y} r\left\{h(y), H[h(y)]\right\}$$` | In expression (24 . 13 . 2), we use the worst SPE as the continuation value in the event of a deviation. The minimum wil | untagged_plausible |  | 1066 |
| 65 | — | `$$\overline{v} = \max_{y} r[h(y), y]$$` | The computation of v utilizes the fact that the best SPE is self-rewarding; that is, the best SPE has continuation value | untagged_plausible |  | 1067 |

## Section 24.13.1: When v 1 is outside the candidate set

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 66 | — | `$$r[h(g), y] \geq (1-\delta) r\left\{h(g), H[h(g)]\right\} + \delta \underline{v}$$` | If our candidate v 1 is not within our candidate set [ v, v ] , we have to seek a smaller set. We could find this set by | untagged_plausible |  | 1067 |
| 67 | 24.13.3 | `$$\underline{v} = r\left\{h(\underline{g}), H[h(\underline{g})]\right\}$$` | If our candidate v 1 is not within our candidate set [ v, v ] , we have to seek a smaller set. We could find this set by | tagged |  | 1067 |
| 68 | 24.13.4 | `$$v_1 = \frac{1-\delta}{\delta} \Big( r\left\{h(\underline{g}), H[h(\underline{g})]\right\} - r(h(\underline{g}), \unde...$$` | Solving this equation for v 1 gives | tagged |  | 1067 |
| 69 | 24.13.5 | `$$\underline{v} = r\left\{h(\underline{g}), H[h(\underline{g})]\right\}$$` | instead of using v R as the continuation value to reward adherence (because that is too much to hope for here), we can s | tagged |  | 1068 |
| 70 | 24.13.6 | `$$\overline{v} = \frac{1-\delta}{\delta} \Big( r\left\{h(\underline{g}), H[h(\underline{g})]\right\} - r(h(\underline{g...$$` | instead of using v R as the continuation value to reward adherence (because that is too much to hope for here), we can s | tagged |  | 1068 |

## Section 24.16: Extensions

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 71 | 1 | `$$U = U^* - \theta(y - x)$$` | Consider the following model of Kydland and Prescott (1977). A government chooses the inflation rate y from a closed int | tagged |  | 1076 |
| 72 | 2 | `$$-.5(y - \xi)^2$$` | where U is the unemployment rate, y is the inflation rate set by the government, and U ∗ &gt; 0 is the natural rate of u | tagged |  | 1076 |
| 73 | 3 | `$$r(x,y) = -.5(U^2 + y^2) = -.5[(U^* - \theta(y-x))^2 + y^2]$$` | Thus, if they know y , private agents set ξ = y . All agents choose the same ξ , so that x = ξ in a rational expectation | tagged |  | 1076 |
| 74 | 4 | `$$(1-\delta) \sum_{t=1}^{\infty} \delta^{t-1} r(x_t, y_t)$$` | Now consider the repeated economy where the government cares about | tagged |  | 1077 |

## Flagged for Review (4 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 1044–1045, 1057

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 1044,1045,1057
```
