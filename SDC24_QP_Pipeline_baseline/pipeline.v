module pipeline #(parameter size=32)(D,Q,clk,reset,E);

input clk,reset,E;
input [size-1:0] D;
output reg [size-1:0] Q;

always @ (posedge clk, negedge reset)


  if(~reset)
    Q<=0;
 else if(!E)
        Q<=Q;
   else
     Q <= D;
 
 endmodule 
