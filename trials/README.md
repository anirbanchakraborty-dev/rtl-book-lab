# Trials

Each folder holds one small experiment, made before the chapters that depend on it, to show whether an open-source tool can do a job on a Mac. Every trial runs a correct design and a planted mistake, and it passes only if the mistake is reported.

```bash
bash trials/<name>/run.sh
```

All twelve were run on 2026-12-23 on macOS with Verilator 5.054, NVC 1.23.1, GHDL 6.1.0, Icarus Verilog 13.0, Yosys 0.72 and cocotb 2.1.0. Eleven ran from a fresh clone. `hardware-generators` ran with its Chisel downloads already in place, so its first download from an empty cache has not been repeated.

| Trial | Other tools | Result | What the book does with it |
| --- | --- | --- | --- |
| `timing` | nextpnr 0.11.1, IceStorm 1.2 | Pass | Teaches nextpnr's timing report beside `icetime`, since the two disagree on the numbers |
| `synth-types` | sv2v 0.0.13 | Pass | Teaches type parameters through sv2v and VHDL mode views through GHDL, since Yosys alone rejects a type parameter |
| `psl` | SymbiYosys 0.72 | Pass | Teaches PSL in both VHDL simulators. The proofs run on GHDL's netlist after a small edit, which the chapter shows |
| `osvvm` | OSVVM 2025.06a | Pass | Teaches OSVVM on NVC and GHDL |
| `uvvm` | UVVM 2025.11.28 | Pass | Teaches UVVM on NVC and GHDL |
| `uvm-registers` | UVM 1800.2-2020.3.1 | Pass | Teaches the UVM register layer on Verilator, without its C interface |
| `gate-level` | none | Pass | Runs the same cocotb test on synthesized gates, with Icarus Verilog and Verilator |
| `mixed-language` | none | Pass by translation | Teaches translating one language to the other. NVC's direct route failed in both directions |
| `mutation` | MCY, commit `5a2cad0` | Pass | Uses MCY to measure a weak test against a strong one |
| `c-model` | none | Pass | Uses one C model from SystemVerilog on Verilator and from VHDL on NVC and GHDL. Icarus Verilog has no such interface |
| `hardware-generators` | Amaranth 0.5.10, Chisel 7.17.0 | Pass | Tests the output of both generators with one cocotb test |
| `portable-stimulus` | pssparser 3.1.1, zuspec-fe-pss 0.1.0 | Pass for a small subset | Teaches actions, constraints and sequences, and states what the tools ignore |

A library's own failure does not always reach the exit code. NVC returned success on failing OSVVM and UVVM runs, and GHDL did the same on failing PSL assertions, so these scripts read the log instead.
