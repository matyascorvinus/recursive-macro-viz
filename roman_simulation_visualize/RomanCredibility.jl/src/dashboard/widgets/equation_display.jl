# Equation display using LaTeXStrings
using LaTeXStrings

"""Key equations for the Roman credibility model."""
const MODEL_EQUATIONS = Dict(
    :budget    => L"g_t = x_t + m_t(1 - h_t)",
    :laffer    => L"s(h) = h(1-h) \cdot M, \quad s^* = \frac{M}{4}",
    :threshold => L"g^* = \tau_{\max} + \frac{M}{4}",
    :omega     => L"\Omega = \{\theta : \exists\, (m,h,x) \text{ credible s.t. } g = x + m(1-h)\}",
    :domega    => L"D(\Omega) = \{\theta : \exists\, a \in \Gamma(\Omega) \text{ s.t. IC holds}\}",
    :welfare   => L"\sum_{t=0}^{\infty} \beta^t [u(c_t) + v(m_t)]",
    :trust     => L"\theta_{t+1} = u'(f(x_{t+1})) \cdot m_{t+1} \cdot h_{t+1}",
    :melt      => L"h_t \geq \underline{h}(m_t) \quad \text{(melt constraint)}",
    :gresham   => L"\text{Gresham: } m^{eff} = m / (1 + \gamma(1-h))",
)

"""
    add_equation_box(layout, row, col, key; kwargs...)

Add an equation card to a layout position.
"""
function add_equation_box(layout, row, col, key::Symbol;
                           fontsize=16, color=TEXT_PRIMARY)
    eq = get(MODEL_EQUATIONS, key, L"?")
    Label(layout[row, col], eq, fontsize=fontsize, color=color)
end
