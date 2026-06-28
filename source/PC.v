`include "ctrl_encode_def.v"

module pc(
    input             clk,
    input             rst_n,
    input             en,
    input      [2:0]  npco_op,
    input      [31:0] branch_target,
    input      [31:0] jump_target,
    input      [31:0] jalr_target,
    output reg [31:0] pc
);

always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        pc <= 32'h00000000;
    end else if (en) begin
        case (npco_op)
            `NPC_PLUS4:  pc <= pc + 4;
            `NPC_BRANCH: pc <= branch_target;
            `NPC_JUMP:   pc <= jump_target;
            `NPC_JALR:   pc <= jalr_target;
            default:     pc <= pc + 4;
        endcase
    end
end

endmodule
