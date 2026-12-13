`timescale 1ns/1ps

module counter (

input wire clk, 
input wire rst_n, 

input wire Beq, 
input wire Bne, 

// zero flag 
input wire z, 

// address of the branch instruction   
input wire [31:0] branch_pc, 

// immediate branch offset 
input wire [31:0] branch_offset,

input wire J, 
input wire Jr, 

// 26-bit immediate address for J and JAL 
input wire [25:0] jump_imm, 
// for JR 
input wire [31:0] jump_reg, 

input wire Stall,

output reg [31:0] current_pc 

);
wire [31:0] pc_inc;
wire [31:0] next_pc;

wire branch_taken; // if branch condition is satisfied 
wire [31:0] branch_target; // address to jump to if a branch is taken  


wire [31:0] jump_addr; // extended imm jump address for J and JAL - converts 26-bit imm to 32 bit addr 
wire [31:0] jump_target; // selected jump target for J, JAL, JR - selects between imm addr and reg addr 

// ============= PC Incrementer ============= //

assign pc_inc = current_pc + 32'd4; // increment PC by 4 to get next instruction address

// ============= branch conditions =========== / 
assign branch_taken = (Beq & z) | (Bne & ~z); 

// =============== branch target =============== / 
assign branch_target = branch_pc + 32'd4 + (branch_offset << 2); // since memory is word addressed
// we need to shift left by 2

// ================= Jump Address ============ / 

wire [31:0] branch_pc_inc;

assign branch_pc_inc = branch_pc + 32'd4;

assign jump_addr = {branch_pc_inc[31:28], jump_imm, 2'b00}; 
// Shift the 26-bit jump immediate left by 2 to obtain
// a word aligned byte address.
//
// Preserve the upper 4 bits of PC + 4 to identify
// the current 256 MiB address region.

// assign jump_addr = {6'b0, jump_imm};

// ================ Jump Target Selection =============== / 
// JR uses addr stored in reg rs, J & JAL use imm jump addr 
assign jump_target = Jr ? jump_reg : jump_addr; 

// =============== Next PC Selection ========== / 
// if jump instruction is active select jump_target
// else if a branch is taken select branch_target
// else if stall keep current instruction addr
// else continue normally 

// since jump and branch taken is determined in the EX stage,
// it would be older than a stall which is determined in the IF stage.
assign next_pc = J ? jump_target : 
                 branch_taken ? branch_target : 
                 Stall ? current_pc :
                 pc_inc;

// assign next_pc = Stall ? current_pc : 
//                  J ? jump_target : 
//                  branch_taken ? branch_target : 
//                  pc_inc; 


// ==================== sequential PC register ================= // 

// sequential PC reg 
// change when rising clock or when reset falls 
always @(posedge clk or negedge rst_n) begin

// if pc is active set pc address to 0, else store the next instruction address 
    if (!rst_n) begin
        current_pc <= 32'b0;
    end
    else begin
        current_pc <= next_pc;
    end 
end 
endmodule
