`timescale 1ns/1ps

module test_CPU;

  reg clk;             // Clock signal
  reg rst_n;             // Reset signal

  wire [31:0] PC;
  wire [31:0] alu_result;
  


  // Clock generation
  initial begin
    clk = 0;
    rst_n = 0;


    #10
    rst_n <= 1;
    #500 $stop; //Extend the delay if you need to simulate longer
  end

  // Toggle the clock every 5 time units
  always begin
    #5 clk = ~clk;
  end

 CPU uut (
    .clk(clk),
    .rst_n (rst_n),
    .alu_result(alu_result),
    .PC (PC)

  );

endmodule