# Several Agents at Once

A round-robin arbiter with four inputs gets one agent for each input and one for its output. A virtual sequence starts ordinary sequences at the four input agents, one after the other, in rounds that begin together, or all at the same time.

| File in `tb/uvm-virtual-sequences/` | What it holds |
| --- | --- |
| `tagged_if.sv` | the output link, which carries the number of the input beside the word |
| `turns_if.sv` | the four pairs of valid and ready, for the check of the turns |
| `arbiter_parts.sv` | the receiver at the output, its items and the virtual sequencer |
| `arbiter_checks.sv` | a scoreboard with one queue for each input, and the check that nobody waits too long |
| `arbiter_plans.sv` | the virtual sequences |
| `arbiter_envs.sv` | the environment with an array of agents |
| `arbiter_tests.sv` | `apart_test`, `meeting_test` and `crowd_test` |
| `arbiter_tb.sv` | the arbiter, its links and the start of the test |
| `together.vhd` | the same idea in VHDL, with a director and four senders |

The arbiter is read from `hdl/sv/arbiters/`, the items and the drivers from `tb/uvm-agents/` and the sequences from `tb/uvm-sequences/`.

Three of the four planted bugs are in the arbiter. One lets the number of the input change while its word waits, one tells every asking input that its word was taken, and one puts the last winner in front of the line again. The fourth is in the plan of `meeting_test`, whose inputs send one after the other instead of together. The scoreboard does not mind this, and only the test's count of the cycles in which all inputs asked reveals it.
