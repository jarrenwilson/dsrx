`timescale 1ns/1ps
module tb;
    logic clk = 0, rst = 1, ce = 0, bit_o;
    logic signed [11:0] din = 0;
    int fi, fo, v;

    always #18.5 clk = ~clk;
    dsm_dac dut (.*);

    initial begin
        fi = $fopen("build/dsm_dac_in.txt", "r");
        fo = $fopen("build/dsm_dac_out.txt", "w");
        repeat (4) @(posedge clk);
        rst <= 0;
        while ($fscanf(fi, "%d", v) == 1) begin
            din <= v[11:0];
            ce  <= 1;
            @(posedge clk);
            ce  <= 0;
            @(posedge clk);
            $fdisplay(fo, "%0d", bit_o);
        end
        $finish(0);
    end

    initial begin
        $dumpfile("build/dsm_dac.vcd");
        $dumpvars(0, tb);
        #200000 $dumpoff;   // keep the waveform file small
    end
endmodule
