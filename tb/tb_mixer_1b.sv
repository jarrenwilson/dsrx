`timescale 1ns/1ps
module tb;
    logic clk = 0, rst = 1, in_valid = 0, bit_i = 0, out_valid;
    logic signed [11:0] cos = 0, sin = 0, i_o, q_o;
    int fi, fo, b, c, s;

    always #18.5 clk = ~clk;
    mixer_1b dut (.*);

    always @(negedge clk) if (!rst && out_valid === 1'b1) $fdisplay(fo, "%0d %0d", i_o, q_o);

    initial begin
        fi = $fopen("build/mixer_1b_in.txt", "r");
        fo = $fopen("build/mixer_1b_out.txt", "w");
        $dumpfile("build/mixer_1b.vcd");
        $dumpvars(0, tb);
        repeat (4) @(posedge clk);
        rst <= 0;
        while ($fscanf(fi, "%d %d %d", b, c, s) == 3) begin
            bit_i    <= b[0];
            cos      <= c[11:0];
            sin      <= s[11:0];
            in_valid <= 1;
            @(posedge clk);
            in_valid <= 0;
            repeat (2) @(posedge clk);
        end
        repeat (8) @(posedge clk);
        $finish(0);
    end
endmodule
