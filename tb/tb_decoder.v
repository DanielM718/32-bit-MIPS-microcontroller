`timescale 1ns/1ps

module test_decoder;
reg [31:0] instruction [46:0];
reg [13:0] memory [46:0];

reg clk;
reg [5:0] address;

wire [31:0] op;
wire [13:0] expected, result;

wire RegDst, RegWrite, ExtOp, ALUSrc;
wire MemWrite, MemRead, MemtoReg;
wire Beq, Bne, J;
wire [3:0] ALUCtrl;

assign op = instruction[address];
assign expected = memory[address];

assign result = {RegDst, RegWrite, ExtOp, ALUSrc, 
    MemRead, MemWrite, MemtoReg, 
    Beq, Bne, J, ALUCtrl
};

initial begin
    $readmemh("tb/test_decoder/instruction.txt", instruction);
    $readmemh("tb/test_decoder/expected.txt", memory);

    clk = 0;
    address = 0;
end

always begin
    #5 clk = ~clk;
end

always @(posedge clk) begin
    if(expected !== result)
        $error("op=%h, received =%h ,expected = %h\n", op, result, expected);
    else
        $display($time, " correct results op=%h, result=%h\n", op, result);
    
    if(address == 46)
        $stop;
    else
        address <= address + 1;
end

decoder dut (
    .op(op),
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
endmodule