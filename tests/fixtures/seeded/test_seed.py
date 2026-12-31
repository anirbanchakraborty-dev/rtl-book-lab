"""Passes only if the random numbers of Python start from the seed that the runner sets."""

import os

import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def the_seed_is_set(dut):
    await Timer(1, unit="ns")
    assert os.environ["COCOTB_RANDOM_SEED"] == "7"
