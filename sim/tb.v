`timescale 1ps/1ps
module fakeram7_256x32(input clk,ce_in,we_in,input[7:0]addr_in,input[31:0]wd_in,output reg[31:0]rd_out);
reg[31:0]m[0:255];always@(posedge clk)if(ce_in)begin if(we_in)m[addr_in]<=wd_in;else rd_out<=#218 m[addr_in];end endmodule
module tb;reg clk=0,rst=0;always #500 clk=~clk;wire v,ins,trap;wire[31:0]a,w;wire[3:0]s;reg r=0;reg[31:0]q;reg[31:0]p[0:4095],e[0:4095];integer n=0,bad=0;
soc u(clk,rst,trap,v,ins,r,a,w,s,q);
initial begin $readmemh("p.hex",p);$readmemh("e.hex",e);#5200 rst=1;#60000000 $display("TIMEOUT n=%0d",n);$finish;end
always@(posedge clk)begin r<=v&&!r;if(v&&!r)begin q<=p[a[13:2]];if(s!=0)begin if(w!==e[n])begin bad=bad+1;$display("bad %0d %h %h",n,w,e[n]);end n=n+1;end end
if(rst&&trap)begin $display("checks=%0d errors=%0d",n,bad);$finish;end end endmodule
