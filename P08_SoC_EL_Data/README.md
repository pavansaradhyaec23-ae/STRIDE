# P08 SoC EL data package

This package contains the model's deterministic test vectors and STRIDE
traceability matrix. The vectors are authored from the access policy in
P08_SoC_EL_Code/rtl/soc_ip_secure_wrapper.sv and correspond to the scenarios
in P08_SoC_EL_Code/tb/tb_soc_ip_secure_wrapper.sv. No external or measured
dataset was used.

## Contents

- datasets/test_vectors.csv: 13 bus transactions with privilege, master,
  operation, address, data, expected response, expected read value, and
  cumulative denied-access count.
- datasets/stride_test_matrix.csv: threat categories, scenarios, stimuli,
  expected outcomes, and explicit out-of-scope cases.
- simulation_logs/compile.log and simulation.log: actual Icarus compile and
  simulation output, with tool path/version, command, exit status, and test
  summary; simulation_logs/sva_compile.log records the separate failed
  attempt to compile concurrent assertions with Icarus.
- implementation_reports/yosys_generic_synthesis.log: actual generic-cell
  Yosys synthesis output; README states its technology-independent scope and
  the absence of device-specific place-and-route results.

The test vectors are synthetic verification inputs, not field data. Values
such as the model ID, control words, secret-register pattern, addresses, and
master IDs are chosen solely to exercise the RTL policy. The SECRET register
does not contain a real credential or key.

## Reproduction and provenance

Run the SystemVerilog testbench from the code package using its README
instructions. Preserve the simulator command, exact simulator version,
transcript, exit status, and date with the captured log. After a successful
run, copy the genuine output into simulation_logs/ and update its README.

Do not treat expected values in test_vectors.csv as measured results. The
expected violation count is the cumulative number of denied transfers at
that point in the sequence.

No device-specific implementation result is included because no target
library, FPGA part, board, pin map, or timing constraints were supplied. The
generic Yosys synthesis report is not a substitute for FPGA/ASIC utilization,
timing, power, or place-and-route results.
