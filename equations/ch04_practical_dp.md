# Chapter 4: Practical Dynamic Programming

**Lines**: 3422–3756 | **Pages**: 149–162 | **Equations**: 6 tagged, 27 untagged plausible, 6 untagged suspect | **Viz keys**: 0


## Section 4.2: Discrete-state dynamic programming

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | — | `$$v(k) = E + F \ln k$$` | The household's maximum problem, for given values of ( w, r ) and given initial values ( a 0 , s 0 ), is to choose a pol | untagged_suspect |  | 149 |
| 2 | — | `$$\bar{k} = \frac{\beta F}{1 + \beta F} A k^{\alpha}$$` | The household's maximum problem, for given values of ( w, r ) and given initial values ( a 0 , s 0 ), is to choose a pol | untagged_plausible |  | 149 |
| 3 | — | `$$c = (1 - \beta\alpha) A k^{\alpha} - \beta\alpha \ln(A[\beta\alpha]) + \frac{\beta\alpha}{1-\beta\alpha}\ln(\beta\alp...$$` | where β ∈ (0 , 1) is a discount factor and r is fixed rate of return on the assets. We assume that β (1 + r ) &lt; 1. He | untagged_plausible |  | 149 |
| 4 | — | `$$v(k) = c = (1-\beta\alpha)\{\ln A[\beta\alpha] + \frac{\beta\alpha}{1-\beta\alpha}\ln(\beta\alpha)\} + \frac{\beta}{1...$$` | where a is next period's value of asset holdings, and s ′ is next period's value of the shock; here v ( a, s ) is the op | untagged_plausible |  | 149 |

