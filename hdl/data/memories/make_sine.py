"""Print the 256 heights of one turn of a sine wave, one hexadecimal byte to a line."""

import math

for angle in range(256):
    print(f"{round(127.5 + 127.5 * math.sin(2 * math.pi * angle / 256)):02x}")
