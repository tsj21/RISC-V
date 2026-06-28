`timescale 1ns / 1ps

module ex_stage(
    input         clk,
    input         rst,
    input         flush,
    input  [31:0] pc_in,
    input  [31:0] reg_a_in,
    input  [31:0] reg_b_in,
    input  [31:0] imm_in,
    input  [4:0]  rs1_in,
    input  [4:0]  rs2_in,
    input  [4:0]  rd_in,
    input  [4:0]  alu_op_in,
    input         reg_we_in,
    input         alu_src_in,
    input         mem_we_in,
    input         mem_re_in,
    input  [1:0]  wb_src_in,
    input         branch_in,
    input         jump_in,
    input  [1:0]  forward_a,
    input  [1:0]  forward_b,
    input  [31:0] alu_result_mem,
    input  [31:0] wb_data,
    output [31:0] pc_out,
    output [31:0] alu_result,
    output [31:0] reg_b_out,
    output [4:0]  rd_out,
    output        reg_we_out,
    output        mem_we_out,
    output        mem_re_out,
    output [1:0]  wb_src_out,
    output        branch_out,
    output        jump_out,
    output        alu_zero,
    output [31:0] jump_target
);

localparam FW_NONE = 2'b00;
localparam FW_MEM  = 2'b01;
localparam FW_WB   = 2'b10;

reg [31:0] alu_a;
reg [31:0] alu_b;

always @(*) begin
    case(forward_a)
        FW_NONE: alu_a = reg_a_in;
        FW_MEM:  alu_a = alu_result_mem;
        FW_WB:   alu_a = wb_data;
        default: alu_a = reg_a_in;
    endcase

    case(forward_b)
        FW_NONE: alu_b = reg_b_in;
        FW_MEM:  alu_b = alu_result_mem;
        FW_WB:   alu_b = wb_data;
        default: alu_b = reg_b_in;
    endcase
end

wire [31:0] alu_b_final = alu_src_in ? imm_in : alu_b;

wire [31:0] alu_result_raw;
wire        alu_zero_raw;

alu alu_unit(
    .a(alu_a),
    .b(alu_b_final),
    .alu_op(alu_op_in),
    .result(alu_result_raw),
    .zero(alu_zero_raw)
);

assign jump_target = pc_in + imm_in;

reg [31:0] pc_reg;
reg [31:0] alu_result_reg;
reg [31:0] reg_b_reg;
reg [4:0]  rd_reg;
reg        reg_we_reg;
reg        mem_we_reg;
reg        mem_re_reg;
reg [1:0]  wb_src_reg;
reg        branch_reg;
reg        jump_reg;
reg        alu_zero_reg;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        pc_reg         <= 32'd0;
        alu_result_reg <= 32'd0;
        reg_b_reg      <= 32'd0;
        rd_reg         <= 5'd0;
        reg_we_reg     <= 1'b0;
        mem_we_reg     <= 1'b0;
        mem_re_reg     <= 1'b0;
        wb_src_reg     <= 2'b00;
        branch_reg     <= 1'b0;
        jump_reg       <= 1'b0;
        alu_zero_reg   <= 1'b0;
    end else begin
        if(flush) begin
            pc_reg         <= 32'd0;
            alu_result_reg <= 32'd0;
            reg_b_reg      <= 32'd0;
            rd_reg         <= 5'd0;
            reg_we_reg     <= 1'b0;
            mem_we_reg     <= 1'b0;
            mem_re_reg     <= 1'b0;
            wb_src_reg     <= 2'b00;
            branch_reg     <= 1'b0;
            jump_reg       <= 1'b0;
            alu_zero_reg   <= 1'b0;
        end else begin
            pc_reg         <= pc_in;
            alu_result_reg <= alu_result_raw;
            reg_b_reg      <= alu_b;
            rd_reg         <= rd_in;
            reg_we_reg     <= reg_we_in;
            mem_we_reg     <= mem_we_in;
            mem_re_reg     <= mem_re_in;
            wb_src_reg     <= wb_src_in;
            branch_reg     <= branch_in;
            jump_reg       <= jump_in;
            alu_zero_reg   <= alu_zero_raw;
        end
    end
end

assign pc_out       = pc_reg;
assign alu_result   = alu_result_reg;
assign reg_b_out    = reg_b_reg;
assign rd_out       = rd_reg;
assign reg_we_out   = reg_we_reg;
assign mem_we_out   = mem_we_reg;
assign mem_re_out   = mem_re_reg;
assign wb_src_out   = wb_src_reg;
assign branch_out   = branch_reg;
assign jump_out     = jump_reg;
assign alu_zero     = alu_zero_reg;

endmodule
