# Author: Reza Iraji
include(joinpath(@__DIR__, "simple_strict_search.jl"))

run_simple_search("simple_onenode", [1], [(1, 1, 1), (1, 2, 1)])
