// First-order delta-sigma DAC. On each ce, output one bit whose average tracks din.
// Hint: convert din to offset binary, add it to a W-bit accumulator, output the carry.
module dsm_dac #(
    parameter int W = 12
) (
    input  logic                clk,
    input  logic                rst,
    input  logic                ce,
    input  logic signed [W-1:0] din,
    output logic                bit_o
);
    // TODO
    assign bit_o = 1'b0;
endmodule
