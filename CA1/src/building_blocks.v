module register #(parameter WIDTH = 12) (
    input  wire             clk,
    input  wire             clr,
    input  wire             en,
    input  wire [WIDTH-1:0] d,
    output reg  [WIDTH-1:0] q
);
    initial q = {WIDTH{1'b0}};

    always @(posedge clk) begin
        if (clr)     q <= {WIDTH{1'b0}};
        else if (en) q <= d;
    end
endmodule

module sr_flag (
    input  wire clk,
    input  wire set,
    input  wire clr,
    output reg  q
);
    initial q = 1'b0;

    always @(posedge clk) begin
        if (clr)      q <= 1'b0;
        else if (set) q <= 1'b1;
    end
endmodule

module counter3 (
    input  wire       clk,
    input  wire       clr,
    input  wire       en,
    output reg  [2:0] count,
    output wire       last
);
    initial count = 3'd0;

    always @(posedge clk) begin
        if (clr)     count <= 3'd0;
        else if (en) count <= count + 3'd1;
    end

    assign last = (count == 3'd7);
endmodule

module rom8x12 (
    input  wire [2:0]  addr,
    output wire [11:0] data
);
    reg [11:0] mem [0:7];

    initial $readmemb("weights.mif", mem);

    assign data = mem[addr];
endmodule

module mux3 #(parameter WIDTH = 12) (
    input  wire [WIDTH-1:0] d0,
    input  wire [WIDTH-1:0] d1,
    input  wire [WIDTH-1:0] d2,
    input  wire [1:0]       sel,
    output reg  [WIDTH-1:0] y
);
    always @* begin
        case (sel)
            2'd0:    y = d0;
            2'd1:    y = d1;
            2'd2:    y = d2;
            default: y = d0;
        endcase
    end
endmodule

module mux4 #(parameter WIDTH = 12) (
    input  wire [WIDTH-1:0] d0,
    input  wire [WIDTH-1:0] d1,
    input  wire [WIDTH-1:0] d2,
    input  wire [WIDTH-1:0] d3,
    input  wire [1:0]       sel,
    output reg  [WIDTH-1:0] y
);
    always @* begin
        case (sel)
            2'd0:    y = d0;
            2'd1:    y = d1;
            2'd2:    y = d2;
            default: y = d3;
        endcase
    end
endmodule

module mux8_1 (
    input  wire [7:0] d,
    input  wire [2:0] sel,
    output wire       y
);
    assign y = d[sel];
endmodule
