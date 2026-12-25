# Interfaces, Modports and Record Views

The lab builds the skid buffer of the chapter *Valid-Ready Handshakes* again, this time with the three signals of a handshake bundled into one port. SystemVerilog bundles them in an interface with modports, and VHDL in a record with a mode view.

| Design | What it does |
| --- | --- |
| `stream_if`, `stream_pkg` | the bundle of `valid`, `ready` and `data`, and the directions of these signals at the source and at the sink |
| `skid_stage` | a skid buffer whose two handshakes are two bundled ports |
| `word_counter` | counts the words that cross a link, and only reads its signals |
| `skid_chain` | a row of skid buffers joined by an array of links, with a counter on the last link |

```bash
uv run tools/run.py interfaces-and-views
```

The tests send words through the chain at full speed, with random pauses on both sides, and into a chain whose sink has stopped. The lab proves that the SystemVerilog and the VHDL chain behave alike, for three stages of 8 bits and for one stage of 1 bit.

Mode views are new in VHDL-2019, so `lab.toml` sets `vhdl_standard = "2019"`. Icarus Verilog does not accept an interface as a port, so SystemVerilog is simulated in Verilator alone. Yosys does not read this use of interfaces either, and the runner lets sv2v translate the files to Verilog first.
