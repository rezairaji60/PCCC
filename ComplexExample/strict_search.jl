# Author: Reza Iraji
using JuMP
using MosekTools
using DynamicPolynomials
using MultivariatePolynomials
using LinearAlgebra
using Printf
using Random
using TSSOS

include(joinpath(@__DIR__, "platoon_model.jl"))
using .PlatoonModel

const MOI = JuMP.MOI

# TSSOS v1.5.2 uses a reverse binary search over the POP variable vector.
# Keep creation order compatible with every variable vector passed to add_psatz!:
# x, [x; y], and [x0; y; yp].
@polyvar x[1:2] x0[1:2] y[1:2] yp[1:2]

parse_coordinate_model() = coordinate_model(get(ENV, "PCCC_COORDINATES", "physical"))
const SEARCH_MODEL = parse_coordinate_model()

function parse_degrees()
    raw = get(ENV, "PCCC_DEGREES", "2,4,6")
    values = sort(unique(parse.(Int, strip.(split(raw, ',')))))
    isempty(values) && error("PCCC_DEGREES must contain at least one degree.")
    any(value -> value < 1, values) && error("PCCC_DEGREES values must be positive.")
    return values
end

function parse_sos_order_offsets()
    raw = get(ENV, "PCCC_SOS_ORDER_OFFSETS", "0")
    values = sort(unique(parse.(Int, strip.(split(raw, ',')))))
    isempty(values) && error("PCCC_SOS_ORDER_OFFSETS must contain at least one offset.")
    any(value -> value < 0, values) && error("PCCC_SOS_ORDER_OFFSETS values must be nonnegative.")
    return values
end

function parse_mosek_quiet()
    raw = lowercase(strip(get(ENV, "PCCC_MOSEK_LOG", "0")))
    raw in ("0", "false", "no", "off", "") && return true
    raw in ("1", "true", "yes", "on") && return false
    error("PCCC_MOSEK_LOG must be 0/1, false/true, no/yes, or off/on.")
end

const DEFAULT_MULTIPLIERS = [
    (tau_s2 = 1.0, tau_3a = 0.0,  tau_3b = 0.5),
    (tau_s2 = 1.0, tau_3a = 0.0,  tau_3b = 1.0),
    (tau_s2 = 1.0, tau_3a = 0.0,  tau_3b = 2.0),
    (tau_s2 = 1.0, tau_3a = 0.0,  tau_3b = 2.05),
    (tau_s2 = 1.0, tau_3a = 0.25, tau_3b = 1.0),
    (tau_s2 = 0.5, tau_3a = 0.0,  tau_3b = 2.0),
    (tau_s2 = 2.0, tau_3a = 0.0,  tau_3b = 2.0),
]

function parse_multiplier_grid()
    raw = strip(get(ENV, "PCCC_MULTIPLIERS", ""))
    grid = if isempty(raw)
        copy(DEFAULT_MULTIPLIERS)
    else
        parsed = NamedTuple[]
        for entry in split(raw, ';')
            fields = strip.(split(strip(entry), ','))
            length(fields) == 3 || error(
                "Each PCCC_MULTIPLIERS entry must be tau_s2,tau_3a,tau_3b; " *
                "separate multiple entries with semicolons."
            )
            values = parse.(Float64, fields)
            push!(parsed, (tau_s2 = values[1], tau_3a = values[2], tau_3b = values[3]))
        end
        parsed
    end

    for multipliers in grid
        any(value -> value < 0, values(multipliers)) &&
            error("All fixed S-procedure multipliers must be nonnegative.")
        assert_multiplier_configuration(multipliers.tau_3a, multipliers.tau_3b)
    end
    return unique(grid)
end

function count_constraints(model::Model)
    total = 0
    for (F, S) in list_of_constraint_types(model)
        total += num_constraints(model, F, S)
    end
    return total
end

strictly_certified(model::Model) =
    termination_status(model) == MOI.OPTIMAL && primal_status(model) == MOI.FEASIBLE_POINT

function sample_state(rng::AbstractRNG)
    leader = SEARCH_MODEL.max_leader * rand(rng)
    current_gap = leader * rand(rng)
    return SEARCH_MODEL.state_from_leader_gap(leader, current_gap)
end

function sample_gap_state(rng::AbstractRNG, bounds)
    current_gap = bounds[1] + (bounds[2] - bounds[1]) * rand(rng)
    leader = current_gap + (SEARCH_MODEL.max_leader - current_gap) * rand(rng)
    return SEARCH_MODEL.state_from_leader_gap(leader, current_gap)
end

function numeric_polynomial(poly_data)
    _, coef, mono = poly_data
    values = value.(coef)
    all(isfinite, values) || error("Solver returned non-finite coefficients.")
    return sum((values[i] * mono[i] for i in eachindex(values)); init = 0.0), values
