"""A test that passes although something it uses has logged an error."""
import cocotb


@cocotb.test()
async def passes_with_an_error_in_the_log(dut):
    cocotb.log.error("this setting has no effect")
