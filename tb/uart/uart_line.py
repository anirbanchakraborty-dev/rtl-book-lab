"""The other end of a serial line: it knows the length of a bit in nanoseconds, and no clock."""

from cocotb.triggers import FallingEdge, Timer


# listing:send
async def send_frame(line, byte, bit, stop=1):
    """Put one frame on the line. `bit` is the length of a bit in nanoseconds."""
    for value in (0, *(byte >> n & 1 for n in range(8)), stop):
        line.value = value
        await Timer(round(bit), "ns")
# end:send


# listing:watch
async def watch_line(line, bit, frames):
    """Read frames from the line and append each one to `frames` as (byte, stop bit)."""
    while True:
        await FallingEdge(line)
        await Timer(round(bit * 1.5), "ns")
        byte = 0
        for n in range(8):
            byte |= int(line.value) << n
            await Timer(round(bit), "ns")
        frames.append((byte, int(line.value)))
# end:watch