## Section 4.3: Bookkeeping

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 5 | — | `$$r_2(x_t, u_t) + r_1(x_{t+1}, u_{t+1}) g'(u_t) = 0, \quad x_{t+1} = g(u_t)$$` | For a discrete state space of small size, it is easy to solve the Bellman equation numerically by manipulating matrices. | untagged_plausible |  | 150 |
| 6 | — | `$$r_2(x, u) + \beta V'(g(x, u)) g_2(x, u) = 0$$` | Define an operator T ([ v 1 , v 2 ]) that maps a pair of n × 1 vectors [ v 1 , v 2 ] into a pair of n × 1 vectors [ tv 1 | untagged_plausible |  | 150 |
| 7 | — | `$$V'(x) = r_1[f(k) - k', k'] + \beta V'(k') f'(k')$$` | Here it is understood that the 'max' operator applied to an ( n × m ) matrix M returns an ( n × 1) vector whose i th ele | untagged_plausible |  | 150 |

## Section 4.4: Application of Howard improvement algorithm

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 8 | — | `$$v_P(x_i) = \max_{P \in \mathcal{M}} \left\{c_P(x_i) + \beta \sum_{j=1}^{N} P_{ij} \, v_P(x_j)\right\}$$` | The matrices P satisfy P ij ≥ 0, ∑ N j =1 P ij = 1, and additional restrictions dictated by the problem at hand that det | untagged_plausible |  | 151 |
| 9 | 4.4.1 | `$$v_P = \max_{P \in \mathcal{M}} \left\{c_P + \beta P v_P\right\}$$` | [NEEDS DESCRIPTION] | tagged |  | 151 |
| 10 | — | `$$v_P = Tv_P$$` | We can express this as | untagged_suspect |  | 151 |
| 11 | — | `$$B = T - I$$` | [NEEDS DESCRIPTION] | untagged_suspect |  | 151 |
| 12 | — | `$$Bv = \max_P \left\{c_P + \beta P v\right\} - v$$` | where T is the operator defined by the right side of (4 . 4 . 1). Following Putterman and Brumelle (1979) and Putterman  | untagged_plausible |  | 151 |
| 13 | 4.4.2 | `$$Bv = 0$$` | where T is the operator defined by the right side of (4 . 4 . 1). Following Putterman and Brumelle (1979) and Putterman  | tagged |  | 151 |
| 14 | 4.4.3 | `$$(I - \beta P_n) \, v_{P_n} = c_{P_n}$$` | In terms of the operator B , the Bellman equation is | tagged |  | 151 |
| 15 | 4.4.4 | `$$c_{P_{n+1}} + (\beta P_{n+1} - I) \, v_{P_n} = Bv_{P_n}$$` | 2. Find P n +1 such that | tagged |  | 152 |
| 16 | 4.4.5 | `$$v_{P_n} = (I - \beta P_n)^{-1} c_{P_n}$$` | Step 1 is accomplished by setting | tagged |  | 152 |
| 17 | — | `$$(I - \beta P_{n+1}) \, v_{P_{n+1}} + (\beta P_{n+1} - I) \, v_{P_n} = Bv_{P_n}$$` | Following Putterman and Brumelle, the policy improvement algorithm can be interpreted as a version of Newton's method fo | untagged_plausible |  | 152 |
| 18 | 4.4.6 | `$$v_{P_{n+1}} = v_{P_n} + (I - \beta P_{n+1})^{-1} Bv_{P_n}$$` | which implies | tagged |  | 152 |
| 19 | — | `$$v_{n+1} = v_n - G'(v_n)^{-1} G(v_n)$$` | 4 Newton's method for finding the solution of G ( z ) = 0 is to iterate on z n +1 = z n -G ′ ( z n ) -1 G ( z n ) . | untagged_plausible |  | 152 |

## Section 4.5: Numerical implementation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 20 | — | `$$J_0(k_0, \theta_0) = E_0 \sum_{t=0}^{\infty} \beta^t \ln(Ak_t^{\alpha}\theta_t - h_t A k_t^{\alpha}\theta_t)$$` | We shall illustrate Howard's policy improvement algorithm by applying it to our savings example. Consider a feasible pol | untagged_plausible |  | 153 |
| 21 | — | `$$\ln(Ak^{\alpha}\theta - k') + 3E_{\theta'\|\theta} \ln A k^{\alpha}\theta_t$$` | Here j = 1 , 2 , . . . , m where m is the number of possible values for s t , and J j ( a, a ′ ) is the element of J j w | untagged_plausible |  | 153 |
| 22 | — | `$$J_1(k_0, \theta_0) = E_0 \sum_{t=0}^{\infty} \beta^t \ln(Ak_t^{\alpha}\theta_t - h_1 Ak_t^{\alpha}\theta_t)$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 153 |

## Section 4.6.1: Example 1: calculating expected utility

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 23 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | Suppose that the one-period utility function is the constant relative risk aversion form u ( c ) = c 1 -γ / (1 -γ ). Sup | untagged_suspect |  | 154 |
| 24 | — | `$$c_t + a_{t+1} = (r+1)a_t + ws_t$$` | where β ∈ (0 , 1). We can express this equation recursively: | untagged_plausible |  | 154 |
| 25 | — | `$$a_t \ \geq 0$$` | We use a guess-and-verify technique to solve equation (4 . 6 . 2) for V ( c t , λ t ). Guess that V ( c t , λ t ) = u (  | untagged_plausible |  | 154 |
| 26 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | Equation (4 . 6 . 3) is a system of linear equations in w i , i = 1 , . . . , n whose solution can be expressed as | untagged_suspect |  | 155 |

## Section 4.6.2: Example 2: risk-sensitive preferences

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 27 | — | `$$c_t + a_{t+1} = (r+1)a_t + ws_t$$` | Suppose we modify the preferences of the previous example to be of the recursive form | untagged_plausible |  | 155 |
| 28 | — | `$$a_{t+1} \geq 0$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 155 |

## Section 4.6.3: Example 3: costs of business cycles

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 29 | — | `$$T(v_1, v_2)(i, h) = \max \left\{ R_i(i, h) + \beta P_1 v_1^c + \beta P_2 v_2^c \right\}$$` | Robert E. Lucas, Jr., (1987) proposed that the cost of business cycles be measured in terms of a proportional upward shi | untagged_plausible |  | 156 |
| 30 | — | `$$tv_1 = \max\{R_1 + \beta P_{11} v_1^c + \beta P_{21} v_2^c\}$$` | Suppose that the utility function and the consumption process are as in example 1. Then for given Ω, the calculations in | untagged_plausible |  | 156 |
| 31 | — | `$$tv_2 = \max\{R_2 + \beta P_{12} v_1^c + \beta P_{22} v_2^c\}$$` | where the summation is over all possible paths of growth rates between 0 and t . In the case of i.i.d. λ t , this expres | untagged_plausible |  | 156 |
| 32 | — | `$$\begin{bmatrix} tv_1 \\ tv_2 \end{bmatrix} = \max \left\{ \begin{bmatrix} R_1 \\ R_2 \end{bmatrix} + \beta (P \otimes...$$` | Given γ, π , a procedure for constructing the cost of cycles-more precisely, the costs of deviations from mean trend-to  | untagged_plausible |  | 156 |

## Section 4.7: Polynomial approximations

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 33 | — | `$$v_P = \max_{P \in \mathcal{M}} \left[ c_P + \beta P v_P \right]$$` | In chapter 21, we shall study Hopenhayn and Nicolini's (1997) model of optimal unemployment insurance. A planner wants t | untagged_plausible |  | 157 |
| 34 | — | `$$v_P = T v_P$$` | where c, a are given by | untagged_suspect |  | 157 |
| 35 | — | `$$\left(I - \beta P_n\right) v_{P_n} = c_{P_n}$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 158 |

## Section 4.7.2: Chebyshev polynomials

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 36 | — | `$$J_j(a, s) = \begin{cases} 1 & \text{if } g(a, s_j) = a' \\ 0 & \text{otherwise} \end{cases}$$` | Given coefficients c j , j = 0 , . . . , n , the n th-order Chebyshev polynomial approximator is | untagged_plausible |  | 159 |
| 37 | — | `$$r_j(a, a') = u[(r+1)a + ws_j - g(a, s_j)], \quad i = 1, \ldots, m$$` | Given coefficients c j , j = 0 , . . . , n , the n th-order Chebyshev polynomial approximator is | untagged_plausible |  | 159 |
| 38 | — | `$$\begin{bmatrix} v_1 \\ v_2 \end{bmatrix} = \left[ I - \beta \begin{pmatrix} P_{11} J_1 & P_{12} J_1 \\ P_{21} J_2 & P...$$` | We are given a real-valued function f of a single variable x ∈ [ -1 , 1]. For computational purposes, we want to form an | untagged_plausible |  | 159 |
| 39 | — | `$$J_1(k_0, \theta_0) = E_0 \sum_{t=0}^{\infty} \beta^t \ln(Ak_t^{\alpha}\theta_t - h_1 Ak_t^{\alpha}\theta_t)$$` | Here x k is the zero of the k th Chebyshev polynomial on [ -1 , 1]. Given the m ≥ n +1 values of f ( x k ) for k = 1 , . | untagged_plausible |  | 159 |

## Flagged for Review (6 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 149, 151, 154–155, 157

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 149,151,154,155,157
```
