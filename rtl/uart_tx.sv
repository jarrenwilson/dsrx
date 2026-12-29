// UART transmitter, 8N1, LSB first. DIV = clocks per bit (27 MHz / 1 Mbaud = 27).
// valid/ready handshake: a byte is taken on a clock edge where valid and ready are both high.
// tx idles high.
module uart_tx #(
    parameter int DIV = 234
) (
    input  logic       clk,
    input  logic       rst,
    input  logic [7:0] data,
    input  logic       valid,
    output logic       ready,
    output logic       tx
);
    // TODO: a 10-bit shift register {stop, data, start}, a bit counter and a baud counter
    assign ready = 1'b0;
    assign tx    = 1'b1;
endmodule
