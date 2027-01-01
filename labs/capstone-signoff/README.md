# Sign-off of the capstone

Everything that is known about the UART peripheral, in one report. The lab checks the design in the form in which it is delivered, with the repaired transmitter: lint, the tests and the plan of the last chapters, the proofs, the comparison of the two languages, and the clock frequency after placement on an iCE40 HX8K.

| File | What it holds |
| --- | --- |
| `labs/capstone-signoff/signoff.toml` | The questions, the results that answer each of them, and what is left open |
| `tb/capstone-signoff/test_first_speed.py` | The test at the speed that the peripheral has after the reset |
| `formal/capstone-signoff/` | The proof that the ticks come at the right distance for every divisor, and the same proof on the short counter |
| `hdl/bugs/capstone-signoff/short_count.sv`, `.vhd` | A counter for the ticks that is too short for this speed |
| `tools/signoff.py` | Collects the results, and accepts only those that were made from the delivered files |
| `tests/test_signoff.py` | The tests of that script |

The design comes from `capstone-build`, `uart`, `apb-registers`, `synchronous-fifo`, `clock-domain-crossing` and `gate-level-simulation`, and the tests and proofs are those of `capstone-verification`.

Run the lab `gate-level-simulation` as well before `uv run tools/signoff.py capstone-signoff`, because one of the questions is answered there. Two planted bugs of the last chapters are run again, to see that the tests still find a fault in this version of the design. A third one, the short counter, passes all earlier tests and is caught by the new one and by the new proof.
