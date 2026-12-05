module lif_neuron (
    input  wire        clk,
    input  wire        Vth_en,
    input  wire [11:0] Vth,
    input  wire        Vrest_en,
    input  wire [11:0] Vrest,
    input  wire [7:0]  input_spikes,
    input  wire        start,
    output wire        spike_out,
    output wire        valid
);

    wire sp, cnt7, ge;

    wire       ld_spk, clr_cnt, cnt_en, clr_I, ld_I, ld_T, ld_V, ld_out, clr_valid;
    wire [1:0] selA, selB, op, selV;

    datapath u_dp (
        .clk          (clk),
        .Vth_en       (Vth_en),
        .Vth          (Vth),
        .Vrest_en     (Vrest_en),
        .Vrest        (Vrest),
        .input_spikes (input_spikes),
        .ld_spk       (ld_spk),
        .clr_cnt      (clr_cnt),
        .cnt_en       (cnt_en),
        .clr_I        (clr_I),
        .ld_I         (ld_I),
        .ld_T         (ld_T),
        .ld_V         (ld_V),
        .ld_out       (ld_out),
        .clr_valid    (clr_valid),
        .selA         (selA),
        .selB         (selB),
        .op           (op),
        .selV         (selV),
        .sp           (sp),
        .cnt7         (cnt7),
        .ge           (ge),
        .spike_out    (spike_out),
        .valid        (valid)
    );

    controller u_ctrl (
        .clk       (clk),
        .start     (start),
        .sp        (sp),
        .cnt7      (cnt7),
        .ge        (ge),
        .ld_spk    (ld_spk),
        .clr_cnt   (clr_cnt),
        .cnt_en    (cnt_en),
        .clr_I     (clr_I),
        .ld_I      (ld_I),
        .ld_T      (ld_T),
        .ld_V      (ld_V),
        .ld_out    (ld_out),
        .clr_valid (clr_valid),
        .selA      (selA),
        .selB      (selB),
        .op        (op),
        .selV      (selV)
    );

endmodule