end

function evaluate(poly, substitutions...)
    result = subs(poly, substitutions...)
    return Float64(result)
end

function sampled_residuals(Cnum, nodes, edges, multipliers; samples = 800, seed = 2601001)
    rng = MersenneTwister(seed)
    min_sos1 = Inf
    min_sos2 = Inf
    min_sos3 = Inf

    for _ in 1:samples
        xv = sample_state(rng)
        yv = sample_state(rng)
        x0v = sample_gap_state(rng, SEARCH_MODEL.x0_gap)
        yvf = sample_gap_state(rng, SEARCH_MODEL.xvf_gap)
        ypvf = sample_gap_state(rng, SEARCH_MODEL.xvf_gap)

        for (p, sigma, q) in edges
            fx = SEARCH_MODEL.f_sigma[sigma](xv)
            min_sos1 = min(min_sos1, evaluate(Cnum[(p, q)], x => xv, y => fx))
            for r in nodes
                residual = evaluate(Cnum[(p, r)], x => xv, y => yv) -
                           multipliers.tau_s2 * evaluate(Cnum[(q, r)], x => fx, y => yv)
                min_sos2 = min(min_sos2, residual)
            end
        end

        for p in nodes, q in nodes, r in nodes
            residual = evaluate(Cnum[(p, q)], x => x0v, y => yvf) -
                       evaluate(Cnum[(p, r)], x => x0v, y => ypvf) - 1.0 -
                       multipliers.tau_3a * evaluate(Cnum[(p, q)], x => x0v, y => yvf) -
                       multipliers.tau_3b * evaluate(Cnum[(q, r)], x => yvf, y => ypvf)
            min_sos3 = min(min_sos3, residual)
        end
    end

    return (sos1 = min_sos1, sos2 = min_sos2, sos3 = min_sos3)
end

function witness_residuals(Cnum)
    # Repeated mode 1 follows the self-loop at graph node 1 in both graph
    # configurations. The corrected witness visits X_vf at times 1--4.
    trajectory = SEARCH_MODEL.witness()
    xinit = trajectory[1]

    reach = [evaluate(Cnum[(1, 1)], x => xinit, y => trajectory[t + 1]) for t in 1:4]
    segments = [evaluate(Cnum[(1, 1)], x => trajectory[t + 1], y => trajectory[t + 2]) for t in 1:3]
    descent = [reach[t] - 1.0 - reach[t + 1] for t in 1:3]

    return (reach = minimum(reach), segment = minimum(segments), descent = minimum(descent))
end

function build_and_solve(nodes, edges, degree, multipliers, order_offset; quiet = true)
    assert_multiplier_configuration(multipliers.tau_3a, multipliers.tau_3b)
    order_offset >= 0 || error("SOS order offset must be nonnegative.")

    model = Model(Mosek.Optimizer)
    quiet && set_silent(model)

    C = Dict{Tuple{Int, Int}, Any}()
    for p in nodes, q in nodes
        C[(p, q)] = add_poly!(model, [x; y], degree)
    end

    sos1_order = 0
    sos2_order = 0
    sos3_order = 0

    for (p, sigma, q) in edges
        fval = SEARCH_MODEL.f_sigma[sigma](x)
        expr = subs(C[(p, q)][1], y => fval)
        order = cld(maxdegree(expr), 2) + order_offset
        sos1_order = max(sos1_order, order)
        add_psatz!(model, expr, x, SEARCH_MODEL.h_X(x), [], order;
                   QUIET = true, CS = false, TS = false, GroebnerBasis = true)
    end

    for (p, sigma, q) in edges, r in nodes
        fval = SEARCH_MODEL.f_sigma[sigma](x)
        expr = C[(p, r)][1] - multipliers.tau_s2 * subs(C[(q, r)][1], x => fval)
        order = cld(maxdegree(expr), 2) + order_offset
        sos2_order = max(sos2_order, order)
        add_psatz!(model, expr, [x; y], [SEARCH_MODEL.h_X(x); SEARCH_MODEL.h_X(y)], [], order;
                   QUIET = true, CS = false, TS = false, GroebnerBasis = true)
    end

    for p in nodes, q in nodes, r in nodes
        Cpq = subs(C[(p, q)][1], x => x0)
        Cpr = subs(C[(p, r)][1], x => x0, y => yp)
        Cqr = subs(C[(q, r)][1], x => y, y => yp)
        expr = Cpq - Cpr - 1.0 - multipliers.tau_3a * Cpq - multipliers.tau_3b * Cqr
        domain = [
            SEARCH_MODEL.h_X(x0);
            SEARCH_MODEL.h_X0(x0);
            SEARCH_MODEL.h_X(y);
            SEARCH_MODEL.h_Xvf(y);
            SEARCH_MODEL.h_X(yp);
            SEARCH_MODEL.h_Xvf(yp);
        ]
        order = cld(maxdegree(expr), 2) + order_offset
        sos3_order = max(sos3_order, order)
        add_psatz!(model, expr, [x0; y; yp], domain, [], order;
                   QUIET = true, CS = false, TS = false, GroebnerBasis = true)
    end

    started = time()
    optimize!(model)
    elapsed = time() - started
    orders = (sos1 = sos1_order, sos2 = sos2_order, sos3 = sos3_order)
    return model, C, elapsed, orders
