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

wire [31:0] instruction; // instruction fetched from instruction memory

wire stall; // stall signal from counter to control the PC update
wire redirect; // redirect signal from counter to control the PC update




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
wire Jr; // indicates if the instruction is a jump register instruction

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
reg ID_EX_Jr; // indicates if the instruction is a jump register instruction

reg [3:0] ID_EX_alu_ctrl;
reg [4:0] ID_EX_shamt;
reg [31:0] ID_EX_bus_a, ID_EX_bus_b;

reg [15:0] ID_EX_imm16;
reg [25:0] ID_EX_imm26;

reg [4:0] ID_EX_RW;

/************ Execute Wires **********/
wire [31:0] extended_imm;
wire [31:0] alu_input_b;

/************ Execute Register **********/
reg EX_MEM_RegWrite;

reg [31:0] EX_MEM_alu_result;

reg EX_MEM_MemWrite;
reg EX_MEM_MemRead;
reg EX_MEM_MemtoReg;

reg [4:0] EX_MEM_RW;
reg [31:0] EX_MEM_bus_b;

/************ Memory Access Wires **********/
wire [31:0] data_out;
wire [31:0] bus_w;

/************ Memory Access Registers **********/
reg [4:0] MEM_WB_rw;
reg [31:0] MEM_WB_bus_w;
reg MEM_WB_regWrite;

/************ Instruction Fetch **********/

inst_mem instruction_memory (
  .addr(PC >> 2), // since memory is word addressed, we need to shift right by 2
  .clk(clk),
  .rst(~rst_n),
  .instruction(instruction)
  
);

assign stall = (instruction[31:26] == 6'h06);

assign redirect = ID_EX_J | (ID_EX_Beq & z) | (ID_EX_Bne & ~z); // if a jump instruction is active or a branch is taken, redirect the PC to the target address

counter pc_counter (
  .clk(clk),
  .rst_n(rst_n),

  .Beq(ID_EX_Beq),
  .Bne(ID_EX_Bne),

  .z(z),

  .branch_pc(ID_EX_PC),
  .branch_offset(extended_imm),

  .J(ID_EX_J),
  .Jr(ID_EX_Jr),

  .jump_imm(ID_EX_imm26),
  .jump_reg(ID_EX_bus_a),

  .Stall(stall),

  .current_pc(PC)
);

/************ Instruction Fetch / Instruction Decode Registers **********/

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    IF_ID_PC <= 32'b0;
    IF_ID_instruction <= 32'hFC000000; // NOP instruction
  end
  else begin
    IF_ID_PC <= PC;
    IF_ID_instruction <= (stall | redirect) ? 32'hFC000000 : instruction;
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

assign Jr = (IF_ID_instruction[31:26] == 6'h00) && (IF_ID_instruction[5:0] == 6'h08); // check if the instruction is a jump register instruction

Register register (
  .clk(clk),
  .rst_n(rst_n),
  .Ra(IF_ID_instruction[25:21]),
  .Rb(IF_ID_instruction[20:16]),
  .Rw(MEM_WB_rw),
  .bus_w(MEM_WB_bus_w),
  .regWrite(MEM_WB_regWrite),

  .bus_a(bus_a),
  .bus_b(bus_b)
);

// if regDst = 1, then write addresss comes from rd (r type instruction), if 0 then it comes from rt
assign write_addr = (J & RegWrite) ? 5'd31 : RegDst ? IF_ID_instruction[15:11] : IF_ID_instruction[20:16];

//assign write_addr = RegDst ? IF_ID_instruction[15:11] : IF_ID_instruction[20:16];

/************ Instruction Decode / Execute Registers **********/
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
    ID_EX_Jr <= 1'b0; // reset the jump register instruction flag

    ID_EX_alu_ctrl <= 4'b0;
    ID_EX_shamt <= 5'b0;

    ID_EX_bus_a <= 32'b0;
    ID_EX_bus_b <= 32'b0;
    
    ID_EX_imm16 <= 16'b0;
    ID_EX_imm26 <= 26'b0;
    
    ID_EX_RW <= 5'b0;
  end
  else if(redirect) begin
    ID_EX_RegWrite <= 1'b0;
    ID_EX_ExtOp <= 1'b0;
    ID_EX_ALUSrc <= 1'b0;

    ID_EX_MemWrite <= 1'b0;
    ID_EX_MemRead <= 1'b0;
    ID_EX_MemtoReg <= 1'b0;

    ID_EX_Beq <= 1'b0;
    ID_EX_Bne <= 1'b0;
    ID_EX_J <= 1'b0;
    ID_EX_Jr <= 1'b0;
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
    ID_EX_Jr <= Jr; // set the jump register instruction flag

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

assign alu_input_b = ID_EX_ALUSrc ? extended_imm : ID_EX_bus_b;

// ALU part
ALU alu (
.a(ID_EX_bus_a),
.b(alu_input_b),
.alu_ctrl(ID_EX_alu_ctrl),
.shamt(ID_EX_shamt),
.result(alu_result),
.zout(z)
);

assign extended_imm = ID_EX_ExtOp ?
    {16'b0, ID_EX_imm16} :
    {{16{ID_EX_imm16[15]}}, ID_EX_imm16};



/************ Execute / Memory Access **********/
always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    EX_MEM_RegWrite <= 1'b0;

    EX_MEM_alu_result <= 32'b0;

    EX_MEM_MemWrite <= 1'b0;
    EX_MEM_MemRead <= 1'b0;
    EX_MEM_MemtoReg <= 1'b0;

    EX_MEM_RW <= 5'b0;
    EX_MEM_bus_b <= 32'b0;
  end
  else begin    
    EX_MEM_RegWrite <= ID_EX_RegWrite;

    //EX_MEM_alu_result <= alu_result;
    EX_MEM_alu_result <= (ID_EX_J & ID_EX_RegWrite) ? (ID_EX_PC + 32'd4) : alu_result; 

    EX_MEM_MemWrite <= ID_EX_MemWrite;
    EX_MEM_MemRead <= ID_EX_MemRead;
    EX_MEM_MemtoReg <= ID_EX_MemtoReg;

    EX_MEM_RW <= ID_EX_RW;
    EX_MEM_bus_b <= ID_EX_bus_b;
  end
end

/************ Memory Access **********/

DataMemory data_memory (
  .clk(clk),
  .addr(EX_MEM_alu_result),
  .data_in(EX_MEM_bus_b),
  .mem_read(EX_MEM_MemRead),
  .mem_write(EX_MEM_MemWrite),
  .data_out(data_out)
);

assign bus_w = EX_MEM_MemtoReg ? data_out : EX_MEM_alu_result;


/************ Memory / Write Back Registers **********/

always @(posedge clk or negedge rst_n) begin
  if(!rst_n) begin
    MEM_WB_rw <= 5'b0;
    MEM_WB_bus_w <= 32'b0;
    MEM_WB_regWrite <= 1'b0;
  end
  else begin
    MEM_WB_rw <= EX_MEM_RW;
    MEM_WB_bus_w <= bus_w;
    MEM_WB_regWrite <= EX_MEM_RegWrite;
  end
end

endmodule
