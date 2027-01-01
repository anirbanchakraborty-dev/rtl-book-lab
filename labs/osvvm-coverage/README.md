# OSVVM: Coverage and Scoreboards

A testbench of the synchronous FIFO whose stimulus is chosen by its own coverage model. The model lists every number of words inside together with the four combinations of offering and taking a word, and the testbench always goes to a combination that has not been seen yet. The scoreboard of OSVVM keeps the expected words.

| File in `tb/osvvm-coverage/` | What it holds |
| --- | --- |
| `steered_bench.vhd` | the two coverage models, the scoreboard, and the process that steers toward the gaps |
| `gaps_demo.vhd` | how many draws it takes to see 64 values, drawn blindly and aimed at the gaps |
| `tags_demo.vhd` | a scoreboard with tags, for replies that come back in another order |

The FIFO comes from the lab of the synchronous FIFO. The runner fetches OSVVM 2026.09 from GitHub and compiles it, as in the lab `osvvm-foundations`.

The four faulty versions of the FIFO have to be caught. The one that fails after 32 cycles without a pause is caught only because of the second coverage model, and with the generic `LONG_RUNS` set to false it passes.
