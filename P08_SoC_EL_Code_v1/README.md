# P08 SoC EL: security wrapper model

This folder contains a portable SystemVerilog model for **STRIDE-Informed
Pre-Silicon Security Verification of SoC Designs with Third-Party IP
Integration**. It demonstrates a privilege-checking wrapper around an
example APB-style peripheral. Replace the example peripheral with the
team's selected third-party IP model before reporting project results.

## Model boundary and assumptions

- ppriv and pmaster are supplied by trusted SoC interconnect/security logic.
  This model does not authenticate a master or prevent a malicious
  interconnect from forging privilege metadata.
- A transfer is sampled while psel && penable is high. The example target
  responds immediately (pready=1).
- The wrapper allows reads of ID (0x00) and STATUS (0x04) at user,
  supervisor, and machine levels. CONTROL (0x08) is supervisor/machine
  read-write. SECRET (0x0C) is machine-only read-write. Reserved privilege
  2'b11 and all unmapped offsets are denied.
- Denials return pslverr, suppress the target select, and update a counter
  and last-event fields. The counter is finite-width and can wrap. There is
  no rate limiting, durable audit log, bus-level arbitration, or fault
  injection protection in this example.
- The demonstration peripheral is synthetic and contains no real secrets.
  Results from this model must not be described as results from vendor IP,
  FPGA hardware, or silicon.

## Files

- rtl/soc_ip_secure_wrapper.sv: access policy, event recording, assertions,
  and example third-party peripheral model.
- tb/tb_soc_ip_secure_wrapper.sv: positive and negative bus transactions
  with self-checks.
- data/stride_test_matrix.csv: initial STRIDE-to-test mapping.
- scripts/run_iverilog.ps1: optional runner for Icarus Verilog.

## Run the simulation

Install an Icarus Verilog build with SystemVerilog support, then from this
directory run:

    ./scripts/run_iverilog.ps1

The runner defines NO_SVA because Icarus Verilog does not support all SVA
constructs consistently. The testbench still checks transaction outcomes
and the violation log procedurally. For concurrent assertions, compile RTL
and testbench with a simulator/version that supports SVA and do not define
NO_SVA. Record the actual simulator name/version and captured output before
including any result in a report.

## Run generic synthesis

Install Node.js, then from this directory run:

    npm ci --prefix tools/yowasp
    node scripts/run_yosys_generic.mjs

This uses Yosys with generic internal cells and ABC disabled. It does not
produce FPGA/ASIC placement, routing, timing, or power results.

## Tools used

| Type | Tool / hardware | Version or status |
|---|---|---|
| HDL | SystemVerilog | IEEE 1800 edition / simulator support to be recorded |
| Simulator | Icarus Verilog (iverilog, vvp) | 14.0 development build; 13 procedural testbench transactions passed; SVA disabled with NO_SVA |
| Synthesis | Yosys via YoWASP WebAssembly package | Package 0.71.188-dev.1267; generic cells, ABC disabled |
| Place and route | Not run | No target device or constraints supplied |
| Hardware board / instruments | None used | No hardware measurement is included |
| Python libraries | None required by the RTL or runners | N/A |

The Icarus Windows installer landed in C:\iverilog on this workstation.
For another machine, install Icarus and add its bin directory to PATH before
running the PowerShell script. Do not list an alternative tool as used unless
the project was run with it.

## Current scope and limitations

This is a behavioral pre-silicon model, not a complete SoC, bus protocol
compliance suite, secure boot chain, or production-ready security IP. STRIDE
coverage is partial: this model emphasizes unauthorized reads/writes and
privilege-policy violations. It does not yet model denial-of-service
mitigation, spoofing of trusted privilege signals, persistent repudiation
evidence, information-flow leakage through timing/power, or compromised-IP
behavior outside the wrapper bus interface. Report these as assumptions and
limitations rather than claiming they are solved.
