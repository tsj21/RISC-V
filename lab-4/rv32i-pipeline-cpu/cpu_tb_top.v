`timescale 1ns / 1ps

module cpu_tb_top();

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
    forever #5000 clk = ~clk;
end

always @(posedge clk) begin
    if(!rst) begin
        cycle = cycle + 1;
    end
end

initial begin
    rst = 1;
    cycle = 0;
    #10000;
    rst = 0;
    #1000000;
    
    errors = 0;
    $display("=== Test: Pipeline CPU with Sorting (using cpu_top) ===");
    $display("Memory after sorting:");
    $display("  mem[0x20] = %h (expected: 00000019)", cpu.dmem_unit.mem[8]);
    $display("  mem[0x24] = %h (expected: 00000014)", cpu.dmem_unit.mem[9]);
    $display("  mem[0x28] = %h (expected: 0000000f)", cpu.dmem_unit.mem[10]);
    $display("  mem[0x2c] = %h (expected: 0000000a)", cpu.dmem_unit.mem[11]);
    $display("  mem[0x30] = %h (expected: 00000005)", cpu.dmem_unit.mem[12]);
    
    if(cpu.dmem_unit.mem[8] !== 32'h19) begin
        $display("[FAIL] mem[0x20] expected 0x19, got %h", cpu.dmem_unit.mem[8]);
        errors = errors + 1;
    end
    if(cpu.dmem_unit.mem[9] !== 32'h14) begin
        $display("[FAIL] mem[0x24] expected 0x14, got %h", cpu.dmem_unit.mem[9]);
        errors = errors + 1;
    end
    if(cpu.dmem_unit.mem[10] !== 32'h0f) begin
        $display("[FAIL] mem[0x28] expected 0x0f, got %h", cpu.dmem_unit.mem[10]);
        errors = errors + 1;
    end
    if(cpu.dmem_unit.mem[11] !== 32'h0a) begin
        $display("[FAIL] mem[0x2c] expected 0x0a, got %h", cpu.dmem_unit.mem[11]);
        errors = errors + 1;
    end
    if(cpu.dmem_unit.mem[12] !== 32'h05) begin
        $display("[FAIL] mem[0x30] expected 0x05, got %h", cpu.dmem_unit.mem[12]);
        errors = errors + 1;
    end
    
    if(errors == 0)
        $display("[PASS] Pipeline CPU sorting test passed!");
    else
        $display("[FAIL] Pipeline CPU sorting test failed with %0d error(s).", errors);
    
    #10000;
    $finish;
end

endmodule
