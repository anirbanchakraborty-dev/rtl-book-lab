# Controller and Datapath

Three designs in which a state machine gives the orders and other parts do the work. `sender` joins `send_fsm` and `send8` from the two labs before this one and adds a counter of the bits. `gcd_datapath` holds two numbers and can load, swap or subtract them. `gcd` puts a controller beside that datapath and finds the greatest common divisor of two bytes.

The test of `sender` sends a message byte after byte and rebuilds each byte from the wire. The test of `gcd_datapath` gives random orders and keeps its own copy of the two numbers in Python. The test of `gcd` compares each answer with Python's `math.gcd` and prints the number of clocks that nine chosen pairs take.

```bash
uv run tools/run.py controller-and-datapath
```

The planted faults are the same in both languages. The faulty `sender` ends each byte one bit too early. The faulty datapath says that `a` is less than `b` when the two are equal. The faulty `gcd` is built from that datapath, so its controller swaps two equal numbers for ever and never answers.

The machine is worth a look in Surfer.

```bash
WAVES=1 uv run tools/run.py controller-and-datapath --stage sim
surfer build/controller-and-datapath/gcd/sim-icarus/gcd.fst
```

The lab takes about 15 seconds on an Apple M5 Pro.
