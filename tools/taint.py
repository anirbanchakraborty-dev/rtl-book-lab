"""Give every wire of a netlist a second wire that says whether a secret can change it.

taint.py NETLIST.json OUTPUT.v

The netlist comes from Yosys, as gates and flip-flops of one bit each. The new module has the name of the old one
with `_taint` at the end, and for each port a second port whose name ends in `_t`.
"""

import json
import sys
from pathlib import Path

# listing:rules
RULES = {
    "$_NOT_": ("~{A}", "{A_t}"),
    "$_AND_": ("{A} & {B}", "{A_t} & {B_t} | {A_t} & {B} | {B_t} & {A}"),
    "$_OR_": ("{A} | {B}", "{A_t} & {B_t} | {A_t} & ~{B} | {B_t} & ~{A}"),
    "$_XOR_": ("{A} ^ {B}", "{A_t} | {B_t}"),
    "$_MUX_": ("{S} ? {B} : {A}", "({S} ? {B_t} : {A_t}) | {S_t} & ({A} ^ {B} | {A_t} | {B_t})"),
}
# end:rules


def wire(bit):
    """The name of a bit, or its value when it is constant."""
    return f"n{bit}" if isinstance(bit, int) else f"1'b{bit}"


def twin(bit):
    """The name of the second wire. A constant never depends on the secret."""
    return f"t{bit}" if isinstance(bit, int) else "1'b0"


def add_taint(name, module):
    """Write the module again, with a second wire beside each wire."""
    ports, body, bits = [], [], set()
    for port, about in module["ports"].items():
        span = f"[{len(about['bits']) - 1}:0] "
        ports += [f"  {about['direction']} {span}{port}", f"  {about['direction']} {span}{port}_t"]
        for i, bit in enumerate(about["bits"]):
            bits.add(bit)
            sides = [(wire(bit), f"{port}[{i}]"), (twin(bit), f"{port}_t[{i}]")]
            if about["direction"] == "output":
                sides = [(outside, inside) for inside, outside in sides]
            body += [f"  assign {left} = {right};" for left, right in sides]
    # listing:cells
    for cell in module["cells"].values():
        pins = {pin: bit[0] for pin, bit in cell["connections"].items()}
        bits.update(pins.values())
        if cell["type"] == "$_DFF_P_":
            clock, d, q = wire(pins["C"]), pins["D"], pins["Q"]
            body += [f"  always @(posedge {clock}) {wire(q)} <= {wire(d)};",
                     f"  always @(posedge {clock}) {twin(q)} <= {twin(d)};"]
            continue
        value, taint = RULES[cell["type"]]
        names = {pin: wire(bit) for pin, bit in pins.items()}
        names |= {pin + "_t": twin(bit) for pin, bit in pins.items()}
        body += [f"  assign {names['Y']} = {value.format(**names)};",
                 f"  assign {names['Y_t']} = {taint.format(**names)};"]
    # end:cells
    clocked = {c["connections"]["Q"][0] for c in module["cells"].values() if c["type"] == "$_DFF_P_"}
    kinds = [f"  {'reg' if bit in clocked else 'wire'} {wire(bit)}, {twin(bit)};"
             for bit in sorted(b for b in bits if isinstance(b, int))]
    return "\n".join([f"module {name}_taint (", ",\n".join(ports), ");", *kinds, *body, "endmodule", ""])


def main():
    modules = json.loads(Path(sys.argv[1]).read_text())["modules"]
    Path(sys.argv[2]).write_text("".join(add_taint(name, module) for name, module in modules.items()))


if __name__ == "__main__":
    main()
