"""Solve a PSS scenario and write the actions it chose as JSON.

usage: scenario.py <pss file> <seed> <json file>
"""

import asyncio
import json
import sys

from zuspec.dataclasses.rt.scenario_runner import ScenarioRunner
from zuspec.fe.pss import load_pss_files


class Record:
    def __init__(self):
        self.steps = []

    def action_solved(self, action):
        if hasattr(action, "en"):
            self.steps.append([type(action).__name__, int(action.en), int(action.cycles)])

    def __getattr__(self, name):
        # Every other tracer call is ignored.
        return lambda *args, **kwargs: None


source, seed, out = sys.argv[1], int(sys.argv[2]), sys.argv[3]
model = load_pss_files([source])
record = Record()
runner = ScenarioRunner(model["pss_top"](), seed=seed, tracer=record)
asyncio.run(runner.run(model["pss_top::run_a"]))
with open(out, "w") as f:
    json.dump(record.steps, f)
for step in record.steps:
    print(*step)
