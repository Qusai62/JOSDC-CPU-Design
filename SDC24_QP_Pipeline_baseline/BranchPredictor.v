module BranchPredictor (clk, fetch_branch_address, fetch_branch_request, decode_branch_address, decode_branch_request, actual_outcome, actual_target, predicted_outcome, predicted_target, stall);
    input clk;
    input [5:0] fetch_branch_address;            // Branch address in the Fetch stage
    input  fetch_branch_request;                 // Branch request signal in the Fetch stage
	 input [5:0] decode_branch_address;
	 input decode_branch_request;
    input actual_outcome;                      // Actual branch outcome in the Decode stage
    input [5:0] actual_target;               // Actual target address in the Decode stage
	 input stall;
    output reg predicted_outcome;            // Predicted outcome in the Fetch stage
    output reg [5:0] predicted_target;     // Predicted target address in the Fetch stage
    
	 
	 
	 

    // BHT with 256 entries of 2-bit counters
    reg [1:0] BHT [63:0];
    // BTB with 256 entries for target addresses and valid bits
    reg [5:0] BTB_target [63:0];
    reg BTB_valid [63:0];
	 

   

    // Initialize BHT and BTB
    integer i;
    initial begin
        for (i = 0; i < 64; i = i + 1) begin
            BHT[i] = 2'b01;            // Weakly not taken state
            BTB_valid[i] = 1'b0;       // Mark BTB entries as invalid
				BTB_target[i]=6'b000000;
        end
		  predicted_outcome=0;
		  predicted_target=6'b000000;
		  
    end

	
    // Fetch Stage - Make prediction based on BHT and BTB
    always @(posedge fetch_branch_request) begin
            predicted_outcome = (BHT[fetch_branch_address][1] == 1'b1);  // Predict taken if MSB of BHT counter is 1
            predicted_target = BTB_valid[fetch_branch_address] ? BTB_target[fetch_branch_address] : 6'h00;  		   
    end
	 

    // Execute Stage - Update BHT and BTB based on actual outcome
    always @(negedge clk) begin
        if (decode_branch_request && stall ) begin
            // Update BHT based on actual branch outcome
            if (actual_outcome) begin
                if (BHT[decode_branch_address] < 2'b11)
                    BHT[decode_branch_address] = BHT[decode_branch_address] + 1; // Increment if branch taken
            end else begin
                if (BHT[decode_branch_address] > 2'b00)
                    BHT[decode_branch_address] = BHT[decode_branch_address] - 1; // Decrement if branch not taken
            end

            // Update BTB with actual target 
            
                BTB_target[decode_branch_address] = actual_target;
                BTB_valid[decode_branch_address] = 1'b1; // Mark entry as valid
     
        end
    end
endmodule
