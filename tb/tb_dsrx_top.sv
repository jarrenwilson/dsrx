// Whole chip in internal loopback. Bytes come off the UART pin and go through the real host parser.
`timescale 1ns/1ps
module tb;
    logic clk = 0, btn = 0, cmp_i = 0, fb_o, dac_o, uart_tx;
    logic [5:0] led;
    logic [7:0] b;
    int fo;

    always #18.5185 clk = ~clk;
    dsrx_top dut (.*);

    initial begin
        fo = $fopen("build/dsrx_top_out.txt", "w");
        repeat (600) @(posedge clk);
        forever begin
            @(negedge uart_tx);
            #500;
            for (int n = 0; n < 8; n++) begin
                #1000;
                b[n] = uart_tx;
            end
            #1000;
            $fdisplay(fo, "%0d", b);
        end
    end

    initial begin
        #40_000_000;
        $finish(0);
    end

    initial begin
        $dumpfile("build/dsrx_top.vcd");
        $dumpvars(0, tb);
        #400000 $dumpoff;   // keep the waveform file small
    end
endmodule
