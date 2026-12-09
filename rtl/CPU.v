`timescale 1ns/1ps

module CPU (
  input wire clk,        // Clock input
  input wire rst_n,        // Reset input (low active)

  output wire [31:0] PC, // Address input (32-bit address)
  output wire [31:0] alu_result  //Debugging output of ALU result
);

wire [31:0] bus_a,bus_b;
wire [3:0] alu_ctrl;
wire [4:0] shamt;
wire [31:0] alu_result;
wire z;

/************Declare other local variables here**********/


// ALU part
ALU alu (
.a(bus_a),
.b(bus_b),
.alu_ctrl(alu_ctrl),
.shamt(shamt),
.result(alu_result),
.zout(z)
);

/************* Instantiate other submodules here ************/


/***********Specify pipeline registers for data path********/

:-
/***********Specify control signal registers**************/


/**********Specify other glue logics *********************/


endmodule