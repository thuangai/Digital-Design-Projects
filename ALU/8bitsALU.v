module alu (
    input [7:0] a,
    input [7:0] b,
    input [2:0] opcode,
    output reg [7:0] result,
    output reg carry,
    output zero,
    output reg overflow
);

    // Write your implementation here.
    always @(*) begin
        carry=0;
        overflow=0;
        case (opcode)
            3'b000: begin //add
                {carry,result} = a+b;
                overflow = (a[7]^result[7]) & (b[7]^result[7]);
            end
            3'b001: begin //minus
                result = a-b;
                carry = (a>=b);
                overflow = (a[7]^b[7]) & (a[7]^result[7]);
            end
            3'b010: result= a&b;
            3'b011: result= a|b;
            3'b100: result= a^b;
            3'b101: result= ~a;
            3'b110: {carry,result}= {a,1'b0};
            3'b111: {result,carry}= {1'b0,a};
            default: result =0;
        endcase
    end
    assign zero = (result == 0);
endmodule