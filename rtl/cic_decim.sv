// CIC decimator: N integrators at the input rate, keep every R-th sample, N combs at the output rate.
// Register width B = IN_W + N*log2(R). Let the integrators wrap; two's complement cancels it.
// dout is the top OUT_W bits of the last comb (truncate).
module cic_decim #(
    parameter int N     = 3,
    parameter int R     = 64,
    parameter int IN_W  = 12,
    parameter int OUT_W = 16
) (
    input  logic                    clk,
    input  logic                    rst,
    input  logic                    in_valid,
    input  logic signed [IN_W-1:0]  din,
    output logic                    out_valid,
    output logic signed [OUT_W-1:0] dout
);
    // TODO
    assign out_valid = 1'b0;
    assign dout      = '0;
endmodule
