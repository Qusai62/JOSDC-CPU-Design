module controlUnit(opCode, funct,
				   RegDst, Branch, MemReadEn, MemtoReg,
				   ALUOp, MemWriteEn, RegWriteEn, ALUSrc2,ALUSrc1,Jumb,Bnq);
				   
		
	// inputs 
	input wire [5:0] opCode, funct;
	
	// outputs (signals)
	output reg  Branch, MemReadEn, MemWriteEn, RegWriteEn,Bnq,ALUSrc1; 
	output reg [3:0] ALUOp;
	output reg [1:0] ALUSrc2,Jumb,MemtoReg,RegDst;
	
	// parameters (opCodes/functs)
	parameter _RType = 6'h0, _addi = 6'h8, _lw = 6'h23, _sw = 6'h2b, _beq = 6'h4;
	parameter _add_ = 6'h20, _sub_ = 6'h22, _and_ = 6'h24, _or_ = 6'h25, _slt_ = 6'h2a,
	           _xor_ = 6'h26, _nor_ = 6'h27, _bne_ = 6'h05, _ori_ =6'h0d, _xori_ = 6'h2c,
				  _andi_ = 6'h0c, _sgt_ = 6'h2d, _sll_ = 6'h0, _srl_ = 6'h02, _slti_ = 6'h0a,
				  _j_ = 6'h02, _jr_ = 6'h08, _jal_ = 6'h03;
	
	
	// unit logic - generate signals
	always @(*) begin
	
		RegDst = 2'b00; Branch = 1'b0; MemReadEn = 1'b0; MemtoReg = 2'b0;
		MemWriteEn = 1'b0; RegWriteEn = 1'b0; ALUSrc2 = 2'b00;
		ALUOp = 4'b0; ALUSrc1 = 1'b0; Jumb =2'b0; Bnq=1'b0;
		
		case(opCode)
				
			_RType : begin
				
				RegDst = 2'b01;
				Branch = 1'b0;
				MemReadEn = 1'b0;
				MemtoReg = 2'b00;
				MemWriteEn = 1'b0;
				Bnq=1'b0;
			
					
				case (funct) 
					
					_add_ : begin
						ALUOp = 4'b0000;
						ALUSrc1 = 1'b0;
						ALUSrc2 = 2'b00;
						RegWriteEn = 1'b1;
						Jumb =2'b0;
					end
						
					_sub_ : begin
						ALUOp = 4'b0001;
						ALUSrc1 = 1'b0;
						ALUSrc2 = 2'b00;
						RegWriteEn = 1'b1;
						Jumb =2'b0;
					end
						
					_and_ : begin
						ALUOp = 4'b0010;
						ALUSrc1 = 1'b0;
						ALUSrc2 = 2'b00;
						RegWriteEn = 1'b1;
						Jumb =2'b0;
					end
						
					_or_ : begin
						ALUOp = 4'b0011;
						ALUSrc1 = 1'b0;
						ALUSrc2 = 2'b00;
						RegWriteEn = 1'b1;
						Jumb =2'b0;
					end
						
					_slt_ : begin
						ALUOp = 4'b0100;
						ALUSrc1 = 1'b0;
						ALUSrc2 = 2'b00;
						RegWriteEn = 1'b1;
						Jumb =2'b0;
					end
					
					_xor_ :begin
					   ALUOp = 4'b0101;
						ALUSrc1 = 1'b0;
						ALUSrc2 = 2'b00;
						RegWriteEn = 1'b1;
						Jumb =2'b0;
					end
					
					_nor_ :begin
					   ALUOp = 4'b0110;
						ALUSrc1 = 1'b0;
						ALUSrc2 = 2'b00;
						RegWriteEn = 1'b1;
						Jumb =2'b0;
					end
					
					_sgt_ :begin
					   ALUOp = 4'b1001;
						ALUSrc1 = 1'b0;
						ALUSrc2 = 2'b00;
						RegWriteEn = 1'b1;
						Jumb =2'b0;
					end
					
					_sll_ :begin
					   ALUOp = 4'b0111;
						//cahnge
						ALUSrc1 = 1'b1;
						ALUSrc2 = 2'b10;
						RegWriteEn = 1'b1;
						Jumb =2'b0;
					end
					
					_srl_ :begin
					   ALUOp = 4'b1000;
						//change
						ALUSrc1 = 1'b1;
						ALUSrc2 = 2'b10;
						RegWriteEn = 1'b1;
						Jumb =2'b0;
					end
						
					_jr_	:begin
					   ALUOp = 4'b0000;
						
						ALUSrc1 = 1'b0;
						ALUSrc2 = 2'b00;
						RegWriteEn = 1'b0;
					  	Jumb =2'b10;
					end
					
					default: ;
				
				endcase
				
			end
				
			_addi : begin
				RegDst = 2'b00;
				Branch = 1'b0;
				MemReadEn = 1'b0;
				MemtoReg = 2'b00;
				ALUOp = 4'b0000;
				MemWriteEn = 1'b0;
				RegWriteEn = 1'b1;
				ALUSrc1 = 1'b0;
				ALUSrc2 = 2'b01;	
				Jumb =2'b0;
				Bnq=1'b0;
			end
				
			_lw : begin
				RegDst = 2'b00;
				Branch = 1'b0;
				MemReadEn = 1'b1;
				MemtoReg = 2'b01;
				ALUOp = 4'b0000;
				MemWriteEn = 1'b0;
				RegWriteEn = 1'b1;
				ALUSrc1 = 1'b0;
				ALUSrc2 = 2'b01;
				Jumb =2'b0;
				Bnq=1'b0;
			end
				
			_sw : begin
				Branch = 1'b0;
				MemReadEn = 1'b0;
				ALUOp = 4'b0000;
				MemWriteEn = 1'b1;
				RegWriteEn = 1'b0;
				ALUSrc1 = 1'b0;
				ALUSrc2 = 2'b01;	
				Jumb =2'b0;
				Bnq=1'b0;
			end
				
			_beq : begin
				Branch = 1'b1;
				Bnq=1'b0;
				MemReadEn = 1'b0;
				ALUOp = 4'b0001;
				MemWriteEn = 1'b0;
				RegWriteEn = 1'b0;
				ALUSrc1 = 1'b0;
				ALUSrc2 = 2'b00;	
				Jumb =2'b0;
				
			end
			
			_bne_ : begin
				Branch = 1'b0;
				Bnq=1'b1;
				MemReadEn = 1'b0;
				ALUOp = 4'b0001;
				MemWriteEn = 1'b0;
				RegWriteEn = 1'b0;
				ALUSrc1 = 1'b0;
				ALUSrc2 = 2'b00;	
				Jumb =2'b0;
				
			end
			
			_ori_ : begin
			   RegDst = 2'b00;
				Branch = 1'b0;
				MemReadEn = 1'b0;
				MemtoReg = 2'b00;
				ALUOp = 4'b0011;
				MemWriteEn = 1'b0;
				RegWriteEn = 1'b1;
				ALUSrc1 = 1'b0;
				ALUSrc2 = 2'b01;	
				Jumb =2'b0;
				Bnq=1'b0;
			end	
			
			_xori_ : begin
			   RegDst = 2'b00;
				Branch = 1'b0;
				MemReadEn = 1'b0;
				MemtoReg = 2'b00;
				ALUOp = 4'b0101;
				MemWriteEn = 1'b0;
				RegWriteEn = 1'b1;
				ALUSrc1 = 1'b0;
				ALUSrc2 = 2'b01;
			   Jumb =2'b0;
			   Bnq=1'b0;	
			end	
			
			_andi_ : begin
			   RegDst = 2'b00;
				Branch = 1'b0;
				MemReadEn = 1'b0;
				MemtoReg = 2'b00;
				ALUOp = 4'b0010;
				MemWriteEn = 1'b0;
				RegWriteEn = 1'b1;
				ALUSrc1 = 1'b0;
				ALUSrc2 = 2'b01;	
				Jumb =2'b0;
				Bnq=1'b0;
			end	
			
			_slti_ : begin
			   RegDst = 2'b00;
				Branch = 1'b0;
				MemReadEn = 1'b0;
				MemtoReg = 2'b00;
				ALUOp = 4'b0100;
				MemWriteEn = 1'b0;
				RegWriteEn = 1'b1;
				ALUSrc1 = 1'b0;
				ALUSrc2 = 2'b01;	
				Jumb =2'b0;
				Bnq=1'b0;
			end
		
		   _j_ : begin
			   RegDst = 2'b00;
				Branch = 1'b0;
				MemReadEn = 1'b0;
				MemtoReg = 2'b00;
				ALUOp = 4'b0000;
				MemWriteEn = 1'b0;
				RegWriteEn = 1'b0;
				ALUSrc1 = 1'b0;
				ALUSrc2 = 2'b11;
			   Jumb =2'b01;	
				Bnq=1'b0;
			end
			
			_jal_ : begin
			   RegDst = 2'b10;
				Branch = 1'b0;
				MemReadEn = 1'b0;
				MemtoReg = 2'b10;
				ALUOp = 4'b0000;
				MemWriteEn = 1'b0;
				RegWriteEn = 1'b1;
				ALUSrc1 = 1'b0;
				ALUSrc2 = 2'b11;
			   Jumb =2'b01;	
				Bnq=1'b0;
			end
			
			
			default: ;
				
		endcase
			
	end
	
	
endmodule
