"""The scenarios of uart.pss and echo.pss, run by pssc's engine on the UART in the simulator."""

import os
import subprocess
import sys
from pathlib import Path

import cocotb
from loop_bench import start, transfer

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent.parent / "tools"))
from pssc import pssc  # noqa: E402


# listing:serve
async def run_scenario(dut, name, seed):
    """Start pssc's engine on one scenario and carry out every access it asks for."""
    asks, engine_asks = os.pipe()
    engine_answers, answers = os.pipe()
    command = [pssc(), "run", "--root", name, "--seed", str(seed), "--platform", "py:engine_bus:Bus"]
    # cocotb's PYTHON settings belong to another version of Python, so the engine must not see them.
    settings = {key: value for key, value in os.environ.items() if not key.startswith("PYTHON")}
    settings |= {"PSS_ASKS": str(engine_asks), "PSS_ANSWERS": str(engine_answers)}
    engine = subprocess.Popen(
        [*command, "uart.pss", "echo.pss", "address_map.pss"],
        cwd=HERE,
        env=settings,
        pass_fds=(engine_asks, engine_answers),
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
    )
    os.close(engine_asks)
    os.close(engine_answers)
    accesses = []
    try:
        with os.fdopen(asks) as questions, os.fdopen(answers, "w") as replies:
            for line in questions:
                kind, address, data = line.split()
                accesses.append(line.strip())
                assert len(accesses) < 20_000, "the scenario still waits for a byte"
                answer = await transfer(dut, kind == "write", int(address, 16), int(data, 16))
                print(f"{answer:x}", file=replies, flush=True)
    except BaseException:
        engine.kill()
        raise
    finally:
        text = engine.communicate()[0]
    return engine.returncode, text, accesses
# end:serve


# listing:test
@cocotb.test()
@cocotb.parametrize(name=["conversation", "echo"])
async def scenario_test(dut, name):
    await start(dut)
    status, text, accesses = await run_scenario(dut, f"pss_top::{name}", cocotb.RANDOM_SEED)
    writes = [access for access in accesses if access.startswith("write")]
    dut._log.info("%d writes and %d reads", len(writes), len(accesses) - len(writes))
    dut._log.info("the first writes: %s", ", ".join(writes[:3]))
    assert status == 0, text
# end:test
