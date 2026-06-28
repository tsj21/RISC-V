`timescale 1ns / 1ps

module if_stage(
    input         clk,
    input         rst,
    input         stall,
    input         flush,
    input  [31:0] jump_target,
    input         jump_en,
    output [31:0] pc,
    output [31:0] pc_plus4
);

reg [31:0] pc_reg;

assign pc_plus4 = pc_reg + 4;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        pc_reg <= 32'd0;
    end else if(!stall) begin
        if(jump_en) begin
            pc_reg <= jump_target;
        end else begin
            pc_reg <= pc_plus4;
        end
    end
end

assign pc = pc_reg;

endmodule
