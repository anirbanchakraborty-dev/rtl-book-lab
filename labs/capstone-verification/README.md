# Capstone: Closing Verification

This lab takes the UART peripheral of the last lab through a verification plan. Random traffic runs on the bus and on the line at the same time, coverage counts which situations of the plan have been reached, and two directed tests go where random traffic seldom comes. The last test compares the plan with what was reached, and fails if a situation is missing without a waiver. Two proofs cover the registers and the receive queue.

| File | What it holds |
| --- | --- |
| `tb/capstone-verification/plan.toml` | The items of the plan, the places that check them, their bins, and the waiver |
| `tb/capstone-verification/uart_coverage.py` | The coverpoints and the component that samples them |
| `tb/capstone-verification/careful.py` | The scoreboard for reads and arrivals that come close together |
| `tb/capstone-verification/test_capstone.py` | The random test, the two directed tests, and the check of the plan |
| `formal/capstone-verification/port_proof.sv` | Six rules for the registers, for every sequence of transfers |
| `formal/capstone-verification/*.sby` | The proof of the registers, the same proof on a faulty design, and the proof of the queue |

The design, the two agents and the base class of the tests are those of `capstone-build`. The coverpoints come from `tb/functional-coverage/bins.py`, and the rules of the queue from `formal/proving-a-fifo`.

The four planted bugs of the last lab are caught again, with a fifth one: a byte that arrives in the same cycle as a read isn't stored, and nobody is told. A sixth bug sits in the registers and is found by the proof alone, because it needs a loss in the same cycle as the write that clears the sign of a loss.
