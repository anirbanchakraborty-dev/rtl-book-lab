# Flip-Flops and Registers

Five small circuits that remember. `sr_latch` is two NOR gates, each fed by the other. `dff` is one D flip-flop, and `dff_en` is a flip-flop that keeps its bit while its enable is 0. `register8` is eight flip-flops with one clock and one enable. `swap_pair` holds two 8-bit numbers that change places at every rising edge of the clock while `load` is 0.

The latch has no clock, so its test compares it with a small Python model after every change of its inputs. The test of the flip-flop changes the data while the clock is 1 and checks that the output does not follow. The two circuits with an enable are each compared with their expected contents over 1,000 rising edges. The test of the pair loads 201 pairs of numbers and checks four swaps of each.

```bash
uv run tools/run.py flip-flops-and-registers
```

The lab takes about a minute on an Apple M5 Pro.

Yosys reports any loop of gates as a fault, and the loop in `sr_latch` is what stores the bit. The latch is therefore linted and simulated but not synthesized, and Verilator's warning about the loop is waived in `lab.toml`.

Each design has one planted fault. The faulty `sr_latch` has its two inputs on the wrong gates. The faulty `dff` is a transparent latch, so its output follows the data for as long as the clock is 1. The faulty `dff_en` clears its bit when the enable is 0, the enable of the faulty `register8` reaches only the lower four bits, and the faulty `swap_pair` gives `b` the value that `a` has just been given.
