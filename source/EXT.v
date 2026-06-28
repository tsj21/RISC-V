`include "ctrl_encode_def.v"

module ext(
    input      [31:0]  instr,
    input      [5:0]   ext_op,
    output reg [31:0]  imm
);

wire [11:0] i_imm = instr[31:20];
wire [11:0] s_imm = {instr[31:25], instr[11:7]};
wire [11:0] b_imm = {instr[31], instr[7], instr[30:25], instr[11:8]};
wire [19:0] u_imm = instr[31:12];
wire [19:0] j_imm = {instr[31], instr[19:12], instr[20], instr[30:21]};

always @(*) begin
    case (ext_op)
        `EXT_CTRL_ITYPE:       imm = {{20{i_imm[11]}}, i_imm};
        `EXT_CTRL_ITYPE_SHAMT: imm = {{27{i_imm[4]}}, i_imm[4:0]};
        `EXT_CTRL_STYPE:       imm = {{20{s_imm[11]}}, s_imm};
        `EXT_CTRL_BTYPE:       imm = {{19{b_imm[11]}}, b_imm, 1'b0};
        `EXT_CTRL_UTYPE:       imm = {u_imm, 12'b0};
        `EXT_CTRL_JTYPE:       imm = {{11{j_imm[19]}}, j_imm, 1'b0};
        default:               imm = 32'b0;
    endcase
end

endmodule
