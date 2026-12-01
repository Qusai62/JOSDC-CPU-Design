`timescale 1ns/1ps
module testbench;

	reg clk, rst;
	
	wire [5:0] PC;
	
	reg [5:0] cycles;
	
	initial cycles = 6'b0;
	
	always@(posedge clk) cycles <= cycles + 6'b1;
	
	initial begin
		clk = 0;
		rst = 0;
		#4 rst = 1;
		#6100 $stop;
	end
	
	always #10 clk = ~clk;
	
	processor uut(clk, rst, PC);
	
	
endmodule
