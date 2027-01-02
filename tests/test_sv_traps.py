"""Three mistakes in SystemVerilog that every tool accepts and no run reports."""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

CAST = re.compile(r"\b\d+'\(((?:[^()]|\((?:[^()]|\([^()]*\))*\))*)\)")
DATA = re.compile(r'\b\w*(?:data|word|value|result|answer|crc|product|sum)\s*!=(?!=)')
REPORT = re.compile(r'\$error|\$fatal|`uvm_error|`uvm_fatal')

# These compare numbers that come from a C function, which has no unknown value.
TWO_STATES = {'tb/reference-models-in-c/crossing_tb.sv'}


def sources(*tops):
    for top in tops:
        for path in sorted((ROOT / top).rglob('*.sv')):
            if 'generated' not in path.parts:
                yield path, [line.split('//')[0] for line in path.read_text().splitlines()]


def narrow_products(lines):
    """A product inside a size cast is calculated in the width of its operands, and its upper bits are lost."""
    return [n for n, line in enumerate(lines, 1) for m in CAST.finditer(line) if '*' in m.group(1)]


def silent_comparisons(lines):
    """An unknown value makes != unknown, and an if takes that for false, so the error is never reported."""
    return [n for n, line in enumerate(lines, 1) if DATA.search(line) and REPORT.search(' '.join(lines[n - 1:n + 2]))]


def drives_apb_without_ready(lines):
    text = '\n'.join(lines)
    return bool(re.search(r'penable\s*<?=\s*1', text)) and 'pready' not in text


def test_the_checks_know_the_forms():
    assert narrow_products(["assert (p == 8'(a * b));"]) == [1]
    assert narrow_products(["assert (p == 8'(a) * 8'(b));"]) == []
    assert silent_comparisons(['if (seen.data != due.data)', '  $error("wrong");']) == [1]
    assert silent_comparisons(['if (seen.data !== due.data)', '  $error("wrong");']) == []
    assert silent_comparisons(['if (count != 0)', '  $error("wrong");']) == []
    assert drives_apb_without_ready(['penable <= 1;'])
    assert not drives_apb_without_ready(['penable <= 1;', 'while (!pready) @(posedge clk);'])


def test_no_product_is_cut_by_its_cast():
    found = [f'{p.relative_to(ROOT)}:{n}' for p, lines in sources('hdl', 'formal') for n in narrow_products(lines)]
    assert not found, found


def test_no_unknown_value_passes_a_comparison():
    found = [f'{p.relative_to(ROOT)}:{n}' for p, lines in sources('tb', 'hdl') for n in silent_comparisons(lines)
             if str(p.relative_to(ROOT)) not in TWO_STATES]
    assert not found, found


def test_every_apb_driver_looks_at_ready():
    found = [str(p.relative_to(ROOT)) for p, lines in sources('tb') if drives_apb_without_ready(lines)]
    assert not found, found
