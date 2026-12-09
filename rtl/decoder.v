module decoder (
    // clock reset
    input wire clk,
    input wire rst_n,

    // full instruction
    input wire [31:0] op,

    // register file control output
    output wire RegDst,
    output wire RegWrite,
    output wire ExtOp,
    output wire ALUSrc, 

    // Main data memory controls
    output wire MemWrite,
    output wire MemRead,
    output wire MemtoReg,

    // branch controls
    output wire Beq,
    output wire Bne,
    output wire J,

    // ALU controls
    output wire [3:0] ALUCtrl
);

assign wire opcode [5:0] = op[31:30];
assign wire funct [5:0] = op[5:0];

always @(posedge clk)
begin
if (rst_n)
begin:
    pass
end
else
begin:
    case (opcode)
        // r-type instructions
        6'h00: begin
            case(funct):
                6'h20: begin // add
                end
                6'h24: begin // and
                end
                6'h08: begin // jump register 
                end
                6'h22: begin // sub
                end
                6'h27: begin // nor
                end
                6'h00: begin // shift maybe logical left
                end
                6'h02: begin // shift maybe logical right
                end
            endcase

        end
        // I-type instructions
        6'h08: begin // add immediate
        end
        6'h0C: begin // and immediate
        end
        6'h04: begin // branch immediate
        end
        6'h05: begin // branch not equal immediate
        end
        6'h30: begin // Load (LD) immediate
        end
        6'h2B: begin // store (ST) immediate
        end
        6'h3F: begin // no op
        end
        6'h06: begin // stall immediate
        end

        //branch instructions 
        6'h02: begin // jump
        end
        6'h03: begin // jump Link (saves address i think)
        end
    endcase


end

end


endmodule
