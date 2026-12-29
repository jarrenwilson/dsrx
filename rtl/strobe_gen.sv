// Worked example: one-clock strobe every DIV clocks.
// The whole design runs on one 27 MHz clock; slower rates are strobes, never divided clocks.
module strobe_gen #(
    parameter int DIV = 8
) (
    input  logic clk,
    input  logic rst,
    output logic stb
);
    localparam int W = $clog2(DIV);
    logic [W-1:0] cnt;

    always_ff @(posedge clk) begin
        if (rst) begin
            cnt <= '0;
            stb <= 1'b0;
        end else begin
            stb <= (cnt == W'(DIV - 1));
            cnt <= (cnt == W'(DIV - 1)) ? '0 : cnt + 1'b1;
        end
    end
endmodule
