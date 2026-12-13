`timescale 1ns/1ps

module CPU (
  input wire clk,        // Clock input
  input wire rst_n,        // Reset input (low active)

  output wire [31:0] PC, // Address input (32-bit address)
  output wire [31:0] alu_result  //Debugging output of ALU result
);

wire z;

/************Declare other local variables here**********/
/************ Instruction Fetch Wires **********/




/************ Instruction Fetch Registers **********/
reg [31:0] IF_ID_PC;
reg [31:0] IF_ID_instruction;
/************ Instruction Decode Wires **********/

// output wires from the decoder
wire RegDst;
wire RegWrite;
wire ExtOp;
wire ALUSrc;

wire MemWrite;
wire MemRead;
wire MemtoReg;

wire Beq;
wire Bne;
wire J;

wire [3:0] ALUCtrl;

wire [31:0] bus_a,bus_b;

wire [4:0] write_addr;

/************ Instruction Decode Register **********/
reg [31:0] ID_EX_PC;

reg ID_EX_RegWrite;
reg ID_EX_ExtOp;
reg ID_EX_ALUSrc;

reg ID_EX_MemWrite;
reg ID_EX_MemRead;
reg ID_EX_MemtoReg;

reg ID_EX_Beq;
reg ID_EX_Bne;
reg ID_EX_J;

reg [3:0] ID_EX_alu_ctrl;
reg [4:0] ID_EX_shamt;
reg [31:0] ID_EX_bus_a, ID_EX_bus_b;

reg [15:0] ID_EX_imm16;
reg [25:0] ID_EX_imm26;

reg [4:0] ID_EX_RW;

/************ Execute Wires **********/
wire [31:0] extended_imm;

/************ Execute Register **********/


/************ Memory Access Wires **********/
wire [31:0] data_out;
wire [31:0] bus_w;

/************ Memory Access Registers **********/
reg [31:0] MEM_WB_bus_w;


/************ Fetch Instruction **********/

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    IF_ID_PC <= 32'b0;
    IF_ID_instruction <= 32'b0;
  end
  else begin

  end
end
/************ Instruction Decode **********/

decoder decoder (
  .op(IF_ID_instruction),

  .RegDst(RegDst),
  .RegWrite(RegWrite),
  .ExtOp(ExtOp),
  .ALUSrc(ALUSrc),

  .MemWrite(MemWrite),
  .MemRead(MemRead),
  .MemtoReg(MemtoReg),

  .Beq(Beq),
  .Bne(Bne),
  .J(J),

  .ALUCtrl(ALUCtrl)
);

Register register (
  .clk(clk),
  .rst_n(rst_n),
  .Ra(IF_ID_instruction[25:21]),
  .Rb(IF_ID_instruction[20:16]),
  .Rw(),
  .bus_w(),
  .regWrite(),

  .bus_a(bus_a),
  .bus_b(bus_b)
);

// if regDst = 1, then write addresss comes from rd (r type instruction), if 0 then it comes from rt
assign write_addr = RegDst ? IF_ID_instruction[15:11] : IF_ID_instruction[20:16];

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    ID_EX_PC <= 32'b0;

    ID_EX_RegWrite <= 1'b0;
    ID_EX_ExtOp <= 1'b0;
    ID_EX_ALUSrc <= 1'b0;

    ID_EX_MemWrite <= 1'b0;
    ID_EX_MemRead <= 1'b0;
    ID_EX_MemtoReg <= 1'b0;

    ID_EX_Beq <= 1'b0;
    ID_EX_Bne <= 1'b0;
    ID_EX_J <= 1'b0;

    ID_EX_alu_ctrl <= 4'b0;
    ID_EX_shamt <= 5'b0;

    ID_EX_bus_a <= 32'b0;
    ID_EX_bus_b <= 32'b0;
    
    ID_EX_imm16 <= 16'b0;
    ID_EX_imm26 <= 26'b0;
    
    ID_EX_RW <= 5'b0;
  end
  else begin
    ID_EX_PC <= IF_ID_PC;

    ID_EX_RegWrite <= RegWrite;
    ID_EX_ExtOp <= ExtOp;
    ID_EX_ALUSrc <= ALUSrc;

    ID_EX_MemWrite <= MemWrite;
    ID_EX_MemRead <= MemRead;
    ID_EX_MemtoReg <= MemtoReg;

    ID_EX_Beq <= Beq;
    ID_EX_Bne <= Bne;
    ID_EX_J <= J;

    ID_EX_alu_ctrl <= ALUCtrl;
    ID_EX_shamt <= IF_ID_instruction[10:6];

    ID_EX_bus_a <= bus_a;
    ID_EX_bus_b <= bus_b;

    ID_EX_imm16 <= IF_ID_instruction[15:0];
    ID_EX_imm26 <= IF_ID_instruction[25:0];

    ID_EX_RW <= write_addr;
  end
end


/************ Execute **********/
// ALU part
ALU alu (
.a(bus_a),
.b(bus_b),
.alu_ctrl(alu_ctrl),
.shamt(shamt),
.result(alu_result),
.zout(z)
);

assign extended_imm = ID_EX_ExtOp ?
    {16'b0, ID_EX_imm16} :
    {{16{ID_EX_imm16[15]}}, ID_EX_imm16};

/************ Memory Access **********/

DataMemory data_memory (
  .clk(clk),
  .addr(),
  .data_in(),
  .mem_read(),
  .mem_write(),
  .data_out(data_out)
);

assign bus_w = ID_EX_MemtoReg ? data_out : ;


/************* Instantiate other submodules here ************/


/***********Specify pipeline registers for data path********/

/***********Specify control signal registers**************/


/**********Specify other glue logics *********************/


endmodule