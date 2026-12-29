// Chip top level.
//   power-on reset: hold rst for the first 255 clocks
//   strobe_gen #(8) -> ce at 3.375 MS/s
//   test tone: nco at 16 kHz -> dsm_dac -> dac_o
//   bit source: dac_o in loopback (power-up default) or dsm_adc_if. A press on btn swaps them.
//   rx_chain with a 15 kHz LO -> iq_framer -> uart_tx #(27), 1 Mbaud
//   led[5] shows loopback, led[4:0] a level meter. LEDs are active low.
module dsrx_top (
    input  logic       clk,
    input  logic       btn,
    input  logic       cmp_i,
    output logic       fb_o,
    output logic       dac_o,
    output logic       uart_tx,
    output logic [5:0] led
);
    localparam logic [31:0] LO_INC   = 32'd19088744;  // 15 kHz * 2^32 / 3.375 MHz
    localparam logic [31:0] TEST_INC = 32'd20361327;  // 16 kHz

    // TODO
    assign fb_o    = 1'b0;
    assign dac_o   = 1'b0;
    assign uart_tx = 1'b1;
    assign led     = '1;
endmodule
