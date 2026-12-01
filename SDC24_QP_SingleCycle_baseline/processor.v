module processor(clk,rst, PC);

	//inputs
	input clk, rst;
	
	//outputs
	output [5:0] PC;
	
	wire [31:0] instruction, writeData, readData1, readData2, extImm, ALUin2, ALUResult, memoryReadData,ALUin1,zeroimm,zerojumbadd,ZeroPcPluse1;
	wire [15:0] imm;
	wire [5:0] opCode, funct,nextPC,PCPlus1,adderResult , PcFrmoFirstMux,PcPluse1Saved;
	wire [4:0] rs, rt, rd, writeRegister, shamt;
	wire [3:0] ALUOp;

	wire  Branch, MemReadEn, MemWriteEn, RegWriteEn,zero, PCsrc,branch,notbranch, Bnq,ALUSrc1;
	wire [25:0] jumbadd;      
	wire [1:0] ALUSrc2,Jumb,MemtoReg,RegDst;	  
		  
	
	assign opCode = instruction[31:26];
	assign rd = instruction[15:11];
	assign rs = instruction[25:21];
	assign rt = instruction[20:16];
	assign shamt= instruction[10:6];
	assign imm = instruction[15:0];
	assign funct = instruction[5:0];
	assign jumbadd= instruction[25:0];
	
	programCounter pc(.clk(~clk), .rst(rst), .PCin(nextPC), .PCout(PC));
	
	D_Filp_Flop #(6) PCPlus1Saver(.clk(~clk),.rst(rst),.Din(PCPlus1),.Qout(PcPluse1Saved));
	
	ZeroExtend #(6) zeroextend3(.in(PcPluse1Saved), .out(ZeroPcPluse1));
	
	
	adder PCAdder(.in1(PC), .in2(6'b000001), .out(PCPlus1));	
	
	instructionMemory IM(.address(PC[5:0]), .clock(clk), .q(instruction));
	
	
	controlUnit CU(.opCode(opCode), .funct(funct), 
				      .RegDst(RegDst), .Branch(Branch), .MemReadEn(MemReadEn), .MemtoReg(MemtoReg),
				      .ALUOp(ALUOp), .MemWriteEn(MemWriteEn), .RegWriteEn(RegWriteEn), .ALUSrc2(ALUSrc2),
						.ALUSrc1(ALUSrc1) ,.Jumb(Jumb),.Bnq(Bnq));
	
	mux4x1 #(5) RFMux(.in1(rt), .in2(rd), .in3(5'b11111), .in4(32'b0) ,.s(RegDst), .out(writeRegister));
	
	
	registerFile RF(.clk(clk), .rst(rst), .we(RegWriteEn), 
					    .readRegister1(rs), .readRegister2(rt), .writeRegister(writeRegister),
					    .writeData(writeData), .readData1(readData1), .readData2(readData2),.Opcode(opCode),.PcPluse1(PcPluse1Saved));
						 
	signextender SignExtend(.in(imm), .out(extImm));
	
	ZeroExtend #(5) zeroextend1(.in(shamt), .out(zeroimm));
	
	ZeroExtend #(26) zeroextend2(.in(jumbadd), .out(zerojumbadd));
	
	
	mux2x1 #(32) ALUMux1(.in1(readData1), .in2(readData2),.s(ALUSrc1),.out(ALUin1));
	//Add Shamt to operand 3
	
	mux4x1 #(32) ALUMux2(.in1(readData2), .in2(extImm),.in3(zeroimm), .in4(32'b0) ,.s(ALUSrc2), .out(ALUin2));
	
	ALU alu(.operand1(ALUin1), .operand2(ALUin2), .opSel(ALUOp), .result(ALUResult), .zero(zero));
	
	ANDGate branchAnd(.in1(zero), .in2(Branch), .out(branch));
	
	//NOT ZERO
	ANDGate branchNotAnd(.in1(~zero), .in2(Bnq), .out(notbranch));
	
	//The wire Name =
	ORGate orGate(.in1(branch), .in2(notbranch), .out(PCsrc));
	
	adder branchAdder(.in1(PCPlus1), .in2(extImm), .out(adderResult));
	
	
	
	dataMemory DM(.address(ALUResult[7:0]), .clock(~clk), .data(readData2), .rden(MemReadEn), .wren(MemWriteEn), .q(memoryReadData));
	
	
	//here is ZeroExtend for pc+1
	
	mux4x1 #(32) WBMux(.in1(ALUResult), .in2(memoryReadData),.in3(ZeroPcPluse1),.in4(32'b0) ,.s(MemtoReg), .out(writeData));

	mux2x1 #(6) PCMux1(.in1(PCPlus1), .in2(adderResult), .s(PCsrc), .out(PcFrmoFirstMux));
	
	//the zerojumbadd must be 6-bit bec the pc=6
	mux4x1 #(6) PCMux2(.in1(PcFrmoFirstMux), .in2(zerojumbadd), .in3(readData1), .in4(6'b0) ,.s(Jumb), .out(nextPC));
	
	
endmodule
