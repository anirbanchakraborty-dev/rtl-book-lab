# Crossing Clock Domains

A value that comes from another clock can change at any moment, even at the clock edge that stores it. The lab holds four designs in SystemVerilog and VHDL that take a value from one clock to another.

| Design | What it does |
| --- | --- |
| `synchronizer` | takes one bit into the domain of `clk` through two or more registers |
| `bitwise_crossing` | sends every bit of a word through its own synchronizer, which is wrong for a word whose bits change together |
| `pulse_crossing` | turns each pulse into a change of level, and the change back into a pulse on the other side |
| `word_crossing` | keeps a word still while a request and an answer cross, with a valid/ready handshake on both sides |

The synchronizer is built with two registers and with three, and `word_crossing` for 8 bits with two registers and for 4 bits with three. A simulator has no metastability, so the tests check only what the designs do with clean zeros and ones. They send 100 pulses and many words from a fast clock to a slow one and back, and they count the clocks that a word needs. The tests of `bitwise_crossing` show that a word arrives whole when all bits change at once, and that a word nobody sent appears when a clock edge falls between two bits.

Three designs have a planted fault, the same in both languages. The faulty `synchronizer` gives out its first register. The faulty `pulse_crossing` sends the pulse itself, so a slow clock misses it. The faulty `word_crossing` stores a new word in every clock, even while the last one is on its way. `bitwise_crossing` has no planted fault, because the design itself is the bad example.

`formal/clock-domain-crossing/words.sby` proves for words of 2 bits that no word is lost, repeated or changed, for any two clocks. It doesn't prove that a word arrives in the end, since a clock may stop, and the tests check that part. It assumes that both resets are held until both clocks have ticked, and that neither comes back later. `bug_is_found.sby` tries the same proof with the faulty design and has to find a case that breaks it.

```bash
WAVES=1 uv run tools/run.py clock-domain-crossing --stage sim
surfer build/clock-domain-crossing/word_crossing-WIDTH8-STAGES2/sim-icarus/word_crossing.fst
```
