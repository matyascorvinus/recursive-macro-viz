# Chapter 2: Time Series

**Lines**: 1033–3143 | **Pages**: 63–138 | **Equations**: 182 tagged, 90 untagged plausible, 5 untagged suspect | **Viz keys**: 4


## Section 2.2: Markov chains

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 1 | — | `$$\text{Prob}\left(x_{t+1} \| x_t, x_{t-1}, \ldots, x_{t-k}\right) = \text{Prob}\left(x_{t+1} \| x_t\right)$$` | Markov chain transition: | untagged_plausible |  | 0 |
| 2 | — | `$$P_{ij} = \text{Prob}\left(x_{t+1} = e_j \| x_t = e_i\right)$$` | an n -dimensional state space consisting of vectors e i , i = 1 , . . . , n , where e i is an n × 1 unit vector whose i  | untagged_plausible |  | 63 |
| 3 | 2.2.1 | `$$\sum_{j=1}^{n} P_{ij} = 1$$` | a. For i = 1 , . . . , n , the matrix P satisfies | tagged |  | 63 |
| 4 | — | `$$\sum_{i=1}^{n} \pi_{0i} = 1$$` | a. For i = 1 , . . . , n , the matrix P satisfies | untagged_plausible |  | 63 |
| 5 | — | `$$\text{Prob}\left(x_{t+2} = e_j \| x_t = e_i\right) = \sum_{k=1}^{n} \text{Prob}\left(x_{t+2} = e_j \| x_{t+1} = e_k\rig...$$` | A matrix P that satisfies property (2 . 2 . 1) is called a stochastic matrix . A stochastic matrix defines the probabili | untagged_plausible |  | 63 |
| 6 | — | `$$\text{Prob}\left(x_{t+k} = e_j \| x_t = e_i\right) = P_{ij}^{(k)}$$` | where P (2) ij is the i, j element of P 2 . Let P ( k ) i,j denote the i, j element of P k . By iterating on the precedi | untagged_plausible |  | 63 |
| 7 | — | `$$\pi_1' = \text{Prob}(x_1) = \pi_0' P$$` | The unconditional probability distributions of x t are determined by | untagged_plausible | [VIZ: Ergodic Distribution] | 64 |
| 8 | — | `$$\pi_2' = \text{Prob}(x_2) = \pi_0' P^2$$` | The unconditional probability distributions of x t are determined by | untagged_plausible |  | 64 |

