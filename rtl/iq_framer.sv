// Turns each I/Q pair into six bytes: A5, sequence count, I high, I low, Q high, Q low.
// The sequence count lets the Mac detect lost data. valid/ready connects straight to uart_tx.
module iq_framer (
    input  logic               clk,
    input  logic               rst,
    input  logic               in_valid,
    input  logic signed [15:0] i_i,
    input  logic signed [15:0] q_i,
    output logic         [7:0] data,
    output logic               valid,
    input  logic               ready
);
    // TODO: a 48-bit shift register and a count of bytes left, or a small FSM
    assign data  = '0;
    assign valid = 1'b0;
endmodule
