`timescale 1ns/1ps
module tb;
    logic clk = 0, rst = 1, ce = 0, valid;
    logic [31:0] inc;
    logic signed [11:0] cos, sin;
    int f, n, r;

    always #18.5 clk = ~clk;
    nco dut (.*);

    always @(negedge clk) if (!rst && valid === 1'b1) $fdisplay(f, "%0d %0d", cos, sin);

    initial begin
        f = $fopen("build/nco_cfg.txt", "r");
        r = $fscanf(f, "%d", inc);
        r = $fscanf(f, "%d", n);
        $fclose(f);
        f = $fopen("build/nco_out.txt", "w");
        $dumpfile("build/nco.vcd");
        $dumpvars(0, tb);
        repeat (4) @(posedge clk);
        rst <= 0;
        repeat (n + 8) begin
            ce <= 1;
            @(posedge clk);
            ce <= 0;
            @(posedge clk);
        end
        $finish(0);
    end
endmodule
