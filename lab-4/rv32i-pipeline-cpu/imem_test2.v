`timescale 1ns / 1ps

module imem_test2(
    input  [31:0] addr,
    output [31:0] data
);

reg [31:0] mem[0:1023];

initial begin
    $readmemh("Test_30_Instr.dat", mem);
end

assign data = mem[addr[31:2]];

endmodule