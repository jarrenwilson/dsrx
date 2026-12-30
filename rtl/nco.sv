// Numerically controlled oscillator. f_out = f_ce * inc / 2^32.
// The top 10 phase bits address rtl/sine1024.hex (one full cycle, 12-bit signed).
// cos reads the same ROM a quarter cycle (256 entries) ahead.
// valid marks new cos/sin, any fixed latency after ce.
module nco (
    input  logic               clk,
    input  logic               rst,
    input  logic               ce,
    input  logic        [31:0] inc,
    output logic               valid,
    output logic signed [11:0] cos,
    output logic signed [11:0] sin
);
    // TODO: 
    logic signed [11:0] rom [0:1023];  
    initial $readmemh("rtl/sine1024.hex", rom);
    assign valid = 1'b0;
    assign cos   = '0;
    assign sin   = '0;
endmodule
