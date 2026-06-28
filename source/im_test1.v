module im_test1(
    input      [31:0]  addr,
    output reg [31:0]  dout
);

reg [31:0] ram [0:1023];

initial begin
    $readmemh("Test_30_Instr.dat", ram);
end

always @(*) begin
    dout = ram[addr[31:2]];
end

endmodule