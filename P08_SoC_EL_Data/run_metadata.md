# Run metadata

Run date: 2026-12-10 (Asia/Calcutta)

## Simulation

- Simulator: Icarus Verilog 14.0 development build and VVP 14.0 development
  build.
- Compile command: iverilog -g2012 -DNO_SVA -s tb_soc_ip_secure_wrapper
  -o build/soc_security_tb.vvp rtl/soc_ip_secure_wrapper.sv
  tb/tb_soc_ip_secure_wrapper.sv
- Simulation command: vvp build/soc_security_tb.vvp
- Compile exit status: 0.
- Simulation exit status: 0.
- Observed result: 13 transactions passed; six denied accesses were logged.
- SVA properties were disabled by NO_SVA. The testbench ran its procedural
  self-checks. A non-fatal Icarus sensitivity warning appears in compile.log.

## Generic synthesis

- Tool: Yosys via @yowasp/yosys WebAssembly package 0.71.188-dev.1267.
- Engine banner: Yosys 0.70+188.
- Commands: read_verilog -sv -DNO_SVA; hierarchy -check; synth -noabc; stat.
- Target: generic internal cells. No FPGA or ASIC technology library was
  selected.
- Result: 483 generic cells across the selected top hierarchy; see the full
  yosys_generic_synthesis.log for module-level counts.
- No placement, routing, timing, power, or hardware run was performed.
