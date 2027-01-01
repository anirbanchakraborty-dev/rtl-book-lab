# Choosing a VHDL Method

One test of the FIFO is written four times: in plain VHDL, with OSVVM, with UVVM and in Python with cocotb. Each version sends the same number of words in the same three parts, compares every word and checks both flags on every cycle, so that the four can be compared by their length, their run time and the faults they find.

| File | What it holds |
| --- | --- |
| `tb/vhdl-methods-compared/plain.vhd` | The test with nothing but the standard packages |
| `tb/vhdl-methods-compared/with_osvvm.vhd` | The same test with OSVVM's random numbers, scoreboard and alerts |
| `tb/vhdl-methods-compared/with_uvvm.vhd` | The same test as orders to two UVVM verification components |
| `tb/vhdl-methods-compared/test_methods.py` | The same test in cocotb, for the FIFO in both languages |
| `tools/compare_methods.py` | Counts the lines, takes the times, and with `--seeds 20` counts the faults found |

The FIFO is read from the lab of the chapter *Synchronous FIFO*, and the two libraries are fetched and built by the runner the first time.

Four faults are planted in the VHDL FIFO and three of them also in the SystemVerilog one. A word is written although the FIFO is full, a full FIFO never says ready again, one word is not counted after 32 cycles with a word on both sides, and a waiting word is written over the oldest one (VHDL only). Each version has to find each fault.
