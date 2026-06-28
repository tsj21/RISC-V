`include "ctrl_encode_def.v"

module alu(
    input  signed [31:0] a,
    input  signed [31:0] b,
    input         [4:0]  alu_op,
    output reg signed [31:0] c,
    output reg          zero,
    output reg          less,
    output reg          lessu
);

always @(*) begin
    case (alu_op)
        `ALUOp_add:    c = a + b;
        `ALUOp_sub:    c = a - b;
        `ALUOp_xor:    c = a ^ b;
        `ALUOp_or:     c = a | b;
        `ALUOp_and:    c = a & b;
        `ALUOp_sll:    c = a << b[4:0];
        `ALUOp_srl:    c = a >> b[4:0];
        `ALUOp_sra:    c = a >>> b[4:0];
        `ALUOp_slt:    c = (a < b) ? 32'd1 : 32'd0;
        `ALUOp_sltu:   c = ($unsigned(a) < $unsigned(b)) ? 32'd1 : 32'd0;
        `ALUOp_lui:    c = b;
        default:       c = a;
    endcase
    
    zero = (c == 32'd0);
    less = (a < b);
    lessu = ($unsigned(a) < $unsigned(b));
end

endmodule
