`timescale 1ns/1ns

module cpu_top_tb;

reg          clk;
reg          rst_n;
reg          en;

wire [31:0]  pc_out;
wire [31:0]  alu_out;
wire [31:0]  mem_addr;
wire [31:0]  mem_din;
wire         mem_we;
wire         mem_re;

cpu_top u_cpu_top(
    .clk      (clk),
    .rst_n    (rst_n),
    .en       (en),
    .pc_out   (pc_out),
    .alu_out  (alu_out),
    .mem_addr (mem_addr),
    .mem_din  (mem_din),
    .mem_we   (mem_we),
    .mem_re   (mem_re)
);

initial begin
    clk   = 1'b0;
    rst_n = 1'b0;
    en    = 1'b0;
    
    #10;
    rst_n = 1'b1;
    en    = 1'b1;
    
    #1000;
    $finish;
end

always #5 clk = ~clk;

initial begin
    $monitor("PC=%h, INSTR=%h, ALU_OUT=%h, MEM_ADDR=%h, MEM_DIN=%h, MEM_WE=%b, MEM_RE=%b",
             pc_out,
             u_cpu_top.instr,
             alu_out,
             mem_addr,
             mem_din,
             mem_we,
             mem_re);
end

endmodule
