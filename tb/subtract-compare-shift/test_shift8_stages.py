"""shift8_stages shifts eight bits by 0 to 7 places, left or right."""

import cocotb
from cocotb.triggers import Timer


# listing:model
def model(value, amount, right, arithmetic):
    """Shift value; an arithmetic right shift copies the sign bit."""
    if not right:
        return (value << amount) % 256
    if arithmetic and value >= 128:
        value -= 256
    return (value >> amount) % 256
# end:model


# listing:every
@cocotb.test()
async def every_input(dut):
    """Try all 8,192 combinations of value, amount, direction and kind."""
    failures = 0
    first = ""
    for case in range(8192):
        value, amount = case >> 5, (case >> 2) & 7
        right, arithmetic = (case >> 1) & 1, case & 1
        dut.data.value = value
        dut.amount.value = amount
        dut.right.value = right
        dut.arithmetic.value = arithmetic
        await Timer(1, unit="ns")
        got = int(dut.result.value)
        want = model(value, amount, right, arithmetic)
        if got != want:
            failures += 1
            first = first or (
                f"{value:08b} by {amount}, right {right}, "
                f"arithmetic {arithmetic}: got {got:08b}, expected {want:08b}"
            )
    assert not failures, f"{failures} of 8192 inputs failed, first {first}"
# end:every
