# Author: Reza Iraji
using JuMP
using MosekTools
using DynamicPolynomials
using MultivariatePolynomials
using TSSOS

const MOI = JuMP.MOI

# The n-dimensional dynamics depend on u only through
# q(u) = sum(u_i^2)/(n-1) in [0,1]. Verifying the reduced (z,q) model is
# therefore dimension-independent and avoids an artificial dense SOS lift.
# Keep creation order compatible with the reverse-ordered variable vectors
# expected internally by TSSOS v1.5.2.
@polyvar z qv x0z yz ypz

h_unit(v) = [v, 1 - v]
h_X0(v) = [v, 1 // 20 - v]
h_Xvf(v) = [v - 4 // 5, 19 // 20 - v]

C(a, b) = 500 * ((b - a) * (6 // 5 - b) - (1 // 20) * (1 - a))

function znext(zvar, qvar, mode)
    r = mode == 1 ? 2 // 5 + qvar * (1 // 10) : 3 // 10 + qvar * (2 // 25)
    return zvar + (1 - zvar) * r
end

model = Model(Mosek.Optimizer)
set_silent(model)

for mode in (1, 2)
    zp = znext(z, qv, mode)

    p1 = C(z, zp)
    add_psatz!(model, p1, [z; qv], [h_unit(z); h_unit(qv)], [], cld(maxdegree(p1), 2);
               QUIET = true, CS = false, TS = false, GroebnerBasis = true)

    p2 = C(z, yz) - C(zp, yz) # fixed s2 = 1
    add_psatz!(model, p2, [z; qv; yz], [h_unit(z); h_unit(qv); h_unit(yz)], [],
               cld(maxdegree(p2), 2);
               QUIET = true, CS = false, TS = false, GroebnerBasis = true)
end

p3 = C(x0z, yz) - C(x0z, ypz) - 1 - (41 // 20) * C(yz, ypz) # s3a=0
add_psatz!(model, p3, [x0z; yz; ypz], [h_X0(x0z); h_Xvf(yz); h_Xvf(ypz)], [],
           cld(maxdegree(p3), 2);
           QUIET = true, CS = false, TS = false, GroebnerBasis = true)

started = time()
optimize!(model)
elapsed = time() - started

constraint_count = sum(num_constraints(model, F, S) for (F, S) in list_of_constraint_types(model))
println("verification abstraction = (z,q), q in [0,1]")
println("valid for every state dimension n >= 2")
println("termination = ", termination_status(model))
println("primal = ", primal_status(model))
println("dual = ", dual_status(model))
println("variables = ", num_variables(model))
println("constraints = ", constraint_count)
println("elapsed_s = ", elapsed)

if termination_status(model) != MOI.OPTIMAL || primal_status(model) != MOI.FEASIBLE_POINT
    error("SOS verification was not strictly certified; do not report this run as proof.")
end
