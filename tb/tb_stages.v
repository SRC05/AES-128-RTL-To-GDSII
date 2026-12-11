// Per-round, per-operation check of the RTL against golden values (golden.vh from golden.py).
module tb_stages; reg clk=0,rst=1,start=0; reg [127:0] p,k; wire [127:0] c; wire busy,done;
reg [127:0] PT[0:1],KEY[0:1],CT[0:1],GS[0:1][1:10],GB[0:1][1:10],GR[0:1][1:10],GM[0:1][1:10],GK[0:1][1:10],GO[0:1][1:10];
`include "golden.vh"
aes_top d(clk,rst,start,p,k,c,busy,done); always #5 clk=~clk;
integer v,r,err=0;
task chk(input [8*12:1] n, input [127:0] got,exp); if(got!==exp) begin err=err+1; $display("  MISMATCH r%0d %0s got %h exp %h",r,n,got,exp); end endtask
initial begin #12 rst=0;
 for(v=0;v<2;v=v+1) begin p=PT[v];k=KEY[v]; @(negedge clk) start=1; @(negedge clk) start=0;
  for(r=1;r<=10;r=r+1) begin // datapath is combinational from st/rk; sample mid-cycle
   chk("start",d.state,GS[v][r]); chk("SubBytes",d.u_round.sb,GB[v][r]); chk("ShiftRows",d.u_round.sr,GR[v][r]); if(r==10) begin chk("FinalSub",d.u_final.sb,GB[v][r]); chk("FinalShift",d.u_final.sr,GR[v][r]); end
   if(r<10) chk("MixColumns",d.u_round.mc,GM[v][r]); chk("RoundKey",d.next_key,GK[v][r]);
   chk("AddRndKey",(r==10)?d.final_out:d.round_out,GO[v][r]);
   $display("vec%0d round %2d: start=%h sub=%h shift=%h mix=%h key=%h", v,r,d.state,d.u_round.sb,d.u_round.sr,(r<10)?d.u_round.mc:128'h0,d.next_key);
   @(negedge clk); end
  wait(done) @(negedge clk); chk("Ciphertext",c,CT[v]); $display("vec%0d ciphertext %h", v, c);
 end
 if(err) $display("*** %0d MISMATCHES ***",err); else $display("ALL STAGES OF ALL ROUNDS MATCH FIPS-197 REFERENCE"); $finish; end
endmodule
