`timescale 1ns/1ps

module tb_lif_neuron;

    localparam [11:0] VTH_VALUE   = 12'h100;
    localparam [11:0] VREST_VALUE = 12'hFE6;

    reg         clk;
    reg         Vth_en, Vrest_en, start;
    reg  [11:0] Vth, Vrest;
    reg  [7:0]  input_spikes;
    wire        spike_out, valid;

    lif_neuron dut (
        .clk          (clk),
        .Vth_en       (Vth_en),
        .Vth          (Vth),
        .Vrest_en     (Vrest_en),
        .Vrest        (Vrest),
        .input_spikes (input_spikes),
        .start        (start),
        .spike_out    (spike_out),
        .valid        (valid)
    );

    wire [11:0] V_mon = dut.u_dp.V;

    initial clk = 1'b0;
    always #5 clk = ~clk;

    integer fd, fout, r;
    integer test_num, errors;
    reg  [7:0]  vec_spikes;
    reg         vec_exp_spike;
    reg  [11:0] vec_exp_V;

    initial begin
        #5_000_000;
        $display("TIMEOUT: valid never went high");
        $finish;
    end

    initial begin
        $dumpfile("lif.vcd");
        $dumpvars(0, tb_lif_neuron);

        Vth_en = 0; Vrest_en = 0; start = 0;
        Vth = 12'd0; Vrest = 12'd0; input_spikes = 8'd0;
        test_num = 0; errors = 0;

        repeat (3) @(negedge clk);

        Vth   = VTH_VALUE;   Vth_en   = 1'b1;
        Vrest = VREST_VALUE; Vrest_en = 1'b1;
        @(negedge clk);
        Vth_en = 1'b0;       Vrest_en = 1'b0;
        @(negedge clk);

        if (V_mon !== VREST_VALUE) begin
            $display("ERROR: V was not set to Vrest after loading (V = %h)", V_mon);
            errors = errors + 1;
        end

        fd   = $fopen("Test_New.csv", "r");
        fout = $fopen("sim_output.csv", "w");
        if (fd == 0) begin
            $display("ERROR: cannot open Test_New.csv");
            $finish;
        end
        $fdisplay(fout, "n,input_spikes,spike_out,V");

        while (!$feof(fd)) begin
            r = $fscanf(fd, "%b,%b,%b\n", vec_spikes, vec_exp_spike, vec_exp_V);
            if (r == 3) begin
                test_num = test_num + 1;

                @(negedge clk);
                input_spikes = vec_spikes;
                start        = 1'b1;
                @(negedge clk);
                start        = 1'b0;

                repeat (2) @(posedge clk);
                #1;
                while (valid !== 1'b1) begin
                    @(posedge clk);
                    #1;
                end

                if (spike_out !== vec_exp_spike || V_mon !== vec_exp_V) begin
                    errors = errors + 1;
                    $display("FAIL  #%0d  spikes=%b  got spike_out=%b V=%b  expected spike_out=%b V=%b",
                             test_num, vec_spikes, spike_out, V_mon, vec_exp_spike, vec_exp_V);
                end else begin
                    $display("PASS  #%0d  spikes=%b  spike_out=%b  V=%b (%0d)",
                             test_num, vec_spikes, spike_out, V_mon, $signed(V_mon));
                end
                $fdisplay(fout, "%0d,%b,%b,%0d", test_num, vec_spikes, spike_out, $signed(V_mon));
            end
        end

        $fclose(fd);
        $fclose(fout);

        if (errors == 0) $display("ALL %0d TESTS PASSED", test_num);
        else             $display("%0d of %0d TESTS FAILED", errors, test_num);
        $finish;
    end

endmodule
