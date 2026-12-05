module controller (
    input  wire       clk,

    input  wire       start,
    input  wire       sp,
    input  wire       cnt7,
    input  wire       ge,

    output reg        ld_spk,
    output reg        clr_cnt,
    output reg        cnt_en,
    output reg        clr_I,
    output reg        ld_I,
    output reg        ld_T,
    output reg        ld_V,
    output reg        ld_out,
    output reg        clr_valid,
    output reg [1:0]  selA,
    output reg [1:0]  selB,
    output reg [1:0]  op,
    output reg [1:0]  selV
);

    localparam [2:0] IDLE  = 3'd0,
                     ACC   = 3'd1,
                     LEAK1 = 3'd2,
                     LEAK2 = 3'd3,
                     LEAK3 = 3'd4,
                     ADD1  = 3'd5,
                     ADD2  = 3'd6,
                     CMP   = 3'd7;

    localparam [1:0] SELA_V = 2'd0, SELA_I = 2'd1, SELA_VREST = 2'd2;
    localparam [1:0] SELB_T = 2'd0, SELB_W = 2'd1, SELB_I = 2'd2, SELB_VTH = 2'd3;
    localparam [1:0] OP_ADD = 2'b00, OP_SUB = 2'b01, OP_SHR2 = 2'b10, OP_CMP = 2'b11;
    localparam [1:0] SELV_ALU = 2'd0, SELV_VREST_REG = 2'd1, SELV_VREST_PIN = 2'd2;

    reg [2:0] state;
    reg [2:0] next_state;

    initial state = IDLE;

    always @(posedge clk)
        state <= next_state;

    always @* begin
        case (state)
            IDLE:    next_state = start ? ACC : IDLE;
            ACC:     next_state = cnt7  ? LEAK1 : ACC;
            LEAK1:   next_state = LEAK2;
            LEAK2:   next_state = LEAK3;
            LEAK3:   next_state = ADD1;
            ADD1:    next_state = ADD2;
            ADD2:    next_state = CMP;
            CMP:     next_state = IDLE;
            default: next_state = IDLE;
        endcase
    end

    always @* begin
        ld_spk    = 1'b0;
        clr_cnt   = 1'b0;
        cnt_en    = 1'b0;
        clr_I     = 1'b0;
        ld_I      = 1'b0;
        ld_T      = 1'b0;
        ld_V      = 1'b0;
        ld_out    = 1'b0;
        clr_valid = 1'b0;
        selA      = SELA_V;
        selB      = SELB_T;
        op        = OP_ADD;
        selV      = SELV_ALU;

        case (state)
            IDLE: begin
                ld_spk  = 1'b1;
                clr_cnt = 1'b1;
                clr_I   = 1'b1;
            end

            ACC: begin
                selA      = SELA_I;
                selB      = SELB_W;
                op        = OP_ADD;
                ld_I      = sp;
                cnt_en    = 1'b1;
                clr_valid = 1'b1;
            end

            LEAK1: begin
                selA = SELA_V;
                op   = OP_SHR2;
                ld_T = 1'b1;
            end

            LEAK2: begin
                selA = SELA_V;
                selB = SELB_T;
                op   = OP_SUB;
                selV = SELV_ALU;
                ld_V = 1'b1;
            end

            LEAK3: begin
                selA = SELA_VREST;
                op   = OP_SHR2;
                ld_T = 1'b1;
            end

            ADD1: begin
                selA = SELA_V;
                selB = SELB_T;
                op   = OP_ADD;
                selV = SELV_ALU;
                ld_V = 1'b1;
            end

            ADD2: begin
                selA = SELA_V;
                selB = SELB_I;
                op   = OP_ADD;
                selV = SELV_ALU;
                ld_V = 1'b1;
            end

            CMP: begin
                selA   = SELA_V;
                selB   = SELB_VTH;
                op     = OP_CMP;
                selV   = SELV_VREST_REG;
                ld_V   = ge;
                ld_out = 1'b1;
            end

            default: ;
        endcase
    end

endmodule
