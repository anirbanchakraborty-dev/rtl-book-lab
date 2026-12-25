# Projects That Mix Both Languages

The lab puts the VHDL FIFO of the chapter *Synchronous FIFO* into a SystemVerilog top level. GHDL turns the FIFO into Verilog first, with a depth of 8 words and a width of 10 bits.

| Design | What it does |
| --- | --- |
| `reading_queue` in SystemVerilog | holds readings of a channel and a level in the converted VHDL FIFO, and raises an alarm when the oldest level is above 100 |
| `reading_queue` in VHDL | the same design in VHDL alone, with the FIFO named in a component declaration |
| `vhdl_top` | the VHDL `reading_queue`, turned into Verilog, around the SystemVerilog FIFO |

```bash
uv run tools/run.py mixed-language-projects
```

One test runs on all three. It checks the alarm for levels on both sides of zero, and it sends random traffic through the queue for 2,000 clocks, in which the queue has been empty, full and everything in between. The lab also proves that the first two designs behave alike.

`lab.toml` lists what has to be converted under `converted`, with the values of the generics. Two designs in this lab have the same top, so the third one carries a `name` of its own, and its files are built under that name.
