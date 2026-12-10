P08 SoC EL code, part 2 of 2

This folder contains the scripts, STRIDE matrix, and Yosys package
manifests. Part 1 contains the README, RTL, and testbench. To assemble one
working P08_SoC_EL_Code project, copy the contents of both part folders into
a new folder named P08_SoC_EL_Code, preserving the subfolders.

Local build outputs, downloaded installers, and node_modules are excluded.
For Yosys reproduction, run npm ci --prefix tools/yowasp from the assembled
P08_SoC_EL_Code folder, then node scripts/run_yosys_generic.mjs.
