# An Arithmetic Logic Unit

`alu8_separate` and `alu8` are two 8-bit arithmetic logic units with the same ports and the same behaviour. A 4-bit code chooses one of ten operations: add, subtract, AND, OR, XOR, three shifts and two comparisons. Both report whether the result is zero or negative, and an addition or a subtraction also reports its carry and its signed overflow. A code that names no operation gives 0. `alu8_separate` writes each operation on its own, and `alu8` uses one adder for the sum, the difference and both comparisons.

One test serves both units. It first tries 2,000 random inputs, which finds most mistakes at once, and then all 1,048,576 combinations of the code and the two numbers.

```bash
uv run tools/run.py alu
```

The lab takes about two and a half minutes on an Apple M5 Pro, because the full test is run in four simulators for each unit and again for each planted fault.

The faulty `alu8_separate` uses all eight bits of `b` as the distance of a left shift instead of the lowest three. The first faulty `alu8` takes the lowest bit of the code as its subtract signal. This is right for the subtraction and for the unsigned comparison, but the code of the signed comparison ends in 0, so the unit adds there. The second negates `b` in eight bits before the adder instead of using the carry in, so the carry is wrong when `b` is 0 and the overflow is wrong when `b` is -128.