## Section 2.2.1: Stationary distributions

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 9 | — | `$$\pi_k' = \text{Prob}(x_k) = \pi_0' P^k$$` | Unconditional probability distributions evolve according to | untagged_plausible |  | 64 |
| 10 | 2.2.2 | `$$\pi_{t+1}' = \pi_t' P$$` | Markov chain transition: | tagged |  | 64 |
| 11 | — | `$$\pi_{t+1} = \pi_t$$` | Markov chain transition: | untagged_plausible | [VIZ: Markov Chain Simulator] | 64 |
| 12 | 2.2.3 | `$$\pi' = \pi' P$$` | that is, if the unconditional distribution remains unaltered with the passage of time. From the law of motion (2 . 2 . 2 | tagged |  | 64 |
| 13 | 2.2.4 | `$$(I - P')\pi = 0$$` | Transposing both sides of this equation gives | tagged |  | 64 |
| 14 | — | `$$P = \begin{bmatrix} 1 & 0 & 0 \\ .2 & .5 & .3 \\ 0 & 0 & 1 \end{bmatrix}$$` | Example 1 . A Markov chain | untagged_plausible |  | 65 |
| 15 | — | `$$P = \begin{bmatrix} .7 & .3 & 0 \\ 0 & .5 & .5 \\ 0 & .9 & .1 \end{bmatrix}$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 65 |

## Section 2.2.2: Asymptotic stationarity

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 16 | — | `$$\lim_{t \to \infty} \pi_t = \pi_{\infty}$$` | We often ask the following question about a Markov process: for an arbitrary initial distribution π 0 , do the unconditi | untagged_plausible |  | 65 |

## Section 2.2.3: Forecasting the state

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 17 | 2.2.5 | `$$E\left[x_{t+1} \| x_t = e_i\right] = \begin{bmatrix} P_{i1} \\ P_{i2} \\ \vdots \\ P_{in} \end{bmatrix} = P' e_i = P_i'$$` | The minimum mean squared error forecast of the state next period is the conditional mathematical expectation: | tagged |  | 66 |
| 18 | 2.2.6 | `$$x_{t+1} = P' x_t + v_{t+1}$$` | Markov chain transition: | tagged |  | 66 |
| 19 | 2.2.7 | `$$y_{t+1} = \overline{y}' P' x_t + \overline{y}' v_{t+1}$$` | Markov chain transition: | tagged |  | 66 |

## Section 2.2.4: Forecasting functions of the state

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 20 | 2.2.8 | `$$E\left(y_{t+1} \| x_t = e_i\right) = \sum_j P_{ij} \overline{y}_j = (P \overline{y})_i$$` | From the conditional and unconditional probability distributions that we have listed, it follows that the unconditional  | tagged |  | 67 |
| 21 | 2.2.9 | `$$E\left(y_{t+2} \| x_t = e_i\right) = \sum_j P_{ij}^{(2)} \overline{y}_j = (P^2 \overline{y})_i$$` | From the conditional and unconditional probability distributions that we have listed, it follows that the unconditional  | tagged |  | 67 |
| 22 | — | `$$E\left[E\left(y_{t+2} \| x_{t+1} = e_j\right) \| x_t = e_i\right] = \sum_j P_{ij} \sum_k P_{jk} \overline{y}_k = \sum_j...$$` | and so on, where P (2) ik denotes the ( i, k ) element of P 2 and ( · ) i denotes the i th row of the matrix ( · ). An e | untagged_plausible |  | 67 |
| 23 | — | `$$Ey_t = \sum_i \pi_{s,i} \overline{y}_i = \pi_s' \overline{y} = (\pi_0' P^t) \overline{y} = \pi_0'(P^t \overline{y})$$` | and so on, where P (2) ik denotes the ( i, k ) element of P 2 and ( · ) i denotes the i th row of the matrix ( · ). An e | untagged_plausible |  | 67 |
| 24 | — | `$$E\left[E\left(y_t \| x_0 = e_i\right)\right] = \sum_i \pi_{0,i} \sum_j P_{ij} \overline{y}_j = \sum_j \left(\sum_i \pi...$$` | Equation the first and last terms yields E [ E ( y t +2 \| x t +1 ) \| x t ] = E [ y t +2 \| x t ] . This is an example of  | untagged_plausible |  | 67 |
| 25 | — | `$$E\left[E(y_t \| x_0 = e_i)\right] = \sum_i \pi_{0i} \sum_j P_{ij} \overline{y}_j = \sum_j \left(\sum_i \pi_{0i} P_{ij}...$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 67 |

## Section 2.2.5: Forecasting functions

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 26 | — | `$$E[y_{t+k}\|x_t = e_i] = (P^k \overline{y})_i$$` | There are powerful formulas for forecasting functions of a Markov state. Again, let y be an n × 1 vector and consider th | untagged_plausible |  | 68 |
| 27 | 2.2.10 | `$$E[y_{t+k}\|x_t] = P^k \overline{y}$$` | where ( P k y ) i denotes the i th row of P k y . Stacking all n rows together, we express this as | tagged |  | 68 |
| 28 | — | `$$\sum_{k=0}^{\infty} \beta^k E[y_{t+k}\|x_t = \pi_t] = \left[(I - \beta P)^{-1} \overline{y}\right]$$` | where ( P k y ) i denotes the i th row of P k y . Stacking all n rows together, we express this as | untagged_plausible |  | 68 |

## Section 2.2.7: Invariant functions and ergodicity

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 29 | 2.2.11 | `$$\frac{1}{T} \sum_{t=1}^{T} y_t \to E[y_{\infty}\|x_0]$$` | Theorem 2.2.3. Let y define a random variable as a function of an underlying state x , where x is governed by a stationa | tagged |  | 69 |
| 30 | 2.2.12 | `$$E[y_{t+1}\|x_t] = y_t$$` | Markov chain transition: | tagged |  | 70 |
| 31 | — | `$$E(y_{t+1} - y_t)^2 = E\left[E\left(y_{t+1}^2 - 2y_{t+1}y_t + y_t^2\right)\|x_t\right] = E\left[Ey_{t+1}^2\|x_t - 2E(y_{...$$` | Proof. By using the law of iterated expectations, notice that | untagged_plausible |  | 70 |
| 32 | 2.2.13 | `$$(P - I)\overline{y} = 0$$` | Equation (2 . 2 . 12) can be expressed as Py = y or | tagged |  | 71 |
| 33 | — | `$$\pi_i = b_1 \hat{\pi}^{(1)} + b_2 \hat{\pi}^{(2)} + \cdots + b_m \hat{\pi}^{(m)}$$` | Remark: Let ˜ π (1) , ˜ π (2) , . . . , ˜ π ( m ) be m distinct 'basis' stationary distributions for an n state Markov c | untagged_plausible |  | 71 |
| 34 | 2.2.14 | `$$\frac{1}{T} \sum_{t=1}^{T} y_t \to E[y_t]$$` | Theorem 2.2.5. Let y define a random variable on a stationary and ergodic Markov chain ( P, π ) . Then with probability  | tagged | [VIZ: LQ Permanent Income] | 71 |
| 35 | — | `$$P = \begin{bmatrix} .8 & .2 & 0 \\ .1 & .9 & 0 \\ 1 & 0 & 0 \end{bmatrix}$$` | has a continuum of | untagged_plausible |  | 72 |

## Section 2.2.9: The likelihood function

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 36 | 2.2.15 | `$$L = \text{Prob}(x_{T_0}, x_{T_0-1}, \ldots, T_0, T_0) = P_{x_1, x_0} P_{x_2, x_1} \cdots P_{x_T, x_{T-1}} \pi_{0, x_0}$$` | Let P be an n × n stochastic matrix with states 1 , 2 , . . . , n . Let π 0 be an n × 1 vector with nonnegative elements | tagged |  | 73 |
| 37 | — | `$$L = \pi_{0,i} \prod_i \prod_j P_{ij}^{n_{ij}}$$` | 2 An index in the back of the book lists Matlab programs. | untagged_plausible |  | 73 |

## Section 2.3: Continuous-state Markov chain

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 38 | 2.3.1 | `$$\pi\left(x'\right) = \pi\left(x_t \| x_{t-1}\right) \cdots \pi\left(x_1 \| x_0\right) \pi_0\left(x_0\right)$$` | In chapter 8, we shall use a somewhat different notation to express the same ideas. This alternative notation can accomm | tagged |  | 74 |
| 39 | — | `$$\pi_t\left(x\right) = \int \pi\left(x \| x_{t-1}\right) \pi_{t-1}\left(x_{t-1}\right) d x_{t-1}$$` | In chapter 8, we shall use a somewhat different notation to express the same ideas. This alternative notation can accomm | untagged_plausible |  | 74 |
| 40 | — | `$$\pi_{\infty}\left(x'\right) \equiv \int \pi\left(x' \| x\right) \pi_{\infty}\left(x\right) dx$$` | A stationary or invariant distribution satisfies | untagged_plausible |  | 74 |
| 41 | — | `$$\pi_0\left(x'\right) \equiv \int \pi\left(x' \| x\right) \pi_0\left(x\right) dx$$` | Definition: A Markov chain ( π ( s ′ \| s ) , π 0 ( s ) ) is said to be stationary if π 0 satisfies | untagged_plausible |  | 74 |
| 42 | — | `$$\int \phi\left(x'\right) \pi\left(x' \| x\right) dx' = \phi\left(x\right)$$` | Definition: Paralleling our discussion of finite-state Markov chains, we can say that the function φ ( s ) is invariant  | untagged_plausible |  | 74 |
| 43 | — | `$$\frac{1}{T} \sum_{t=1}^{T} y_t \to Ey = \int y\left(x\right) \pi_0\left(x\right) dx$$` | Theorem 2.3.1. Let y ( s ) be a random variable, a measurable function of s , and let ( π ( s ′ \| s ) , π 0 ( s ) ) be a | untagged_plausible |  | 75 |

## Section 2.4: Stochastic linear difference equations

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 44 | 2.4.1 | `$$x_{t+1} = Ax_t + Cw_{t+1}$$` | Markov chain transition: | tagged | [VIZ: Impulse Response Function] | 75 |
| 45 | — | `$$f\left(x\right) = (2\pi)^{-\frac{1}{2}n} \|\Sigma\|^{-\frac{1}{2}} \exp\left\{-\frac{1}{2}(x - \mu)' \Sigma^{-1} (x - \...$$` | 4 An n × 1 vector z that is multivariate normal has the density function | untagged_plausible |  | 75 |
| 46 | 2.4.2a | `$$Ew_{t+1}\|J_t = 0$$` | Markov chain transition: | tagged |  | 76 |
| 47 | 2.4.2b | `$$Ew_{t+1}w_{t+1}'\|J_t = I$$` | Markov chain transition: | tagged |  | 76 |
| 48 | — | `$$Ew_{t+1} = 0$$` | Markov chain transition: | untagged_suspect |  | 76 |
| 49 | — | `$$Ew_t w_{t-j} = \begin{cases} I, & \text{if } j = 0; \\ 0, & \text{if } j \neq 0. \end{cases}$$` | Assumption A3: w t +1 is a process satisfying | untagged_plausible |  | 76 |
| 50 | 2.4.3a | `$$x_{t+1} = Ax_t + Cw_{t+1}$$` | Markov chain transition: | tagged |  | 76 |
| 51 | 2.4.3b | `$$y_t = Gx_t$$` | Markov chain transition: | tagged |  | 76 |
| 52 | — | `$$\begin{bmatrix} x_{1,t+1} \\ x_{2,t} \\ 1 \end{bmatrix} = \begin{bmatrix} \rho_1 & \rho_2 & \alpha \\ 1 & 0 & 0 \\ 0 ...$$` | Example 1. Scalar second-order autoregression: Assume that z t and w t are scalar processes and that | untagged_plausible |  | 77 |
| 53 | — | `$$x_y = \begin{bmatrix} 1 & 0 & 0 \end{bmatrix} \begin{bmatrix} x_{1,t} \\ x_{2,t-1} \\ 1 \end{bmatrix}$$` | Represent this relationship as the system which has form (2 . 4 . 3). | untagged_plausible |  | 77 |
| 54 | — | `$$x_{t+1} = \rho x_t + \sigma w_{t+1} + \gamma w_t$$` | Example 2. First-order scalar mixed moving average and autoregression: Let | untagged_plausible |  | 77 |
| 55 | — | `$$\begin{bmatrix} x_{t+1} \\ w_{t+1} \end{bmatrix} = \begin{bmatrix} \rho & \gamma \\ 0 & 0 \end{bmatrix} \begin{bmatri...$$` | Example 3. Vector autoregression: Let z t be an n × 1 vector of random variables. We define a vector autoregression by a | untagged_plausible |  | 77 |
| 56 | 2.4.4 | `$$x_{t+1} = \sum_{j=1}^{p} A_j x_{t+1-j} + C_0 w_{t+1}$$` | Example 3. Vector autoregression: Let z t be an n × 1 vector of random variables. We define a vector autoregression by a | tagged |  | 77 |
| 57 | 2.4.5 | `$$\begin{bmatrix} x_{t+1} \\ x_t \\ x_{t-1} \\ x_{t-2} \end{bmatrix} = \begin{bmatrix} A_1 & A_2 & A_3 & A_4 \\ I & 0 &...$$` | Markov chain transition: | tagged |  | 77 |

## Section 2.4.1: First and second moments

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 58 | 2.4.6 | `$$\begin{bmatrix} x_{1,t+1} \\ 1 \end{bmatrix} = \begin{bmatrix} \hat{A} & \hat{\mu} \\ 0 & 1 \end{bmatrix} \begin{bmat...$$` | We shall often find it useful to assume that (2 . 4 . 3) takes the special form | tagged |  | 78 |
| 59 | 2.4.7 | `$$\mu_{t+1} = A\mu_t$$` | Markov chain transition: | tagged |  | 79 |
| 60 | 2.4.8 | `$$(I - A)\mu = 0$$` | Moment formulas — unconditional mean and covariance: | tagged |  | 79 |
| 61 | 2.4.9 | `$$x_{t+1} - \mu_{t+1} = A\left(x_t - \mu_t\right) + Cw_{t+1}$$` | which characterizes the mean µ as an eigenvector associated with the single unit eigenvalue of A . The condition that th | tagged |  | 79 |
| 62 | — | `$$E\left(x_{t+1} - \mu_{t+1}\right)\left(x_{t+1} - \mu_{t+1}\right)' = AE\left(x_t - \mu_t\right)\left(x_t - \mu_t\righ...$$` | From equation (2 . 4 . 9), we can compute that the law of motion of the covariance matrices Σ t ≡ E ( x t -µ t )( x t -µ | untagged_plausible |  | 79 |
| 63 | — | `$$\Sigma_{t+1} = A\Sigma_t A' + CC'$$` | Markov chain transition: | untagged_plausible |  | 79 |
| 64 | 2.4.10 | `$$\Sigma_{\infty} = A\Sigma_{\infty} A' + CC'$$` | A fixed point of this matrix difference equation evidently satisfies | tagged |  | 80 |
| 65 | — | `$$(x_{t+j} - \mu_{t+j}) = A^j\left(x_t - \mu_t\right) + Cw_{t+j} + \cdots + A^{j-1}Cw_{t+1}$$` | By virtue of (2 . 4 . 1) and (2 . 4 . 7), note that for j ≥ | untagged_plausible |  | 80 |
| 66 | 2.4.11 | `$$\Sigma_{x,t,j} \equiv E\left(x_{t+j} - \mu_{t+j}\right)\left(x_t - \mu_t\right)' = A^j \Sigma_t$$` | Postmultiplying both sides by ( x t -µ t ) ′ and taking expectations shows that the autocovariance sequence satisfies | tagged |  | 80 |
| 67 | 2.4.12 | `$$E\left(y_{t+j} - \mu_{y,t+j}\right)\left(y_t - \mu_{y,t}\right)' = G\Sigma_{x,t+j,t}G'$$` | Suppose that y t = Gx t . Then µ yt = Ey t = Gµ t and | tagged |  | 80 |

## Section 2.4.3: Impulse response function

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 68 | 2.4.13 | `$$(I - AL)x_{t+1} = Cw_{t+1}$$` | Markov chain transition: | tagged |  | 81 |
| 69 | 2.4.14 | `$$x_t = A^t x_0 + \sum_{j=0}^{t-1} A^j C w_{t-j}$$` | Iterate equation (2 . 4 . 1) forward from t = 0 to get | tagged |  | 81 |
| 70 | 2.4.15 | `$$y_t = GA^t x_0 + G \sum_{j=0}^{t-1} A^j C w_{t-j}$$` | Iterate equation (2 . 4 . 1) forward from t = 0 to get | tagged |  | 81 |
| 71 | 2.4.16 | `$$E\left(y_t - Ey_t\|x_0\right)\left(y_t - Ey_t\|x_0\right)' = G\left(\sum_{k=0}^{t-1} A^k CC' A^{k'}\right) G'$$` | Equation (2 . 4 . 15) implies that the t -step ahead conditional covariance matrices are given by | tagged |  | 82 |

## Section 2.4.4: Prediction and discounting

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 72 | 2.4.17 | `$$E_t x_{t+j} = A^j x_t$$` | Markov chain transition: | tagged |  | 82 |
| 73 | 2.4.18 | `$$E_t \sum_{j=0}^{\infty} \beta^j y_{t+j} = G(I - \beta A)^{-1} x_t$$` | for j ≥ 1, where E t ( · ) denotes the mathematical expectation conditioned on x t = ( x t , x t -1 , . . . , x 0 ). Let | tagged |  | 82 |

## Section 2.4.5: 2. Evaluation of dynamic criterion

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 74 | 2.4.19 | `$$a_t = x_t' \nu x_t + \sigma$$` | Markov chain transition: | tagged |  | 83 |
| 75 | — | `$$a_t = x_t' Y x_t + \beta E_t \left(x_{t+1}' \nu x_{t+1} + \sigma\right) = x_t' Y x_t + \beta E_t \left[\left(Ax_t + C...$$` | where x t obeys the stochastic difference equation (2 . 4 . 1) and Y is an n × n matrix. To get a formula for α t , we u | untagged_plausible |  | 83 |
| 76 | 2.4.20a | `$$\nu = Y + \beta A' \nu A$$` | where ν is an ( n × n ) matrix and σ is a scalar. The definition of α t and the guess (2 . 4 . 19) imply | tagged |  | 83 |
| 77 | 2.4.20b | `$$\sigma = \beta \sigma + \beta \, \text{trace} \, \nu CC'$$` | It follows that ν and σ satisfy | tagged |  | 83 |
| 78 | — | `$$z_t = Hx_t$$` | Markov chain transition: | untagged_suspect |  | 84 |
| 79 | 2.4.21 | `$$a_t = E_t \sum_{j=0}^{\infty} \left(\beta^j z_{t+j}\right) w_{t+j}$$` | To compute α t , we simply set Y = H ′ G in (2 . 4 . 19) and (2 . 4 . 20). In this application, the term σ functions as  | tagged |  | 84 |
| 80 | 2.4.22 | `$$x_{t+1} = Ax_t + Bu_t + Cw_{t+1}$$` | Markov chain transition: | tagged |  | 84 |
| 81 | 2.4.23 | `$$u_t = -F_0 x_t$$` | Markov chain transition: | tagged |  | 84 |
| 82 | — | `$$x_{t+1} = A_o x_t + Cw_{t+1}$$` | Markov chain transition: | untagged_plausible |  | 84 |
| 83 | — | `$$v(x_0) = -E_0 \sum_{t=0}^{\infty} \beta^t \left[x_t' R x_t + u_t' Q u_t\right]$$` | where A o = A -BF 0 . We want to compute the value function | untagged_plausible |  | 84 |
| 84 | 2.4.24 | `$$v(x_0) = -x_0' P_0 x_0 - \sigma$$` | for fixed positive definite matrices R and Q , fixed decision rule F 0 in (2 . 4 . 23) and arbitrary initial condition x | tagged |  | 84 |
| 85 | 2.4.25 | `$$P_0 = R + F_0' Q F_0 + \beta (A - BF_0)' P_0 (A - BF_0)$$` | where by applying formulas (2 . 4 . 19) and (2 . 4 . 20), P 0 satisfies the following formula: | tagged |  | 85 |
| 86 | 2.4.26 | `$$v(x_1) = -x_1' P_0 x_1 - \sigma$$` | Now consider the following one-period problem. Suppose that we must use decision rule F 0 from time 1 onward, so that th | tagged |  | 85 |
| 87 | 2.4.27 | `$$\max -\left[x_0' R x_0 + u_0' Q u_0 + \beta E\left\{(Ax_0 + Bu_0 + Cw_1)' P_0 (Ax_0 + Bu_0 + Cw_1) + \beta\sigma\righ...$$` | Taking u t = -F 0 x t as given for t ≥ 1, what is the best choice of u 0 ? This leads to the optimum problem: | tagged |  | 85 |
| 88 | 2.4.28 | `$$u_0 = -F_1 x_0$$` | The first-order conditions for this problem can be rearranged to attain | tagged |  | 85 |
| 89 | 2.4.29 | `$$F_1 = \beta (Q + \beta B' P_0 B)^{-1} B' P_0 A$$` | The first-order conditions for this problem can be rearranged to attain | tagged |  | 85 |
| 90 | 2.4.30 | `$$P_j = R + F_j' Q F_j + \beta (A - BF_j)' P_j (A - BF_j) \quad F_{j+1} = \beta (Q + \beta B' P_j B)^{-1} B' P_j A$$` | It is tempting to iterate on (2 . 4 . 29) and (2 . 4 . 25) as follows to seek a decision rule from which a decision make | tagged |  | 85 |
| 91 | 2.4.31a | `$$P_{j+1} = R + F_j' Q F_j + \beta (A - BF_j)' P_j (A - BF_j)$$` | As we shall see in chapter 4, this is an excellent algorithm for solving a dynamic programming problem. It is an example | tagged |  | 86 |

## Section 2.5: Population regression

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 92 | 2.4.31b | `$$F_j = \beta (Q + \beta B' P_j B)^{-1} B' P_j A$$` | We consider the following least-squares approximation problem: find a 1 × p vector of real numbers β that attain | tagged |  | 86 |
| 93 | 2.5.2 | `$$E(Y - \beta X) X' = 0$$` | E ( Y -βX ) 2 with respect to β is | tagged |  | 87 |
| 94 | 2.5.3 | `$$\beta = (EYX') \left[E(XX')\right]^{-1}$$` | which can be rearranged as | tagged |  | 87 |
| 95 | 2.5.4 | `$$Y = \beta X + \epsilon$$` | By using the formulas (2 . 4 . 8), (2 . 4 . 10), (2 . 4 . 11), and (2 . 4 . 12), we can compute EXX ′ and EY X ′ for wha | tagged |  | 87 |

## Section 2.5.1: Multiple regressors

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 96 | 2.5.5 | `$$Y = \beta X + \epsilon$$` | Now let Y be an n × 1 vector of random variables and think of regression solving the least squares problem for each of t | tagged |  | 88 |
| 97 | 2.5.6 | `$$\hat{\beta} = E(YX')[E(XX')]^{-1}$$` | where β is now n × p and /epsilon1 is now an n × 1 vector of least squares residuals. The population regression coeffici | tagged |  | 88 |

## Section 2.6: Estimation of model parameters

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 98 | 2.6.1 | `$$f(x_T, x_{T-1}, \ldots, x_0) = f(x_T \| x_{T-1}, \ldots, x_0) \, f(x_{T-1} \| x_{T-2}, \ldots, x_0) \cdots f(x_1 \| x_0)...$$` | Given a sample of observations for { x t } T t =0 ≡ x t , t = 0 , . . . , T , the likelihood function is defined as the  | tagged |  | 88 |
| 99 | 2.6.2 | `$$f(x_T, \ldots, x_0) = f(x_T \| x_{T-1}) \, f(x_{T-1} \| x_{T-2}) \cdots f(x_1 \| x_0) \, f(x_0)$$` | property possessed by equation (2 . 4 . 1). Then the likelihood function has the recursive form | tagged |  | 89 |
| 100 | 2.6.3 | `$$\begin{aligned} \log f(x_{t+1} \| x_t) &= -\tfrac{5}{2} n \log(2\pi) - .5 \log \det\,(CC') \\ &- .5 (x_{t+1} - Ax_t)' ...$$` | If we assume that the w t 's are Gaussian, then the conditional distribution f ( x t +1 \| x t ) is Gaussian with mean Ax | tagged |  | 89 |

## Section 2.7: The Kalman filter

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 101 | 2.7.1 | `$$x_{t+1} = Ax_t + Cw_{t+1}$$` | Markov chain transition: | tagged |  | 90 |
| 102 | 2.7.2 | `$$y_t = Gx_t + v_t$$` | Markov chain transition: | tagged |  | 90 |
| 103 | 2.7.3 | `$$x_0 \sim \mathcal{N}(\hat{x}_0, \Sigma_0)$$` | where x t is an n × 1 state vector and y t is an m × 1 vector of signals on the hidden state; w t +1 is a p × 1 vector i | tagged |  | 90 |
| 104 | 2.7.4 | `$$y_t \sim \mathcal{N}(G\hat{x}_t, G\Sigma_t G' + R)$$` | We work forward in time, starting at time t = 0 before we observe y 0 . Specification (2 . 7 . 2), (2 . 7 . 3) implies t | tagged |  | 90 |
| 105 | 2.7.5 | `$$y_t \sim \mathcal{N}(G\hat{x}_t, G\Sigma_t G' + R)$$` | For t ≥ 0, let y t = [ y t , y t -1 , . . . , y 0 ] . We want seek an expression for the probability distribution of y t | tagged |  | 90 |
| 106 | 2.7.6 | `$$x_a - \hat{x}_0 = L_0(y_0 - G\hat{x}_0) + \eta$$` | We use the insight that the information in y 0 that is new relative to the information (ˆ x 0 , Σ 0 ) that we knew befor | tagged |  | 91 |
| 107 | 2.7.7 | `$$L_0 = \Sigma_0 G'(G\Sigma_0 G' + R)^{-1}$$` | where η is a matrix of least squares residuals whose orthogonality to ( y 0 -G ˆ x 0 ) characterizes L 0 as population l | tagged |  | 91 |
| 108 | 2.7.8 | `$$x_1 = A\hat{x}_0 + A(x_a - \hat{x}_0) + Cw_1$$` | Evaluating the moment matrices and solving for L 0 gives the formula | tagged |  | 91 |
| 109 | 2.7.9 | `$$\hat{x}_1 = A\hat{x}_0 + AL_0(y_0 - G\hat{x}_0)$$` | Having constructed E [ x 0 \| y 0 ] , we can construct ˆ x 1 = E [ x 1 \| y 0 ] as follows. 16 Equation (2 . 7 . 1) implie | tagged |  | 91 |
| 110 | 2.7.10 | `$$K_0 = A\Sigma_0 G'(G\Sigma_0 G' + R)^{-1}$$` | Furthermore, applying (2 . 7 . 6) shows that Ex 1 \| y 0 = A ˆ x 0 + AL 0 ( y 0 -G ˆ x 0 ), which we express as | tagged |  | 91 |
| 111 | 2.7.9 | `$$\hat{x}_1 = A\hat{x}_0 + K_0(y_0 - G\hat{x}_0)$$` | Furthermore, applying (2 . 7 . 6) shows that Ex 1 \| y 0 = A ˆ x 0 + AL 0 ( y 0 -G ˆ x 0 ), which we express as | tagged |  | 91 |
| 112 | 2.7.11 | `$$x_1 - \hat{x}_1 = A(x_a - \hat{x}_0) + Cw_1 - K_0(y_0 - G\hat{x}_0)$$` | Subtract (2 . 7 . 9) from (2 . 7 . 8) to get | tagged |  | 92 |
| 113 | 2.7.12 | `$$\Sigma_1 = (A - K_0 G)\Sigma_0(A - K_0 G)' + (CC' + K_0 R K_0')$$` | Use this equation and y 0 = Gx 0 + v 0 to compute the following formula for the conditional variance E ( x 1 -ˆ x 1 )( x | tagged |  | 92 |
| 114 | 2.7.13a | `$$a_0 = y_0 - G\hat{x}_0$$` | Thus, we have deduced the conditional distribution x 1 \| y 0 ∼ N (ˆ x 1 , Σ 1 ). Collecting equations, we can write | tagged |  | 92 |
| 115 | 2.7.13b | `$$K_0 = A\Sigma_0 G'(G\Sigma_0 G' + R)^{-1}$$` | Thus, we have deduced the conditional distribution x 1 \| y 0 ∼ N (ˆ x 1 , Σ 1 ). Collecting equations, we can write | tagged |  | 92 |
| 116 | 2.7.13c | `$$\hat{x}_1 = A\hat{x}_0 + K_0 a_0$$` | [NEEDS DESCRIPTION] | tagged |  | 92 |
| 117 | 2.7.13d | `$$\Sigma_1 = CC' + K_0 R K_0' + (A - K_0 G)\,\Sigma_0\,(A - K_0 G)'$$` | [NEEDS DESCRIPTION] | tagged |  | 92 |
| 118 | 2.7.14a | `$$a_t = y_t - G\hat{x}_t$$` | Markov chain transition: | tagged |  | 92 |
| 119 | 2.7.14b | `$$K_t = A\Sigma_t G'(G\Sigma_t G' + R)^{-1}$$` | Markov chain transition: | tagged |  | 92 |
| 120 | 2.7.14c | `$$\hat{x}_{t+1} = A\hat{x}_t + K_t a_t$$` | Markov chain transition: | tagged |  | 92 |
| 121 | 2.7.14d | `$$\Sigma_{t+1} = CC' + K_t R K_t' + (A - K_t G)\,\Sigma_t\,(A - K_t G)'$$` | Markov chain transition: | tagged |  | 92 |
| 122 | 2.7.15 | `$$\Sigma_{t+1} = A\Sigma_t A' + CC' - A\Sigma_t G'(G\Sigma_t G' + R)^{-1} G\Sigma_t A'$$` | Markov chain transition: | tagged |  | 92 |

## Section 2.8: Estimation again

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 123 | 2.8.1a | `$$\hat{x}_{t+1} = A\hat{x}_t + K_t a_t$$` | Markov chain transition: | tagged |  | 94 |
| 124 | 2.8.1b | `$$y_t = G\hat{x}_t + a_t$$` | Markov chain transition: | tagged |  | 94 |
| 125 | 2.8.2 | `$$f(y_T, \ldots, y_0) = f(y_T \| y^{T-1})\, f(y_{T-1} \| y^{T-2}) \cdots f(y_1 \| y_0)\, f(y_0)$$` | As a counterpart to (2 . 6 . 2), we can factor the likelihood function for a sample ( y T , y T -1 , . . . , y 0 ) as | tagged |  | 94 |
| 126 | 2.8.3 | `$$\log f(y_t \| y^{t-1}) = -\tfrac{5}{2} m \log(2\pi) - .5 \log \det(\Omega_t) - .5 a_t' \Omega_t^{-1} a_t$$` | The log of the conditional density of the m × 1 vector y t is | tagged |  | 94 |
| 127 | — | `$$\hat{p}(\theta \| y_0^T) = \frac{f(y_0^T \| \theta)\, p(\theta)}{\int f(y_0^T \| \theta)\, p(\theta)\, d\theta}$$` | 'views' or 'information' about θ before seeing y T 0 , our views about θ after seeing y T 0 are described by a posterior | untagged_plausible |  | 95 |

## Section 2.9.2: A time-invariant VAR

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 128 | 2.9.1a | `$$\hat{x}_{t+1} = \bar{A}\hat{x}_t + K a_t$$` | Markov chain transition: | tagged |  | 95 |
| 129 | 2.9.1b | `$$y_t = G\hat{x}_t + a_t$$` | Markov chain transition: | tagged |  | 95 |
| 130 | 2.9.2 | `$$\hat{x}_{t+1} = \sum_{j=0}^{\infty} (A - KG)^j K y_{t-j}$$` | unity, 22 we can solve the preceding equation to get | tagged |  | 96 |
| 131 | 2.9.3 | `$$y_t = G \sum_{j=0}^{\infty} (A - KG)^j K y_{t-j-1} + a_t$$` | Then solving (2 . 9 . 1 b ) for y t gives the vector autoregression | tagged |  | 96 |
| 132 | 2.9.4 | `$$E\left[a_t y_{t-j-1}'\right] = 0 \quad \forall j \geq 0$$` | The orthogonality conditions (2 . 9 . 4) identify (2 . 9 . 3) as a vector autoregression. | tagged |  | 96 |

## Section 2.10.1: Muth's reverse engineering exercise

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 133 | 2.10.1a | `$$y_{t+1}^e = K \sum_{j=0}^{\infty} (1 - K)^j y_{t-j}$$` | [NEEDS DESCRIPTION] | tagged |  | 97 |
| 134 | 2.10.1b | `$$y_{t+1}^e = (1 - K) y_t^e + K y_t$$` | Markov chain transition: | tagged |  | 97 |
| 135 | 2.10.2a | `$$x_{t+1} = x_t + w_{t+1}$$` | Markov chain transition: | tagged |  | 97 |
| 136 | 2.10.2b | `$$y_t = x_t + v_t$$` | Markov chain transition: | tagged |  | 97 |
| 137 | 2.10.3a | `$$K_t = \frac{\Sigma_t}{\Sigma_t + R}$$` | For this problem, A = 1 , CC ′ = Q,G = 1, making the Kalman filtering equations become | tagged |  | 98 |
| 138 | 2.10.3b | `$$\Sigma_{t+1} = \Sigma_t + Q - \frac{\Sigma_t^2}{\Sigma_t + R}$$` | For this problem, A = 1 , CC ′ = Q,G = 1, making the Kalman filtering equations become | tagged |  | 98 |
| 139 | 2.10.4 | `$$\Sigma_{t+1} = \frac{\Sigma_t(R + Q) + QR}{\Sigma_t + R}$$` | The second equation can be rewritten | tagged |  | 98 |
| 140 | 2.10.5 | `$$\hat{x}_{t+1} = (1 - K)\hat{x}_t + K y_t$$` | Markov chain transition: | tagged |  | 99 |
| 141 | 2.10.6a | `$$E\left[x_{t+j} \| y^{t-1}\right] = A^j \hat{x}_t$$` | The dependence of the forecast on horizon can be studied using the formulas | tagged |  | 99 |
| 142 | 2.10.6b | `$$E\left[y_{t+j} \| y^{t-1}\right] = GA^j \hat{x}_t$$` | In the case of Muth's example, | tagged |  | 99 |
| 143 | — | `$$\hat{x}_{t+1} = \hat{x}_t + K a_t$$` | Markov chain transition: | untagged_plausible |  | 99 |
| 144 | 2.10.7 | `$$y_{t+1} - y_t = a_{t+1} + (K - 1) a_t$$` | Markov chain transition: | tagged |  | 100 |

## Section 2.10.2: Jovanovic's application

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 145 | 2.10.8a | `$$m_t = (1 - K_t) m_{t-1} + K_t y_t$$` | Markov chain transition: | tagged |  | 100 |
| 146 | 2.10.8b | `$$K_t = \frac{\Sigma_0}{\Sigma_0 + R}$$` | In chapter 6, we will describe a version of Jovanovic's (1979) matching model, at the core of which is a 'signal-extract | tagged |  | 100 |
| 147 | 2.10.8c | `$$\Sigma_{t+1} = \frac{\Sigma_0 R}{\Sigma_0 + R}$$` | [NEEDS DESCRIPTION] | tagged |  | 100 |
| 148 | 2.10.9 | `$$\frac{1}{\Sigma_{t+1}} = \frac{1}{\Sigma_t} + \frac{1}{R}$$` | It is instructive to write equation (2 . 10 . 8 c ) as | tagged |  | 100 |
| 149 | — | `$$m_{t+1} = m_t + \bar{K}_{t+1} a_{t+1}$$` | Markov chain transition: | untagged_plausible |  | 101 |
| 150 | — | `$$E(m_{t+1} - m_t)^2 = K_{t+1}^2 \sigma_{a,t+1}^2$$` | We can represent the Kalman filter in the form | untagged_plausible |  | 101 |
| 151 | — | `$$E(m_{t+1} - m_t)^2 = \frac{\Sigma_{t+1}^2}{\Sigma_{t+1} + R}$$` | where a t +1 = y t +1 -m t and the variance of a t is equal to σ 2 a,t +1 = (Σ t +1 + R ) from equation (5 . 6 . 5). Thi | untagged_plausible |  | 101 |
| 152 | — | `$$m_{t+1} = m_t + \beta_{t+1} u_{t+1}$$` | Markov chain transition: | untagged_plausible |  | 101 |

## Section 2.11: The spectrum

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 153 | 2.11.1 | `$$S_x(\omega) \equiv \sum_{\tau=-\infty}^{\infty} C_x(\tau) e^{-i\omega\tau}$$` | The spectral density matrix of this covariance stationary distribution S x ( ω ) is defined to be the Fourier transform  | tagged |  | 102 |
| 154 | 2.11.2 | `$$S_x(\omega) = \left[I - Ae^{-i\omega}\right]^{-1} CC' \left[I - A'e^{+i\omega}\right]^{-1}, \quad \forall \omega \in ...$$` | For the system (2 . 4 . 1), the spectral density of the stationary distribution is given by the formula | tagged |  | 102 |
| 155 | — | `$$C_x(\tau) = (1/2\pi) \int_{-\pi}^{\pi} S_x(\omega)\, e^{i\tau\omega}\, d\omega$$` | The spectral density summarizes all covariances. They can be recovered from S x ( ω ) by the Fourier inversion formula | untagged_plausible |  | 102 |
| 156 | — | `$$C_x(0) = (1/2\pi) \int_{-\pi}^{\pi} S_x(\omega)\, d\omega$$` | Setting τ = 0 in the inversion formula gives | untagged_plausible |  | 102 |
| 157 | — | `$$S_x(0) = \sum_{\tau=-\infty}^{\infty} C_x(\tau)$$` | which shows that the spectral density decomposes covariance across frequencies. 27 A formula used in the process of gene | untagged_plausible |  | 102 |

## Section 2.11.1: Examples

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 158 | — | `$$a(L)\, y_t = b(L)\, w_t$$` | takes as an input a univariate process of the form | untagged_suspect |  | 104 |

## Section 2.12: Example: the LQ permanent income model

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 159 | 2.12.1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | The LQ permanent income model is a modification (and not quite a special case, for reasons that will be apparent later)  | tagged |  | 105 |
| 160 | 2.12.2 | `$$c_t + b_t = R^{-1} b_{t+1} + y_t$$` | Markov chain transition: | tagged |  | 106 |
| 161 | 2.12.3a | `$$z_{t+1} = A_{22} z_t + C_2 w_{t+1}$$` | Markov chain transition: | tagged |  | 106 |
| 162 | 2.12.3b | `$$y_t = U_y z_t$$` | Markov chain transition: | tagged |  | 106 |
| 163 | 2.12.4 | `$$E_t \sum_{j=0}^{\infty} \beta^j b_{t+j}^2 < +\infty$$` | where w t +1 is an i.i.d. process with mean zero and identity contemporaneous covariance matrix, A 22 is a stable matrix | tagged |  | 106 |
| 164 | 2.12.5 | `$$E_t u'(c_{t+1}) = u'(c_t), \quad \forall t \geq 0$$` | Markov chain transition: | tagged |  | 106 |
| 165 | 2.12.6 | `$$E_t c_{t+1} = c_t$$` | Markov chain transition: | tagged |  | 106 |
| 166 | 2.12.7 | `$$b_t = \sum_{j=0}^{\infty} \beta^j (y_{t+j} - c_{t+j})$$` | To deduce the optimal decision rule, we have to solve the system of difference equations formed by (2 . 12 . 2) and (2 . | tagged |  | 107 |
| 167 | 2.12.8 | `$$b_t = \sum_{j=0}^{\infty} \beta^j E_t y_{t+j} - \frac{1}{1-\beta} c_t$$` | Imposing lim T → + ∞ β T b T +1 = 0 suffices to impose (2 . 12 . 4) on the debt path. Take conditional expectations on b | tagged |  | 107 |
| 168 | 2.12.9 | `$$c_t = (1 - \beta) \left[\sum_{j=0}^{\infty} \beta^j E_t y_{t+j} - b_t\right]$$` | Imposing lim T → + ∞ β T b T +1 = 0 suffices to impose (2 . 12 . 4) on the debt path. Take conditional expectations on b | tagged |  | 107 |
| 169 | 2.12.10 | `$$c_t = \frac{r}{1+r} \left[\sum_{j=0}^{\infty} \beta^j E_t y_{t+j} - b_t\right]$$` | [NEEDS DESCRIPTION] | tagged |  | 107 |

## Section 2.12.1: Another representation

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 170 | — | `$$\begin{aligned} z_{t+1} &= A_{22} z_t + C_2 w_{t+1} \\ b_{t+1} &= b_t + U_y \left[(I - \beta A_{22})^{-1} (A_{22} - I...$$` | Pulling together our preceding results, we can regard z t , b t as the time t state, where z t is an exogenous component | untagged_plausible |  | 108 |
| 171 | 2.12.11 | `$$b_{t+1} = b_t + (\beta^{-1} - 1) \sum_{j=0}^{\infty} \beta^j E_t y_{t+j} - \beta^{-1} y_t$$` | To represent the solution for b t , substitute (2 . 12 . 9) into (2 . 12 . 2) and after rearranging obtain | tagged |  | 108 |
| 172 | — | `$$c_{t+1} = (1 - \beta) \sum_{j=0}^{\infty} E_{t+1} \beta^j y_{t+j+1} - (1 - \beta) \left[\beta^{-1}(c_t + b_t - y_t)\r...$$` | Next, shift (2 . 12 . 9) forward one period and eliminate b t +1 by using (2 . 12 . 2) to obtain | untagged_plausible |  | 108 |
| 173 | 2.12.12 | `$$c_{t+1} - c_t = (1 - \beta) \sum_{j=0}^{\infty} \beta^j \left(E_{t+1} y_{t+j+1} - E_t y_{t+j+1}\right)$$` | If we add and subtract β -1 (1 -β ) ∑ ∞ j =0 β j E t y t + j from the right side of the preceding equation and rearrange | tagged |  | 108 |
| 174 | 2.12.13 | `$$y_{t+1} = d(L)\, w_{t+1}$$` | Markov chain transition: | tagged |  | 109 |
| 175 | 2.12.14 | `$$y_{t+1} - E_t y_{t+j} = d_0 w_{t+j} + d_1 w_{t+j-1} + \cdots + d_{j-1} w_{t+1}$$` | Markov chain transition: | tagged |  | 109 |
| 176 | 2.12.15 | `$$E_{t+1} y_{t+j} - E_t y_{t+j} = d_{j-1} w_{t+1}$$` | Markov chain transition: | tagged |  | 109 |
| 177 | 2.12.15 | `$$c_{t+1} - c_t = (1 - \beta)\, d(\beta)\, w_{t+1}$$` | Using (2 . 12 . 14) in (2 . 12 . 12) gives | tagged |  | 109 |
| 178 | 2.12.16 | `$$c_{t+1} = c_t + (1 - \beta) \sum_{j=0}^{\infty} \beta^j \left(E_{t+1} y_{t+j+1} - E_t y_{t+j+1}\right)$$` | After all of this work, we can represent the optimal decision rule for c t , b t +1 in the form of the two equations (2  | tagged |  | 109 |
| 179 | 2.12.17 | `$$b_t = \sum_{j=0}^{\infty} \beta^j E_t y_{t+j} - \frac{1}{1-\beta} c_t$$` | After all of this work, we can represent the optimal decision rule for c t , b t +1 in the form of the two equations (2  | tagged |  | 109 |
| 180 | — | `$$(1 - .8L^4)y_t = w_t$$` | Markov chain transition: | untagged_plausible |  | 110 |
| 181 | — | `$$(1 - .98L)y_t = (1 - .7L)w_t$$` | Markov chain transition: | untagged_plausible |  | 110 |
| 182 | — | `$$a(L)y_t = b(L)w_t$$` | Substituting these formulas into (2 . 12 . 16) and (2 . 12 . 17) and using (2 . 12 . 3 a ) gives the following represent | untagged_plausible |  | 110 |
| 183 | — | `$$(1 - .8L^4)y_t = w_t$$` | Markov chain transition: | untagged_plausible |  | 110 |
| 184 | — | `$$(1 - .98L)y_t = (1 - .7L)w_t$$` | Markov chain transition: | untagged_plausible |  | 110 |
| 185 | 2.12.1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | response function of c t is a box: for all j ≥ 1, the response of c t + j to an increase in the innovation w t +1 is (1  | tagged |  | 111 |

## Section 2.12.2: Debt dynamics

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 186 | 2.12.1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t u(c_t)$$` | If we subtract equation (2 . 12 . 18 b ) evaluated at time t from equation (2 . 12 . 18 b ) evaluated at time t +1 we ob | tagged |  | 111 |
| 187 | 2.12.20 | `$$b_{t+1} - b_t = U_y (I - \beta A_{22})^{-1} (A_{22} - I) z_t$$` | Substituting z t +1 -z t = ( A 22 -I ) z t + C 2 w t +1 and equation (2 . 12 . 18 a ) into the above equation and rearra | tagged |  | 111 |

## Section 2.12.3: Two classic examples

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 188 | 2.12.2 | `$$c_t + b_t = R^{-1} b_{t+1} + y_t$$` | Markov chain transition: | tagged |  | 112 |
| 189 | 2.12.3a | `$$z_{t+1} = A_{22} z_t + C_2 w_{t+1}$$` | Markov chain transition: | tagged |  | 112 |
| 190 | 2.12.3b | `$$y_t = U_y z_t$$` | Markov chain transition: | tagged |  | 112 |
| 191 | 2.12.4 | `$$E_0 \sum_{t=0}^{\infty} \beta^t b_t^2 < +\infty$$` | Example 2. Assume that the consumer observes y t , and its history up to t , but not z t at time t . Under this assumpti | tagged |  | 112 |
| 192 | 2.12.7 | `$$b_t = \sum_{j=0}^{\infty} \beta^j (y_{t+j} - c_{t+j})$$` | of the variance of the permanent shock to the variance of the transitory shock to income increases. Applying formulas (2 | tagged |  | 113 |
| 193 | 2.12.8 | `$$b_t = \sum_{j=0}^{\infty} \beta^j E_t y_{t+j} - \frac{1}{1-\beta} c_t$$` | where the endowment process can now be represented in terms of the univariate innovation to y t as | tagged |  | 113 |
| 194 | 2.12.9 | `$$c_t = (1-\beta) \left[ \sum_{j=0}^{\infty} \beta^j E_t y_{t+j} - b_t \right]$$` | Equation (2 . 12 . 24) indicates that the consumer regards a fraction K of an innovation a t +1 to y t +1 as permanent a | tagged |  | 113 |

## Section 2.12.5: Invariant subspace approach

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 195 | 2.12.11 | `$$b_{t+1} = b_t + (\beta^{-1} - 1) \sum_{j=0}^{\infty} \beta^j E_t y_{t+j} - \beta^{-1} y_t$$` | We can glean additional insights about the structure of the optimal decision rule by solving the decision problem in a m | tagged |  | 114 |
| 196 | 2.12.12 | `$$c_{t+1} = (1-\beta) \sum_{j=0}^{\infty} \beta^j \left[ E_{t+1} y_{t+j+1} - E_t y_{t+j+1} \right]$$` | where C 1 is an undetermined coefficient. Premultiply both sides by the inverse of the matrix on the left and write | tagged |  | 114 |
| 197 | — | `$$z_{t+1} = A_{22} z_t + C_2 w_{t+1}$$` | Markov chain transition: | untagged_suspect |  | 114 |
| 198 | — | `$$h_{t+1} = h_t + U_y \left[ (I - \beta A_{22})^{-1} (A_{22} - I) \right] z_t$$` | Formula (2 . 12 . 28) gives the unique value of c t that ensures that (2 . 12 . 4) is satisfied, or in other words, that | untagged_plausible |  | 114 |

## Section 2.13: Concluding remarks

| # | Tag | Equation | Description | Quality | Viz | Page |
|---|-----|----------|-------------|---------|-----|------|
| 199 | 2.12.13 | `$$y_{t+j} = d(L) w_{t+j}$$` | Markov chain transition: | tagged |  | 115 |
| 200 | 2.12.14 | `$$E_{t+1} y_{t+j} - E_t y_{t+j} = d_{j-1} w_{t+1}$$` | Markov chain transition: | tagged |  | 115 |
| 201 | — | `$$E_0 \sum_{j=0}^{\infty} \beta^j z_{t+j} = (I - \beta A_{22})^{-1} z_t$$` | Now let \| λ \| &gt; 1. Rewrite equation (2 .A. 1) as | untagged_plausible |  | 116 |
| 202 | — | `$$E_{t+1} \sum_{j=0}^{\infty} \beta^j z_{t+j+1} = (I - \beta A_{22})^{-1} z_{t+1}$$` | Now let \| λ \| &gt; 1. Rewrite equation (2 .A. 1) as | untagged_plausible |  | 116 |
| 203 | — | `$$E_0 \sum_{j=0}^{\infty} \beta^j y_{t+j} = U_y (I - \beta A_{22})^{-1} z_t$$` | A solution is for any k . To verify that this is a solution, check the consequences of operating on both sides of equati | untagged_plausible |  | 116 |
| 204 | 2.12.18a | `$$c_{t+1} = c_t + (1-\beta) U_y (I - \beta A_{22})^{-1} C_2 w_{t+1}$$` | Now consider the second order difference equation | tagged |  | 116 |
| 205 | 2.12.18b | `$$b_t = U_y (I - \beta A_{22})^{-1} z_t - \frac{1}{1-\beta} c_t$$` | where { u t } is a bounded sequence, y 0 is an initial condition, \| λ 1 \| &lt; 1 and \| λ 2 \| &gt; 1. We seek a bounded s | tagged |  | 116 |
| 206 | 2.12.18c | `$$z_{t+1} = A_{22} z_t + C_2 w_{t+1}$$` | Markov chain transition: | tagged |  | 116 |
| 207 | — | `$$\begin{bmatrix} z_{1t+1} \\ z_{2t+1} \end{bmatrix} = \begin{bmatrix} 1 & 0 \\ 0 & 0 \end{bmatrix} \begin{bmatrix} z_{...$$` | - Exercise 2.3 Consumption is governed by an n -state Markov chain P, π 0 where P is a stochastic matrix and π 0 is an i | untagged_plausible |  | 118 |
| 208 | 2.12.21 | `$$c_{t+1} - c_t = \sigma_1 w_{1,t+1} + (1-\beta) \sigma_2 w_{2,t+1}$$` | [NEEDS DESCRIPTION] | tagged |  | 118 |
| 209 | 2.12.23 | `$$c_{t+1} - c_t = [1 - \beta(1-K)] a_{t+1}$$` | - d. Suppose that the econometrician uses Bayes' law to revise his initial probability estimates for the two models, whe | tagged |  | 119 |
| 210 | 2.12.24 | `$$y_{t+1} - y_t = a_{t+1} - (1-K) a_t$$` | Markov chain transition: | tagged |  | 119 |
| 211 | 2.12.25 | `$$b_{t+1} - b_t = (K-1) a_t$$` | Markov chain transition: | tagged |  | 119 |
| 212 | — | `$$\begin{bmatrix} \beta & 0 & 0 \\ 0 & I & 0 \\ 0 & 0 & 1 \end{bmatrix} \begin{bmatrix} b_{t+1} \\ z_{t+1} \\ c_{t+1} \...$$` | - b. For each of the following examples, if possible, assume that the initial conditions are such that y t is covariance | untagged_plausible |  | 120 |
| 213 | — | `$$\tilde{A} = V \Lambda V^{-1}$$` | - Exercise 2.5 A consumer's rate of consumption follows the stochastic process | untagged_plausible |  | 120 |
| 214 | 2.A.1 | `$$(1 - \lambda L) y_t = u_t$$` | Markov chain transition: | tagged |  | 121 |
| 215 | 2.A.2 | `$$y_t = (1 - \lambda L)^{-1} u_t + k \lambda^t$$` | The consumer evaluates consumption streams according to | tagged |  | 121 |
| 216 | 2.A.1 | `$$(1 - \lambda L)\, y_t = u_t, \; \forall t$$` | Markov chain transition: | tagged |  | 121 |
| 217 | 2.A.2 | `$$y_t = (1 - \lambda L)^{-1} u_t + k \lambda^t$$` | - b. Compute V 0 for the following two sets of parameter values: | tagged |  | 121 |
| 218 | — | `$$c_{t+2} = a_0 + a_1 z_t + a_2 z_{t-4} + w_t$$` | Markov chain transition: | untagged_plausible |  | 121 |
| 219 | 2.A.3 | `$$y_{t+1} = \lambda^{-1} y_t - \lambda^{-1} u_t$$` | Markov chain transition: | tagged |  | 122 |
| 220 | 2.A.4 | `$$(1 - \lambda^{-1} L^{-1}) y_t = -\lambda^{-1} u_{t+1}$$` | Markov chain transition: | tagged |  | 122 |
| 221 | 2.A.5 | `$$y_t = -\lambda^{-1} \left( \frac{1}{1 - \lambda^{-1} L^{-1}} \right) u_{t+1} + k \lambda^t$$` | [NEEDS DESCRIPTION] | tagged |  | 122 |
| 222 | 2.A.6 | `$$(1 - \lambda_1 L)(1 - \lambda_2 L) y_{t+1} = u_t$$` | Markov chain transition: | tagged |  | 122 |
| 223 | 2.A.7 | `$$y_{t+1} = \lambda_1 y_t - \frac{\lambda_2^{-1}}{1 - \lambda_2^{-1} L^{-1}} u_{t+1}$$` | [NEEDS DESCRIPTION] | tagged |  | 122 |
| 224 | 2.A.3 | `$$y_{t+1} = \lambda^{-1} y_t - \lambda^{-1} u_t, \; \forall t$$` | Markov chain transition: | tagged |  | 122 |
| 225 | 2.A.4 | `$$(1 - \lambda^{-1} L^{-1})\, y_t = -\lambda^{-1} u_{t+1}$$` | Markov chain transition: | tagged |  | 122 |
| 226 | 2.A.5 | `$$y_t = -\lambda^{-1} \left( \frac{1}{1 - \lambda^{-1} L^{-1}} \right) u_{t+1} + k \lambda^t$$` | where m t is the log of the nominal money supply and p t is the price level at t . Equation (1) states that the demand f | tagged |  | 122 |
| 227 | 2.A.6 | `$$(1 - \lambda_1 L)(1 - \lambda_2 L)\, y_{t+1} = u_t$$` | Markov chain transition: | tagged |  | 122 |
| 228 | — | `$$-\frac{\lambda_2^{-1}}{1 - \lambda_2^{-1} L^{-1}} u_{t+1}$$` | (i.e., the demand for money equals the supply). For now assume that | untagged_plausible |  | 123 |
| 229 | 5 | `$$p_t = \sum_{j=0}^{\infty} w_j m_{t-j} + f_t$$` | a. Find an expression for an equilibrium p t of the form | tagged |  | 123 |
| 230 | 1 | `$$x_{t+1} = A x_t + C_t w_{t+1}$$` | Markov chain transition: | tagged |  | 123 |
| 231 | 2 | `$$p_{t+1} = P' x_{t+1}$$` | Markov chain transition: | tagged |  | 123 |
| 232 | 3 | `$$m_{t+1} = \frac{M' x_{t+1}}{M' x_t}$$` | The stochastic discount factor for this economy is a scalar m t +1 that obeys | tagged |  | 123 |
| 233 | 4 | `$$E [m_{t+1} p_{t+1} \| \mathcal{J}_t] = q_t$$` | Markov chain transition: | tagged |  | 123 |
| 234 | — | `$$P = \left( \begin{bmatrix} \frac{2}{3} & \frac{1}{4} \\ \frac{1}{3} & \frac{3}{4} \end{bmatrix}, \begin{bmatrix} 1 \\...$$` | Exercise 2.11 Consider a Markov chain with transition matrix | untagged_plausible |  | 124 |
| 235 | — | `$$\bar{y} = \begin{bmatrix} 1 \\ 5 \end{bmatrix}$$` | with initial distribution π 0 = [ π 1 , 0 π 2 , 0 π 3 , 0 ] ′ . Let π t = [ π 1 t π 2 t π 3 t ] ′ be the distribution ov | untagged_plausible |  | 124 |
| 236 | — | `$$E\left[ y_{t+1} \| x_t \right] = \begin{bmatrix} 5.8 \\ 15.4 \end{bmatrix}$$` | Exercise 2.13 A household has preferences over consumption processes { c t } ∞ t =0 that are ordered by | untagged_plausible |  | 124 |
| 237 | — | `$$\text{Prob}(M_i \| \text{data}) = \frac{\text{Prob}(\text{data}\|M_i) \cdot \text{Prob}(M_i)}{\sum_j \text{Prob}(\text{...$$` | where β = . 95. The household chooses a consumption, borrowing plan to maximize (1) subject to the sequence of budget co | untagged_plausible |  | 125 |
| 238 | — | `$$y_{t+1} = \alpha + \sum_{j=1}^{k} \rho_j y_{t+1-j} + C w_{t+1}$$` | for t ≥ 0, where b 0 is an initial condition, β -1 is the one-period gross risk-free interest rate, b t is the household | untagged_suspect |  | 125 |
| 239 | — | `$$A = \begin{bmatrix} \rho_1 & \rho_2 & \rho_3 & \rho_4 \\ 1 & 0 & 0 & 0 \\ 0 & 1 & 0 & 0 \\ 0 & 0 & 0 & 1 \end{bmatrix}$$` | - c. Use the household's optimal decision rule to compute the law of motion for x t under the optimal decision rule in t | untagged_plausible |  | 125 |
| 240 | — | `$$\bar{x} = \begin{bmatrix} 1 \\ y \end{bmatrix}$$` | Exercise 2.14 Consider a Markov chain with transition matrix | untagged_plausible |  | 125 |
| 241 | 1 | `$$y_{t+1} = \alpha + \sum_{j=1}^{k} \rho_j y_{t+1-j} + C w_{t+1}$$` | Exercise 2.15 Suppose that a scalar is related to a scalar white noise w t with variance 1 by y t = h ( L ) w t where h  | tagged |  | 126 |
| 242 | 1 | `$$\beta_{t+1} = \sum_{j=1}^{k} \alpha_j \beta_{t+1-j} + C w_{t+1}$$` | c. m = 40 , n = 10. | tagged |  | 126 |
| 243 | — | `$$A = \begin{bmatrix} \rho_1 & \rho_2 & \delta_1 & n_1 \\ 1 & 0 & 0 & 0 \\ \gamma_1 & \gamma_2 & 0 & 0 \\ 0 & 0 & 1 & 0...$$` | - d. Define an indicator function by letting I ij,t = 1 if x t = e i , x t -1 = e j at time t , and 0 otherwise. Compute | untagged_plausible |  | 127 |
| 244 | — | `$$V_0 = E_0 \sum_{t=0}^{\infty} .95^t u(c_t)$$` | - e. Building on your results in part d, construct method of moments estimators of λ and δ . Assuming that you know the  | untagged_plausible |  | 127 |
| 245 | 1 | `$$m_t - p_t = -\alpha(p_{t+1} - p_t), \quad \alpha > 0, \quad t \geq 0$$` | A Markov chain has state space X = { e i , i = 1 , . . . , 4 } where e i is the unit vector and transition matrix | tagged |  | 128 |
| 246 | 1 | `$$x_{t+1} = A x_t + C_t w_{t+1}$$` | Markov chain transition: | tagged |  | 129 |
| 247 | 2 | `$$p_{t+1} = P x_t$$` | Markov chain transition: | tagged |  | 129 |
| 248 | 3 | `$$m_{t+1} = \frac{M_{t+1}}{M_t}$$` | Consider the state space system | tagged |  | 129 |
| 249 | 4 | `$$E(m_{t+1} \| J_t) = q_t$$` | Markov chain transition: | tagged |  | 129 |
| 250 | — | `$$P = \begin{bmatrix} 1 & 0 & 0 \\ 2 & .5 & .3 \\ 0 & 0 & 1 \end{bmatrix}$$` | - b. Construct a recursive representation for ˆ x t of the form: | untagged_plausible |  | 130 |
| 251 | — | `$$\pi_{1t} = \pi_{1,0} + 2 \left( \frac{1 - \beta^t}{1 - \beta} \right) \pi_{2,0}$$` | where a t +1 = y t +1 -E [ y t +1 \| y t ] for t ≥ 0 and verify that | untagged_plausible |  | 130 |
| 252 | — | `$$\pi_{2t} = \beta^t \pi_{2,0}$$` | A monopolist produces a quantity Q t of a single good in every period t ≥ 0 at zero cost. At the beginning of each perio | untagged_plausible |  | 130 |
| 253 | — | `$$\pi_{3t} = \pi_{3,0}$$` | where p t satisfies the linear inverse demand curve | untagged_plausible |  | 130 |
| 254 | — | `$$(1 - \rho_1 L - \rho_2 L^2) y_{t+1} = (1 - \rho_1 - \rho_2) 5 + .05 v_{t+1}$$` | - e. Now suppose that instead of maximizing (1) each period, there is a single infinitely lived monopolist who once and  | untagged_plausible |  | 131 |
| 255 | — | `$$c_t + b_t = \beta b_{t+1} + y_t$$` | Markov chain transition: | untagged_plausible |  | 131 |
| 256 | 1 | `$$E_0 \sum_{t=0}^{\infty} \beta^t u\left(c_t^i\right)$$` | Each of two consumers named i = 1 , 2 has preferences over consumption streams that are ordered by the utility functiona | tagged |  | 133 |
| 257 | — | `$$c_t^i + b_t^i = R^{-1} b_{t+1}^i + y_t^i$$` | Markov chain transition: | untagged_plausible |  | 133 |
| 258 | — | `$$E_0 \sum_{t=0}^{\infty} \beta^t \left(b_t^i\right)^2 < +\infty$$` | where y t is an exogenous stationary endowment process, R is a constant gross risk-free interest rate, b i t is one-peri | untagged_plausible |  | 133 |
| 259 | — | `$$b_{t+1}^1 \left(s_t = 0\right) = b_t^1 - .25$$` | - a. Find optimal decision rules for consumption for both consumers. Prove that the consumers' optimal decisions imply t | untagged_plausible |  | 134 |
| 260 | — | `$$b_{t+1}^1 \left(s_t = 1\right) = b_t^1 + .25$$` | - a. Find optimal decision rules for consumption for both consumers. Prove that the consumers' optimal decisions imply t | untagged_plausible |  | 134 |
| 261 | — | `$$b_{t+1}^2 \left(s_t = 0\right) = b_t^2 + .25$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 134 |
| 262 | — | `$$b_{t+1}^2 \left(s_t = 1\right) = b_t^2 - .25$$` | [NEEDS DESCRIPTION] | untagged_plausible |  | 134 |
| 263 | — | `$$b_t^1 + b_t^2 = 0 \quad \forall t \geq 1$$` | - d. Verify that with the initial conditions b 1 0 = b 2 0 = 0, the following two equalities obtain: | untagged_plausible |  | 134 |
| 264 | — | `$$c_t^1 + c_t^2 = 1.5 \quad \forall t \geq 1$$` | - d. Verify that with the initial conditions b 1 0 = b 2 0 = 0, the following two equalities obtain: | untagged_plausible |  | 134 |
| 265 | — | `$$m_{t+1}^1 = \begin{cases} \beta + .25 \frac{\beta(1+\beta)}{(\gamma - .75)^2}, & \text{if } s_{t+1} = 0; \\ \beta - ....$$` | - e. Define the 'stochastic discount factor of consumer i ' as m i t +1 = βu ′ ( c i t +1 ) u ′ ( c i t ) . Show that th | untagged_plausible |  | 134 |
| 266 | — | `$$m_{t+1}^2 = \begin{cases} \beta - .25 \frac{\beta(1+\beta)}{(\gamma - .75)^2}, & \text{if } s_{t+1} = 0; \\ \beta + ....$$` | Are the stochastic discount factors of the two consumers equal? | untagged_plausible |  | 134 |
| 267 | 1 | `$$y_t = \epsilon_t - 2\epsilon_{t-1}$$` | Markov chain transition: | tagged |  | 135 |
| 268 | 2 | `$$y_t = a_t - .5a_{t-1}$$` | Markov chain transition: | tagged |  | 135 |
| 269 | 3 | `$$y_t = \sum_{j=1}^{\infty} A_j y_{t-j} + \epsilon_t$$` | - d. Find an autoregressive representation for y t of the form | tagged |  | 135 |
| 270 | 1 | `$$\mu_t = Rx_t + K' \mu_{t+1}$$` | Markov chain transition: | tagged |  | 135 |
| 271 | 2 | `$$\mu_t = R \sum_{j=0}^{\infty} A'^j p_{t+j}$$` | a. Show that | tagged |  | 136 |
| 272 | 3 | `$$P = R + A'PA$$` | a. Guess that µ t = Px t , then verify that | tagged |  | 136 |
| 273 | — | `$$x_{t+1} = Ax_t + Bu_t, \quad t \geq 0$$` | Markov chain transition: | untagged_plausible |  | 136 |
| 274 | — | `$$r(x_t, u_t) = -\left(x_t' R x_t + u_t' Q u_t\right)$$` | where A is an n × n matrix, B is an n × k matrix, u t is a k × 1 vector of time t 'controls', and x 0 is a given initial | untagged_plausible |  | 136 |
| 275 | 1 | `$$V(x) = r(x, -Fx) + \beta V\left((A - BF)x\right)$$` | a. Let V ( x ) solve the following Bellman equation: | tagged |  | 136 |
| 276 | 2 | `$$U(x) = \max_u \left\{r(x, u) + \delta V\left(Ax + Bu\right)\right\}$$` | - c. Consider the functional equation | tagged |  | 137 |
| 277 | 2 | `$$U(x) = r(x, -Gx) + \delta V\left((A - BG)x\right)$$` | where V ( x ) satisfies the Bellman equation (1). Further, let U ( x ) be attained by u = -Gx , so that | tagged |  | 137 |

## Flagged for Review (5 equations)

These equations need manual verification via page-image extraction.

**Pages to extract**: 76, 84, 104, 114, 125

```bash
# Extract flagged pages for manual review
/home/dominus/miniconda3/envs/dominus_pinecone/bin/python extract_page_image.py "research_docs/Macroeconomic/[PDF_NAME].pdf" --pages 76,84,104,114,125
```
