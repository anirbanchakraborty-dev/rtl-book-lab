# Connecting Classes to Wires

Classes that send, receive and observe words on any link, because each object holds a virtual interface. The designs are `fifo` from the lab `synchronous-fifo` and `skid_buffer` from the lab `valid-ready-handshakes`, connected in a row.

| File in `tb/virtual-interfaces/` | What it holds |
| --- | --- |
| `link_if.sv` | the interface: a word, its handshake, and a clocking block that observes them |
| `link_parts.sv` | a package with the classes `sender`, `receiver`, `watcher` and `comparer` |
| `variable_tb.sv` | one virtual interface that names two links in turn, without a design |
| `chain_tb.sv` | the FIFO and the skid buffer between three links, each block checked for itself |

```bash
uv run tools/run.py virtual-interfaces
```
