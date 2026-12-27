# 8-bit ALU in Verilog

A combinational arithmetic logic unit with eight operations and three status flags. The module takes two 8-bit operands (`a` and `b`) and a 3-bit `opcode`. It produces an 8-bit `result`, `carry`, `zero`, and `overflow` without a clock or reset.

## Operations

| Opcode | Operation | Result | Carry |
|:------:|-----------|--------|-------|
| `000` | ADD | Low 8 bits of `a + b` | Carry out of bit 7 |
| `001` | SUB | Low 8 bits of `a - b` | 1 if unsigned `a >= b` (no borrow) |
| `010` | AND | Bitwise AND of a and b | 0 |
| `011` | OR | Bitwise OR of a and b | 0 |
| `100` | XOR | Bitwise XOR of a and b | 0 |
| `101` | NOT | Invert every bit of a | 0 |
| `110` | SLL | Shift a left by one, filling with 0 | Original `a[7]` |
| `111` | SRL | Shift a right by one, filling with 0 | Original `a[0]` |

NOT and both shifts ignore operand `b`. The **zero** flag is 1 whenever the result is zero. **Overflow** is 1 when the signed sum or difference falls outside the 8-bit two’s complement range of −128 to 127. All other operations clear overflow.

## Flag examples

| Operation | 8-bit result | Carry | Zero | Overflow | Explanation |
|-----------|:------------:|:-----:|:----:|:--------:|-------------|
| 127 + 1 | `0x80` | 0 | 0 | 1 | The signed sum exceeds 127. |
| 255 + 1 | `0x00` | 1 | 1 | 0 | The unsigned sum is 256. The same inputs represent −1 and 1 when signed. |
| 5 − 5 | `0x00` | 1 | 1 | 0 | Equal operands give zero without a borrow. |
| 3 − 5 | `0xFE` | 0 | 0 | 0 | Unsigned subtraction needs a borrow. The signed result is −2. |

## Simulation

Run these commands from the project directory with Icarus Verilog installed. The `-g2012` option enables SystemVerilog, and `-s` selects the testbench for the ALU in `8bitsALU.v`.

### Directed tests

`8bitsALU_tb.v` checks 30 cases against fixed expected results and flags. A successful run prints 30 lines of `PASS`.

```sh
iverilog -g2012 -s alu_tb -o sim 8bitsALU.v 8bitsALU_tb.v
vvp sim
```

### Exhaustive tests

`alu_tests.v` checks every binary input combination across all eight opcodes (8 × 256 × 256 = 524,288). It compares the result and all flags with a reference calculation. For signed overflow, it uses wider arithmetic and checks whether the answer fits in eight signed bits.

```sh
iverilog -g2012 -s alu_tests -o sim 8bitsALU.v alu_tests.v
vvp sim +all
```

A successful run prints `PASS: 524288 tests`. Omit `+all` to see selected examples with both signed and unsigned results.
