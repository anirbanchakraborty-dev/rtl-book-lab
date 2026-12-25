# Classes, Objects and Inheritance

One multiplication as an object, and a testbench that takes any kind of multiplication. The design is `serial_multiplier` from the lab `multiply-divide`.

| File in `tb/classes-and-objects/` | What it holds |
| --- | --- |
| `multiplications.sv` | the class `multiplication` and the class `slow_multiplication` that extends it |
| `virtual_forgotten.sv` | the same package without the word `virtual` in front of `patience()` |
| `handles_tb.sv` | handles, copies and `$cast`, without a design |
| `classes_tb.sv` | the multiplier tested with objects of both classes |

```bash
uv run tools/run.py classes-and-objects
```

`classes_tb` has to report an error on two faulty designs and on the package without `virtual`. It finds the last one only because it counts how long products were left waiting.
