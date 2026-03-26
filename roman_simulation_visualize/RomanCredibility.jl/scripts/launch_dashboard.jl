# Launch the RomanCredibility.jl interactive dashboard
# Usage: julia --project=. scripts/launch_dashboard.jl

using RomanCredibility
println("Launching RomanCredibility.jl dashboard...")
RomanCredibility.launch_dashboard()
println("Dashboard running. Close the window to exit.")
