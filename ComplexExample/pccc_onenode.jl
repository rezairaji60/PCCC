# Author: Reza Iraji
include(joinpath(@__DIR__, "strict_search.jl"))

nodes = [1]
edges = [(1, 1, 1), (1, 2, 1)]

run_strict_search("platoon_onenode", nodes, edges)
