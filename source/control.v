`include "ctrl_encode_def.v"

module control(
    input      [6:0]  opcode,
    input      [6:0]  funct7,
    input      [2:0]  funct3,
    input             zero,
    input             less,
    input             lessu,
    
    output reg        reg_write,
    output reg        mem_read,
    output reg        mem_write,
    output reg        branch,
    output reg        jump,
    output reg        alu_src,
    output reg [4:0]  alu_op,
    output reg [5:0]  ext_op,
    output reg [1:0]  wd_sel,
    output reg [2:0]  npco_op
);

wire [1:0] op_type;

assign op_type = {opcode[6], opcode[5]};

wire i_lui    = (opcode == 7'b0110111);
wire i_auipc  = (opcode == 7'b0010111);
wire i_jal    = (opcode == 7'b1101111);
wire i_jalr   = (opcode == 7'b1100111);
wire i_btype  = (opcode == 7'b1100011);
wire i_load   = (opcode == 7'b0000011);
wire i_store  = (opcode == 7'b0100011);
wire i_arithi = (opcode == 7'b0010011);
wire i_arithr = (opcode == 7'b0110011);

wire i_beq  = i_btype & (funct3 == 3'b000);
wire i_bne  = i_btype & (funct3 == 3'b001);
wire i_blt  = i_btype & (funct3 == 3'b100);
wire i_bge  = i_btype & (funct3 == 3'b101);
wire i_bltu = i_btype & (funct3 == 3'b110);
wire i_bgeu = i_btype & (funct3 == 3'b111);

wire i_addi  = i_arithi & (funct3 == 3'b000);
wire i_slti  = i_arithi & (funct3 == 3'b010);
wire i_sltiu = i_arithi & (funct3 == 3'b011);
wire i_xori  = i_arithi & (funct3 == 3'b100);
wire i_ori   = i_arithi & (funct3 == 3'b110);
wire i_andi  = i_arithi & (funct3 == 3'b111);
wire i_slli  = i_arithi & (funct3 == 3'b001) & (funct7 == 7'b0000000);
wire i_srli  = i_arithi & (funct3 == 3'b101) & (funct7 == 7'b0000000);
wire i_srai  = i_arithi & (funct3 == 3'b101) & (funct7 == 7'b0100000);

wire i_add   = i_arithr & (funct3 == 3'b000) & (funct7 == 7'b0000000);
wire i_sub   = i_arithr & (funct3 == 3'b000) & (funct7 == 7'b0100000);
wire i_sll   = i_arithr & (funct3 == 3'b001) & (funct7 == 7'b0000000);
wire i_slt   = i_arithr & (funct3 == 3'b010) & (funct7 == 7'b0000000);
wire i_sltu  = i_arithr & (funct3 == 3'b011) & (funct7 == 7'b0000000);
wire i_xor   = i_arithr & (funct3 == 3'b100) & (funct7 == 7'b0000000);
wire i_srl   = i_arithr & (funct3 == 3'b101) & (funct7 == 7'b0000000);
wire i_sra   = i_arithr & (funct3 == 3'b101) & (funct7 == 7'b0100000);
wire i_or    = i_arithr & (funct3 == 3'b110) & (funct7 == 7'b0000000);
wire i_and   = i_arithr & (funct3 == 3'b111) & (funct7 == 7'b0000000);

wire i_lw = i_load & (funct3 == 3'b010);
wire i_sw = i_store & (funct3 == 3'b010);

always @(*) begin
    reg_write = 1'b0;
    mem_read  = 1'b0;
    mem_write = 1'b0;
    branch    = 1'b0;
    jump      = 1'b0;
    alu_src   = 1'b0;
    alu_op    = `ALUOp_nop;
    ext_op    = 6'b0;
    wd_sel    = `WDSel_FromALU;
    npco_op   = `NPC_PLUS4;

    case (1'b1)
        i_lui: begin
            reg_write = 1'b1;
            alu_src   = 1'b1;
            alu_op    = `ALUOp_lui;
            ext_op    = `EXT_CTRL_UTYPE;
            wd_sel    = `WDSel_FromALU;
        end
        
        i_addi, i_slti, i_sltiu, i_xori, i_ori, i_andi, i_slli, i_srli, i_srai: begin
            reg_write = 1'b1;
            alu_src   = 1'b1;
            ext_op    = (funct3 == 3'b001 || funct3 == 3'b101) ? `EXT_CTRL_ITYPE_SHAMT : `EXT_CTRL_ITYPE;
            
            casex ({funct7, funct3})
                {7'b0000000, 3'b000}: alu_op = `ALUOp_add;
                {7'b0000000, 3'b001}: alu_op = `ALUOp_sll;
                {7'b0000000, 3'b010}: alu_op = `ALUOp_slt;
                {7'b0000000, 3'b011}: alu_op = `ALUOp_sltu;
                {7'b0000000, 3'b100}: alu_op = `ALUOp_xor;
                {7'b0000000, 3'b101}: alu_op = `ALUOp_srl;
                {7'b0100000, 3'b101}: alu_op = `ALUOp_sra;
                {7'b0000000, 3'b110}: alu_op = `ALUOp_or;
                {7'b0000000, 3'b111}: alu_op = `ALUOp_and;
                default:              alu_op = `ALUOp_add;
            endcase
        end
        
        i_add, i_sub, i_sll, i_slt, i_sltu, i_xor, i_srl, i_sra, i_or, i_and: begin
            reg_write = 1'b1;
            alu_src   = 1'b0;
            
            casex ({funct7, funct3})
                {7'b0000000, 3'b000}: alu_op = `ALUOp_add;
                {7'b0100000, 3'b000}: alu_op = `ALUOp_sub;
                {7'b0000000, 3'b001}: alu_op = `ALUOp_sll;
                {7'b0000000, 3'b010}: alu_op = `ALUOp_slt;
                {7'b0000000, 3'b011}: alu_op = `ALUOp_sltu;
                {7'b0000000, 3'b100}: alu_op = `ALUOp_xor;
                {7'b0000000, 3'b101}: alu_op = `ALUOp_srl;
                {7'b0100000, 3'b101}: alu_op = `ALUOp_sra;
                {7'b0000000, 3'b110}: alu_op = `ALUOp_or;
                {7'b0000000, 3'b111}: alu_op = `ALUOp_and;
                default:              alu_op = `ALUOp_add;
            endcase
        end
        
        i_lw: begin
            reg_write = 1'b1;
            mem_read  = 1'b1;
            alu_src   = 1'b1;
            alu_op    = `ALUOp_add;
            ext_op    = `EXT_CTRL_ITYPE;
            wd_sel    = `WDSel_FromMEM;
        end
        
        i_sw: begin
            mem_write = 1'b1;
            alu_src   = 1'b1;
            alu_op    = `ALUOp_add;
            ext_op    = `EXT_CTRL_STYPE;
        end
        
        i_beq: begin
            branch    = 1'b1;
            alu_src   = 1'b0;
            alu_op    = `ALUOp_sub;
            ext_op    = `EXT_CTRL_BTYPE;
            npco_op   = (zero) ? `NPC_BRANCH : `NPC_PLUS4;
        end
        
        i_bne: begin
            branch    = 1'b1;
            alu_src   = 1'b0;
            alu_op    = `ALUOp_sub;
            ext_op    = `EXT_CTRL_BTYPE;
            npco_op   = (!zero) ? `NPC_BRANCH : `NPC_PLUS4;
        end
        
        i_blt: begin
            branch    = 1'b1;
            alu_src   = 1'b0;
            alu_op    = `ALUOp_sub;
            ext_op    = `EXT_CTRL_BTYPE;
            npco_op   = (less) ? `NPC_BRANCH : `NPC_PLUS4;
        end
        
        i_bge: begin
            branch    = 1'b1;
            alu_src   = 1'b0;
            alu_op    = `ALUOp_sub;
            ext_op    = `EXT_CTRL_BTYPE;
            npco_op   = (!less) ? `NPC_BRANCH : `NPC_PLUS4;
        end
        
        i_bltu: begin
            branch    = 1'b1;
            alu_src   = 1'b0;
            alu_op    = `ALUOp_sub;
            ext_op    = `EXT_CTRL_BTYPE;
            npco_op   = (lessu) ? `NPC_BRANCH : `NPC_PLUS4;
        end
        
        i_bgeu: begin
            branch    = 1'b1;
            alu_src   = 1'b0;
            alu_op    = `ALUOp_sub;
            ext_op    = `EXT_CTRL_BTYPE;
            npco_op   = (!lessu) ? `NPC_BRANCH : `NPC_PLUS4;
        end
        
        i_jal: begin
            reg_write = 1'b1;
            jump      = 1'b1;
            ext_op    = `EXT_CTRL_JTYPE;
            wd_sel    = `WDSel_FromPC;
            npco_op   = `NPC_JUMP;
        end
        
        i_jalr: begin
            reg_write = 1'b1;
            jump      = 1'b1;
            alu_src   = 1'b1;
            alu_op    = `ALUOp_add;
            ext_op    = `EXT_CTRL_ITYPE;
            wd_sel    = `WDSel_FromPC;
            npco_op   = `NPC_JALR;
        end
        
        default: begin
        end
    endcase
end

endmodule
