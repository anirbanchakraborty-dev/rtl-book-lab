<div align="center">

<a href="https://dranirbanchakraborty.com/learn/rtl-design-and-verification"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/anirbanchakraborty-dev/anirbanchakraborty-dev/output/repo-rtl-book-lab-banner-dark.svg"><img alt="rtl-book-lab, the companion code for RTL Design and Verification. Beside the description, the waveforms of a three-bit counter: its count is unknown until a clock edge finds the reset at 1, and then runs from 0 to 7." src="https://raw.githubusercontent.com/anirbanchakraborty-dev/anirbanchakraborty-dev/output/repo-rtl-book-lab-banner-light.svg" width="100%"></picture></a>

[The book](https://dranirbanchakraborty.com/learn/rtl-design-and-verification) · [Checking the tools](#checking-the-tools) · [Running a lab](#running-a-lab) · [Waveforms](#looking-at-the-waveforms) · [What a lab holds](#what-a-lab-holds) · [Layout](#layout) · [Licence](#licence)

</div>

This repository holds the code for *RTL Design and Verification*, the online book at [dranirbanchakraborty.com/learn/rtl-design-and-verification](https://dranirbanchakraborty.com/learn/rtl-design-and-verification). The book teaches SystemVerilog and VHDL side by side, so each design is written in both languages, tested by one shared testbench and, where a proof is practical, shown to behave identically in the two. Every tool is open source and runs on a Mac with Apple silicon or on Linux. Each chapter with code has one lab here.

```mermaid
flowchart LR
  sv["SystemVerilog"] --> sim["one cocotb test on four simulators"]
  vhdl["VHDL"] --> sim
  sim --> bug["the same test on a planted bug, which it must catch"]
  sim --> coverage["code coverage from Verilator and NVC, for a design with a goal"]
  coverage --> record
  sv --> synth["synthesis with Yosys"]
  vhdl --> synth
  synth --> gates["the same test on the gates, for a lab that asks"]
  gates --> record
  synth --> equiv["proof that both languages agree"]
  bug --> record["passed.json"]
  sv --> bench["a testbench in SystemVerilog, built by Verilator, and its planted bugs"]
  bench --> record
  equiv --> record
  synth --> timing["timing report from nextpnr, for a design with a clock goal"]
  timing --> record
  vhdl --> vbench["a testbench in VHDL, run by NVC and GHDL, and its planted bugs"]
  vbench --> record
  sim --> mutants["many small faults planted by Yosys, for a lab that counts them"]
  mutants --> record
  equiv --> judge["rules that a language model proposed, checked by a solver"]
  judge --> record
```

## Checking the tools

Most of the tools come from Homebrew, while GHDL, Verible and MCY come from their own projects. On Ubuntu 24.04, GHDL's own build also needs the `libgnat-13` package. The script below lists every tool that is missing or too old in one run, with the command or page that installs it.

```bash
tools/check-env.sh
```

A reader working through a single Part needs fewer tools, and `tools/check-env.sh --part I` checks only those. The Python packages are pinned in `uv.lock`, and `uv` installs them on the first run.

## Running a lab

```bash
uv run tools/run.py <slug>
```

The name is that of the lab's folder in `labs/`. A full run checks the code with Verilator, NVC and GHDL, simulates it on Verilator, Icarus Verilog, NVC and GHDL, runs the same test on each planted bug, builds and runs each testbench written in SystemVerilog or in VHDL, measures the code coverage where a lab sets a goal, synthesizes both languages, counts the block RAMs where a lab names a number, runs the test again on the gates where a lab asks for it, runs the proofs, checks each clock goal against the timing report of nextpnr, counts the small faults that a test finds where a lab asks for it, and judges the rules that a language model has proposed. A bug that neither the test nor an assertion inside the design catches is a failure, and so are a test file in which no test ran and an assertion inside the design that fires while the test passes. A proof file that looks only a number of steps ahead prints `no failure in 40 steps` where a complete proof prints `proved`. Two options shorten the wait: `--fast` leaves out the proofs, the equivalence checks, the timing report, the mutants, the proposed rules and the UVM testbenches, which take a minute or more to compile, and `--stage sim` runs one stage alone.

When every stage has passed, the run writes `passed.json` beside the lab, with the hash of each file it used and the version of each tool. The book takes its listings only from files that match that record. The hashes are taken before the first stage, and a file that changes while the run is under way fails it. A failed run removes the record and leaves its logs in `build/`.

## Looking at the waveforms

Setting `WAVES=1` makes each simulator record every signal, and Surfer opens the recordings.

```bash
WAVES=1 uv run tools/run.py rtl-tour --stage sim
surfer build/rtl-tour/decade_counter/sim-icarus/decade_counter.fst
```

Verilator writes `dump.vcd`, Icarus Verilog and NVC write an `.fst` file, and GHDL writes a `.ghw` file, each in its own folder under `build/`. The book's waveform figures are drawn from such recordings by `tools/waves.py`, which takes the recording and the names of the signals to show.

```bash
uv run tools/waves.py build/rtl-tour/decade_counter/sim-icarus/decade_counter.fst \
  --signals clk,rst,en,count --until 150 --title "The decade counter" > counter.svg
```

## What a lab holds

Each `labs/<slug>/lab.toml` has one `[[design]]` table per design.

| Key | Meaning |
| --- | --- |
| `top` | name of the top module and entity |
| `name` | what the runner calls the design and its build folder, `top` by default. Two designs with the same top need one |
| `sv`, `vhdl` | source files, in the order they compile |
| `vhdl_standard` | `"2008"`, the default, or `"2019"` for a design that needs the newer standard |
| `converted` | VHDL designs inside a SystemVerilog one, such as `[{ top = "fifo", vhdl = ["fifo.vhd"], generics = { WIDTH = 12 } }]`. GHDL turns each into Verilog before the first stage |
| `test` | the cocotb test file |
| `simulators` | any of `verilator`, `icarus`, `nvc`, `ghdl` (all four by default); the lint stage leaves out the others too |
| `parameters` | the settings to try, such as `[{ WIDTH = 8 }, { WIDTH = 1 }]`. Every stage but the proof runs at each of them |
| `bugs` | versions with a planted bug, each with its language and files, with the setting that shows the bug where that is not the first one, and with `simulators` where only some of them can show it |
| `synthesis` | `false` for code that only a simulator can run |
| `gates` | whether to run the test again on the gates that Yosys makes. `true` uses Yosys's own gates, and a list such as `["generic", "ice40"]` also builds the design from the cells of an iCE40 FPGA. A bug marked `found = "gates"` has to pass as source and fail there, in the first set of the list or in the one that its `cells` names |
| `coverage` | the least code coverage in percent that the test must reach, for each simulator and kind, as in `{ verilator = { line = 100, branch = 100 }, nvc = { statement = 100 } }`. Verilator measures `line`, `toggle`, `branch` and `expr`, NVC `statement`, `branch`, `toggle` and `expression`. The marked source is written to `coverage-verilator/annotated/` in the design's build folder, and NVC's pages to `coverage-nvc/report/` |
| `c`, `link` | C or C++ files that the testbench calls, and the libraries they need, such as `["z"]` for zlib. They work in `[[testbench]]` and in `[[vhdl_bench]]`, where the files are built into `model.so` and the VHDL code names `./model.so` in its `foreign` attribute |
| `equivalence` | whether to prove that the two languages agree. Registers are paired by name, so a generate block carries the same label in both languages |
| `proof` | SymbiYosys files to run |
| `block_rams` | how many block RAMs the memories must take on an iCE40 |
| `clock` | the clock goal in MHz, which nextpnr must meet on an iCE40 HX8K |
| `mutants` | how many small faults to plant with Yosys and what the test must make of them, such as `{ number = 200, seed = 1, same = 5, missed = 35 }`. `same` counts those that change nothing at the ports, and `missed` those that the test doesn't notice |
| `judge` | files of proposed rules, one rule in each line as `name: expression`. Each `[[design.judge]]` has the `proposals`, the number of `mutants` with their `seed`, the `result` it must come to, and optionally another source in `sv` |
| `waivers` | Verilator warnings to silence, each with its reason |
| `data` | files that the design or its test reads, such as the contents of a ROM. Each tool finds a copy in the folder it runs from, and a change in one of them asks for a new run |

A testbench written in SystemVerilog has a `[[testbench]]` table of its own, and a lab may hold such tables and no `[[design]]`. Verilator turns the testbench and its design into one program, which must stop without an error and print a line that begins with `pass`. On each planted bug the program must stop with an error of its own, from `$error`, `$fatal` or an assertion. With `WAVES=1` the program is started with `+waves`, and a testbench that looks for that word records its signals.

| Key | Meaning |
| --- | --- |
| `top` | name of the testbench module |
| `tb` | the testbench's files, in the order they are compiled |
| `sv` | the design's files, compiled before the testbench. A testbench can do without them |
| `bugs` | planted bugs, each with the `files` that take the place of the design's |
| `waivers` | Verilator warnings to silence, each with its reason |
| `data` | files that the testbench reads |
| `coverage` | `true` makes the program write what its covergroups have counted to `coverage.dat` |
| `points` | `true` makes the program count how often each line, branch and signal edge was reached, for a testbench that reads those counters itself |
| `uvm` | the names of the UVM tests to run, for a testbench built on UVM. The first run downloads the copy of the UVM library that Verilator's authors maintain, at one fixed commit, into `build/`. The testbench is then judged by UVM's own report instead of the `pass` line: a test fails on any `UVM_ERROR` or `UVM_FATAL`, and each planted bug has to be caught by at least one of the named tests |

A testbench written in VHDL has a `[[vhdl_bench]]` table. NVC and GHDL both run it, and it must report a line that begins with `pass`, or end with the closing report of its library.

| Key | Meaning |
| --- | --- |
| `top` | name of the testbench entity |
| `vhdl` | all files, the design's first, in the order they compile |
| `simulators`, `vhdl_standard` | as for a design |
| `libraries` | `["osvvm"]` or `["uvvm"]`. The first run downloads the library at one fixed commit and compiles it into `build/` |
| `bugs` | planted bugs, each with all its `files` |
| `data` | files that the testbench reads |

## Other tools

Some chapters come with a small program of their own.

| Tool | What it does |
| --- | --- |
| `tools/crossings.py <lab>` | lists the places where a signal passes from one clock to another |
| `tools/mutants.py` | plants small faults and counts how many a test finds |
| `tools/taint.py` | adds a second wire to each wire of a netlist, which says whether a secret can change it |
| `tools/judge.py` | checks proposed rules, and counts the mutants that each of them sees |
| `tools/signoff.py` | collects what is known about a finished design in one report |
| `tools/compare_methods.py` | compares four testbenches for one FIFO by length and speed |
| `tools/generate.py`, `tools/pssc.py` | write the generated sources again, and say with `--check` whether they are up to date |

## Layout

The tools are in `tools/` and their own tests in `tests/`, which `uv run pytest` runs. Designs go in `hdl/sv/` and `hdl/vhdl/`, planted bugs in `hdl/bugs/`, cocotb tests and SystemVerilog testbenches in `tb/` and proofs in `formal/`, each with one folder per chapter. The book's waveform figures are in `figures/`, and `trials/` holds small experiments that show what each tool can do for the later Parts.

## Licence

The code is released under the [MIT licence](LICENSE).
