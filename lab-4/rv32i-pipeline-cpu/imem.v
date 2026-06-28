`timescale 1ns / 1ps

module imem(
    input  [31:0] addr,
    output [31:0] data
);

reg [31:0] mem[0:1023];

initial begin
    $readmemh("riscv_sidascsorting_new.dat", mem);
end

assign data = mem[addr[31:2]];

endmodule
