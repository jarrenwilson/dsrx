// Quadrature mixer for a 1-bit input: bit 1 means +1, bit 0 means -1, so no multiplier is needed.
// i_o = +/-cos,  q_o = -/+sin  (multiply by e^-jwt). out_valid follows in_valid by a fixed latency.
module mixer_1b (
    input  logic               clk,
    input  logic               rst,
    input  logic               in_valid,
    input  logic               bit_i,
    input  logic signed [11:0] cos,
    input  logic signed [11:0] sin,
    output logic               out_valid,
    output logic signed [11:0] i_o,
    output logic signed [11:0] q_o
);
    // TODO
    assign out_valid = 1'b0;
    assign i_o       = '0;
    assign q_o       = '0;
endmodule
