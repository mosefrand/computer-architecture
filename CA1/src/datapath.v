module datapath (
    input  wire        clk,

    input  wire        Vth_en,
    input  wire [11:0] Vth,
    input  wire        Vrest_en,
    input  wire [11:0] Vrest,
    input  wire [7:0]  input_spikes,

    input  wire        ld_spk,
    input  wire        clr_cnt,
    input  wire        cnt_en,
    input  wire        clr_I,
    input  wire        ld_I,
    input  wire        ld_T,
    input  wire        ld_V,
    input  wire        ld_out,
    input  wire        clr_valid,
    input  wire [1:0]  selA,
    input  wire [1:0]  selB,
    input  wire [1:0]  op,
    input  wire [1:0]  selV,

    output wire        sp,
    output wire        cnt7,
    output wire        ge,

    output wire        spike_out,
    output wire        valid
);

    wire [11:0] Vth_q;
    wire [11:0] Vrest_q;
    wire [7:0]  spk_q;
    wire [2:0]  cnt;
    wire [11:0] W;
    wire [11:0] V;
    wire [11:0] I;
    wire [11:0] T;
    wire [11:0] A, B;
    wire [11:0] alu_result;
    wire [11:0] V_next;
    wire [1:0]  selV_int;

    assign selV_int = Vrest_en ? 2'b10 : selV;

    register #(12) u_Vth_reg   (.clk(clk), .clr(1'b0), .en(Vth_en),   .d(Vth),   .q(Vth_q));
    register #(12) u_Vrest_reg (.clk(clk), .clr(1'b0), .en(Vrest_en), .d(Vrest), .q(Vrest_q));

    register #(8)  u_spk_reg   (.clk(clk), .clr(1'b0), .en(ld_spk), .d(input_spikes), .q(spk_q));
    counter3       u_cnt       (.clk(clk), .clr(clr_cnt), .en(cnt_en), .count(cnt), .last(cnt7));
    rom8x12        u_rom       (.addr(cnt), .data(W));
    mux8_1         u_spk_mux   (.d(spk_q), .sel(cnt), .y(sp));

    mux3 #(12) u_A_mux (.d0(V), .d1(I), .d2(Vrest_q),           .sel(selA), .y(A));
    mux4 #(12) u_B_mux (.d0(T), .d1(W), .d2(I),       .d3(Vth_q), .sel(selB), .y(B));
    alu        u_alu   (.a(A), .b(B), .op(op), .result(alu_result), .ge(ge));

    mux3 #(12) u_V_mux (.d0(alu_result), .d1(Vrest_q), .d2(Vrest), .sel(selV_int), .y(V_next));
    register #(12) u_V (.clk(clk), .clr(1'b0),  .en(ld_V | Vrest_en), .d(V_next),     .q(V));
    register #(12) u_I (.clk(clk), .clr(clr_I), .en(ld_I),            .d(alu_result), .q(I));
    register #(12) u_T (.clk(clk), .clr(1'b0),  .en(ld_T),            .d(alu_result), .q(T));

    register #(1)  u_spike_out (.clk(clk), .clr(1'b0), .en(ld_out), .d(ge), .q(spike_out));
    sr_flag        u_valid     (.clk(clk), .set(ld_out), .clr(clr_valid), .q(valid));

endmodule