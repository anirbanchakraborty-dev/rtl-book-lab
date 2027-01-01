"""A register model built from a description, and four tests that need nothing else."""

import tomllib

import cocotb

ALL_ONES = 0xFFFFFFFF


# listing:access
AFTER_WRITE = {
    "RW": lambda old, written: written,
    "RO": lambda old, written: old,
    "W1C": lambda old, written: old & ~written,
}
# end:access


# listing:field
class Field:
    def __init__(self, entry):
        self.name, self.access, self.signal = entry["name"], entry["access"], entry.get("signal")
        high, self.low = entry["bits"]
        self.mask = (1 << (high - self.low + 1)) - 1
        self.reset = entry["reset"]

    def of(self, word):
        """The part of a register's word that belongs to this field."""
        return word >> self.low & self.mask
# end:field


# listing:register
class Register:
    """One register, and the value it should hold now."""

    def __init__(self, entry):
        self.name, self.address = entry["name"], entry["address"]
        self.changes = entry.get("changes", False)
        self.fields = [Field(field) for field in entry["fields"]]
        self.writable = any(field.access != "RO" for field in self.fields)
        self.reset = sum(field.reset << field.low for field in self.fields)
        self.value = self.reset

    def after_write(self, data):
        """What the register should hold after `data` is written to it."""
        value = 0
        for field in self.fields:
            new = AFTER_WRITE[field.access](field.of(self.value), field.of(data))
            value |= (new & field.mask) << field.low
        return value
# end:register


# listing:block
class RegisterBlock:
    """Every register of a design, reached over `bus` or directly in `design`."""

    def __init__(self, path, bus, design):
        with open(path, "rb") as file:
            self.registers = [Register(entry) for entry in tomllib.load(file)["register"]]
        self.bus, self.design = bus, design
        self.checks, self.faults = 0, []
        self.can_poke = cocotb.SIM_NAME != "GHDL"  # GHDL keeps a poked value too long

    def check(self, what, found, expected):
        self.checks += 1
        if found != expected:
            self.faults.append(f"{what} is {found:x}, expected {expected:x}")

    async def write(self, register, data):
        error = await self.bus.write(register.address, data)
        self.check(f"error of a write to {register.name}", error, not register.writable)
        register.value = register.after_write(data)

    async def read(self, register, when):
        value, error = await self.bus.read(register.address)
        self.check(f"error of a read from {register.name}", error, False)
        self.check(f"{register.name} {when}", value, register.value)
# end:block

    # listing:direct
    def signal(self, field):
        """The signal inside the design that keeps this field."""
        handle = self.design
        for name in field.signal.split("."):
            handle = getattr(handle, name)
        return handle

    async def peek(self, register, field, when):
        """Look at the field inside the design, without the bus."""
        await self.bus.settle()
        found = int(self.signal(field).value)
        self.check(f"{register.name}.{field.name} inside {when}", found, field.of(register.value))

    async def poke(self, register, field, value):
        """Put a value into the field inside the design, without the bus."""
        await self.bus.settle()
        self.signal(field).value = value
        register.value &= ~(field.mask << field.low)
        register.value |= value << field.low
    # end:direct


# listing:resets
async def check_resets(block):
    """Every register holds its reset value."""
    for register in block.registers:
        await block.read(register, "after the reset")
# end:resets


# listing:bits
async def check_bits(block):
    """Every bit takes a one and a zero, or keeps its value, as its access type says."""
    for register in block.registers:
        if register.changes:
            continue
        for bit in range(32):
            for data in (1 << bit, ALL_ONES ^ 1 << bit):
                await block.write(register, data)
                await block.read(register, f"after a write of {data:08x}")
        await block.write(register, register.reset)
# end:bits


# listing:neighbors
async def check_neighbors(block):
    """A write to one register changes no other one."""
    for register in block.registers:
        for data in (0x00000000, 0xA5A5A5A4):
            await block.write(register, data)
            for other in block.registers:
                if not other.changes:
                    await block.read(other, f"after {data:08x} was written to {register.name}")
# end:neighbors


# listing:inside
async def check_inside(block):
    """The bus and a direct look into the design agree on every field."""
    for register in block.registers:
        for field in register.fields:
            if field.signal is None:
                continue
            for value in (field.mask, 0, 0x1234 & field.mask):
                await block.write(register, value << field.low)
                await block.peek(register, field, f"after a write of {value:x}")
                if not block.can_poke:
                    continue
                await block.poke(register, field, field.mask ^ value)
                await block.read(register, f"after {field.name} was set directly")
                await block.write(register, ALL_ONES)
                await block.read(register, "after a write of ones")
            await block.write(register, register.reset)
# end:inside
