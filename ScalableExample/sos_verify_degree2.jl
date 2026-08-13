# Author: Reza Iraji
using JuMP
using MosekTools
using DynamicPolynomials
using MultivariatePolynomials
using TSSOS
using Printf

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

strictly_certified(model::Model) =
    termination_status(model) == MOI.OPTIMAL && primal_status(model) == MOI.FEASIBLE_POINT

function count_constraints(model::Model)
    return sum(num_constraints(model, F, S) for (F, S) in list_of_constraint_types(model))
end

function parse_orders()
    raw = get(ENV, "PCCC_SOS_ORDERS", "2,3,4")
    return sort(unique(parse.(Int, strip.(split(raw, ',')))))
end

function solve_putinar(label, poly, vars, domain, order)
    min_order = cld(maxdegree(poly), 2)
    order < min_order && return nothing

    model = Model(Mosek.Optimizer)
    set_silent(model)
    add_psatz!(model, poly, vars, domain, [], order;
               QUIET = true, CS = false, TS = false, GroebnerBasis = true)

    started = time()
    optimize!(model)
    elapsed = time() - started

    @printf("%-12s order=%d degree=%d termination=%s primal=%s dual=%s time_s=%.6f variables=%d constraints=%d certified=%s\n",
            label, order, maxdegree(poly), termination_status(model), primal_status(model),
            dual_status(model), elapsed, num_variables(model), count_constraints(model),
            strictly_certified(model))
    return strictly_certified(model)
end

conditions = []
for mode in (1, 2)
    zp = znext(z, qv, mode)
    p1 = C(z, zp)
    push!(conditions, ("PC-CC1/m$mode", p1, [z; qv], [h_unit(z); h_unit(qv)]))

    p2 = C(z, yz) - C(zp, yz) # fixed s2 = 1
    push!(conditions, ("PC-CC2/m$mode", p2, [z; qv; yz], [h_unit(z); h_unit(qv); h_unit(yz)]))
end

p3 = C(x0z, yz) - C(x0z, ypz) - 1 - (41 // 20) * C(yz, ypz) # s3a=0
push!(conditions, ("PC-CC3", p3, [x0z; yz; ypz], [h_X0(x0z); h_Xvf(yz); h_Xvf(ypz)]))

println("verification abstraction = (z,q), q in [0,1]")
println("valid for every state dimension n >= 2")
println("certificate degree = 2; exact PC-CC3 margin = 475/3904 > 0")
println("This script diagnoses Putinar relaxation membership; exact positivity is verified separately.")

orders = parse_orders()
first_certified = Dict{String, Union{Nothing, Int}}()
for (label, poly, vars, domain) in conditions
    first_certified[label] = nothing
    minimum_order = cld(maxdegree(poly), 2)
    candidate_orders = sort(unique([minimum_order; orders]))
    for order in candidate_orders
        result = solve_putinar(label, poly, vars, domain, order)
        if result === true
            first_certified[label] = order
            break
        end
    end
end

println("first certified relaxation order by condition:")
for key in sort(collect(keys(first_certified)))
    println("  ", key, " => ", first_certified[key])
end

if any(value === nothing for value in values(first_certified))
    error("At least one exact PC-CC inequality was not represented by the tested Putinar orders. This does not invalidate the exact certificate; increase PCCC_SOS_ORDERS or use the exact algebraic verification.")
end

println("All exact PC-CC inequalities received strict MOSEK/TSSOS Putinar certificates within the tested orders.")
