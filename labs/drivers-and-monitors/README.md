# Drivers, Monitors and Transactions

The stream arbiter of the [arbiters lab](../arbiters/README.md), tested in words instead of signals. A driver takes words from a queue and puts them on the signals of an input. A monitor watches one stream, checks the rules of the handshake on every clock, and puts each word that has moved into a queue. The same driver and the same monitor then test the skid buffer of the [handshakes lab](../valid-ready-handshakes/README.md).

| File in `tb/drivers-and-monitors/` | What it holds |
| --- | --- |
| `stream.py` | the word, the ports, the two drivers and the monitor |
| `test_stream_arbiter.py` | three words at fixed times, random traffic, and a driver that breaks a rule on purpose |
| `test_skid_buffer.py` | random traffic through the skid buffer |

```bash
uv run tools/run.py drivers-and-monitors
```

There are four faulty versions of the arbiter in each language. Two of them break a rule of the handshake, and the monitor of the output reports it. The other two keep all the rules but lose or repeat words, which shows only when the words that arrived are compared with the words that were sent.
