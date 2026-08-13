# Author: Reza Iraji
include(joinpath(@__DIR__, "simple_strict_search.jl"))

run_simple_search(
    "simple_twonode",
    [1, 2],
    [(1, 1, 1), (1, 2, 2), (2, 2, 1), (1, 1, 2)],
)
