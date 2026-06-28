`timescale 1ns / 1ps

module ext(
    input  [31:0] instr,
    input  [2:0]  ext_op,
    output reg [31:0] imm
);

localparam EXT_I = 3'b000;
localparam EXT_S = 3'b001;
localparam EXT_B = 3'b010;
localparam EXT_U = 3'b011;
localparam EXT_J = 3'b100;

wire [11:0] i_imm = instr[31:20];
wire [11:0] s_imm = {instr[31:25], instr[11:7]};
wire [11:0] b_imm = {instr[31], instr[7], instr[30:25], instr[11:8]};
wire [19:0] u_imm = instr[31:12];
wire [19:0] j_imm = {instr[31], instr[19:12], instr[20], instr[30:21]};

always @(*) begin
    case(ext_op)
        EXT_I: imm = {{20{i_imm[11]}}, i_imm};
        EXT_S: imm = {{20{s_imm[11]}}, s_imm};
        EXT_B: imm = {{19{b_imm[11]}}, b_imm, 1'b0};
        EXT_U: imm = {u_imm, 12'b0};
        EXT_J: imm = {{11{j_imm[19]}}, j_imm, 1'b0};
        default: imm = 32'd0;
    endcase
end

endmodule
