# Processes, Events and Mailboxes

Parts of a testbench that run at the same time, and the means by which they wait for each other. The design is `fifo` from the lab `synchronous-fifo`.

| File in `tb/threads-and-mailboxes/` | What it holds |
| --- | --- |
| `processes_tb.sv` | the three endings of a fork, a loop that starts processes, an event, a mailbox and a semaphore, without a design |
| `parts_tb.sv` | the FIFO tested by six processes that hand words to each other through three mailboxes |

```bash
uv run tools/run.py threads-and-mailboxes
```

`parts_tb` has to report an error on three faulty designs. One of them, `hdl/bugs/threads-and-mailboxes/stays_full.sv`, stops taking words after it was full, and only the limit of 2000 clocks finds it.
