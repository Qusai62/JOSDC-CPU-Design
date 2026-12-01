module mux8x1 #(parameter size = 32) (in1, in2, in3, in4, in5, in6, in7, in8, s, out);

input[2:0] s;
input [size -1:0] in1, in2, in3, in4, in5, in6, in7, in8;
output [size -1:0] out;

assign out =(s == 3'b000) ? in1 :
               (s == 3'b001) ? in2 :
               (s == 3'b010) ? in3:
               (s == 3'b011) ? in4 : 
					(s == 3'b100) ? in5 : 
					(s == 3'b101) ? in6 : 
					(s == 3'b110) ? in7 : 
					(s == 3'b111) ? in8 : 1'b0;
					

endmodule
