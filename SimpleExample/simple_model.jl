# Author: Reza Iraji
module SimplePlatoonModel

export f1, f2, f_sigma, h_X, h_X0, h_Xvf

function f1(v)
    return [0.01 * v[2] + 0.9 * v[1] - 0.02 * v[1]^2,
            2.0 + 0.8 * v[2] - 0.04 * v[2]^2]
end

function f2(v)
    return [0.9 * v[1] - 0.02 * v[1]^2,
            2.0 + 0.8 * v[2] - 0.04 * v[2]^2]
end

const f_sigma = (f1, f2)

h_X(v) = [v[1], 6 - v[1], v[2], 6 - v[2], v[2] - v[1]]
h_X0(v) = [0.3 - (v[2] - v[1])]
h_Xvf(v) = [0.2 - (v[2] - v[1])]

end
