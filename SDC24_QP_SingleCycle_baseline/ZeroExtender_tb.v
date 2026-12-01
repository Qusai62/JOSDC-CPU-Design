module ZeroExtender_tb;


 reg [4:0] in;
    wire [31:0] out;

 ZeroExtend uut (
        .in(in),
        .out(out)
    );

	 initial begin
        // Display header
        $display("Time | Input (16-bit) | Output (32-bit)");
        $display("---------------------------------------");

        // Test case 1: All zeros
        in = 4'b0000;
        #10; // Wait for output to stabilize
       // $display("%0t | %b | %b", $time, in, out);

        // Test case 2: All ones
        in = 4'b1111;
        #10;
    //    $display("%0t | %b | %b", $time, in, out);

        // Test case 3: Half ones, half zeros
        in = 4'b1110;
        #10;
      //  $display("%0t | %b | %b", $time, in, out);

        // Test case 4: Alternate bits
        in = 4'b1010;
        #10;
       // $display("%0t | %b | %b", $time, in, out);

        // Test case 5: Random pattern
        in = 4'b0101;
        #10;
       // $display("%0t | %b | %b", $time, in, out);

        // End simulation
        $finish;
    end
endmodule