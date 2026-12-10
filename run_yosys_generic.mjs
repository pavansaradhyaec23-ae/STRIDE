import { readFile, writeFile } from "node:fs/promises";
import { runYosys, version } from "../tools/yowasp/node_modules/@yowasp/yosys/gen/bundle.js";

const rtlPath = new URL("../rtl/soc_ip_secure_wrapper.sv", import.meta.url);
const rtl = await readFile(rtlPath);
let stdout = "";
let stderr = "";
const collect = (target) => (chunk) => {
  if (chunk) target.value += Buffer.from(chunk).toString("utf8");
};
const out = { value: "" };
const err = { value: "" };

try {
  await runYosys(
    [
      "-p",
      "read_verilog -sv -DNO_SVA soc_ip_secure_wrapper.sv; hierarchy -check -top soc_ip_secure_wrapper; synth -noabc -top soc_ip_secure_wrapper; stat",
    ],
    { "soc_ip_secure_wrapper.sv": new Uint8Array(rtl) },
    { stdout: collect(out), stderr: collect(err) },
  );
  stdout = out.value;
  stderr = err.value;
} catch (error) {
  stdout = out.value;
  stderr = err.value + String(error);
  await writeFile(new URL("../build/yosys_generic.log", import.meta.url), stdout + "\n" + stderr);
  process.exitCode = 1;
}

const report = [
  "Generic RTL synthesis with Yosys WebAssembly",
  `Yosys package version: ${version}`,
  `Run date: ${new Date().toISOString()}`,
  "Target: generic internal cells (no FPGA or ASIC technology mapping)",
  "Assertions: NO_SVA defined; SVA properties are excluded from synthesis.",
  "",
  "=== Yosys stdout ===",
  stdout,
  "=== Yosys stderr ===",
  stderr,
].join("\n");
await writeFile(new URL("../../P08_SoC_EL_Data/implementation_reports/yosys_generic_synthesis.log", import.meta.url), report);
if (process.exitCode) process.exit(process.exitCode);
