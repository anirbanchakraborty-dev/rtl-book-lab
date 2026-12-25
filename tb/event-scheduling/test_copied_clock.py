import cocotb
from cocotb.clock import Clock
from cocotb.triggers import FallingEdge

# How many edges a number needs from d to q in each language.
EDGES = {"Icarus Verilog": 2, "Verilator": 2}


@cocotb.test()
async def the_language_decides_how_many_edges_a_number_needs(dut):
    edges = EDGES.get(cocotb.SIM_NAME, 1)
    dut.d.value = 0
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start(start_high=False))
    await FallingEdge(dut.clk)
    sent = []
    for number in range(1, 21):
        dut.d.value = number
        sent.append(number)
        await FallingEdge(dut.clk)
        if len(sent) < edges:
            continue
        q = int(dut.q.value)
        dut._log.info("edge %d: d is %d and q is %d", number, number, q)
        assert q == sent[-edges], f"edge {number}: q is {q}, expected {sent[-edges]}"
