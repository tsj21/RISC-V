module dm(
    input             clk,
    input             rst_n,
    input             we,
    input             re,
    input      [31:0] addr,
    input      [31:0] din,
    output reg [31:0] dout
);

reg [31:0] ram [0:1023];

integer i;
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        for (i = 0; i < 1024; i = i + 1) begin
            ram[i] <= 32'b0;
        end
    end else if (we) begin
        ram[addr[31:2]] <= din;
    end
end

always @(*) begin
    if (re) begin
        dout = ram[addr[31:2]];
    end else begin
        dout = 32'b0;
    end
end

endmodule
