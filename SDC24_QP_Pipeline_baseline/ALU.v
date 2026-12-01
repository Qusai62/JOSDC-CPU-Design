module ALU (operand1, operand2, opSel, result, zero );
	
	parameter data_width = 32;
	parameter sel_width = 4;
	
	// Inputs
	// ......
	
	input signed [data_width - 1 : 0] operand1, operand2;
	input [sel_width - 1 :0] opSel;
	
	// Outputs
	// .......
	
	output reg [data_width - 1 : 0] result;
	output reg zero;
	
	initial result <= 32'b0;
	initial zero <= 1'b0;
		
	// Operation Parameters
	// ....................
	parameter   _AND  = 'b0010, _SUB  = 'b0001, _ADD = 'b0000,
				_OR   = 'b0011, _SLT  = 'b0100, _XOR ='b0101, _NOR='b0110,
				 _SHIFT_LEFT='b0111,_SHIFT_RIGHT='b1000,_SGT='b1001;	
	
	// Perform Operation
	// .................
	
	always @ (*) begin
		
		case(opSel)
			
			_ADD: result = operand1 + operand2;
			
			_SUB: result = operand1 - operand2;
			
			_AND: result = operand1 & operand2;
			
			_OR : result = operand1 | operand2;
			
			_SLT: result = (operand1 < operand2) ? 1 : 0; 
			
			_XOR: result =operand1 ^ operand2;
			
			_SGT: result =(operand1 > operand2) ? 1 : 0;
		
         _NOR: result= ~(operand1 | operand2);	
		
	      _SHIFT_LEFT :result =operand2 << operand1; 	
			
			_SHIFT_RIGHT:result =operand2 >> operand1; 	 
			
			default result <= 32'b0;
			
		

		endcase
	
	end
	
	always @ (*) begin 
		
		zero = (result == 'b0);
	
	end

endmodule