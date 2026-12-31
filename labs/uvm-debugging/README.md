# Reports, Objections and Tests That Hang

A chain of a FIFO and a skid buffer gets a testbench that explains itself when something goes wrong. A logger prints the traffic only when it is asked to, the environment keeps the run open until the last word is out, and a watch ends a run in which nothing moves and says which side of each link is waiting. A second test checks that the comparer still raises an error for a wrong word.

| File in `tb/uvm-debugging/` | What it holds |
| --- | --- |
| `watchers.sv` | the logger, the watch for standing traffic and the report catcher |
| `patient_envs.sv` | the environment, which asks for more time while words are inside |
| `patient_tests.sv` | `words_test` and `alarm_test` |
| `patient_tb.sv` | the FIFO, the skid buffer, the links and the start of the test |
| `patient.vhd` | the same idea in VHDL, with one signal that all busy processes drive |

The links, the agents, the sequences, the comparers and the coverage come from the labs of the earlier UVM chapters.

One of the six planted faults is in the FIFO, which accepts nothing more after it was full. The other five are in the testbench: a sequence waits for an answer that never comes, a test never drops its objection, a test never raises one, the environment ends the run too early, and a comparer turns its error into a quiet note. The last one is found by `alarm_test` alone.
