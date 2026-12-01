module hazard_detection_unit(rt_EX, rt_MEM, MemWriteEn_ID, MemReadEn_EX, MemReadEn_MEM, rs_ID, rt_ID, rd_EX, RegDst_ID, RegDst_EX, Branch_ID, Bnq_ID, Jump_ID, RegWriteEn_EX, stall);

input [4:0] rt_EX, rt_MEM, rs_ID, rd_EX, rt_ID;
input MemWriteEn_ID, MemReadEn_EX, MemReadEn_MEM, RegDst_ID, RegDst_EX, Branch_ID, Bnq_ID, RegWriteEn_EX;
input [1:0] Jump_ID;
output reg stall;

initial stall <= 1'b0;

 always @(*) begin
 
  stall =1;
 
  if(RegDst_ID && Jump_ID==2'b00) begin
  
     if(rt_EX==rs_ID && MemReadEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		if(rt_EX==rt_ID && MemReadEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		 end
		 
		 
	if(!RegDst_ID && !Branch_ID && !Bnq_ID && Jump_ID==2'b00)  begin
	 
	   if(rt_EX==rs_ID && MemReadEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
	   if(rt_EX==rt_ID && MemWriteEn_ID && MemReadEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		 end
		 
		 
		 
   if(!RegDst_ID && Branch_ID)  begin
	 
	   if(rt_EX==rs_ID && MemReadEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		 if(rt_EX==rt_ID && MemReadEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		 
		 end
		 
		 
		 
		 
	if( Branch_ID && RegDst_EX )  begin
	 
	   if(rd_EX==rs_ID && RegWriteEn_EX && rd_EX!=0) begin
	     
	    stall=0; end
		 
		 if(rd_EX==rt_ID && RegWriteEn_EX && rd_EX!=0) begin
	     
	    stall=0; end
		 
		 
		 end
		 
		 
   if( Branch_ID && !RegDst_EX)  begin
	 
	   if(rt_EX==rs_ID && RegWriteEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		 if(rt_EX==rt_ID && RegWriteEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		 
		 end

		 
		 
	if(Branch_ID) begin
	
	   if(rt_MEM==rs_ID && MemReadEn_MEM && rt_MEM!=0) begin
	     
	    stall=0; end
		 
		if(rt_MEM==rt_ID && MemReadEn_MEM && rt_MEM!=0) begin
	     
	    stall=0; end
		 
		 end
		 
		 
	 if(!RegDst_ID && Bnq_ID)  begin
	 
	   if(rt_EX==rs_ID && MemReadEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		 if(rt_EX==rt_ID && MemReadEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		 
		 end
		 
		 
		 
		 
	if( Bnq_ID && RegDst_EX)  begin
	 
	   if(rd_EX==rs_ID && RegWriteEn_EX && rd_EX!=0) begin
	     
	    stall=0; end
		 
		 if(rd_EX==rt_ID && RegWriteEn_EX && rd_EX!=0) begin
	     
	    stall=0; end
		 
		 
		 end
		 
		 
   if( Bnq_ID && !RegDst_EX)  begin
	 
	   if(rt_EX==rs_ID && RegWriteEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		 if(rt_EX==rt_ID && RegWriteEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		 
		 end

		 
		 
	if(Bnq_ID) begin
	
	   if(rt_MEM==rs_ID && MemReadEn_MEM && rt_MEM!=0) begin
	     
	    stall=0; end
		 
		if(rt_MEM==rt_ID && MemReadEn_MEM && rt_MEM!=0) begin
	     
	    stall=0; end
		 
		 end
		 
		 
		 
		 
	 if(RegDst_ID && Jump_ID==2'b10)  begin
	 
	   if(rt_EX==rs_ID && MemReadEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		 end
		 
		 
		 
		 
	if( Jump_ID==2'b10 && RegDst_EX )  begin
	 
	   if(rd_EX==rs_ID && RegWriteEn_EX && rd_EX!=0) begin
	     
	    stall=0; end
		 
		 end
		 
		 
   if( Jump_ID==2'b10 && !RegDst_EX )  begin
	 
	   if(rt_EX==rs_ID && RegWriteEn_EX && rt_EX!=0) begin
	     
	    stall=0; end
		 
		 end

		 
		 
	if(Jump_ID==2'b10) begin
	
	   if(rt_MEM==rs_ID && MemReadEn_MEM && rt_MEM!=0) begin
	     
	    stall=0; end
		 
		 end
		 
		 
	end  
	
	
	endmodule
	  
	  






	
		 
	     
