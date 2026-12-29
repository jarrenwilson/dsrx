// Digital half of the delta-sigma ADC. The RC node and comparator are off chip.
// cmp_i is asynchronous: pass it through two flip-flops first.
// On each ce, fb_o takes the synchronised comparator value and drives the feedback resistor.
// More input voltage needs less feedback, so bit_o = ~fb_o makes the density rise with the input.
module dsm_adc_if (
    input  logic clk,
    input  logic rst,
    input  logic ce,
    input  logic cmp_i,
    output logic fb_o,
    output logic bit_o
);
    // TODO
    assign fb_o  = 1'b0;
    assign bit_o = 1'b1;
endmodule
