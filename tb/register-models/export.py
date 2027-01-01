"""Print the description of a register block as a C header or as a table in Markdown.

python3 tb/register-models/export.py tb/register-models/timer.toml c
python3 tb/register-models/export.py tb/register-models/timer.toml table
"""

import sys
import tomllib


# listing:header
def header(block):
    """One line with the address of each register, and one with the mask of each field."""
    for register in block["register"]:
        name = f"{block['name']}_{register['name']}".upper()
        yield f"#define {name} 0x{register['address']:02x}u"
        for field in register["fields"]:
            high, low = field["bits"]
            mask = (1 << (high + 1)) - (1 << low)
            yield f"#define {name}_{field['name'].upper()} 0x{mask:08x}u"
# end:header


def table(block):
    yield "| Address | Register | Field | Bits | Access | After reset |"
    yield "| --- | --- | --- | --- | --- | --- |"
    for register in block["register"]:
        for field in register["fields"]:
            high, low = field["bits"]
            bits = f"{high}:{low}" if high != low else f"{low}"
            cells = [f"{register['address']:02x}", register["name"], field["name"], bits, field["access"]]
            yield "| " + " | ".join([*cells, f"{field['reset']:x}"]) + " |"


if __name__ == "__main__":
    path, kind = sys.argv[1:]
    with open(path, "rb") as file:
        description = tomllib.load(file)
    print("\n".join({"c": header, "table": table}[kind](description)))
