"""The rules of tools/taint.py, checked against every possible input of every gate."""

import itertools
import re
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from taint import RULES, add_taint  # noqa: E402

GATES = {
    "$_NOT_": ("A", lambda a: 1 - a),
    "$_AND_": ("AB", lambda a, b: a & b),
    "$_OR_": ("AB", lambda a, b: a | b),
    "$_XOR_": ("AB", lambda a, b: a ^ b),
    "$_MUX_": ("ABS", lambda a, b, s: b if s else a),
}


def work_out(rule, names):
    """Work out a Verilog expression of single bits in Python."""
    text = rule.format(**{name: f"({value})" for name, value in names.items()})
    if "?" in text:
        before, rest = text.split(" ? ", 1)
        first, second = rest.split(" : ", 1)
        if before.startswith("(("):  # the choice stands in parentheses, and more follows
            second, more = second.split(")) | ", 1)
            chosen = f"({first} if {before[1:]} else {second}))"
            text = f"{chosen} | {more}"
        else:
            text = f"{first} if {before} else {second}"
    text = re.sub(r"~\((\d)\)", r"(1 - \1)", text)
    return eval(text)  # noqa: S307  the text holds only digits and operators, from the table RULES


@pytest.mark.parametrize("gate", GATES)
def test_marked_exactly_when_the_secret_can_change_the_output(gate):
    pins, function = GATES[gate]
    for values in itertools.product((0, 1), repeat=len(pins)):
        for marks in itertools.product((0, 1), repeat=len(pins)):
            names = dict(zip(pins, values, strict=True)) | {p + "_t": m for p, m in zip(pins, marks, strict=True)}
            others = itertools.product(*[(0, 1) if mark else (value,) for value, mark in zip(values, marks, strict=True)])
            outputs = {function(*other) for other in others}
            assert work_out(RULES[gate][0], names) == function(*values)
            assert work_out(RULES[gate][1], names) == (len(outputs) == 2), (gate, values, marks)


def test_a_flip_flop_keeps_the_mark_and_a_constant_has_none():
    bits = {"clk": [2], "secret": [3], "q": [4], "low": ["0"]}
    ports = {name: {"direction": "output" if name in ("q", "low") else "input", "bits": b} for name, b in bits.items()}
    cell = {"type": "$_DFF_P_", "connections": {"C": [2], "D": [3], "Q": [4]}}
    text = add_taint("one", {"ports": ports, "cells": {"flop": cell}})
    assert "always @(posedge n2) t4 <= t3;" in text
    assert "assign low_t[0] = 1'b0;" in text
    assert "reg n4, t4;" in text
