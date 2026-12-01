module processor(clk, rst, PC);

	//inputs
	input clk, rst;
	
	//outputs
	output [5:0] PC;      
	
	wire [31:0] instruction, instruction_out, writeData_WB, rs1_ID, rs2_ID, rs1_EX, rs2_EX, extImm_ID, extImm_EX, ALUin2, ALUin1, ALUResult_EX, ALUResult_MEM, ALUResult_WB, memoryWriteData_EX, memoryWriteData_MEM, memoryReadData_MEM, memoryReadData_WB, Zero_jump, Zero_shift, Zero_shift_EX, C_out, D_out;
	wire [15:0] imm_ID;
	wire [5:0] opCode_ID, funct_ID, opCode_EX, funct_EX, PC_ID, Target_branch, nextPC, PCPlus1, PCPlus1_out, PCPlus1_ID, PCPlus1_wire, adderResult_ID, PCMux2_out, PC_out ;
	wire [4:0] rs_ID, rt_ID, rd_ID, rs_EX, rt_EX, rd_EX, rt_MEM, rd_MEM, rt_WB, rd_WB, writeRegister, shamt;
	wire [3:0] ALUOp_ID, ALUOp_EX;
	wire RegDst_ID, Branch_ID, MemReadEn_ID, MemtoReg_ID, MemWriteEn_ID, RegWriteEn_ID, ALUSrc_ID, Bnq_ID, zero_ID, flush_ID;
	wire RegDst_EX, MemReadEn_EX, MemtoReg_EX, MemWriteEn_EX, RegWriteEn_EX, ALUSrc_EX, Branch_EX , Bnq_EX, zero_EX;
   wire RegDst_MEM, MemReadEn_MEM, MemtoReg_MEM, MemWriteEn_MEM, RegWriteEn_MEM;
	wire RegDst_WB, MemtoReg_WB, RegWriteEn_WB, MemReadEn_WB;
	wire [1:0] A, B, C, D, SW;
	wire [1:0] Jump_ID, Jump_EX;
	wire stall;
	wire And1_out, And2_out;
	wire [25:0]jump_address;
	wire fetch_branch_request, decode_branch_request, predicted_outcome, predicted_outcome_ID, actual_outcome, chosen_pc;
	wire [5:0] predicted_target, predicted_target_ID;
	wire Jump_request;
	wire [1:0] Jump_mux;
	
	
	assign fetch_branch_request = (instruction_out[31:26]==6'h05) || (instruction_out[31:26]==6'h04);
	assign chosen_pc = predicted_outcome && fetch_branch_request;
	assign actual_outcome = And1_out || And2_out;
	
	assign flush_ID= ((actual_outcome && !predicted_outcome_ID && decode_branch_request)|| (!actual_outcome && predicted_outcome_ID && decode_branch_request) || ((predicted_target_ID!=adderResult_ID[5:0]) && actual_outcome && predicted_outcome_ID)|| Jump_ID[1]) && stall;
	
	
	
	assign jump_address= instruction_out[25:0];
	assign Jump_request= ((instruction_out[31:26]==6'h02) || (instruction_out[31:26]==6'h03));
	assign Jump_mux={Jump_ID[1],Jump_request};
	
	wire [51:0] IF_ID_input, IF_ID_output;
	wire [168:0] ID_EX_input, ID_EX_output, stall_output;
	wire [78:0] EX_MEM_input, EX_MEM_output;
	wire [77:0] MEM_WB_input, MEM_WB_output;
	
	//assign opCode = instruction[31:26];
	//assign rd = instruction[15:11];
	//assign rs = instruction[25:21];
	//assign rt = instruction[20:16];
	//assign imm = instruction[15:0];
	//assign funct = instruction[5:0];
	
	
	
	
	programCounter pc(.clk(~clk), .rst(rst), .PCin(nextPC), .PCout(PC), .E(stall));
	
	pipeline #(6) saved_pc(.D(PC),.Q(PC_out),.clk(~clk),.reset(rst),.E(1));
	
	pipeline #(6) saved_pcplus1(.D(PCPlus1),.Q(PCPlus1_out),.clk(~clk),.reset(rst),.E(1));
	
	adder PCAdder(.in1(PC), .in2(6'b000001), .out(PCPlus1));	
	
	instructionMemory IM(.address(PC[5:0]), .clock(clk), .q(instruction));
	
	mux2x1 #(32) flush_mux(.in1(instruction), .in2(32'b0), .s(flush_ID), .out(instruction_out));
	
	BranchPredictor BP(.clk(clk), .fetch_branch_address(instruction_out[5:0]), .fetch_branch_request(fetch_branch_request), .decode_branch_address(IF_ID_output[5:0]), .decode_branch_request(decode_branch_request), .actual_outcome(actual_outcome), .actual_target(adderResult_ID[5:0]), .predicted_outcome(predicted_outcome), .predicted_target(predicted_target), .stall(stall));
	
	ZeroExtend #(26) z_jump(.in(jump_address),.out(Zero_jump));
	
	assign IF_ID_input={predicted_target, PCPlus1_out, predicted_outcome, fetch_branch_request, PC_out, instruction_out};
	
	pipeline #(52) IF_ID(.D(IF_ID_input),.Q(IF_ID_output),.clk(clk),.reset(rst),.E(stall));
	
	assign opCode_ID = IF_ID_output[31:26];
	assign rd_ID = IF_ID_output[15:11];
	assign rs_ID = IF_ID_output[25:21];
	assign rt_ID = IF_ID_output[20:16];
	assign imm_ID = IF_ID_output[15:0];
	assign funct_ID = IF_ID_output[5:0];
	assign shamt= IF_ID_output[10:6]; 
	assign PC_ID = IF_ID_output[37:32];
	assign decode_branch_request = IF_ID_output[38];
	assign predicted_outcome_ID = IF_ID_output[39];
	assign PCPlus1_ID = IF_ID_output[45:40];
	assign predicted_target_ID = IF_ID_output[51:46];
	
	controlUnit CU(.opCode(opCode_ID), .funct(funct_ID), 
				      .RegDst(RegDst_ID), .Branch(Branch_ID), .MemReadEn(MemReadEn_ID), .MemtoReg(MemtoReg_ID),
				      .ALUOp(ALUOp_ID), .MemWriteEn(MemWriteEn_ID), .RegWriteEn(RegWriteEn_ID), .ALUSrc(ALUSrc_ID),.Bnq(Bnq_ID), .Jumb(Jump_ID));
	
	mux2x1 #(5) RFMux(.in1(rt_WB), .in2(rd_WB), .s(RegDst_WB), .out(writeRegister));
	
	registerFile RF(.clk(~clk), .rst(rst), .we(RegWriteEn_WB), 
					    .readRegister1(rs_ID), .readRegister2(rt_ID), .writeRegister(writeRegister),
					    .writeData(writeData_WB), .readData1(rs1_ID), .readData2(rs2_ID), .opCode_ID(opCode_ID), .PC_ID(PCPlus1_ID) );
						 
	mux4x1 #(32) C_mux(.in1(rs1_ID), .in2(ALUResult_MEM), .in3(writeData_WB), .in4(32'b0), .s(C), .out(C_out));
	mux4x1 #(32) D_mux(.in1(rs2_ID), .in2(ALUResult_MEM), .in3(writeData_WB), .in4(32'b0), .s(D), .out(D_out));
						 
	comparetor #(32) cm(.in1(C_out),.in2(D_out),.out(zero_ID));
						 
	signextender SignExtend(.in(imm_ID), .out(extImm_ID));
	
	adder branchAdder(.in1(PC_ID), .in2(extImm_ID), .out(adderResult_ID));
	
	ANDGate branchAnd1(.in1(zero_ID), .in2(Branch_ID), .out(And1_out));
	
	ANDGate branchAnd2(.in1(~zero_ID), .in2(Bnq_ID), .out(And2_out));
	
	ZeroExtend #(5) z_shift(.in(shamt),.out(Zero_shift));

	
		
	assign ID_EX_input={Zero_shift, Jump_ID, Branch_ID , Bnq_ID, opCode_ID, funct_ID, rs_ID, rt_ID, rd_ID, extImm_ID, rs1_ID, rs2_ID, ALUOp_ID, RegDst_ID, MemReadEn_ID, MemtoReg_ID, MemWriteEn_ID, RegWriteEn_ID, ALUSrc_ID};

	mux2x1 #(169) ID_EX_mux(.in1(169'b0), .in2(ID_EX_input), .s(stall), .out(stall_output));
	
	pipeline #(169) ID_EX(.D(stall_output),.Q(ID_EX_output),.clk(clk),.reset(rst),.E(1));
	
	
	assign Zero_shift_EX =ID_EX_output[168:137];
	assign Jump_EX =ID_EX_output[136:135];
	assign Branch_EX =ID_EX_output[134];
	assign Bnq_EX =ID_EX_output[133];
	assign opCode_EX =ID_EX_output[132:127];
	assign funct_EX =ID_EX_output[126:121];
	assign rs_EX =ID_EX_output[120:116];
	assign rt_EX =ID_EX_output[115:111];
	assign rd_EX =ID_EX_output[110:106];
	assign extImm_EX =ID_EX_output[105:74];
	assign rs1_EX =ID_EX_output[73:42];
	assign rs2_EX =ID_EX_output[41:10];
	assign ALUOp_EX =ID_EX_output[9:6];
	assign RegDst_EX =ID_EX_output[5];
	assign MemReadEn_EX =ID_EX_output[4];
	assign MemtoReg_EX =ID_EX_output[3];
	assign MemWriteEn_EX =ID_EX_output[2];
	assign RegWriteEn_EX =ID_EX_output[1];
	assign ALUSrc_EX=ID_EX_output[0];
	
	mux4x1 #(32) A1(.in1(rs1_EX), .in2(ALUResult_MEM), .in3(writeData_WB), .in4(Zero_shift_EX), .s(A), .out(ALUin1));
	
	mux4x1 #(32) A2(.in1(rs2_EX), .in2(ALUResult_MEM), .in3(writeData_WB), .in4(extImm_EX), .s(B), .out(ALUin2));
	
	mux4x1 #(32) A3(.in1(rs2_EX), .in2(ALUResult_MEM), .in3(writeData_WB), .in4(32'b0), .s(SW), .out(memoryWriteData_EX));

	ALU alu(.operand1(ALUin1), .operand2(ALUin2), .opSel(ALUOp_EX), .result(ALUResult_EX), .zero(zero_EX));
	
	assign EX_MEM_input={ALUResult_EX, rt_EX, rd_EX, memoryWriteData_EX, RegDst_EX, MemReadEn_EX, MemtoReg_EX, MemWriteEn_EX, RegWriteEn_EX};
	
	pipeline #(79) EX_MEM(.D(EX_MEM_input),.Q(EX_MEM_output),.clk(clk),.reset(rst),.E(1));
	
	assign ALUResult_MEM = EX_MEM_output[78:47];
	assign rt_MEM = EX_MEM_output[46:42];
   assign rd_MEM = EX_MEM_output[41:37];
   assign memoryWriteData_MEM = EX_MEM_output[36:5];
   assign RegDst_MEM = EX_MEM_output[4];
   assign MemReadEn_MEM = EX_MEM_output[3];
   assign MemtoReg_MEM = EX_MEM_output[2];
   assign MemWriteEn_MEM = EX_MEM_output[1];
   assign RegWriteEn_MEM = EX_MEM_output[0];
	
	
	dataMemory DM(.address(ALUResult_MEM[7:0]), .clock(~clk), .data(memoryWriteData_MEM), .rden(MemReadEn_MEM), .wren(MemWriteEn_MEM), .q(memoryReadData_MEM));
	
	assign MEM_WB_input={MemReadEn_MEM, ALUResult_MEM, rt_MEM, rd_MEM, memoryReadData_MEM, RegDst_MEM, MemtoReg_MEM, RegWriteEn_MEM};
	
	pipeline #(78) MEM_WB(.D(MEM_WB_input),.Q(MEM_WB_output),.clk(clk),.reset(rst),.E(1));
	
	assign MemReadEn_WB = MEM_WB_output[77];
	assign ALUResult_WB = MEM_WB_output[76:45];
   assign rt_WB = MEM_WB_output[44:40];
   assign rd_WB = MEM_WB_output[39:35];
   assign memoryReadData_WB = MEM_WB_output[34:3];
   assign RegDst_WB = MEM_WB_output[2];
   assign MemtoReg_WB = MEM_WB_output[1];
   assign RegWriteEn_WB = MEM_WB_output[0];
	

	
	mux2x1 #(32) WBMux(.in1(ALUResult_WB), .in2(memoryReadData_WB), .s(MemtoReg_WB), .out(writeData_WB));
	
	mux2x1 #(6) PCMux(.in1(PCPlus1), .in2(PCPlus1_ID), .s(flush_ID), .out(PCPlus1_wire));
// we take 6 bits only
	mux2x1 #(6) PCMux1(.in1(PCPlus1_wire), .in2(adderResult_ID), .s(flush_ID && actual_outcome ), .out(Target_branch));
// we take 6 bits only	
	mux4x1 #(6) PCMux2(.in1(Target_branch), .in2(Zero_jump), .in3(C_out), .in4(6'b0), .s(Jump_mux), .out(PCMux2_out));
// we take 6 bits only	
	mux2x1 #(6) PCMux3(.in1(PCMux2_out), .in2(predicted_target), .s(chosen_pc), .out(nextPC));

	forwarding_unit FU(.rd_MEM(rd_MEM), .rd_WB(rd_WB), .rt_MEM(rt_MEM), .rt_WB(rt_WB), .RegWriteEn_MEM(RegWriteEn_MEM), .RegWriteEn_WB(RegWriteEn_WB), .RegDst_EX(RegDst_EX), .RegDst_MEM(RegDst_MEM), .RegDst_WB(RegDst_WB), .ALUSrc_EX(ALUSrc_EX), .rs_EX(rs_EX), .rt_EX(rt_EX), .Branch_ID(Branch_ID), .Bnq_ID(Bnq_ID), .Branch_EX(Branch_EX), .Bnq_EX(Bnq_EX), .MemReadEn_WB(MemReadEn_WB), .rs_ID(rs_ID), .rt_ID(rt_ID), .Jump_ID(Jump_ID), .Jump_EX(Jump_EX), .opCode_EX(opCode_EX), .funct_EX(funct_EX), .A(A), .B(B), .C(C), .D(D), .SW(SW));

	hazard_detection_unit HU(.rt_EX(rt_EX), .rt_MEM(rt_MEM), .MemWriteEn_ID(MemWriteEn_ID), .MemReadEn_EX(MemReadEn_EX), .MemReadEn_MEM(MemReadEn_MEM), .rs_ID(rs_ID), .rt_ID(rt_ID), .rd_EX(rd_EX), .RegDst_ID(RegDst_ID), .RegDst_EX(RegDst_EX), .Branch_ID(Branch_ID), .RegWriteEn_EX(RegWriteEn_EX), .Jump_ID(Jump_ID), .stall(stall), .Bnq_ID(Bnq_ID));
	
endmodule
