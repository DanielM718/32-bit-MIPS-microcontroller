module decoder (
    // full instruction
    input wire [31:0] op,

    // register file control output
    output reg RegDst,
    output reg RegWrite,
    output reg ExtOp,
    output reg ALUSrc, 

    // Main data memory controls
    output reg MemWrite,
    output reg MemRead,
    output reg MemtoReg,

    // branch controls
    output reg Beq,
    output reg Bne,
    output reg J,

    // ALU controls
    output reg [3:0] ALUCtrl
);

wire [5:0] opcode = op[31:26];
wire [5:0] funct = op[5:0];

always @(*) begin
    // Default values for control signals
    RegDst = 1'b0;
    RegWrite = 1'b0;
    ExtOp = 1'b0; // default to sign extension
    ALUSrc = 1'b0;

    MemRead = 1'b0;
    MemWrite = 1'b0;
    MemtoReg = 1'b0;

    Beq = 1'b0;
    Bne = 1'b0;
    J = 1'b0;

    ALUCtrl = 4'b0000;
    
    case (opcode)
        // r-type instructions
        6'h00: begin
            RegDst = 1'b1;
            case(funct)
                6'h20: begin // add
                    RegWrite = 1'b1;
                end
                6'h24: begin // and
                    ALUCtrl = 4'b0100;
                    RegWrite = 1'b1;
                end
                6'h08: begin // jump to register 
                    J = 1'b1;
                end
                6'h22: begin // sub
                    ALUCtrl = 4'b0010;
                    RegWrite = 1'b1;
                end
                6'h27: begin // nor
                    ALUCtrl = 4'b0101;
                    RegWrite = 1'b1;
                end
                6'h00: begin // shift logical left
                    ALUCtrl = 4'b1010;
                    RegWrite = 1'b1;
                end
                6'h02: begin // shift logical right
                    ALUCtrl = 4'b1011;
                    RegWrite = 1'b1;
                end
                default: begin
                end
            endcase
        end
        // I-type instructions
        6'h08: begin // add immediate
            RegWrite = 1'b1;
            ALUSrc = 1'b1;

        end
        6'h0C: begin // and immediate
            RegWrite = 1'b1;
            ExtOp = 1'b1; // zero extension
            ALUSrc = 1'b1;

            ALUCtrl = 4'b0100;
        end
        6'h04: begin // branch equal immediate
            Beq = 1'b1;
            ALUCtrl = 4'b0010;
        end
        6'h05: begin // branch not equal immediate
            Bne = 1'b1;
            ALUCtrl = 4'b0010;
        end
        6'h30: begin // Load (LD) immediate
            RegWrite = 1'b1;
            ALUSrc = 1'b1;

            MemRead = 1'b1;
            MemtoReg = 1'b1;
        end
        6'h2B: begin // store (ST) immediate
            ALUSrc = 1'b1;
            MemWrite = 1'b1;
        end
        6'h3F: begin // no op
        end
        6'h06: begin // stall immediate // we'll need other logic to handle stall
        end

        //branch instructions 
        6'h02: begin // jump
            J = 1'b1;
        end
        6'h03: begin // jump Link (saves address i think)
            RegWrite = 1'b1; // store in register
            J = 1'b1;
        end
        default: begin
        end
    endcase
end

endmodule
