# Timing and the critical path

Three circuits that find the largest of four bytes, with registers in front of the comparisons and behind them. `max4_chain` compares one number after another, so its longest path crosses three comparisons. `max4_tree` compares two pairs at the same time, and its longest path crosses two. `max4_pipe` puts registers in the middle of the tree, so that no path crosses more than one, and its answer comes one clock later.

One test serves all three. It gives four new numbers in every clock and expects each answer after two clocks, or after three for `max4_pipe`.

```bash
uv run tools/run.py timing-critical-path
```

The `timing` stage places and routes each design in an iCE40 HX8K with nextpnr and holds it to the `clock` goal in `lab.toml`, in MHz. The machine `gcd` of the lab before this one is measured as well. No board is needed, since only the report is used. nextpnr comes from Homebrew.

```bash
brew install nextpnr-ice40
```

The planted faults are the same in both languages. In the faulty `max4_chain` the third number is left out, and in the faulty `max4_tree` the fourth. The faulty `max4_pipe` compares a number from the register in the middle with one that has not gone through its register, so it mixes two sets of numbers.
