`timescale 1ns/1ps
module tb;
    localparam int DIV = 27;
    logic clk = 0, rst = 1, valid = 0, ready, tx;
    logic [7:0] data = 0, sent [0:255], rx;
    int got = 0, errors = 0;

    always #18.5 clk = ~clk;
    uart_tx #(.DIV(DIV)) dut (.*);

    initial begin
        $dumpfile("build/uart_tx.vcd");
        $dumpvars(0, tb);
        repeat (4) @(posedge clk);
        rst <= 0;
        repeat (3 * DIV) @(posedge clk);
        if (tx !== 1'b1) $fatal(1, "FAIL: tx must idle high");
        for (int n = 0; n < 256; n++) begin
            sent[n] = $urandom;
            data  <= sent[n];
            valid <= 1;
            do @(posedge clk); while (ready !== 1'b1);
            valid <= 0;
            if (n % 3 == 0) repeat ($urandom_range(0, 40)) @(posedge clk);
        end
    end

    initial begin
        for (int n = 0; n < 256; n++) begin
            @(negedge tx);
            repeat (DIV / 2) @(posedge clk);
            if (tx !== 1'b0) errors++;
            for (int b = 0; b < 8; b++) begin
                repeat (DIV) @(posedge clk);
                rx[b] = tx;
            end
            repeat (DIV) @(posedge clk);
            if (tx !== 1'b1) errors++;
            if (rx !== sent[n]) errors++;
            got++;
        end
        if (errors == 0) $display("  ok    %0d bytes received, LSB first, start and stop bits good", got);
        else $fatal(1, "FAIL: %0d errors in %0d bytes", errors, got);
        $finish(0);
    end

    initial begin
        #(37.0 * DIV * 10 * 400);
        $fatal(1, "FAIL: timed out after %0d bytes", got);
    end
endmodule
