module forwarding_unit(rd_MEM, rd_WB, rt_MEM, rt_WB, RegWriteEn_MEM, RegWriteEn_WB, RegDst_EX, RegDst_MEM, RegDst_WB, ALUSrc_EX, Branch_ID, Bnq_ID, Branch_EX , Bnq_EX, MemReadEn_WB, rs_ID, rt_ID, rs_EX, rt_EX, Jump_ID, Jump_EX, opCode_EX, funct_EX, A, B, C, D, SW);

input [4:0] rd_MEM, rd_WB, rt_MEM, rt_WB , rs_EX, rs_ID, rt_ID ,rt_EX;
input [5:0] opCode_EX, funct_EX;
input RegWriteEn_MEM, RegWriteEn_WB, RegDst_EX, RegDst_MEM, RegDst_WB, ALUSrc_EX, Branch_ID , Bnq_ID, Branch_EX , Bnq_EX, MemReadEn_WB;
input [1:0] Jump_ID, Jump_EX;
output reg [1:0] A, B, C, D, SW;


always @(*) begin

A=2'b00; B=2'b00; C=2'b00; D=2'b00; SW=2'b00; 


if(RegDst_MEM && RegDst_EX && Jump_EX==2'b00 ) begin

  if(rd_MEM==rs_EX && RegWriteEn_MEM && rd_MEM!=0) begin
    A=2'b01; end

  if(rd_MEM==rt_EX && RegWriteEn_MEM && rd_MEM!=0) begin
    B=2'b01; end
	 end
	 
	 
 if(RegDst_MEM && !RegDst_EX && Jump_EX==2'b00 && !Branch_EX && !Bnq_EX) begin
 
  if(rd_MEM==rs_EX && RegWriteEn_MEM && rd_MEM!=0) begin
    A=2'b01; end
  if(rd_MEM==rt_EX && RegWriteEn_MEM && rd_MEM!=0 && opCode_EX==6'h2b) begin // sw   or memwrite
    SW=2'b01; end 
	 
	 end
	 
	 
	 
if(!RegDst_MEM && RegDst_EX && Jump_EX==2'b00 ) begin

  if(rt_MEM==rs_EX && RegWriteEn_MEM && rt_MEM!=0) begin
    A=2'b01; end

  if(rt_MEM==rt_EX && RegWriteEn_MEM && rt_MEM!=0) begin
    B=2'b01; end
	 end
	 
 if(!RegDst_MEM && !RegDst_EX && Jump_EX==2'b00 && !Branch_EX && !Bnq_EX) begin
 
  if(rt_MEM==rs_EX && RegWriteEn_MEM && rt_MEM!=0) begin
    A=2'b01; end
  if(rt_MEM==rt_EX && RegWriteEn_MEM && rt_MEM!=0 && opCode_EX==6'h2b) begin // sw   or memwrite
    SW=2'b01; end 
	 end
	 
	 
	 // WB to EX
	 
if(RegDst_WB && RegDst_EX && Jump_EX==2'b00 ) begin

  if(rd_WB==rs_EX && RegWriteEn_WB && rd_WB!=0 && ~(rd_MEM==rs_EX && RegWriteEn_MEM && rd_MEM!=0)) begin
    A=2'b10; end

  if(rd_WB==rt_EX && RegWriteEn_WB && rd_WB!=0 && ~(rd_MEM==rt_EX && RegWriteEn_MEM && rd_MEM!=0)) begin
    B=2'b10; end
	 end
	 
	 
 if(RegDst_WB && !RegDst_EX && Jump_EX==2'b00 && !Branch_EX && !Bnq_EX) begin
 
  if(rd_WB==rs_EX && RegWriteEn_WB && rd_WB!=0 && ~(rd_MEM==rs_EX && RegWriteEn_MEM && rd_MEM!=0)) begin
    A=2'b10; end
  if(rd_WB==rt_EX && RegWriteEn_WB && rd_WB!=0 && opCode_EX==6'h2b && ~(rd_MEM==rt_EX && RegWriteEn_MEM && rd_MEM!=0 && opCode_EX==6'h2b)) begin // sw   or memwrite
    SW=2'b10; end
	 end
	 
	 
	 
if(!RegDst_WB && RegDst_EX && Jump_EX==2'b00) begin

  if(rt_WB==rs_EX && RegWriteEn_WB && rt_WB!=0 && ~(rt_MEM==rs_EX && RegWriteEn_MEM && rt_MEM!=0)) begin
    A=2'b10; end

  if(rt_WB==rt_EX && RegWriteEn_WB && rt_WB!=0 && ~(rt_MEM==rt_EX && RegWriteEn_MEM && rt_MEM!=0)) begin
    B=2'b10; end
	 end
	 
 if(!RegDst_WB && !RegDst_EX  && Jump_EX==2'b00 && !Branch_EX && !Bnq_EX) begin
 
  if(rt_WB==rs_EX && RegWriteEn_WB && rt_WB!=0 && ~(rt_MEM==rs_EX && RegWriteEn_MEM && rt_MEM!=0)) begin
    A=2'b10; end
  if(rt_WB==rt_EX && RegWriteEn_WB && rt_WB!=0 && opCode_EX==6'h2b && ~(rt_MEM==rt_EX && RegWriteEn_MEM && rt_MEM!=0 && opCode_EX==6'h2b)) begin // sw   or memwrite
    SW=2'b10; end
	 end
	 
	 
  if(ALUSrc_EX)
	 B=2'b11;
	 
  if(Branch_ID && MemReadEn_WB && rt_WB==rs_ID && rt_WB!=0)
    C=2'b10;
	 
  if(Branch_ID && MemReadEn_WB && rt_WB==rt_ID && rt_WB!=0)
    D=2'b10;
	 
	 
 if( RegDst_MEM ) begin
	
  if(Branch_ID && RegWriteEn_MEM && rd_MEM==rs_ID && rd_MEM!=0)
    C=2'b01;
	 
  if(Branch_ID && RegWriteEn_MEM && rd_MEM==rt_ID && rd_MEM!=0)
    D=2'b01;
	 
  end
  
  
  if(!RegDst_MEM ) begin
	
  if(Branch_ID && RegWriteEn_MEM && rt_MEM==rs_ID && rt_MEM!=0)
    C=2'b01;
	 
  if(Branch_ID && RegWriteEn_MEM && rt_MEM==rt_ID && rt_MEM!=0)
    D=2'b01;
	 
  end
  
  
   if(Bnq_ID && MemReadEn_WB && rt_WB==rs_ID && rt_WB!=0)
    C=2'b10;
	 
   if(Bnq_ID && MemReadEn_WB && rt_WB==rt_ID && rt_WB!=0)
    D=2'b10;
	 
 if( RegDst_MEM) begin
	
  if(Bnq_ID && RegWriteEn_MEM && rd_MEM==rs_ID && rd_MEM!=0)
    C=2'b01;
	 
  if(Bnq_ID && RegWriteEn_MEM && rd_MEM==rt_ID && rd_MEM!=0)
    D=2'b01;
	 
  end
  
  
  if(!RegDst_MEM) begin
	
  if(Bnq_ID && RegWriteEn_MEM && rt_MEM==rs_ID && rt_MEM!=0)
    C=2'b01;
	 
  if(Bnq_ID && RegWriteEn_MEM && rt_MEM==rt_ID && rt_MEM!=0)
    D=2'b01;
	 
  end
   
  if(Jump_ID==2'b10 && MemReadEn_WB && rt_WB==rs_ID && rt_WB!=0)
    C=2'b10;
	 
	 
 if( RegDst_MEM) begin
	
  if(Jump_ID==2'b10 && RegWriteEn_MEM && rd_MEM==rs_ID && rd_MEM!=0)
    C=2'b01;
	 
  end
  
  
  if(!RegDst_MEM) begin
	
  if(Jump_ID==2'b10 && RegWriteEn_MEM && rt_MEM==rs_ID && rt_MEM!=0)
    C=2'b01;
	 
  end
	
  if(opCode_EX==6'b000000 && funct_EX==6'b000000)	begin
     
		 A=2'b11;
	
	 end
	 
  if(opCode_EX==6'b000000 && funct_EX==6'b000010)	begin
		 A=2'b11;
	
	 end
	 
 end



 endmodule 