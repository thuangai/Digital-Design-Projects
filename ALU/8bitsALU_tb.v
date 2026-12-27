module alu_tb;

    reg [7:0] a, b;
    reg [2:0] opcode;
    reg [7:0] result;
    reg carry;
    wire zero;
    reg overflow;

    alu test(a, b, opcode, result, carry, zero, overflow);
    task check;
        input [7:0] A, B;
        input [2:0] OP;
        input [7:0] R;
        input C, Z, V;

        begin
            a = A;
            b = B;
            opcode = OP;
            #1;

            if ({result, carry, zero, overflow} === {R, C, Z, V})
                $display("PASS");
            else
                $display("FAIL: A=%0d B=%0d OP=%0d", A, B, OP);
        end
    endtask

    initial begin
    //    a    b   op  result C  Z  O

    // ADD (0)
    check(10,  20,  0,  30,  0, 0, 0);
    check(0,    0,  0,   0,  0, 1, 0);
    check(127,  1,  0, 128,  0, 0, 1);
    check(255,  1,  0,   0,  1, 1, 0);
    check(128,128,  0,   0,  1, 1, 1);
    check(255,255,  0, 254,  1, 0, 0);
    check(128,255,  0, 127,  1, 0, 1);

    // SUB (1)
    check(5,    5,  1,   0,  1, 1, 0);
    check(10,   3,  1,   7,  1, 0, 0);
    check(3,    5,  1, 254,  0, 0, 0);
    check(128,  1,  1, 127,  1, 0, 1);
    check(127,255,  1, 128,  0, 0, 1);
    check(0,    1,  1, 255,  0, 0, 0);
    check(129,  1,  1, 128,  1, 0, 0);
    check(0,    0,  1,   0,  1, 1, 0);

    // AND (2)
    check(170, 85,  2,   0,  0, 1, 0);
    check(170,204,  2, 136,  0, 0, 0);

    // OR (3)
    check(170, 85,  3, 255,  0, 0, 0);
    check(0,    0,  3,   0,  0, 1, 0);

    // XOR (4)
    check(170,204,  4, 102,  0, 0, 0);
    check(42,  42,  4,   0,  0, 1, 0);

    // NOT (5)
    check(0,    0,  5, 255,  0, 0, 0);
    check(255, 12,  5,   0,  0, 1, 0);
    check(170,  0,  5,  85,  0, 0, 0);

    // SLL (6)
    check(64,   1,  6, 128,  0, 0, 0);
    check(128,  1,  6,   0,  1, 1, 0);
    check(129,  1,  6,   2,  1, 0, 0);

    // SRL (7)
    check(128,  1,  7,  64,  0, 0, 0);
    check(1,    1,  7,   0,  1, 1, 0);
    check(255,  1,  7, 127,  1, 0, 0);
       
        $finish;
    end

endmodule