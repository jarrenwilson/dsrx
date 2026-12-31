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
    localparam int W = $clog2(DIV);
    logic [W-1:0] baud_cnt;
    logic[3:0] bit_cnt;
    logic [9:0] shift_register;

    assign ready = (bit_cnt == 0); // can i take new byte? // ready = 1
    assign tx = ready ? 1'b1 : shift_register[0];

    always_ff @(posedge clk) begin
        if (rst) begin // if reset high then idle shifting
            bit_cnt <= '0; // when idle no bits send
            baud_cnt <= '0; // each bit timing starts from 0
            shift_register <= '1; // idle UART sits high thus keep all shift reg values high, 0 is "start bit"
        end else if (ready) begin // checks if idle
            if (valid) begin // if ready & valid then load byte (checks if theres byte)
                shift_register <= {1'b1, data, 1'b0};
                bit_cnt <= 4'b1010; // 10 bits to send, counts down from 10
                baud_cnt <= '0; // starts at 0
            end
        end else if (baud_cnt == W'(DIV-1)) begin
            baud_cnt <= '0; // restart counter
            bit_cnt <= bit_cnt - 1'b1; // decrement counter as one bit is now shifted in
            shift_register <= {1'b1, shift_register[9:1]}; // shift out LSB shift in 1 from MSB
        end else begin
            baud_cnt <= baud_cnt + 1'b1;
        end
    end
endmodule
