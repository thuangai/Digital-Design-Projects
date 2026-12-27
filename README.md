# Digital Design

I use this repository to practice designing digital circuits in Verilog and verifying their behavior with self-checking testbenches. Each project has its own folder with the design, tests, and simulation instructions.

## Projects

| Project | Design | Verification |
| --- | --- | --- |
| [8-bit ALU](./ALU/) | Combinational logic for eight arithmetic, bitwise, and shift operations | 30 directed tests and all 524,288 input combinations passed |

<!-- Add one row above this comment for each new project. -->

## Run a simulation

With Icarus Verilog installed, run the following commands from the repository root to check the ALU across every combination of its two 8-bit inputs and 3-bit opcode.

```sh
cd ALU
iverilog -g2012 -s alu_tests -o sim 8bitsALU.v alu_tests.v
vvp sim +all
```

A successful run prints `PASS: 524288 tests`. The testbench checks the 8-bit result and the carry, zero, and signed overflow flags for every input combination.

See the [ALU README](./ALU/README.md) for the opcode table, flag examples, and instructions for running the 30 directed tests.
