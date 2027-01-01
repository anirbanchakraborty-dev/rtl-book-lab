# Checking Against a C or C++ Model

A unit that computes the CRC-32 of a message is compared with the `crc32` function of zlib, which ZIP files and PNG images have relied on since the 1990s. The SystemVerilog testbench reaches the function through the DPI, and the VHDL one through the `foreign` attribute. Both use the same C++ file.

| File | What it holds |
| --- | --- |
| `hdl/sv/reference-models-in-c/crc32.sv`, `hdl/vhdl/reference-models-in-c/crc32.vhd` | The unit, one byte in each clock cycle |
| `tb/reference-models-in-c/crc_model.cpp` | The model, as functions with a C interface |
| `tb/reference-models-in-c/crc_tester.sv`, `crc_tb.sv` | Random messages and the comparison after every clock edge, for two units at the same time |
| `tb/reference-models-in-c/crc_model.vhd`, `crc_tester.vhd`, `crc_bench.vhd` | The same in VHDL |
| `tb/reference-models-in-c/crossing_tb.sv`, `crossing.cpp` | The time for one call per byte and for one call per message |
| `tb/reference-models-in-c/test_crc32.py` | The unit against the function that Python brings along |

Two bugs are planted. In `not_inverted` the value is handed out without the inversion that the standard asks for at the end, and in `start_missed` a byte that comes together with `start` is added to the message before.
