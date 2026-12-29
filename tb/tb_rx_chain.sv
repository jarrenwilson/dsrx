`timescale 1ns/1ps
module tb;
    logic clk = 0, rst = 1, ce = 0, bit_i = 0, out_valid;
    logic [31:0] lo_inc = 0;
    logic signed [15:0] i_o, q_o;
    int fi, fo, v, r;

    always #18.5 clk = ~clk;
    rx_chain dut (.*);

    always @(negedge clk) if (!rst && out_valid === 1'b1) $fdisplay(fo, "%0d %0d", i_o, q_o);

    initial begin
        fi = $fopen("build/rx_chain_cfg.txt", "r");
        r  = $fscanf(fi, "%d", lo_inc);
        $fclose(fi);
        fi = $fopen("build/rx_chain_in.txt", "r");
        fo = $fopen("build/rx_chain_out.txt", "w");
        repeat (4) @(posedge clk);
        rst <= 0;
        while ($fscanf(fi, "%d", v) == 1) begin
            bit_i <= v[0];
            ce    <= 1;
            @(posedge clk);
            ce    <= 0;
            repeat (7) @(posedge clk);
        end
        $finish(0);
    end

    initial begin
        $dumpfile("build/rx_chain.vcd");
        $dumpvars(0, tb);
        #400000 $dumpoff;   // keep the waveform file small
    end
endmodule
