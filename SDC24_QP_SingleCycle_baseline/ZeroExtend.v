module ZeroExtend #(parameter size = 32)(in,out);

   //inputs
	input [size-1:0] in;
	
	//outputs
	output [31:0] out;
	
	// Unit logic
	assign out = {{(32-size){1'b0}},in};
	
endmodule