`timescale 1ns / 1ps

module regfile(
    input         clk,
    input         rst,
    input         we,
    input  [4:0]  addr_a,
    input  [4:0]  addr_b,
    input  [4:0]  addr_w,
    input  [31:0] data_w,
    output [31:0] data_a,
    output [31:0] data_b
);

reg [31:0] regs[31:0];
integer i;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        for(i = 0; i < 32; i = i + 1) begin
            regs[i] <= 32'd0;
        end
    end else if(we && (addr_w != 5'd0)) begin
        regs[addr_w] <= data_w;
    end
end

assign data_a = (addr_a == 5'd0) ? 32'd0 : regs[addr_a];
assign data_b = (addr_b == 5'd0) ? 32'd0 : regs[addr_b];

endmodule
