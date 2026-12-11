module tb; reg clk=0,rst=1,start=0; reg [127:0] p,k; wire [127:0] c; wire busy,done;
aes_top d(clk,rst,start,p,k,c,busy,done); always #5 clk=~clk;
task t(input [127:0] pp,kk,e); begin p=pp;k=kk;@(negedge clk) start=1;@(negedge clk) start=0; wait(done); @(negedge clk);
 $display("%s %h", c==e?"PASS":"FAIL", c); end endtask
initial begin #12 rst=0;
 t(128'h00112233445566778899aabbccddeeff,128'h000102030405060708090a0b0c0d0e0f,128'h69c4e0d86a7b0430d8cdb78070b4c55a);
 t(128'h3243f6a8885a308d313198a2e0370734,128'h2b7e151628aed2a6abf7158809cf4f3c,128'h3925841d02dc09fbdc118597196a0b32);
 $finish; end endmodule
