# Types, Records and Packages

A small network device that answers a ping. The first eight bytes of the message form its header, and the header has five fields. Two packages, one in each language, hold the types of these fields and the functions that work on them, and every design file uses the package.

- `icmp` is the package. It names the kinds of message, gives the header its fields, and builds the answer to a request, with the checksum brought up to date.
- `header_unpacker` collects eight bytes and gives them as one header.
- `header_packer` takes one header and sends its eight bytes.
- `icmp_host` joins the two. It answers an echo request with an echo reply, keeps the sequence number of the last request, and keeps the gateway address of a redirect message. It works on the header alone, so a message is exactly eight bytes here and the bytes of data stay outside.

The tests build every message from the layout in RFC 792 and never from the package, because a mistake in the package would then stand on both sides of the comparison. The proof in `formal/types-and-packages/` shows for every header and every sum of the data that the answer to a valid request is a valid message.

The planted fault puts the identifier and the sequence number in the wrong order in the package. The answer still comes out right, and only the number that the design keeps is wrong. A second fault loses a carry in the checksum, and the proof finds it.

Run everything with:

```bash
uv run tools/run.py types-and-packages
```

To look at the fields of the header in Surfer, record the waves first. NVC and GHDL record each field of a record on its own, whereas Icarus and Verilator record the header as one number of 64 bits:

```bash
WAVES=1 uv run tools/run.py types-and-packages --stage sim
surfer build/types-and-packages/icmp_host/sim-nvc/icmp_host.fst
```
