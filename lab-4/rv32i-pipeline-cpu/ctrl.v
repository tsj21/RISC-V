`timescale 1ns / 1ps

module ctrl(
    input  [6:0] opcode,
    input  [2:0] funct3,
    input  [6:0] funct7,
    output reg [4:0] alu_op,
    output reg [2:0] ext_op,
    output reg       reg_we,
    output reg       alu_src,
    output reg       mem_we,
    output reg       mem_re,
    output reg [1:0] wb_src,
    output reg       branch,
    output reg       jump
);

localparam OP_R      = 7'b0110011;
localparam OP_I_ALU  = 7'b0010011;
localparam OP_I_LOAD = 7'b0000011;
localparam OP_S      = 7'b0100011;
localparam OP_B      = 7'b1100011;
localparam OP_U_LUI  = 7'b0110111;
localparam OP_U_AUIPC= 7'b0010111;
localparam OP_J_JAL  = 7'b1101111;
localparam OP_J_JALR = 7'b1100111;

localparam ALU_ADD = 5'b00000;
localparam ALU_SUB = 5'b00001;
localparam ALU_SLL = 5'b00010;
localparam ALU_SLT = 5'b00011;
localparam ALU_SLTU= 5'b00100;
localparam ALU_XOR = 5'b00101;
localparam ALU_SRL = 5'b00110;
localparam ALU_SRA = 5'b00111;
localparam ALU_OR  = 5'b01000;
localparam ALU_AND = 5'b01001;

localparam EXT_I = 3'b000;
localparam EXT_S = 3'b001;
localparam EXT_B = 3'b010;
localparam EXT_U = 3'b011;
localparam EXT_J = 3'b100;

localparam WB_ALU   = 2'b00;
localparam WB_MEM   = 2'b01;
localparam WB_PC4   = 2'b10;

always @(*) begin
    reg_we   = 1'b0;
    alu_src  = 1'b0;
    mem_we   = 1'b0;
    mem_re   = 1'b0;
    wb_src   = WB_ALU;
    branch   = 1'b0;
    jump     = 1'b0;
    alu_op   = ALU_ADD;
    ext_op   = EXT_I;

    case(opcode)
        OP_R: begin
            reg_we = 1'b1;
            case(funct3)
                3'b000: alu_op = (funct7[5]) ? ALU_SUB : ALU_ADD;
                3'b001: alu_op = ALU_SLL;
                3'b010: alu_op = ALU_SLT;
                3'b011: alu_op = ALU_SLTU;
                3'b100: alu_op = ALU_XOR;
                3'b101: alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL;
                3'b110: alu_op = ALU_OR;
                3'b111: alu_op = ALU_AND;
            endcase
        end

        OP_I_ALU: begin
            reg_we = 1'b1;
            alu_src = 1'b1;
            ext_op = EXT_I;
            case(funct3)
                3'b000: alu_op = ALU_ADD;
                3'b001: alu_op = ALU_SLL;
                3'b010: alu_op = ALU_SLT;
                3'b011: alu_op = ALU_SLTU;
                3'b100: alu_op = ALU_XOR;
                3'b101: alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL;
                3'b110: alu_op = ALU_OR;
                3'b111: alu_op = ALU_AND;
            endcase
        end

        OP_I_LOAD: begin
            reg_we = 1'b1;
            alu_src = 1'b1;
            mem_re = 1'b1;
            wb_src = WB_MEM;
            alu_op = ALU_ADD;
            ext_op = EXT_I;
        end

        OP_S: begin
            alu_src = 1'b1;
            mem_we = 1'b1;
            alu_op = ALU_ADD;
            ext_op = EXT_S;
        end

        OP_B: begin
            branch = 1'b1;
            alu_op = ALU_SUB;
            ext_op = EXT_B;
        end

        OP_U_LUI: begin
            reg_we = 1'b1;
            alu_src = 1'b1;
            alu_op = ALU_ADD;
            ext_op = EXT_U;
        end

        OP_U_AUIPC: begin
            reg_we = 1'b1;
            alu_src = 1'b1;
            alu_op = ALU_ADD;
            ext_op = EXT_U;
        end

        OP_J_JAL: begin
            reg_we = 1'b1;
            jump = 1'b1;
            wb_src = WB_PC4;
            ext_op = EXT_J;
        end

        OP_J_JALR: begin
            reg_we = 1'b1;
            jump = 1'b1;
            alu_src = 1'b1;
            wb_src = WB_PC4;
            alu_op = ALU_ADD;
            ext_op = EXT_I;
        end
    endcase
end

endmodule
