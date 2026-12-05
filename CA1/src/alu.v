module alu (
    input  wire [11:0] a,
    input  wire [11:0] b,
    input  wire [1:0]  op,
    output reg  [11:0] result,
    output wire        ge
);
    localparam OP_ADD  = 2'b00;
    localparam OP_SUB  = 2'b01;
    localparam OP_SHR2 = 2'b10;
    localparam OP_CMP  = 2'b11;

    assign ge = ($signed(a) >= $signed(b));

    always @(*) begin
        case (op)
            OP_ADD:  result = a + b;
            OP_SUB:  result = a - b;
            OP_SHR2: result = $signed(a) >>> 2;
            default: result = 12'd0;
        endcase
    end
endmodule
