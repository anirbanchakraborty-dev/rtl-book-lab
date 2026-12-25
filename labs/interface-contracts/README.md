# Interface Contracts

Two blocks in a row, a joint that merges two streams and a counter that counts the ones of each word, and the rules that each side of a connection promises to the other. Each block is proved alone. What one block assumes about its neighbour is what the neighbour has to prove.

| Design | What it does | The planted faults |
| --- | --- | --- |
| `merge_two` | joins two streams, the first input before the second, and never exchanges a word that waits | `offer_exchanged`, in which a word of the first input takes the place of a waiting one |
| `ones_in_place` | counts the ones of a word, one bit per clock, while the word stays with its source | `slow_counter`, which rests for one clock after each count and so breaks a promise about time |
| `merged_ones` | the joint and the counter, connected | the joint with `offer_exchanged` |

```bash
uv run tools/run.py interface-contracts
uv run tools/run.py interface-contracts --stage proof
```

The rules of a connection are in `formal/interface-contracts/stream_contract.sv` and `stream_contract.vhd`. The same file is used on both sides. On the side of the source it asserts the rules of the offer and assumes that the receiver takes a word in time, and on the side of the receiver it does the opposite.

The files `offer_exchanged_whole.sby` and `too_trusting.sby` pass on purpose. The first shows a fault that the outer contracts can't see, and the second shows an assumption that no neighbour has proved.
