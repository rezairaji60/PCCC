# Author: Reza Iraji
using JuMP
using MosekTools
using DynamicPolynomials
using MultivariatePolynomials
using TSSOS
using Printf

include(joinpath(@__DIR__, "simple_model.jl"))
using .SimplePlatoonModel

const MOI = JuMP.MOI
const DEGREE = 2
const TAU_S2 = 1.0
const TAU_3A = 1.0
const TAU_3B = 1.0

# Keep DynamicPolynomials creation order compatible with the reverse-ordered
# variable vectors expected internally by TSSOS v1.5.2.
@polyvar x[1:2] x0[1:2] y[1:2] yp[1:2]

strictly_certified(model::Model) =
    termination_status(model) == MOI.OPTIMAL && primal_status(model) == MOI.FEASIBLE_POINT

function count_constraints(model::Model)
    return sum(num_constraints(model, F, S) for (F, S) in list_of_constraint_types(model))
end

function run_simple_search(label::String, nodes, edges)
    model = Model(Mosek.Optimizer)
    set_silent(model)

    C = Dict{Tuple{Int, Int}, Any}()
    for p in nodes, q in nodes
        C[(p, q)] = add_poly!(model, [x; y], DEGREE)
    end

    for (p, sigma, q) in edges
        expr = subs(C[(p, q)][1], y => f_sigma[sigma](x))
        add_psatz!(model, expr, x, h_X(x), [], cld(maxdegree(expr), 2);
                   QUIET = true, CS = false, TS = false, GroebnerBasis = true)
    end

    for (p, sigma, q) in edges, r in nodes
        expr = C[(p, r)][1] - TAU_S2 * subs(C[(q, r)][1], x => f_sigma[sigma](x))
        add_psatz!(model, expr, [x; y], [h_X(x); h_X(y)], [], cld(maxdegree(expr), 2);
                   QUIET = true, CS = false, TS = false, GroebnerBasis = true)
    end

    for p in nodes, q in nodes, r in nodes
        Cpq = subs(C[(p, q)][1], x => x0)
        Cpr = subs(C[(p, r)][1], x => x0, y => yp)
        Cqr = subs(C[(q, r)][1], x => y, y => yp)
        expr = Cpq - Cpr - 1.0 - TAU_3A * Cpq - TAU_3B * Cqr
        domain = [h_X(x0); h_X0(x0); h_X(y); h_Xvf(y); h_X(yp); h_Xvf(yp)]
        add_psatz!(model, expr, [x0; y; yp], domain, [], cld(maxdegree(expr), 2);
                   QUIET = true, CS = false, TS = false, GroebnerBasis = true)
    end

    started = time()
    optimize!(model)
    elapsed = time() - started

    term = termination_status(model)
    primal = primal_status(model)
    dual = dual_status(model)
    @printf("label=%s degree=%d termination=%s primal=%s dual=%s time_s=%.6f variables=%d constraints=%d\n",
            label, DEGREE, term, primal, dual, elapsed, num_variables(model), count_constraints(model))

    if !strictly_certified(model)
        error("Simple-example solve was not OPTIMAL with a FEASIBLE_POINT; no certificate was exported.")
    end

    outdir = joinpath(@__DIR__, "results")
    mkpath(outdir)
    outpath = joinpath(outdir, "$(label)_certificate.txt")
    open(outpath, "w") do io
        println(io, "author=Reza Iraji")
        println(io, "status=$term primal=$primal dual=$dual")
        println(io, "degree_at_most=$DEGREE")
        println(io, "note=PC-CC3 is vacuous for this tutorial; use GraphIndexedExample for repeated visits.")
        for key in sort(collect(keys(C)))
            _, coefficients, monomials = C[key]
            values = value.(coefficients)
            all(isfinite, values) || error("non-finite coefficient returned")
            polynomial = sum((values[i] * monomials[i] for i in eachindex(values)); init = 0.0)
            println(io, "C[$key] = ", polynomial)
            println(io, "coefficients[$key] = ", repr(values))
        end
    end
    println("Strict full-precision output written to $outpath")
end
