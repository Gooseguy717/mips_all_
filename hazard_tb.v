`timescale 1ns/1ps
module hazard_tb;
 reg clk=0,rst=1;
 always #5 clk=~clk;
 mips_pipeline uut(clk,rst);
 integer stalls=0, branches=0, i;
 initial begin
   #1; for(i=0;i<256;i=i+1) uut.instr_mem[i]=0;
   $readmemb("instr_hazards.mem",uut.instr_mem);
   #9 rst=0;
   #350;
   if(stalls==2 && branches==1 && uut.regfile[1]===32'd1 && uut.regfile[2]===32'd4 &&
      uut.regfile[3]===32'd8 && uut.regfile[4]===32'd8 && uut.regfile[5]===32'd16 &&
      uut.regfile[6]===32'd0 && uut.regfile[7]===32'd16 && uut.regfile[8]===32'd16 && uut.data_mem[6]===32'd8)
      $display("PASS: hazard tests stalls=%0d branches=%0d",stalls,branches);
   else $display("FAIL: hazard tests stalls=%0d branches=%0d",stalls,branches);
   $finish;
 end
 always @(posedge clk) if(!rst) begin
   if(uut.stall && !uut.pcsrc) stalls=stalls+1;
   if(uut.pcsrc) branches=branches+1;
 end
endmodule
