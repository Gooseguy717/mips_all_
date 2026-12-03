`timescale 1ns/1ps
module mips_pipeline_tb;
 reg clk=0, rst=1;
 always #5 clk=~clk;
 mips_pipeline uut(clk,rst);
 mips_baseline baseline(clk,rst);
 integer cycles=0, stalls=0, opt_done=0, base_done=0, ow=0, bw=0;
 initial begin
   #10 rst=0;
   #300;
   if (opt_done==11 && base_done==23 && stalls==0 &&
       uut.regfile[1]===32'd12 && uut.regfile[2]===32'd2 && uut.regfile[3]===32'd3 &&
       baseline.regfile[1]===32'd12 && baseline.regfile[2]===32'd2 && baseline.regfile[3]===32'd3)
     $display("PASS: optimized=%0d cycles baseline=%0d cycles stalls=%0d",opt_done,base_done,stalls);
   else $display("FAIL: optimized=%0d baseline=%0d stalls=%0d",opt_done,base_done,stalls);
   $finish;
 end
 always @(posedge clk) if (!rst) begin
   cycles=cycles+1;
   if (uut.stall && !uut.pcsrc) stalls=stalls+1;
   // Final ADD writes R1 for the fifth time; count its actual WB event.
   if (uut.memwb_regwrite && uut.memwb_dest==1) begin
     ow=ow+1; if (ow==5) opt_done=cycles;
   end
   if (baseline.memwb_regwrite && baseline.memwb_dest==1) begin
     bw=bw+1; if (bw==5) base_done=cycles;
   end
   #1 $display("cycle=%0d opt R1=%0d baseline R1=%0d",cycles,uut.regfile[1],baseline.regfile[1]);
 end
endmodule
