`timescale 1ns / 1ps

module dmem(
    input         clk,
    input  [31:0] addr,
    input  [31:0] data_in,
    input         we,
    input         re,
    output reg [31:0] data_out
);

reg [31:0] mem[0:1023];

always @(posedge clk) begin
    if(we) begin
        mem[addr[31:2]] <= data_in;
    end
    if(re) begin
        data_out <= mem[addr[31:2]];
    end
end

endmodule
