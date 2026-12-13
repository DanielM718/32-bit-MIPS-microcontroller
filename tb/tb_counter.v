`timescale 1ps/1ps 

module test_counter;

reg [31:0] expected_mem [0:16];
reg [7:0] control_mem [0:16];

reg [31:0] branch_pc_mem [0:16];
reg [31:0] branch_offset_mem [0:16];

reg [25:0] jump_imm_mem [0:16];
reg [31:0] jump_reg_mem [0:16];

reg clk;
reg [4:0] address;

wire [31:0] expected, current_pc;

wire [7:0] control;

wire rst_n;

wire Beq;
wire Bne;
wire z;

wire J;
wire Jr;

wire Stall;

wire [31:0] branch_pc;
wire [31:0] branch_offset;

wire [25:0] jump_imm;
wire [31:0] jump_reg;

// select the current test case based on the address
assign expected = expected_mem[address];
assign control = control_mem[address];

assign branch_pc = branch_pc_mem[address];
assign branch_offset = branch_offset_mem[address];

assign jump_imm = jump_imm_mem[address];
assign jump_reg = jump_reg_mem[address];

// extract control signals from the control bus
assign rst_n = control[6];
assign Beq = control[5];
assign Bne = control[4];
assign z = control[3];
assign J = control[2];
assign Jr = control[1];
assign Stall = control[0];

// initialize the testbench
initial begin
    $readmemh("tb/test_counter/expected.txt", expected_mem);
    $readmemh("tb/test_counter/control.txt", control_mem);
    $readmemh("tb/test_counter/branch_pc.txt", branch_pc_mem);
    $readmemh("tb/test_counter/branch_offset.txt", branch_offset_mem);
    $readmemh("tb/test_counter/jump_imm.txt", jump_imm_mem);
    $readmemh("tb/test_counter/jump_reg.txt", jump_reg_mem);

    clk = 0;
    address = 0;
end

// generate a clock with a period of 10ns 
always begin
    #5 clk = ~clk;
end

// check the result after each rising edge of the clock
always @(posedge clk) begin
    #1 //wait for the sequential PC register to update 
// compare the actual output with the expected output and report any errors
    if(expected !== current_pc)
        $error("Address=%0d, received =%h, expected = %h\n", address, current_pc, expected);
    else
        $display($time, " correct results address=%d, result=%h\n", address, current_pc);
// stop the simulation after all test cases have been checked
    if(address == 16)
        $stop;
    else
    // increment the address to select the next test case
        address <= address + 1;
end


// instantiate the counter module and connect it to the testbench signals
counter dut (
    .clk(clk),
    .rst_n(rst_n),
    .Beq(Beq),
    .Bne(Bne),
    .z(z),
    .branch_pc(branch_pc),
    .branch_offset(branch_offset),
    .J(J),
    .Jr(Jr),
    .jump_imm(jump_imm),
    .jump_reg(jump_reg),
    .Stall(Stall),
    .current_pc(current_pc)
);

endmodule
