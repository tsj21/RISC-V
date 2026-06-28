`timescale 1ns / 1ps

module hazard_unit(
    input  [4:0] rs1_id,
    input  [4:0] rs2_id,
    input  [4:0] rs1_ex,
    input  [4:0] rs2_ex,
    input  [4:0] rd_ex,
    input  [4:0] rd_mem,
    input  [4:0] rd_wb,
    input        mem_re_id,
    input        mem_re_ex,
    input        mem_re_mem,
    input        reg_we_ex,
    input        reg_we_mem,
    input        reg_we_wb,
    input        branch_ex,
    input        jump_ex,
    input        branch_taken_ex,
    output reg   stall_if_id,
    output reg   stall_pc,
    output reg   flush_id_ex,
    output reg   flush_if_id,
    output reg [1:0] forward_a,
    output reg [1:0] forward_b
);

localparam FW_NONE = 2'b00;
localparam FW_MEM  = 2'b01;
localparam FW_WB   = 2'b10;

always @(*) begin
    stall_if_id = 1'b0;
    stall_pc = 1'b0;
    flush_id_ex = 1'b0;
    flush_if_id = 1'b0;
    forward_a = FW_NONE;
    forward_b = FW_NONE;

    if(mem_re_ex && rd_ex != 5'd0 && (rd_ex == rs1_id || rd_ex == rs2_id)) begin
        stall_if_id = 1'b1;
        stall_pc = 1'b1;
        flush_if_id = 1'b1;
    end

    if(mem_re_mem && rd_mem != 5'd0 && (rd_mem == rs1_id || rd_mem == rs2_id)) begin
        stall_pc = 1'b1;
        stall_if_id = 1'b1;
        flush_if_id = 1'b1;
    end

    if(branch_taken_ex || jump_ex) begin
        flush_id_ex = 1'b1;
        flush_if_id = 1'b1;
    end

    if(rs1_ex != 5'd0) begin
        if(reg_we_mem && rd_mem == rs1_ex) begin
            forward_a = FW_MEM;
        end else if(reg_we_wb && rd_wb == rs1_ex) begin
            forward_a = FW_WB;
        end
    end

    if(rs2_ex != 5'd0) begin
        if(reg_we_mem && rd_mem == rs2_ex) begin
            forward_b = FW_MEM;
        end else if(reg_we_wb && rd_wb == rs2_ex) begin
            forward_b = FW_WB;
        end
    end
end

endmodule
