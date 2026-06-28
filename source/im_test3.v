module im_test3(
    input      [31:0]  addr,
    output reg [31:0]  dout
);

reg [31:0] ram [0:1023];

initial begin
    $readmemh("riscv_sidascsorting_sim.dat", ram);
end

always @(*) begin
    dout = ram[addr[31:2]];
end

endmodule