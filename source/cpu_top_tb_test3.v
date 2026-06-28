`timescale 1ns/1ns

module cpu_top_tb_test3;

reg          clk;
reg          rst_n;
reg          en;
integer      errors;
integer      cycle;

wire [31:0]  pc_out;
wire [31:0]  alu_out;
wire [31:0]  mem_addr;
wire [31:0]  mem_din;
wire         mem_we;
wire         mem_re;

cpu_top_test3 u_cpu_top(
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
    errors = 0;
    cycle = 0;
    
    #10;
    rst_n = 1'b1;
    en    = 1'b1;
    
    #2000;
    
    $display("=== Test 3 - Single Cycle CPU with Sorting ===");
    $display("Memory after sorting (addresses 0x20-0x34):");
    $display("  mem[0x20] = %h (should be smallest)", u_cpu_top.u_dm.ram[8]);
    $display("  mem[0x24] = %h", u_cpu_top.u_dm.ram[9]);
    $display("  mem[0x28] = %h", u_cpu_top.u_dm.ram[10]);
    $display("  mem[0x2c] = %h", u_cpu_top.u_dm.ram[11]);
    $display("  mem[0x30] = %h (should be largest)", u_cpu_top.u_dm.ram[12]);
    
    if (u_cpu_top.u_dm.ram[8] > u_cpu_top.u_dm.ram[9]) begin
        $display("[FAIL] mem[0x20] > mem[0x24], sorting failed");
        errors = errors + 1;
    end
    if (u_cpu_top.u_dm.ram[9] > u_cpu_top.u_dm.ram[10]) begin
        $display("[FAIL] mem[0x24] > mem[0x28], sorting failed");
        errors = errors + 1;
    end
    if (u_cpu_top.u_dm.ram[10] > u_cpu_top.u_dm.ram[11]) begin
        $display("[FAIL] mem[0x28] > mem[0x2c], sorting failed");
        errors = errors + 1;
    end
    if (u_cpu_top.u_dm.ram[11] > u_cpu_top.u_dm.ram[12]) begin
        $display("[FAIL] mem[0x2c] > mem[0x30], sorting failed");
        errors = errors + 1;
    end

    if(errors == 0)
        $display("[PASS] Test 3 - Single Cycle CPU with riscv_sidascsorting_sim.dat passed!");
    else
        $display("[FAIL] Test 3 - Single Cycle CPU with riscv_sidascsorting_sim.dat failed with %0d error(s).", errors);
    
    #20;
    $finish;
end

always #5 clk = ~clk;

always @(posedge clk) begin
    cycle = cycle + 1;
    if (cycle % 20 == 0) begin
        $display("Cycle=%0d, PC=%h, x1=%h, x2=%h, x3=%h",
                 cycle, pc_out,
                 u_cpu_top.u_regfile.regs[1],
                 u_cpu_top.u_regfile.regs[2],
                 u_cpu_top.u_regfile.regs[3]);
    end
end

initial begin
    $dumpfile("cpu_top_test3.vcd");
    $dumpvars(0, cpu_top_tb_test3);
end

endmodule

`include "ctrl_encode_def.v"

module cpu_top_test3(
    input             clk,
    input             rst_n,
    input             en,
    
    output [31:0]     pc_out,
    output [31:0]     alu_out,
    output [31:0]     mem_addr,
    output [31:0]     mem_din,
    output            mem_we,
    output            mem_re
);

wire [31:0]  pc;
wire [31:0]  instr;
wire [31:0]  imm;
wire [31:0]  rd1;
wire [31:0]  rd2;
wire [31:0]  alu_a;
wire [31:0]  alu_b;
wire [31:0]  alu_c;
wire [31:0]  dm_dout;
reg [31:0]   wd;
wire [31:0]  branch_target;
wire [31:0]  jump_target;
wire [31:0]  jalr_target;

wire [4:0]   rs1;
wire [4:0]   rs2;
wire [4:0]   rd;
wire [6:0]   opcode;
wire [6:0]   funct7;
wire [2:0]   funct3;

wire         reg_write;
wire         mem_read;
wire         mem_write;
wire         branch;
wire         jump;
wire         alu_src;
wire [4:0]   alu_op;
wire [5:0]   ext_op;
wire [1:0]   wd_sel;
wire [2:0]   npco_op;

wire         zero;
wire         less;
wire         lessu;

assign rs1      = instr[19:15];
assign rs2      = instr[24:20];
assign rd       = instr[11:7];
assign opcode   = instr[6:0];
assign funct7   = instr[31:25];
assign funct3   = instr[14:12];

assign alu_a    = rd1;
assign alu_b    = alu_src ? imm : rd2;

assign branch_target = pc + imm;
assign jump_target   = pc + imm;
assign jalr_target   = (rd1 + imm) & 32'hfffffffe;

assign pc_out   = pc;
assign alu_out  = alu_c;
assign mem_addr = alu_c;
assign mem_din  = rd2;
assign mem_we   = mem_write;
assign mem_re   = mem_read;

always @(*) begin
    case (wd_sel)
        `WDSel_FromALU: wd = alu_c;
        `WDSel_FromMEM: wd = dm_dout;
        `WDSel_FromPC:  wd = pc + 4;
        default:        wd = alu_c;
    endcase
end

pc       u_pc(
    .clk           (clk),
    .rst_n         (rst_n),
    .en            (en),
    .npco_op       (npco_op),
    .branch_target (branch_target),
    .jump_target   (jump_target),
    .jalr_target   (jalr_target),
    .pc            (pc)
);

im_test3  u_im(
    .addr          (pc),
    .dout          (instr)
);

ext      u_ext(
    .instr         (instr),
    .ext_op        (ext_op),
    .imm           (imm)
);

regfile  u_regfile(
    .clk           (clk),
    .rst_n         (rst_n),
    .we            (reg_write),
    .ra1           (rs1),
    .ra2           (rs2),
    .wa            (rd),
    .wd            (wd),
    .rd1           (rd1),
    .rd2           (rd2)
);

alu      u_alu(
    .a             (alu_a),
    .b             (alu_b),
    .alu_op        (alu_op),
    .c             (alu_c),
    .zero          (zero),
    .less          (less),
    .lessu         (lessu)
);

control  u_control(
    .opcode        (opcode),
    .funct7        (funct7),
    .funct3        (funct3),
    .zero          (zero),
    .less          (less),
    .lessu         (lessu),
    .reg_write     (reg_write),
    .mem_read      (mem_read),
    .mem_write     (mem_write),
    .branch        (branch),
    .jump          (jump),
    .alu_src       (alu_src),
    .alu_op        (alu_op),
    .ext_op        (ext_op),
    .wd_sel        (wd_sel),
    .npco_op       (npco_op)
);

dm       u_dm(
    .clk           (clk),
    .rst_n         (rst_n),
    .we            (mem_write),
    .re            (mem_read),
    .addr          (alu_c),
    .din           (rd2),
    .dout          (dm_dout)
);

endmodule