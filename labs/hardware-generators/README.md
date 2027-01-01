# Verifying Generated Hardware

A program in Chisel and another in Amaranth each write the Verilog of a FIFO, for any number of words and any width. The tests and the proof that the handwritten FIFO had to pass are run on what they write, in sizes of one, six and eight words.

| File | What it holds |
| --- | --- |
| `hdl/chisel/hardware-generators/Fifo.scala` | The generator in Chisel |
| `hdl/amaranth/hardware-generators/fifo.py` | The generator in Amaranth |
| `hdl/generated/hardware-generators/` | The Verilog that the two have written, which nobody edits |
| `tools/generate.py` | Runs both generators, and with `--check` says whether the kept files are still what they write |
| `tb/hardware-generators/test_family.py` | The tests of `tb/synchronous-fifo/test_fifo.py`, with the number of words read from the name of the design |
| `formal/hardware-generators/family_proof.sv` | One set of rules for every size |

The planted fault is in the generators. In `hdl/bugs/hardware-generators` the pointers return to zero by running out of bits, which happens at the right moment only when the number of words is a power of two. The FIFO of six words is caught by the tests and by a proof. The FIFO of eight words, written by the same faulty generator, passes both. The script of the failing proof turns the memory into registers first, since the solver would otherwise give a memory of six rows eight of them and find nothing.

The lab reads only the kept Verilog, so it needs neither Chisel nor Amaranth. `uv run tools/generate.py` fetches both into `build/` when it is run for the first time.
