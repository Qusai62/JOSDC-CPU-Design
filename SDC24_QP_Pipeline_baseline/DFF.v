module D_flip_flop #(parameter size=32)(D,Q,clk);

input clk;
input [size-1:0] D;
output reg [size-1:0] Q;

always @ (posedge clk)
 Q <= D;
 
 endmodule 
