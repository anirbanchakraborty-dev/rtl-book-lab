#!/usr/bin/env python3
"""Draw part of a recorded simulation as an SVG figure.

    uv run tools/waves.py <recording> --signals clk,rst,en,count \
        --until 170 --title "What the figure shows" > figure.svg

The recording is a VCD, FST or GHW file, such as WAVES=1 tools/run.py leaves in
build/. Times are in nanoseconds.
"""

import argparse
import sys
from html import escape
from pathlib import Path

import pywellen

LEFT, RIGHT, WIDTH = 84, 12, 720
ROW, HIGH, TOP = 40, 22, 14
NANOSECONDS = {"fs": 1e-6, "ps": 1e-3, "ns": 1.0, "us": 1e3, "ms": 1e6, "s": 1e9}


def text_of(value, bits):
    """A bus value as a decimal number, or x while any of its bits is unknown."""
    if isinstance(value, int):
        return str(value)
    digits = str(value).lower()
    if set(digits) <= {"0", "1"}:
        return digits if bits == 1 else str(int(digits, 2))
    return "x"


def spans(signal, bits, scale, until):
    """The signal as (start, end, text), one entry for each value it held."""
    steps = {}
    for time, value in signal:
        steps[time * scale] = text_of(value, bits)  # the last value at one time wins
    out = []
    for time in sorted(steps):
        if time >= until:
            break
        if out and out[-1][1] == steps[time]:
            continue
        out.append((time, steps[time]))
    ends = [time for time, _ in out[1:]] + [until]
    return [(start, end, text) for (start, text), end in zip(out, ends)]


def draw(names, tracks, until, title):
    height = TOP + ROW * len(names) + 26
    unit = (WIDTH - LEFT - RIGHT) / until

    def x(time):
        return round(LEFT + time * unit, 1)

    lines = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {WIDTH} {height}" width="{WIDTH}" height="{height}">',
        f"<title>{escape(title)}</title>",
    ]
    rises = [start for start, _, text in tracks[0][1] if text == "1" and start > 0] if names[0] == "clk" else []
    bottom = TOP + ROW * len(names) - 6
    for time in rises:
        lines.append(
            f'<line x1="{x(time)}" y1="{TOP - 6}" x2="{x(time)}" y2="{bottom}" '
            'stroke="var(--text-3,#5a5448)" stroke-width="0.75" stroke-dasharray="2 4"/>'
        )
    for row, (name, (bits, track)) in enumerate(zip(names, tracks)):
        top = TOP + row * ROW
        low = top + HIGH
        lines.append(
            f'<text x="{LEFT - 12}" y="{top + 16}" font-family="IBM Plex Mono, monospace" '
            f'font-size="13" text-anchor="end" fill="currentColor">{escape(name)}</text>'
        )
        if bits == 1 and all(text != "x" for _, _, text in track):
            points = []
            for start, end, text in track:
                y = top if text == "1" else low
                points += [f"{x(start)},{y}", f"{x(end)},{y}"]
            lines.append(
                f'<polyline points="{" ".join(points)}" fill="none" stroke="currentColor" stroke-width="1.5"/>'
            )
            continue
        for start, end, text in track:
            unknown = text == "x"
            colour = "var(--red,#a1211f)" if unknown else "currentColor"
            lines.append(
                f'<rect x="{x(start)}" y="{top}" width="{round(x(end) - x(start), 1)}" height="{HIGH}" '
                f'fill="var(--bg-2,#f3eee3)" stroke="{colour}" stroke-width="1.5"/>'
            )
            lines.append(
                f'<text x="{round((x(start) + x(end)) / 2, 1)}" y="{top + 16}" font-family="IBM Plex Mono, monospace" '
                f'font-size="13" text-anchor="middle" fill="{colour}">{text}</text>'
            )
    for time in (0, until):
        anchor = "start" if time == 0 else "end"
        lines.append(
            f'<text x="{x(time)}" y="{height - 8}" font-size="11" text-anchor="{anchor}" '
            f'fill="var(--text-3,#5a5448)">{time:g} ns</text>'
        )
    return "\n".join([*lines, "</svg>"])


def main():
    parser = argparse.ArgumentParser(description="Draw part of a recorded simulation as an SVG figure.")
    parser.add_argument("recording")
    parser.add_argument("--signals", required=True, help="names separated by commas, top row first")
    parser.add_argument("--until", type=float, required=True, help="where the figure ends, in ns")
    parser.add_argument("--title", required=True)
    options = parser.parse_args()

    if not Path(options.recording).is_file():
        print(f"no recording at {options.recording}; run the lab with WAVES=1 to make one", file=sys.stderr)
        return 2
    waveform = pywellen.Waveform(options.recording)
    scale = waveform.timescale.factor * NANOSECONDS[str(waveform.timescale.unit)]
    recorded = {}
    for variable in waveform.all_vars():
        short = variable.name.split("[")[0].strip().lower()
        recorded.setdefault(short, variable)

    names = options.signals.split(",")
    missing = [name for name in names if name not in recorded]
    if missing:
        print(f"not in the recording: {', '.join(missing)}; it has {', '.join(sorted(recorded))}", file=sys.stderr)
        return 2
    tracks = []
    for name in names:
        bits = recorded[name].size or 1
        tracks.append((bits, spans(recorded[name].signal, bits, scale, options.until)))
    print(draw(names, tracks, options.until, options.title))
    return 0


if __name__ == "__main__":
    sys.exit(main())
