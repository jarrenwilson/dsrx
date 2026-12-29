// Board check: LEDs count in binary about twice a second. LEDs are active low.
module blinky (
    input  logic       clk,
    output logic [5:0] led
);
    logic tick;
    logic [5:0] n = '0;

    strobe_gen #(.DIV(13_500_000)) u_tick (.clk, .rst(1'b0), .stb(tick));
    always_ff @(posedge clk) if (tick) n <= n + 1'b1;
    assign led = ~n;
endmodule
