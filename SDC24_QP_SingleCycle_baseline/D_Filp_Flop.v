module D_Filp_Flop #(parameter size = 32) (clk, rst, Din, Qout);
	
	//inputs
	input clk, rst;
	input [size-1:0] Din;
	
	//outputs 
	output reg [size-1:0] Qout;
	
	//Counter logic
	always@(posedge clk, negedge rst) begin
		if(~rst ) begin
			Qout <= 6'b111111;
		end
		else Qout <= Din;
	end
	
endmodule
