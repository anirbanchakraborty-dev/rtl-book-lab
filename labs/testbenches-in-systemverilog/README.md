# A Testbench in SystemVerilog

Three testbenches written in SystemVerilog and run with Verilator. The design is `serial_multiplier` from the lab `multiply-divide`.

| Testbench | What it shows |
| --- | --- |
| `race_tb` | an input changed at the clock edge, with `=` and with `<=` |
| `first_tb` | a clock, a reset and one product, driven at the falling edge |
| `multiplier_tb` | a clocking block, tasks, 200 random products, a reset in the middle and a time limit |

```bash
uv run tools/run.py testbenches-in-systemverilog
WAVES=1 uv run tools/run.py testbenches-in-systemverilog
```

The second command also records the signals of `multiplier_tb`, in `build/testbenches-in-systemverilog/multiplier_tb/bench/multiplier_tb.vcd`.

`multiplier_tb` runs on six faulty designs and has to report an error on each. `first_tb` runs on the two of them that it always finds. Icarus Verilog 13 does not read clocking blocks, so it runs `race_tb` and `first_tb` only. Its answer for `race_tb` differs from Verilator's, which is the point of that testbench.
