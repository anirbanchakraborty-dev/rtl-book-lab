# Queues, Dynamic and Associative Arrays

Three containers that change their size while the simulation runs, and a reference model of a FIFO built from one of them. The design is `fifo` from the lab `synchronous-fifo`.

| File in `tb/queues-and-arrays/` | What it holds |
| --- | --- |
| `containers_tb.sv` | a queue, a dynamic array, an associative array and three searches, without a design |
| `fifo_tb.sv` | the FIFO checked against a queue in every clock |

```bash
uv run tools/run.py queues-and-arrays
```

`fifo_tb` has to report an error on three faulty designs. At the end it also requires that every number of waiting words from 0 to 8 was seen.
