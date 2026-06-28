`timescale 1ns / 1ps

module id_stage(
    input         clk,
    input         rst,
    input         stall,
    input         flush,
    input  [31:0] pc_in,
    input  [31:0] instr_in,
    input  [31:0] wb_data,
    input  [4:0]  wb_addr,
    input         wb_we,
    output [31:0] pc_out,
    output [31:0] instr_out,
    output [31:0] reg_a,
    output [31:0] reg_b,
    output [31:0] imm,
    output [4:0]  rs1,
    output [4:0]  rs2,
    output [4:0]  rd,
    output [4:0]  alu_op,
    output        reg_we,
    output        alu_src,
    output        mem_we,
    output        mem_re,
    output [1:0]  wb_src,
    output        branch,
    output        jump
);

wire [6:0] opcode = instr_in[6:0];
wire [2:0] funct3 = instr_in[14:12];
wire [6:0] funct7 = instr_in[31:25];

assign rs1 = instr_in[19:15];
assign rs2 = instr_in[24:20];
assign rd = instr_in[11:7];

wire [31:0] reg_a_raw, reg_b_raw;
wire [31:0] imm_raw;
wire [4:0]  alu_op_raw;
wire        reg_we_raw;
wire        alu_src_raw;
wire        mem_we_raw;
wire        mem_re_raw;
wire [1:0]  wb_src_raw;
wire        branch_raw;
wire        jump_raw;

regfile reg_file(
    .clk(clk),
    .rst(rst),
    .we(wb_we),
    .addr_a(rs1),
    .addr_b(rs2),
    .addr_w(wb_addr),
    .data_w(wb_data),
    .data_a(reg_a_raw),
    .data_b(reg_b_raw)
);

ext ext_unit(
    .instr(instr_in),
    .ext_op(3'b000),
    .imm(imm_raw)
);

ctrl ctrl_unit(
    .opcode(opcode),
    .funct3(funct3),
    .funct7(funct7),
    .alu_op(alu_op_raw),
    .ext_op(),
    .reg_we(reg_we_raw),
    .alu_src(alu_src_raw),
    .mem_we(mem_we_raw),
    .mem_re(mem_re_raw),
    .wb_src(wb_src_raw),
    .branch(branch_raw),
    .jump(jump_raw)
);

reg [31:0] pc_reg;
reg [31:0] instr_reg;
reg [31:0] reg_a_reg;
reg [31:0] reg_b_reg;
reg [31:0] imm_reg;
reg [4:0]  alu_op_reg;
reg        reg_we_reg;
reg        alu_src_reg;
reg        mem_we_reg;
reg        mem_re_reg;
reg [1:0]  wb_src_reg;
reg        branch_reg;
reg        jump_reg;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        pc_reg      <= 32'd0;
        instr_reg   <= 32'd0;
        reg_a_reg   <= 32'd0;
        reg_b_reg   <= 32'd0;
        imm_reg     <= 32'd0;
        alu_op_reg  <= 5'd0;
        reg_we_reg  <= 1'b0;
        alu_src_reg <= 1'b0;
        mem_we_reg  <= 1'b0;
        mem_re_reg  <= 1'b0;
        wb_src_reg  <= 2'b00;
        branch_reg  <= 1'b0;
        jump_reg    <= 1'b0;
    end else if(!stall) begin
        if(flush) begin
            pc_reg      <= 32'd0;
            instr_reg   <= 32'd0;
            reg_a_reg   <= 32'd0;
            reg_b_reg   <= 32'd0;
            imm_reg     <= 32'd0;
            alu_op_reg  <= 5'd0;
            reg_we_reg  <= 1'b0;
            alu_src_reg <= 1'b0;
            mem_we_reg  <= 1'b0;
            mem_re_reg  <= 1'b0;
            wb_src_reg  <= 2'b00;
            branch_reg  <= 1'b0;
            jump_reg    <= 1'b0;
        end else begin
            pc_reg      <= pc_in;
            instr_reg   <= instr_in;
            reg_a_reg   <= reg_a_raw;
            reg_b_reg   <= reg_b_raw;
            imm_reg     <= imm_raw;
            alu_op_reg  <= alu_op_raw;
            reg_we_reg  <= reg_we_raw;
            alu_src_reg <= alu_src_raw;
            mem_we_reg  <= mem_we_raw;
            mem_re_reg  <= mem_re_raw;
            wb_src_reg  <= wb_src_raw;
            branch_reg  <= branch_raw;
            jump_reg    <= jump_raw;
        end
    end
end

assign pc_out   = pc_reg;
assign instr_out = instr_reg;
assign reg_a    = reg_a_reg;
assign reg_b    = reg_b_reg;
assign imm      = imm_reg;
assign alu_op   = alu_op_reg;
assign reg_we   = reg_we_reg;
assign alu_src  = alu_src_reg;
assign mem_we   = mem_we_reg;
assign mem_re   = mem_re_reg;
assign wb_src   = wb_src_reg;
assign branch   = branch_reg;
assign jump     = jump_reg;

endmodule
