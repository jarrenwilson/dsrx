// Digital receiver: nco -> mixer_1b -> cic_decim (I and Q) -> fir_decim (I and Q).
// bit_i arrives at the ce rate (3.375 MS/s). I/Q leaves at 3.375 MS/s / 256 = 13.18 kS/s.
module rx_chain (
    input  logic               clk,
    input  logic               rst,
    input  logic               ce,
    input  logic               bit_i,
    input  logic        [31:0] lo_inc,
    output logic               out_valid,
    output logic signed [15:0] i_o,
    output logic signed [15:0] q_o
);
    // TODO: wiring only, no new logic
    assign out_valid = 1'b0;
    assign i_o       = '0;
    assign q_o       = '0;
endmodule
