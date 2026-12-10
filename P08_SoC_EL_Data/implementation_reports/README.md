# Synthesis and implementation reports

yosys_generic_synthesis.log is an actual Yosys synthesis run on the
SystemVerilog top soc_ip_secure_wrapper. Yosys was run through the YoWASP
WebAssembly package, version 0.71.188-dev.1267 (engine banner 0.70+188).
The run used generic internal cells with ABC disabled; it is not mapped to
an FPGA or ASIC technology.

Summary: 483 generic cells across the hierarchy, comprising 132 AND, 108
enabled flip-flop, 1 flip-flop, 98 mux, 21 inverter, 92 OR, and 31 XOR
cells. This count describes the current RTL including the synthetic example
peripheral. It is not a device utilization, timing, power, or area result.

No place-and-route or physical implementation report is included. No FPGA
or ASIC target, board, pin constraints, timing constraints, or target
technology was selected, so a device-specific implementation cannot be
reported from this run.
