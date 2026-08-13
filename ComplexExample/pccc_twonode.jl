# Author: Reza Iraji
include(joinpath(@__DIR__, "strict_search.jl"))

nodes = [1, 2]
edges = [(1, 1, 1), (1, 2, 2), (2, 2, 1), (1, 1, 2)]

run_strict_search("platoon_twonode", nodes, edges)
