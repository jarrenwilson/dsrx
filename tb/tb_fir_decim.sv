`timescale 1ns/1ps
module tb;
    logic clk = 0, rst = 1, in_valid = 0, out_valid;
    logic signed [15:0] din = 0, dout;
    int fi, fo, v;

    always #18.5 clk = ~clk;
    fir_decim #(.TAPS(64), .R(4)) dut (.*);

    always @(negedge clk) if (!rst && out_valid === 1'b1) $fdisplay(fo, "%0d", dout);

    initial begin
        fi = $fopen("build/fir_decim_in.txt", "r");
        fo = $fopen("build/fir_decim_out.txt", "w");
        repeat (4) @(posedge clk);
        rst <= 0;
        while ($fscanf(fi, "%d", v) == 1) begin
            din      <= v[15:0];
            in_valid <= 1;
            @(posedge clk);
            in_valid <= 0;
            repeat (511) @(posedge clk);   // one CIC output every 512 clocks
        end
        $finish(0);
    end

    initial begin
        $dumpfile("build/fir_decim.vcd");
        $dumpvars(0, tb);
        #1000000 $dumpoff;   // keep the waveform file small
    end
endmodule
