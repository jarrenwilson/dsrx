// Real-number model of the analog front end closes the loop around your RTL.
`timescale 1ns/1ps
module tb;
    localparam real R1 = 10.0e3, R2 = 10.0e3, C = 1.0e-9, VDD = 3.3, HYST = 5.0e-3;
    localparam real DT = 37.037e-9;
    logic clk = 0, rst = 1, ce, cmp_i = 0, fb_o, bit_o;
    real  vn = 1.65, vin = 0, t = 0;
    int   fo;

    always #18.5185 clk = ~clk;
    strobe_gen u_stb (.clk, .rst, .stb(ce));
    dsm_adc_if dut (.*);

    // AC-coupled source, 2 kHz, 1.0 V peak around the 1.65 V bias
    always @(posedge clk) begin
        t   = t + DT;
        vin = 1.65 + 1.0 * $sin(2.0 * 3.14159265358979 * 2000.0 * t);
        vn  = vn + DT / C * ((vin - vn) / R1 + ((fb_o === 1'b1 ? VDD : 0.0) - vn) / R2);
        // comparator: node on the minus input, 1.65 V on the plus input, about 60 ns delay
        if (vn < 1.65 - HYST / 2) cmp_i <= #60 1'b1;
        else if (vn > 1.65 + HYST / 2) cmp_i <= #60 1'b0;
    end

    always @(negedge clk) if (!rst && ce === 1'b1) $fdisplay(fo, "%0d", bit_o);

    initial begin
        fo = $fopen("build/dsm_adc_if_out.txt", "w");
        repeat (4) @(posedge clk);
        rst <= 0;
        repeat (8 * (131072 + 2000)) @(posedge clk);
        $finish(0);
    end

    initial begin
        $dumpfile("build/dsm_adc_if.vcd");
        $dumpvars(0, tb);
        #400000 $dumpoff;   // keep the waveform file small
    end
endmodule
