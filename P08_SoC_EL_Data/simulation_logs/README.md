# Simulation logs

The included compile and simulation logs are from an actual run on 2026-12-10
using Icarus Verilog 14.0 (development build) and VVP 14.0 (development
build). The exact commands are recorded in compile.log and simulation.log.

The testbench passed all 13 transactions and recorded six denied accesses.
Compile used -DNO_SVA, so the testbench's procedural checks ran, but the
concurrent SVA properties in the RTL were not enabled or evaluated. An
additional compile attempt without NO_SVA is recorded in sva_compile.log;
Icarus 14 rejected the property syntax, so concurrent assertions were not
simulated. Icarus printed a non-fatal sensitivity warning for the example
peripheral's always_comb read logic; the testbench compile exit code was 0.

For a reproduction, use P08_SoC_EL_Code/scripts/run_iverilog.ps1 and record
the simulator version and run date for the new logs.
