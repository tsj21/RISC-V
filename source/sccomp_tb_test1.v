`timescale 1ns/1ns 
module sccomp_tb_test1();
   reg    clk, rstn;
   reg  [4:0] reg_sel;
   wire [31:0] reg_data;
   integer errors;
   integer cycle;

   sccomp_test1 sccomp(.clk(clk), .rstn(rstn), .reg_sel(reg_sel), .reg_data(reg_data));

   initial begin
     $readmemh("Test_30_Instr.dat", sccomp.U_imem.RAM);
      clk = 1;
      rstn = 1;
      errors = 0;
      cycle = 0;
      #10 ;
      rstn = 0;
      reg_sel = 0;
   end
   
   always begin
      #(5) clk = ~clk;
   end

   always @(posedge clk) begin
      cycle = cycle + 1;
      $display("Cycle=%0d, PC=%h, x1=%h, x2=%h, x3=%h, x4=%h, x5=%h, x6=%h",
               cycle, sccomp.PC, sccomp.U_SCCPU.U_RF.rf[1], sccomp.U_SCCPU.U_RF.rf[2],
               sccomp.U_SCCPU.U_RF.rf[3], sccomp.U_SCCPU.U_RF.rf[4],
               sccomp.U_SCCPU.U_RF.rf[5], sccomp.U_SCCPU.U_RF.rf[6]);
   end

   initial begin
      $dumpfile("sccomp_test1.vcd");
      $dumpvars(0, sccomp_tb_test1);

      #600;

      if (sccomp.U_SCCPU.U_RF.rf[1] !== 32'h00000005) begin
          $display("[FAIL] x1 expected 0x00000005, got %h", sccomp.U_SCCPU.U_RF.rf[1]);
          errors = errors + 1;
      end
      if (sccomp.U_SCCPU.U_RF.rf[2] !== 32'h0000000a) begin
          $display("[FAIL] x2 expected 0x0000000a, got %h", sccomp.U_SCCPU.U_RF.rf[2]);
          errors = errors + 1;
      end
      if (sccomp.U_SCCPU.U_RF.rf[3] !== 32'h0000000f) begin
          $display("[FAIL] x3 expected 0x0000000f, got %h", sccomp.U_SCCPU.U_RF.rf[3]);
          errors = errors + 1;
      end

      if (errors == 0)
          $display("[PASS] Test 1 - Single Cycle CPU with Test_30_Instr.dat passed!");
      else
          $display("[FAIL] Test 1 - Single Cycle CPU with Test_30_Instr.dat failed with %0d error(s).", errors);

      #20;
      $finish;
   end
   
endmodule

`include "ctrl_encode_def.v"
module sccomp_test1(clk, rstn, reg_sel, reg_data);
   input          clk, rstn; 
   input [4:0]    reg_sel;
   output [31:0]  reg_data;
   
   wire [31:0]    instr;
   wire [31:0]    PC;
   wire           MemWrite;
   wire [31:0]    dm_addr, dm_din, dm_dout;
   
   wire reset;
   assign reset = rstn;
   
   SCCPU U_SCCPU(
         .clk(clk),
         .reset(reset),
         .inst_in(instr),
         .Data_in(dm_dout),
         .mem_w(MemWrite),
         .PC_out(PC),
         .Addr_out(dm_addr),
         .Data_out(dm_din),
         .reg_sel(reg_sel),
         .reg_data(reg_data)
         );
   
   dm    U_DM(
         .clk(clk),
         .DMWr(MemWrite),
         .addr(dm_addr),
         .din(dm_din),
         .dout(dm_dout)
         );
         
   im_test1    U_imem ( 
      .addr(PC[31:2]),
      .dout(instr)
   );
  
endmodule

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