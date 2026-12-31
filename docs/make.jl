using StatisticalRethinking, Documenter
using StatisticalRethinking: StatBookSuiteTools

# Load the packages that activate the extensions, so the
# docstrings of the extension methods are included as well.
using CmdStan, DynamicHMC, Turing, MCMCChains
using CausalInference, MetaGraphs, GraphViz, CairoMakie

DOC_ROOT = @__DIR__
DocDir = joinpath(@__DIR__, "src")

page_list = Array{Pair{String, Any}, 1}();
append!(page_list, [Pair("Home", "index.md")])
append!(page_list, [Pair("Using a sampler", "samplers.md")])
append!(page_list, [Pair("Results per chapter", "results.md")])
append!(page_list, [Pair("Timings of the samplers", "timings.md")])
append!(page_list, [Pair("Open items per chapter", "open_items.md")])
append!(page_list, [Pair("Testing the notebooks", "testing.md")])
append!(page_list, [Pair("Guidelines for a book suite", "guidelines.md")])
append!(page_list, [Pair("Acknowledgements", "acknowledgements.md")]);
append!(page_list, [Pair("References", "references.md")])
append!(page_list, [Pair("Functions", "functions.md")])

# Only the examples of this package: StatBookSuiteTools.jl runs those of its own functions
doctest(StatisticalRethinking; manual = false)

makedocs(
    format = Documenter.HTML(prettyurls = haskey(ENV, "GITHUB_ACTIONS")),
    root = DOC_ROOT,
    modules = [StatisticalRethinking; StatBookSuiteTools;
        [Base.get_extension(StatisticalRethinking, e)
            for e in (:CmdStanExt, :CausalInferenceExt, :GraphVizExt, :MakieExt)];
        [Base.get_extension(StatBookSuiteTools, e)
            for e in (:CmdStanExt, :DynamicHMCExt, :TuringExt, :MakieExt)]],
    # The functions of StatBookSuiteTools.jl that the notebooks don't use are not listed
    checkdocs_ignored_modules = [StatBookSuiteTools],
    doctest = false,   # done above
    checkdocs = :exports,
    sitename = "StatisticalRethinking.jl",
    authors = "Rob Goedman and contributors.",
    pages = page_list,
)

devurl = "dev"
deploydocs(
    root = DOC_ROOT,
    repo = "github.com/StatisticalRethinkingJulia/StatisticalRethinking.jl.git",
    devbranch = "master",
    push_preview = true,
    devurl=devurl,
    versions = ["stable"=> "v^", "v#.#",
                "latest"=>devurl]
)