end

function run_strict_search(label::String, nodes, edges)
    outdir = joinpath(@__DIR__, "results")
    mkpath(outdir)
    coordinate_suffix = SEARCH_MODEL.slug == "physical" ? "" : "_$(SEARCH_MODEL.slug)"
    summary_path = joinpath(outdir, "$(label)$(coordinate_suffix)_summary.tsv")
    cert_path = joinpath(outdir, "$(label)$(coordinate_suffix)_certificates.txt")

    isfile(cert_path) && rm(cert_path)

    degrees = parse_degrees()
    order_offsets = parse_sos_order_offsets()
    multipliers_grid = parse_multiplier_grid()
    quiet = parse_mosek_quiet()

    println("coordinate model = $(SEARCH_MODEL.slug): $(SEARCH_MODEL.description)")

    open(summary_path, "w") do summary
        println(summary, "coordinates\tdegree\tsos_order_offset\tsos1_order\tsos2_order\tsos3_order\ttau_s2\ttau_3a\ttau_3b\ttermination\tprimal\tdual\ttime_s\tvariables\tconstraints\tmin_sos1\tmin_sos2\tmin_sos3\tmin_witness_reach\tmin_witness_segment\tmin_witness_descent\taccepted")

        for degree in degrees, order_offset in order_offsets, multipliers in multipliers_grid
            @printf("[%s/%s] degree=%d order_offset=%d multipliers=(%.3g, %.3g, %.3g)\n",
                    label, SEARCH_MODEL.slug, degree, order_offset,
                    multipliers.tau_s2, multipliers.tau_3a, multipliers.tau_3b)

            model, C, elapsed, orders =
                build_and_solve(nodes, edges, degree, multipliers, order_offset; quiet = quiet)
            term = termination_status(model)
            primal = primal_status(model)
            dual = dual_status(model)
            accepted = false
            residuals = (sos1 = NaN, sos2 = NaN, sos3 = NaN)
            witness = (reach = NaN, segment = NaN, descent = NaN)

            if strictly_certified(model)
                Cnum = Dict{Tuple{Int, Int}, Any}()
                coefficient_data = Dict{Tuple{Int, Int}, Vector{Float64}}()
                for key in keys(C)
                    Cnum[key], coefficient_data[key] = numeric_polynomial(C[key])
                end
                residuals = sampled_residuals(Cnum, nodes, edges, multipliers)
                witness = witness_residuals(Cnum)
                accepted = minimum((residuals.sos1, residuals.sos2, residuals.sos3,
                                    witness.reach, witness.segment, witness.descent)) >= -1e-7

                if accepted
                    open(cert_path, "a") do cert
                        println(cert, repeat("=", 78))
                        println(cert, "author=Reza Iraji")
                        println(cert, "label=$label coordinates=$(SEARCH_MODEL.slug)")
                        println(cert, "degree=$degree sos_order_offset=$order_offset")
                        println(cert, "orders=$orders multipliers=$multipliers")
                        println(cert, "termination=$term primal=$primal dual=$dual elapsed_s=$elapsed")
                        println(cert, "sampled_residuals=$residuals")
                        println(cert, "four_visit_witness_residuals=$witness")
                        for key in sort(collect(keys(Cnum)))
                            println(cert, "C[$key] = ", Cnum[key])
                            println(cert, "coefficients[$key] = ", repr(coefficient_data[key]))
                        end
                    end
                end
            end

            println(summary, join((SEARCH_MODEL.slug, degree, order_offset,
                                   orders.sos1, orders.sos2, orders.sos3,
                                   multipliers.tau_s2, multipliers.tau_3a,
                                   multipliers.tau_3b, term, primal, dual, elapsed,
                                   num_variables(model), count_constraints(model),
                                   residuals.sos1, residuals.sos2, residuals.sos3,
                                   witness.reach, witness.segment, witness.descent,
                                   accepted), "\t"))
            flush(summary)

            @printf("  -> orders=(%d,%d,%d) termination=%s primal=%s variables=%d constraints=%d accepted=%s\n",
                    orders.sos1, orders.sos2, orders.sos3,
                    string(term), string(primal), num_variables(model),
                    count_constraints(model), accepted ? "true" : "false")
        end
    end

    println("Summary written to $summary_path")
    println("Only strict, full-precision certificates are appended to $cert_path")
end
