# Four States, Nine Values

The lab of the chapter [Four States, Nine Values](https://dranirbanchakraborty.com/learn/rtl-design-and-verification/four-states-nine-values). It has four small designs, each in SystemVerilog and in VHDL:

- `two_answers` lets two outputs meet on eight lines, and its test records what each of the four simulators shows there.
- `shared_bus` joins four devices to the same eight lines. Only the device that is asked drives them.
- `wait_line` is one line with a pull-up resistor, which any of three devices can hold at 0.
- `selected_bus` does the work of `shared_bus` with ordinary gates, as the inside of a chip needs it.

The first three are models of wires between chips, so the lab simulates them and does not synthesize them. `shared_bus` leaves out Verilator, which has no value for a line that nobody drives.

```bash
uv run tools/run.py four-states-nine-values
```

The faulty versions in `hdl/bugs/four-states-nine-values` give two devices the same address, let one device drive the lines without being asked, and compare a pulled-up line with `'1'` in VHDL.
