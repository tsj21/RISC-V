`timescale 1ns / 1ps

module wb_stage(
    input         clk,
    input         rst,
    input  [31:0] pc_in,
    input  [31:0] alu_result_in,
    input  [31:0] mem_data_in,
    input  [4:0]  rd_in,
    input         reg_we_in,
    input  [1:0]  wb_src_in,
    output [31:0] wb_data,
    output [4:0]  wb_addr,
    output        wb_we
);

localparam WB_ALU = 2'b00;
localparam WB_MEM = 2'b01;
localparam WB_PC4 = 2'b10;

reg [31:0] wb_data_reg;

always @(*) begin
    case(wb_src_in)
        WB_ALU: wb_data_reg = alu_result_in;
        WB_MEM: wb_data_reg = mem_data_in;
        WB_PC4: wb_data_reg = pc_in + 4;
        default: wb_data_reg = alu_result_in;
    endcase
end

assign wb_data = wb_data_reg;
assign wb_addr = rd_in;
assign wb_we   = reg_we_in;

endmodule
