// Decimate-by-R FIR with one multiplier. Coefficients: rtl/fir64.hex, Q1.15, sum = 32768.
// Inputs arrive every 512 clocks, so 64 multiply-accumulates fit easily between them.
// dout = (sum of coef*sample) >>> 15, saturated to 16 bits.
// Give the sample RAM an initial value of zero or simulation shows x.
module fir_decim #(
    parameter int TAPS = 64,
    parameter int R    = 4
) (
    input  logic               clk,
    input  logic               rst,
    input  logic               in_valid,
    input  logic signed [15:0] din,
    output logic               out_valid,
    output logic signed [15:0] dout
);
    // TODO: circular sample buffer, coefficient ROM, address counter, MAC, round-off
    assign out_valid = 1'b0;
    assign dout      = '0;
endmodule
