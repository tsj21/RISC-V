module regfile(
    input             clk,
    input             rst_n,
    input             we,
    input      [4:0]  ra1,
    input      [4:0]  ra2,
    input      [4:0]  wa,
    input      [31:0] wd,
    output reg [31:0] rd1,
    output reg [31:0] rd2
);

reg [31:0] regs [31:0];

integer i;
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        for (i = 0; i < 32; i = i + 1) begin
            regs[i] <= 32'b0;
        end
    end else if (we && wa != 5'b0) begin
        regs[wa] <= wd;
    end
end

always @(*) begin
    rd1 = (ra1 == 5'b0) ? 32'b0 : regs[ra1];
    rd2 = (ra2 == 5'b0) ? 32'b0 : regs[ra2];
end

endmodule
