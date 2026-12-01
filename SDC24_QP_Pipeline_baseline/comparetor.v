module comparetor #(parameter size=32)(in1,in2,out);

input [size-1:0]in1,in2;
output out;

  assign out = (in1 == in2);
		

endmodule 