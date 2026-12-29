`timescale 1ns/1ps
module tb;
    logic clk = 0, rst = 1, in_valid = 0, valid, ready = 0;
    logic signed [15:0] i_i = 0, q_i = 0;
    logic [7:0] data;
    logic [7:0] want [0:4095];
    int wr = 0, rd = 0, errors = 0;

    always #18.5 clk = ~clk;
    iq_framer dut (.*);

    always @(posedge clk) begin
        ready <= ($urandom_range(0, 3) == 0);
        if (!rst && valid === 1'b1 && ready) begin
            if (data !== want[rd]) errors++;
            rd++;
        end
    end

    initial begin
        $dumpfile("build/iq_framer.vcd");
        $dumpvars(0, tb);
        repeat (4) @(posedge clk);
        rst <= 0;
        for (int n = 0; n < 300; n++) begin
            i_i      <= $urandom;
            q_i      <= $urandom;
            in_valid <= 1;
            @(posedge clk);
            want[wr] = 8'hA5;     want[wr+1] = n[7:0];
            want[wr+2] = i_i[15:8]; want[wr+3] = i_i[7:0];
            want[wr+4] = q_i[15:8]; want[wr+5] = q_i[7:0];
            wr += 6;
            in_valid <= 0;
            repeat (200) @(posedge clk);
        end
        if (rd == wr && errors == 0) $display("  ok    %0d bytes framed as A5 seq Ihi Ilo Qhi Qlo", rd);
        else $fatal(1, "FAIL: %0d of %0d bytes sent, %0d wrong", rd, wr, errors);
        $finish(0);
    end
endmodule
