`timescale 1ns / 1ps

module cpu_tb();

reg clk;
reg rst;
integer errors;
integer cycle;

cpu_top cpu(
    .clk(clk),
    .rst(rst)
);

initial begin
    clk = 0;
    rst = 1;
    errors = 0;
    cycle = 0;
    #10;
    rst = 0;
end

always begin
    #5 clk = ~clk;
end

always @(posedge clk) begin
    cycle = cycle + 1;
    $display("Cycle=%0d, PC=%h, Instr=%h, x1=%h, x2=%h, x4=%h, x5=%h",
             cycle, cpu.pc_reg, cpu.instr, 
             cpu.reg_file.regs[1], cpu.reg_file.regs[2], 
             cpu.reg_file.regs[4], cpu.reg_file.regs[5]);
end

initial begin
    $dumpfile("cpu_tb.vcd");
    $dumpvars(0, cpu_tb);
    
    #260;
    
    if(cpu.reg_file.regs[1] !== 32'h00000005) begin
        $display("[FAIL] x1 expected 0x00000005, got %h", cpu.reg_file.regs[1]);
        errors = errors + 1;
    end
    if(cpu.reg_file.regs[2] !== 32'h00000005) begin
        $display("[FAIL] x2 expected 0x00000005, got %h", cpu.reg_file.regs[2]);
        errors = errors + 1;
    end
    if(cpu.reg_file.regs[4] !== 32'h00000014) begin
        $display("[FAIL] x4 expected 0x00000014 (taken branch), got %h", cpu.reg_file.regs[4]);
        errors = errors + 1;
    end
    if(cpu.reg_file.regs[5] !== 32'h00000000) begin
        $display("[FAIL] x5 expected 0x00000000 (skipped), got %h", cpu.reg_file.regs[5]);
        errors = errors + 1;
    end

    if(errors == 0)
        $display("[PASS] RISC-V Pipeline CPU tests passed!");
    else
        $display("[FAIL] RISC-V Pipeline CPU tests failed with %0d error(s).", errors);
    
    #20;
    $finish;
end

endmodule
