# Making Proofs Finish

The lab of the chapter *Making Proofs Finish*. The FIFO with two pointers is proved with 256 words of eight bits, in SystemVerilog and in VHDL.

| Proof | What it shows |
| --- | --- |
| `one_bit` | control never depends on the data, and the rules hold for eight words of one bit |
| `large` | the rules hold for 256 words of eight bits, with a promise in place of the memory |
| `memory` | the memory keeps that promise, for 256 words of eight bits, in about half a minute |
| `large_psl` | the VHDL FIFO with 256 words of eight bits, with a helper that sees the memory |
| `large_cover`, `large_cover_psl` | a followed word can come out of the large FIFO |
| `overwrites_large` | a design that writes into a full memory still passes the first of the two proofs |
| `overwrites_memory`, `overwrites_psl` | the same design is caught |
| `short_count_eight`, `short_count_eight_psl` | a fault that a FIFO with eight words doesn't have |
| `short_count_sixteen`, `short_count_sixteen_psl` | the same fault with sixteen words |
| `short_count_large`, `short_count_large_psl` | with 256 words the proof neither passes nor finds the fault |

```bash
uv run tools/run.py making-proofs-finish
uv run tools/run.py making-proofs-finish --stage proof
```

The rules come from the lab `proving-a-fifo`. The files `fifo_inside.sv` and `fifo_unit_inside.vhd` add what the proofs know about the inside of the design.
