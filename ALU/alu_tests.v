// Self-checking testbench for an 8-bit combinational ALU.
// iverilog -g2012 -s alu_tests -o sim 8bitsALU.v alu_tests.v
// vvp sim          prints selected examples for all eight operations
// vvp sim +all     checks 8 * 256 * 256 combinations, printing only failures
`timescale 1ns/1ps
module alu_tests;
    reg [7:0] a, b;
    reg [2:0] opcode;
    wire [7:0] result;
    wire carry, zero, overflow;

    // Match this instance to the module and port names in your design.
    alu test (
        .a(a), .b(b), .opcode(opcode), .result(result),
        .carry(carry), .zero(zero), .overflow(overflow)
    );

    integer tests, errors;
    integer op, i, j;
    reg exhaustive;

    // Use wider signed arithmetic to check the overflow flag independently.
    task check_output;
        integer sa, sb, math_result;
        reg [7:0] expected;
        reg exp_c, exp_z, exp_o;
        begin
            sa = $signed({{24{a[7]}}, a});
            sb = $signed({{24{b[7]}}, b});
            math_result = 0;
            exp_c = 0;
            exp_o = 0;
            case (opcode)
                0: begin // ADD
                    math_result = sa + sb;
                    expected = math_result[7:0];
                    exp_c = ({1'b0,a} + {1'b0,b}) > 9'd255;
                end
                1: begin // SUB, carry means no borrow
                    math_result = sa - sb;
                    expected = math_result[7:0];
                    exp_c = (a >= b);
                end
                2: expected = a & b;
                3: expected = a | b;
                4: expected = a ^ b;
                5: expected = ~a;
                6: begin // SLL by one
                    expected = {a[6:0], 1'b0};
                    exp_c = a[7];
                end
                7: begin // SRL by one
                    expected = {1'b0, a[7:1]};
                    exp_c = a[0];
                end
                default: expected = 0;
            endcase
            if (opcode == 0 || opcode == 1)
                exp_o = math_result < -128 || math_result > 127;
            exp_z = (expected == 0);
            tests = tests + 1;

            // Case inequality also catches unknown or undriven output bits.
            if ({result,carry,zero,overflow} !== {expected,exp_c,exp_z,exp_o}) begin
                errors = errors + 1;
                if (errors <= 10 || !exhaustive) begin
                    $display("FAIL opcode=%0d a=%0d b=%0d", opcode, a, b);
                    $display("  expected Result=%0d C=%b Z=%b O=%b", expected, exp_c, exp_z, exp_o);
                    $display("  received Result=%0d C=%b Z=%b O=%b", result, carry, zero, overflow);
                end
            end
        end
    endtask

    // Each call sets the inputs, waits one time unit, then prints and checks.
    task run_case;
        input [2:0] operation;
        input [7:0] value_a, value_b;
        begin
            a = value_a;
            b = value_b;
            opcode = operation;
            #1;
            if (!exhaustive) begin
                $display("\nopcode = %0d, a = %0d, b = %0d", opcode, a, b);
                $display("Result = %0d", result);
                $display("C = %0d", carry);
                $display("Z = %0d", zero);
                $display("O = %0d", overflow);
                $display("Signed result = %0d", $signed(result));
            end
            check_output;
        end
    endtask

    initial begin
        tests = 0;
        errors = 0;
        exhaustive = $test$plusargs("all");
        if (exhaustive) begin
            for (op = 0; op < 8; op = op + 1)
                for (i = 0; i < 256; i = i + 1)
                    for (j = 0; j < 256; j = j + 1)
                        run_case(op[2:0], i[7:0], j[7:0]);
        end else begin
            // run_case(opcode, a, b)   Expected unsigned result and flags C Z O
            $display("ADD");
            run_case(0, 10, 20);     //  30    0 0 0
            run_case(0, 0, 0);       //   0    0 1 0
            run_case(0, 127, 1);     // 128    0 0 1
            run_case(0, 255, 1);     //   0    1 1 0
            run_case(0, 128, 128);   //   0    1 1 1
            run_case(0, 255, 255);   // 254    1 0 0
            run_case(0, 128, 255);   // 127    1 0 1

            $display("\nSUB");
            run_case(1, 5, 5);       //   0    1 1 0
            run_case(1, 10, 3);      //   7    1 0 0
            run_case(1, 3, 5);       // 254    0 0 0   signed -2
            run_case(1, 128, 1);     // 127    1 0 1   -128 - 1
            run_case(1, 127, 255);   // 128    0 0 1    127 - (-1)
            run_case(1, 0, 1);       // 255    0 0 0
            run_case(1, 129, 1);     // 128    1 0 0
            run_case(1, 0, 0);       //   0    1 1 0

            $display("\nAND");
            run_case(2, 170, 85);    //   0    0 1 0
            run_case(2, 170, 204);   // 136    0 0 0

            $display("\nOR");
            run_case(3, 170, 85);    // 255    0 0 0
            run_case(3, 0, 0);       //   0    0 1 0

            $display("\nXOR");
            run_case(4, 170, 204);   // 102    0 0 0
            run_case(4, 42, 42);     //   0    0 1 0

            $display("\nNOT A");
            run_case(5, 0, 0);       // 255    0 0 0
            run_case(5, 255, 12);    //   0    0 1 0
            run_case(5, 170, 0);     //  85    0 0 0

            $display("\nSLL");
            run_case(6, 64, 1);      // 128    0 0 0
            run_case(6, 128, 1);     //   0    1 1 0
            run_case(6, 129, 1);     //   2    1 0 0

            $display("\nSRL");
            run_case(7, 128, 1);     //  64    0 0 0
            run_case(7, 1, 1);       //   0    1 1 0
            run_case(7, 255, 1);     // 127    1 0 0
        end
        if (errors != 0)
            $fatal(1, "FAIL: %0d of %0d tests failed", errors, tests);
        $display("\nPASS: %0d tests", tests);
        $finish;
    end
endmodule
