module programCounter (clk, rst, PCin, PCout, E);
	
	//inputs
	input clk, rst, E;
	input [5:0] PCin;
	
	//outputs 
	output reg [5:0] PCout;
	
	
	//Counter logic
	always@(posedge clk, negedge rst) begin
	
	
	 if(~rst ) begin
	 
			PCout <= 6'b111111;
			
		end
		
		else if(!E) begin
		
	    PCout <= PCout;
		 
        end
		  
		else PCout <= PCin;
		
	end
	
endmodule
