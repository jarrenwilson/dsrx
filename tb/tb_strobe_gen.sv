// Worked example of a self-checking testbench.
`timescale 1ns/1ps
module tb;
    localparam int DIV = 8;
    logic clk = 0, rst = 1, stb;
    int   last = -1, gaps = 0, errors = 0;

    always #18.5 clk = ~clk;
    strobe_gen #(.DIV(DIV)) dut (.*);

    initial begin
        $dumpfile("build/strobe_gen.vcd");
        $dumpvars(0, tb);
        repeat (4) @(posedge clk);
        rst <= 0;
        for (int n = 0; n < 1000; n++) begin
            @(negedge clk);
            if (stb === 1'b1) begin
                if (last >= 0) begin
                    gaps++;
                    if (n - last != DIV) errors++;
                end
                last = n;
            end
        end
        if (gaps > 100 && errors == 0) $display("  ok    %0d strobes, all %0d clocks apart", gaps, DIV);
        else $fatal(1, "FAIL: %0d gaps seen, %0d wrong", gaps, errors);
        $finish(0);
    end
endmodule
