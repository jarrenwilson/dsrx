`timescale 1ns/1ps

module tb;
  logic clk = 0, rst = 1, valid = 0, ready, tx;
  logic [7:0] data = 8'h00;
  
  always #18.5 clk = ~clk; // 1 clk cycle is 37 ns 

  uart_tx #(.DIV(27)) dut(.*); // instantiate uart_tx changing parameter of DIV to be 27, and with a name of dut
  initial begin
  // allows for waveform to be open
  $dumpfile("build/uart_tx_reset.vcd");
  $dumpvars(0, tb);

  repeat(4) @(posedge clk); //pauses until 4 rising edges
  rst <= 0;
  
  valid <= 1;
  @(posedge clk);
  valid <= 0;

  repeat(100) @(posedge clk); // pauses until 100 rising edges
  @(negedge clk);
  if (ready !== 1'b0 || tx !== 1'b0) $fatal(1, "FAIL: not BUSY");
  
  rst <= 1;
  @(posedge clk);
  rst <= 0;

  @(negedge clk);
  if (ready !== 1'b1 || tx !== 1'b1) $fatal(1, "FAIL: reset did not return to idle"); // after reset: ready and tx == 1

  valid <= 1; //send byte
  @(posedge clk);
  valid <= 0;
  @(negedge clk);
  if (tx !== 1'b0) $fatal(1, "FAIL: no start bit after reset");

  $display(" ok  mid-byte reset return to idle and restarts cleanly");
  $finish(0);
  end
endmodule
