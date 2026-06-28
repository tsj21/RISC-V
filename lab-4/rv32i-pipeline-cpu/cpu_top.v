`timescale 1ns / 1ps

module cpu_top(
    input         clk,
    input         rst
);

// IF Stage
reg [31:0] pc_reg;
wire [31:0] pc_plus4 = pc_reg + 4;
wire [31:0] instr;

wire [31:0] jump_target;
wire        jump_en;

wire stall_pc;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        pc_reg <= 32'd0;
    end else if(!stall_pc) begin
        if(jump_en) begin
            pc_reg <= jump_target;
        end else begin
            pc_reg <= pc_plus4;
        end
    end
end

imem imem_unit(
    .addr(pc_reg),
    .data(instr)
);

// IF/ID Pipeline Register
reg [31:0] pc_if_id;
reg [31:0] instr_if_id;
wire stall_if_id;
wire flush_if_id;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        pc_if_id    <= 32'd0;
        instr_if_id <= 32'd0;
    end else if(!stall_if_id) begin
        if(flush_if_id) begin
            pc_if_id    <= 32'd0;
            instr_if_id <= 32'd0;
        end else begin
            pc_if_id    <= pc_reg;
            instr_if_id <= instr;
        end
    end
end

// ID Stage
wire [6:0] opcode = instr_if_id[6:0];
wire [2:0] funct3 = instr_if_id[14:12];
wire [6:0] funct7 = instr_if_id[31:25];
wire [4:0] rs1 = instr_if_id[19:15];
wire [4:0] rs2 = instr_if_id[24:20];
wire [4:0] rd = instr_if_id[11:7];

wire [31:0] reg_a, reg_b;
wire [31:0] imm;

wire [4:0]  alu_op;
wire        reg_we;
wire        alu_src;
wire        mem_we;
wire        mem_re;
wire [1:0]  wb_src;
wire        branch;
wire        jump;
wire [2:0]  ext_op;

wire [31:0] wb_data;
wire [4:0]  wb_addr;
wire        wb_we;

regfile reg_file(
    .clk(clk),
    .rst(rst),
    .we(wb_we),
    .addr_a(rs1),
    .addr_b(rs2),
    .addr_w(wb_addr),
    .data_w(wb_data),
    .data_a(reg_a),
    .data_b(reg_b)
);

ext ext_unit(
    .instr(instr_if_id),
    .ext_op(ext_op),
    .imm(imm)
);

ctrl ctrl_unit(
    .opcode(opcode),
    .funct3(funct3),
    .funct7(funct7),
    .alu_op(alu_op),
    .ext_op(ext_op),
    .reg_we(reg_we),
    .alu_src(alu_src),
    .mem_we(mem_we),
    .mem_re(mem_re),
    .wb_src(wb_src),
    .branch(branch),
    .jump(jump)
);

// ID/EX Pipeline Register
reg [31:0] pc_id_ex;
reg [31:0] reg_a_id_ex;
reg [31:0] reg_b_id_ex;
reg [31:0] imm_id_ex;
reg [4:0]  rs1_id_ex;
reg [4:0]  rs2_id_ex;
reg [4:0]  rd_id_ex;
reg [4:0]  alu_op_id_ex;
reg        reg_we_id_ex;
reg        alu_src_id_ex;
reg        mem_we_id_ex;
reg        mem_re_id_ex;
reg [1:0]  wb_src_id_ex;
reg        branch_id_ex;
reg        jump_id_ex;

wire flush_id_ex;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        pc_id_ex      <= 32'd0;
        reg_a_id_ex   <= 32'd0;
        reg_b_id_ex   <= 32'd0;
        imm_id_ex     <= 32'd0;
        rs1_id_ex     <= 5'd0;
        rs2_id_ex     <= 5'd0;
        rd_id_ex      <= 5'd0;
        alu_op_id_ex  <= 5'd0;
        reg_we_id_ex  <= 1'b0;
        alu_src_id_ex <= 1'b0;
        mem_we_id_ex  <= 1'b0;
        mem_re_id_ex  <= 1'b0;
        wb_src_id_ex  <= 2'b00;
        branch_id_ex  <= 1'b0;
        jump_id_ex    <= 1'b0;
    end else if(!stall_if_id) begin
        if(flush_id_ex) begin
            pc_id_ex      <= 32'd0;
            reg_a_id_ex   <= 32'd0;
            reg_b_id_ex   <= 32'd0;
            imm_id_ex     <= 32'd0;
            rs1_id_ex     <= 5'd0;
            rs2_id_ex     <= 5'd0;
            rd_id_ex      <= 5'd0;
            alu_op_id_ex  <= 5'd0;
            reg_we_id_ex  <= 1'b0;
            alu_src_id_ex <= 1'b0;
            mem_we_id_ex  <= 1'b0;
            mem_re_id_ex  <= 1'b0;
            wb_src_id_ex  <= 2'b00;
            branch_id_ex  <= 1'b0;
            jump_id_ex    <= 1'b0;
        end else begin
            pc_id_ex      <= pc_if_id;
            reg_a_id_ex   <= reg_a;
            reg_b_id_ex   <= reg_b;
            imm_id_ex     <= imm;
            rs1_id_ex     <= rs1;
            rs2_id_ex     <= rs2;
            rd_id_ex      <= rd;
            alu_op_id_ex  <= alu_op;
            reg_we_id_ex  <= reg_we;
            alu_src_id_ex <= alu_src;
            mem_we_id_ex  <= mem_we;
            mem_re_id_ex  <= mem_re;
            wb_src_id_ex  <= wb_src;
            branch_id_ex  <= branch;
            jump_id_ex    <= jump;
        end
    end
end

// Hazard Unit
wire [1:0] forward_a;
wire [1:0] forward_b;
wire [4:0] rd_mem;
wire [4:0] rd_wb;
wire       reg_we_mem;
wire       reg_we_wb;
wire       alu_zero;

hazard_unit hazard_unit(
    .rs1_id(rs1),
    .rs2_id(rs2),
    .rs1_ex(rs1_id_ex),
    .rs2_ex(rs2_id_ex),
    .rd_ex(rd_id_ex),
    .rd_mem(rd_mem),
    .rd_wb(rd_wb),
    .mem_re_id(mem_re),
    .mem_re_ex(mem_re_id_ex),
    .mem_re_mem(mem_re_ex_mem),
    .reg_we_ex(reg_we_id_ex),
    .reg_we_mem(reg_we_mem),
    .reg_we_wb(reg_we_wb),
    .branch_ex(branch_id_ex),
    .jump_ex(jump_id_ex),
    .branch_taken_ex(branch_id_ex && alu_zero),
    .stall_if_id(stall_if_id),
    .stall_pc(stall_pc),
    .flush_id_ex(flush_id_ex),
    .flush_if_id(flush_if_id),
    .forward_a(forward_a),
    .forward_b(forward_b)
);

// EX Stage
wire [31:0] alu_a;
wire [31:0] alu_b;

assign alu_a = (forward_a == 2'b01) ? alu_result_mem : 
               (forward_a == 2'b10) ? wb_data : reg_a_id_ex;
assign alu_b = (forward_b == 2'b01) ? alu_result_mem : 
               (forward_b == 2'b10) ? wb_data : reg_b_id_ex;

wire [31:0] alu_b_final = alu_src_id_ex ? imm_id_ex : alu_b;

wire [31:0] alu_result_ex;

alu alu_unit(
    .a(alu_a),
    .b(alu_b_final),
    .alu_op(alu_op_id_ex),
    .result(alu_result_ex),
    .zero(alu_zero)
);

assign jump_target = pc_id_ex + imm_id_ex;
assign jump_en = (branch_id_ex && alu_zero) || jump_id_ex;

// EX/MEM Pipeline Register
reg [31:0] pc_ex_mem;
reg [31:0] alu_result_ex_mem;
reg [31:0] reg_b_ex_mem;
reg [4:0]  rd_ex_mem;
reg        reg_we_ex_mem;
reg        mem_we_ex_mem;
reg        mem_re_ex_mem;
reg [1:0]  wb_src_ex_mem;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        pc_ex_mem          <= 32'd0;
        alu_result_ex_mem  <= 32'd0;
        reg_b_ex_mem       <= 32'd0;
        rd_ex_mem          <= 5'd0;
        reg_we_ex_mem      <= 1'b0;
        mem_we_ex_mem      <= 1'b0;
        mem_re_ex_mem      <= 1'b0;
        wb_src_ex_mem      <= 2'b00;
    end else begin
        pc_ex_mem          <= pc_id_ex;
        alu_result_ex_mem  <= alu_result_ex;
        reg_b_ex_mem       <= alu_b;
        rd_ex_mem          <= rd_id_ex;
        reg_we_ex_mem      <= reg_we_id_ex;
        mem_we_ex_mem      <= mem_we_id_ex;
        mem_re_ex_mem      <= mem_re_id_ex;
        wb_src_ex_mem      <= wb_src_id_ex;
    end
end

assign rd_mem = rd_ex_mem;
assign reg_we_mem = reg_we_ex_mem;
wire [31:0] alu_result_mem = alu_result_ex_mem;

// MEM Stage
wire [31:0] mem_data;

dmem dmem_unit(
    .clk(clk),
    .addr(alu_result_ex_mem),
    .data_in(reg_b_ex_mem),
    .we(mem_we_ex_mem),
    .re(mem_re_ex_mem),
    .data_out(mem_data)
);

// MEM/WB Pipeline Register
reg [31:0] pc_mem_wb;
reg [31:0] alu_result_mem_wb;
reg [31:0] mem_data_mem_wb;
reg [4:0]  rd_mem_wb;
reg        reg_we_mem_wb;
reg [1:0]  wb_src_mem_wb;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        pc_mem_wb         <= 32'd0;
        alu_result_mem_wb <= 32'd0;
        mem_data_mem_wb   <= 32'd0;
        rd_mem_wb         <= 5'd0;
        reg_we_mem_wb     <= 1'b0;
        wb_src_mem_wb     <= 2'b00;
    end else begin
        pc_mem_wb         <= pc_ex_mem;
        alu_result_mem_wb <= alu_result_ex_mem;
        mem_data_mem_wb   <= mem_data;
        rd_mem_wb         <= rd_ex_mem;
        reg_we_mem_wb     <= reg_we_ex_mem;
        wb_src_mem_wb     <= wb_src_ex_mem;
    end
end

assign rd_wb = rd_mem_wb;
assign reg_we_wb = reg_we_mem_wb;

// WB Stage
assign wb_data = (wb_src_mem_wb == 2'b00) ? alu_result_mem_wb :
                 (wb_src_mem_wb == 2'b01) ? mem_data_mem_wb :
                 (wb_src_mem_wb == 2'b10) ? pc_mem_wb + 4 : alu_result_mem_wb;
assign wb_addr = rd_mem_wb;
assign wb_we   = reg_we_mem_wb;

endmodule
