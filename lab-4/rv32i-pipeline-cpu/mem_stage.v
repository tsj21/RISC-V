`timescale 1ns / 1ps

module mem_stage(
    input         clk,
    input         rst,
    input  [31:0] pc_in,
    input  [31:0] alu_result_in,
    input  [31:0] reg_b_in,
    input  [4:0]  rd_in,
    input         reg_we_in,
    input         mem_we_in,
    input         mem_re_in,
    input  [1:0]  wb_src_in,
    output [31:0] pc_out,
    output [31:0] alu_result_out,
    output [31:0] mem_data_out,
    output [4:0]  rd_out,
    output        reg_we_out,
    output [1:0]  wb_src_out
);

wire [31:0] mem_data_raw;

dmem dmem_unit(
    .clk(clk),
    .addr(alu_result_in),
    .data_in(reg_b_in),
    .we(mem_we_in),
    .re(mem_re_in),
    .data_out(mem_data_raw)
);

reg [31:0] pc_reg;
reg [31:0] alu_result_reg;
reg [31:0] mem_data_reg;
reg [4:0]  rd_reg;
reg        reg_we_reg;
reg [1:0]  wb_src_reg;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        pc_reg          <= 32'd0;
        alu_result_reg  <= 32'd0;
        mem_data_reg    <= 32'd0;
        rd_reg          <= 5'd0;
        reg_we_reg      <= 1'b0;
        wb_src_reg      <= 2'b00;
    end else begin
        pc_reg          <= pc_in;
        alu_result_reg  <= alu_result_in;
        mem_data_reg    <= mem_data_raw;
        rd_reg          <= rd_in;
        reg_we_reg      <= reg_we_in;
        wb_src_reg      <= wb_src_in;
    end
end

assign pc_out        = pc_reg;
assign alu_result_out = alu_result_reg;
assign mem_data_out  = mem_data_reg;
assign rd_out        = rd_reg;
assign reg_we_out    = reg_we_reg;
assign wb_src_out    = wb_src_reg;

endmodule
