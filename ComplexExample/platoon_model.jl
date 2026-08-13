# Author: Reza Iraji
module PlatoonModel

export f1, f2, f_sigma, h_X, h_X0, h_Xvf,
       X0_GAP, XVF_GAP, corrected_witness, gap,
       assert_multiplier_configuration

const X0_GAP = (3.6, 3.8)
const XVF_GAP = (3.2, 3.55)

function f1(v)
    return [0.01 * v[2] + 0.9 * v[1] - 0.02 * v[1]^2,
            2.0 + 0.8 * v[2] - 0.04 * v[2]^2]
end

function f2(v)
    return [0.9 * v[1] - 0.02 * v[1]^2,
            2.0 + 0.8 * v[2] - 0.04 * v[2]^2]
end

const f_sigma = (f1, f2)

gap(v) = v[2] - v[1]

h_X(v) = [v[1], 6 - v[1], v[2], 6 - v[2], v[2] - v[1]]
h_X0(v) = [gap(v) - X0_GAP[1], X0_GAP[2] - gap(v)]
h_Xvf(v) = [gap(v) - XVF_GAP[1], XVF_GAP[2] - gap(v)]

function corrected_witness()
    x = [2.4, 6.0]
    states = [copy(x)]
    for _ in 1:8
        x = f1(x)
        push!(states, copy(x))
    end
    return states
end

function assert_multiplier_configuration(tau_3a::Real, tau_3b::Real)
    if isapprox(tau_3a, 1.0; atol = 1e-12, rtol = 0.0) && tau_3b >= 0
        error("tau_3a = 1 cancels C_pq in SOS-3 and cannot certify genuine repeated visits with a nonnegative tau_3b. Use tau_3a != 1 or an alternating multiplier scheme.")
    end
    tau_3a < 0 && error("SOS premise multipliers must be nonnegative.")
    tau_3b < 0 && error("SOS premise multipliers must be nonnegative.")
    return nothing
end

end
