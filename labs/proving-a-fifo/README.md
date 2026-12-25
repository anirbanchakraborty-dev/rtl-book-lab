# Proving a FIFO

One set of rules, written only about the ports, is proved for the three FIFOs of the lab `synchronous-fifo`, in both languages and for all time.

| Design | What it is | Fault that the lab plants |
| --- | --- | --- |
| `fifo` | compares two pointers | writes into the memory even when it is full |
| `fifo_count` | counts its words | stores the words under other addresses |
| `fifo_ram` | reads its memory at the clock edge | leaves a gap after every word |

```bash
uv run tools/run.py proving-a-fifo
uv run tools/run.py proving-a-fifo --stage proof
```

The rules are in `formal/proving-a-fifo/fifo_rules.sv` and `fifo_rules.vhd`. The files `fifo_proof.sv` and `fifo_proof.vhd` connect them to one of the three designs, and `DESIGN` says which one. The offers at the output are checked by the contract of the lab `interface-contracts`.

The proofs use four words of eight bits. Only `eight_words.sby` proves the first FIFO with eight words. In `nobody_chosen.sby` no word is ever followed, and the cover shows it.
