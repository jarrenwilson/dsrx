`timescale 1ns/1ps
module tb;
    logic clk = 0, rst = 1, in_valid = 0, out_valid;
    logic signed [11:0] din = 0;
    logic signed [15:0] dout;
    int fi, fo, v;

    always #18.5 clk = ~clk;
    cic_decim #(.N(3), .R(64), .IN_W(12), .OUT_W(16)) dut (.*);

    always @(negedge clk) if (!rst && out_valid === 1'b1) $fdisplay(fo, "%0d", dout);

    initial begin
        fi = $fopen("build/cic_decim_in.txt", "r");
        fo = $fopen("build/cic_decim_out.txt", "w");
        $dumpfile("build/cic_decim.vcd");
        $dumpvars(0, tb);
        repeat (4) @(posedge clk);
        rst <= 0;
        while ($fscanf(fi, "%d", v) == 1) begin
            din      <= v[11:0];
            in_valid <= 1;
            @(posedge clk);
            in_valid <= 0;
            repeat (7) @(posedge clk);
        end
        repeat (16) @(posedge clk);
        $finish(0);
    end
endmodule
